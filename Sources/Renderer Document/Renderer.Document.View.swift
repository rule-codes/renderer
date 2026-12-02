#if Byte
    public import Renderer

    extension Renderer.Document {

        public protocol View: ~Copyable {
            associatedtype Body: View & ~Copyable
            @Builder var body: Body { get }

            static func _render(
                _ view: borrowing Self,
                context: inout Context
            )
        }
    }

    extension Renderer.Document.View where Self: Copyable {

        @inlinable
        public static func _render(
            _ view: borrowing Self,
            context: inout Renderer.Document.Context
        ) {
            let viewCopy = copy view
            let pointer = UnsafeMutablePointer<Self>.allocate(capacity: 1)
            unsafe pointer.initialize(to: viewCopy)
            unsafe context._stack.append(
                .render(
                    pointer: UnsafeMutableRawPointer(pointer),
                    thunk: Renderer.Document.Thunk(view: Self.self)
                )
            )
        }
    }

    extension Renderer.Document.View where Self: ~Copyable, Body == Never {

        static var unrendered: Never {
            // swift-linter:disable:next fatal error outside tests
            // REASON: The only statement of a property of type Never, which the rule exempts since rule-codes/Issues#271; the linter CI runs predates that.
            fatalError("A view whose Body is Never has no body; rendering is performed by _render")
        }
    }

    extension Never: Renderer.Document.View {

        public typealias Body = Never

        public var body: Never { Self.unrendered }

        public static func _render(
            _ view: borrowing Self,
            context: inout Renderer.Document.Context
        ) {}
    }
#endif
