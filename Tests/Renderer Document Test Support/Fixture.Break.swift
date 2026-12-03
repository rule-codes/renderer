#if Byte
    public import Renderer_Document

    extension Fixture {
        public struct Break: Renderer.Document.View, Sendable {
            public init() {}

            public typealias Body = Never
            public var body: Never { fatalError("body is never evaluated; rendering is performed by _render") }

            public static func _render(
                _ view: borrowing Self,
                context: inout Renderer.Document.Context
            ) {
                context.`break`.line()
            }
        }
    }
#endif
