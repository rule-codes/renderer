#if Byte
    public import Renderer

    extension Array: Renderer.Document.View where Element: Renderer.Document.View {

        public typealias Body = Never

        public var body: Never { fatalError("rendered by _render") }

        public static func _render(
            _ view: borrowing Self,
            context: inout Renderer.Document.Context
        ) {
            let marker = unsafe context._stack.count
            let copy = copy view
            for element in copy {
                let pointer = UnsafeMutablePointer<Element>.allocate(capacity: 1)
                unsafe pointer.initialize(to: element)
                unsafe context._stack.append(
                    .render(
                        pointer: UnsafeMutableRawPointer(pointer),
                        thunk: Renderer.Document.Thunk(Element.self)
                    )
                )
            }
            context._reverse(above: marker)
        }
    }
#endif
