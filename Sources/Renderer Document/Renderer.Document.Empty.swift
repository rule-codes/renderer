#if Byte
    public import Renderer

    extension Renderer.Document {
        public struct Empty: Renderer.Document.View, Sendable, Hashable {
            public init() {}
        }
    }

    extension Renderer.Document.Empty {
        public typealias Body = Never

        public var body: Never { Self.unrendered }

        public static func _render(
            _ view: borrowing Self,
            context: inout Renderer.Document.Context
        ) {}
    }
#endif
