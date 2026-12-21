#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Renderer
    import Renderer_Document
    import Testing

    extension Allocations {
        static var push: Renderer.Document.Push {
            Renderer.Document.Push(
                block: { _, _ in },
                inline: { _, _ in },
                list: { _, _ in },
                item: {},
                link: { _ in }
            )
        }

        static func context() -> Renderer.Document.Context {
            Renderer.Document.Context(
                text: { _ in },
                break: Renderer.Document.Break(line: {}, thematic: {}, page: {}),
                image: { _, _ in },
                push: Self.push,
                pop: Renderer.Document.Pop(block: {}, inline: {}, list: {}, item: {}, link: {})
            )
        }

        @Test
        func `push and builder`() {
            let identity = Renderer.Document.Identity(7)
            Self.record("Renderer.Document.Push.list(kind:start:)", expected: 0) {
                Self.push.list(kind: .ordered, start: 3)
            }
            Self.record("Renderer.Document.Push.identity(_:)", expected: 0) {
                Self.push.identity(identity)
            }
            Self.record("Renderer.Document.Builder.buildBlock(_: repeat each Content)", expected: 1) {
                Benchmark.consume(Renderer.Document.Builder.buildBlock(Renderer.Document.Empty(), Renderer.Document.Empty()))
            }
        }

        @Test
        func `context calls`() {
            var context = Self.context()
            let actions: [Renderer.Document.Action] = [.text("a"), .push(.item), .pop(.item)]
            Self.record("Renderer.Document.Context.apply(inlineStyle:)", expected: 0) {
                Benchmark.consume(context.apply(inlineStyle: 1))
            }
            Self.record("Renderer.Document.Context.interpret(_: Renderer.Document.Action)", expected: 0) {
                context.interpret(.text("a"))
            }
            Self.record("Renderer.Document.Context.interpret(_: [Renderer.Document.Action])", expected: 0) {
                context.interpret(actions)
            }
            Self.record("Renderer.Document.Context.render(_:)", expected: 0) {
                context.render(Renderer.Document.Empty())
            }
            Self.record("Renderer.Document.Context.open(push:pop:)", expected: 0) {
                context.open(push: .item, pop: .item)
            }
        }
    }
#endif
