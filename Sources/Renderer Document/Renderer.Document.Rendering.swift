#if Byte && !hasFeature(Embedded)
    public import Renderer
    internal import _Concurrency

    extension Renderer.Document {

        public struct Rendering: ~Copyable {

            var context: Context

            public init<V: Renderer.Document.View & ~Copyable>(_ view: borrowing V, into context: consuming Context) {
                self.context = context
                self.context._waiting = .possible
                V._render(view, context: &self.context)
            }

            deinit {
                for unsafe work in unsafe context._stack {
                    if case .render(let pointer, let thunk) = unsafe work { unsafe thunk.destroy(pointer) }
                }
            }
        }
    }

    extension Renderer.Document.Rendering {

        public mutating func advance(until enough: () -> Bool) throws(Failure) -> Stop {
            while true {
                if context._waiting == .missed { throw .nested }
                guard let work = unsafe context._stack.last else { return .end }
                if case .awaited = unsafe work { return .awaited }
                if enough() { return .enough }
                context._step()
            }
        }

        public mutating func wait() async throws(Failure) {
            guard case .awaited(let content)? = unsafe context._stack.last else { return }
            unsafe context._stack.removeLast()
            if Task.isCancelled { throw .cancelled }
            let render: (inout Renderer.Document.Context) -> Void
            do {
                render = try await content()
            } catch {
                throw Task.isCancelled ? .cancelled : error
            }
            if Task.isCancelled { throw .cancelled }
            render(&context)
        }
    }
#endif
