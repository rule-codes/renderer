import Renderer
import Testing

enum `Renderer Tests` {}

extension `Renderer Tests` {
    @Suite struct `Renderers reuse operations across inputs and mutate supplied contexts` {
        struct Prefixed: Renderer.`Protocol` {
            let prefix: String
            func render(_ input: borrowing String, into context: inout String) { context += prefix + input }
        }

        struct Event: Renderer.`Protocol` {
            let offset: Int
            func render(_ input: borrowing Int, into context: inout [Int]) { context.append(input + offset) }
        }

        enum Owned {
            struct Input: ~Copyable { let value: String }
            struct Writer: ~Copyable, Renderer.`Protocol` {
                borrowing func render(_ input: borrowing Input, into context: inout String) { context += input.value }
            }
        }
        fileprivate struct OwnedContext: ~Copyable { var count = 0 }

        @Test func `An operation is independent of an input instance`() {
            let renderer = Prefixed(prefix: "[")
            var context = ""
            renderer.render("a", into: &context)
            renderer.render("b", into: &context)
            #expect(context == "[a[b")
        }

        @Test func `A target need not be text or bytes`() {
            var context: [Int] = []
            [Event(offset: 1), Event(offset: 4)].render(3, into: &context)
            let absent: Event? = nil
            absent.render(3, into: &context)
            #expect(context == [4, 7])
        }

        @Test func `Noncopyable inputs and renderers are borrowed`() {
            let renderer = Owned.Writer()
            let input = Owned.Input(value: "a")
            var context = ""
            renderer.render(input, into: &context)
            renderer.render(input, into: &context)
            #expect(context == "aa")
        }

        @Test func `A witness can mutate a noncopyable context`() {
            let renderer = Renderer.Witness<Int, OwnedContext, Never> { input, context in context.count += input }
            var context = OwnedContext()
            renderer.render(3, into: &context)
            #expect(context.count == 3)
        }
    }
}
