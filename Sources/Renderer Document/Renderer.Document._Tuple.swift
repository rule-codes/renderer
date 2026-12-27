#if Byte
    public import Renderer

    #if !hasFeature(Embedded)
        extension Renderer.Document {

            public struct _Tuple<each Content> {

                @usableFromInline
                let storage: Renderer.Document.Indirect<(repeat each Content)>

                @inlinable
                public var content: (repeat each Content) {
                    borrow { storage.value }
                }

                @inlinable
                public init(_ content: repeat each Content) {
                    self.storage = Renderer.Document.Indirect((repeat each content))
                }
            }
        }

        extension Renderer.Document._Tuple: Renderer.Document.View where repeat each Content: Renderer.Document.View {

            public typealias Body = Never

            public var body: Never { fatalError("rendered by _render") }

            public static func _render(
                _ view: borrowing Self,
                context: inout Renderer.Document.Context
            ) {
                let marker = unsafe context._stack.count
                func push<V: Renderer.Document.View>(_ v: V, _ ctx: inout Renderer.Document.Context) {
                    let pointer = UnsafeMutablePointer<V>.allocate(capacity: 1)
                    unsafe pointer.initialize(to: v)
                    unsafe ctx._stack.append(
                        .render(
                            pointer: UnsafeMutableRawPointer(pointer),
                            thunk: Renderer.Document.Thunk(V.self)
                        )
                    )
                }
                repeat push(each view.content, &context)
                context._reverse(above: marker)
            }
        }

        extension Renderer.Document._Tuple: Sendable where repeat each Content: Sendable {}
    #endif
#endif
