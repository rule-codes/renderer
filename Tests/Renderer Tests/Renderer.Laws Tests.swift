import Renderer
import Renderer_Test_Support
import Testing

private struct Prefixed: Renderer.`Protocol` {
    let prefix: String
    func render(_ input: borrowing String, into context: inout String) { context += prefix + input }
}

private struct Word: Renderer.Renderable {
    struct Operation: Renderer.`Protocol` {
        func render(_ input: borrowing Word, into context: inout String) { context += input.text }
    }

    static var renderer: Operation { .init() }

    let text: String
}

@Suite
struct `Renderer.Laws Tests` {

    @Test
    func `A renderer writes the same for the same input`() {
        #expect(Renderer.Laws.repeats(Prefixed(prefix: "["), "a", context: { "" }, observe: { copy $0 }))
    }

    @Test
    func `A renderer that depends on how often it ran breaks the law`() {
        final class Count { var value = 0 }
        struct Counting: Renderer.`Protocol` {
            let count = Count()
            func render(_: borrowing Int, into context: inout Int) {
                count.value += 1
                context += count.value
            }
        }
        #expect(!Renderer.Laws.repeats(Counting(), 0, context: { 0 }, observe: { copy $0 }))
    }

    @Test
    func `A renderable value renders as its type's renderer renders it`() {
        #expect(Renderer.Laws.renders(Word(text: "a"), context: { "" }, observe: { copy $0 }))
    }
}
