#if Byte && !hasFeature(Embedded)
    public import Renderer
    public import _Concurrency

    extension Renderer.Document {

        public struct Arriving<Elements: AsyncSequence, Content: Renderer.Document.View, Placeholder: Renderer.Document.View> {

            public let elements: Elements

            public let content: @Sendable (Elements.Element) -> Content

            public let placeholder: Placeholder

            public init(
                _ elements: Elements,
                @Renderer.Document.Builder content: @escaping @Sendable (Elements.Element) -> Content,
                @Renderer.Document.Builder placeholder: () -> Placeholder = { Renderer.Document.Empty() }
            ) {
                self.elements = elements
                self.content = content
                self.placeholder = placeholder()
            }
        }
    }

    extension Renderer.Document.Arriving: Renderer.Document.View {

        public typealias Body = Never

        public var body: Never { fatalError("rendered by _render") }

        public static func _render(
            _ view: borrowing Self,
            context: inout Renderer.Document.Context
        ) {
            guard context._canWait() else { return Placeholder._render(view.placeholder, context: &context) }
            let content = view.content
            var elements = view.elements.makeAsyncIterator()
            func next() async throws(Renderer.Document.Rendering.Failure) -> (inout Renderer.Document.Context) -> Void {
                let arrived: Elements.Element?
                do { arrived = try await elements.next(isolation: #isolation) } catch { throw .content(error) }
                guard let element = arrived else { return { _ in } }
                let view = content(element)
                return { context in
                    unsafe context._stack.append(.awaited(next))
                    Content._render(view, context: &context)
                }
            }
            unsafe context._stack.append(.awaited(next))
        }
    }

    extension Renderer.Document.Arriving: Sendable where Elements: Sendable, Placeholder: Sendable {}
#endif
