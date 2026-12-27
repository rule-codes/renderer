#if Byte
    public import Renderer

    extension Renderer.Document {

        public struct ForEach<Data: Swift.Collection, ID: Hashable, Content: Renderer.Document.View> {

            public let data: Data

            public let id: (Data.Element) -> ID

            public let content: (Data.Element) -> Content

            public init(
                _ data: Data,
                id: @escaping (Data.Element) -> ID,
                @Renderer.Document.Builder content: @escaping (Data.Element) -> Content
            ) {
                self.data = data
                self.id = id
                self.content = content
            }
        }
    }

    extension Renderer.Document.ForEach: Renderer.Document.View {

        public typealias Body = Never

        public var body: Never { fatalError("rendered by _render") }

        public static func _render(
            _ view: borrowing Self,
            context: inout Renderer.Document.Context
        ) {
            #if !hasFeature(Embedded)
                if context._waiting == .possible {
                    return resume(view.data.makeIterator(), id: view.id, content: view.content, context: &context)
                }
            #endif
            for element in view.data {
                context.interpret(.push(.identity(Renderer.Document.Identity(view.id(element)))))
                context.render(view.content(element))
                context.interpret(.pop(.identity))
            }
        }

        #if !hasFeature(Embedded)
            private static func resume(
                _ rows: Data.Iterator,
                id: @escaping (Data.Element) -> ID,
                content: @escaping (Data.Element) -> Content,
                context: inout Renderer.Document.Context
            ) {
                var rows = rows
                guard let element = rows.next() else { return }
                unsafe context._stack.append(
                    .resume { [rows] context in resume(rows, id: id, content: content, context: &context) }
                )
                unsafe context._stack.append(.action(.pop(.identity)))
                context.interpret(.push(.identity(Renderer.Document.Identity(id(element)))))
                Content._render(content(element), context: &context)
            }
        #endif
    }
#endif
