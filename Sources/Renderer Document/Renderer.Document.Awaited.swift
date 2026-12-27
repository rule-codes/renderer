#if Byte && !hasFeature(Embedded)
    public import Renderer
    internal import _Concurrency

    extension Renderer.Document {

        public struct Awaited<Content: Renderer.Document.View, Placeholder: Renderer.Document.View, Failure: Swift.Error> {

            public let content: @Sendable () async throws(Failure) -> Content

            public let placeholder: Placeholder

            public init(
                @Renderer.Document.Builder content: @escaping @Sendable () async throws(Failure) -> Content,
                @Renderer.Document.Builder placeholder: () -> Placeholder = { Renderer.Document.Empty() }
            ) {
                self.content = content
                self.placeholder = placeholder()
            }
        }
    }

    extension Renderer.Document.Awaited: Renderer.Document.View {

        public typealias Body = Never

        public var body: Never { fatalError("rendered by _render") }

        public static func _render(
            _ view: borrowing Self,
            context: inout Renderer.Document.Context
        ) {
            guard context._canWait() else { return Placeholder._render(view.placeholder, context: &context) }
            let content = view.content
            unsafe context._stack.append(
                .awaited { () async throws(Renderer.Document.Rendering.Failure) in
                    let view: Content
                    do { view = try await content() } catch { throw .content(error) }
                    return { context in Content._render(view, context: &context) }
                }
            )
        }
    }

    extension Renderer.Document.Awaited: Sendable where Placeholder: Sendable {}
#endif
