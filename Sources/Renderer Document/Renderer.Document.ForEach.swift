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

        public var body: Never { Self.unrendered }

        public static func _render(
            _ view: borrowing Self,
            context: inout Renderer.Document.Context
        ) {
            #if !hasFeature(Embedded)
                if context._waiting == .possible { return resume(view, at: view.data.startIndex, context: &context) }
            #endif
            for element in view.data {
                context.interpret(.push(.identity(Renderer.Document.Identity(view.id(element)))))
                context.render(view.content(element))
                context.interpret(.pop(.identity))
            }
        }

        #if !hasFeature(Embedded)
            private static func resume(
                _ view: borrowing Self,
                at index: Data.Index,
                context: inout Renderer.Document.Context
            ) {
                guard index != view.data.endIndex else { return }
                let element = view.data[index]
                let copy = copy view
                unsafe context._stack.append(
                    .resume { context in resume(copy, at: copy.data.index(after: index), context: &context) }
                )
                unsafe context._stack.append(.action(.pop(.identity)))
                context.interpret(.push(.identity(Renderer.Document.Identity(view.id(element)))))
                Content._render(view.content(element), context: &context)
            }
        #endif
    }
#endif
