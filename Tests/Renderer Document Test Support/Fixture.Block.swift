#if Byte
    public import Renderer_Document

    extension Fixture {
        public struct Block<Content: Renderer.Document.View>: Renderer.Document.View {
            public let role: Renderer.Document.Semantic.Block?
            public let style: Renderer.Document.Style
            public let content: Content

            public init(
                role: Renderer.Document.Semantic.Block? = nil,
                style: Renderer.Document.Style = .empty,
                @Renderer.Document.Builder content: () -> Content
            ) {
                self.role = role
                self.style = style
                self.content = content()
            }

            public typealias Body = Never
            public var body: Never { fatalError("body is never evaluated; rendering is performed by _render") }

            public static func _render(
                _ view: borrowing Self,
                context: inout Renderer.Document.Context
            ) {
                context.open(
                    push: .block(role: view.role, style: view.style),
                    pop: .block
                )
                Content._render(view.content, context: &context)
            }
        }
    }
#endif
