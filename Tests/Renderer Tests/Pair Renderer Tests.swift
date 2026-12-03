import Renderer
import Testing

enum `Pair Renderer Tests` {}

extension `Pair Renderer Tests` {
    @Suite struct `Pair renderer contracts` {
        enum Failure: Swift.Error, Equatable { case stopped }

        struct Prefixed: Renderer.`Protocol` {
            let prefix: String
            func render(_ input: borrowing String, into context: inout String) { context += prefix + input }
        }

        enum Owned {
            struct Input: ~Copyable { let value: String }
            struct Writer: ~Copyable, Renderer.`Protocol` {
                borrowing func render(_ input: borrowing Input, into context: inout String) { context += input.value }
            }
        }

        @Test func `A pair preserves operation order`() {
            var context = ""
            Pair(Prefixed(prefix: "a"), Prefixed(prefix: "b")).render("!", into: &context)
            #expect(context == "a!b!")
        }

        @Test func `Composition is associative`() {
            let a = Prefixed(prefix: "a")
            let b = Prefixed(prefix: "b")
            let c = Prefixed(prefix: "c")
            var left = ""
            var right = ""
            Pair(Pair(a, b), c).render("!", into: &left)
            Pair(a, Pair(b, c)).render("!", into: &right)
            #expect(left == right)
            #expect(left == "a!b!c!")
        }

        @Test func `Failure stops later effects and preserves earlier effects`() {
            let first = Renderer.Witness<Int, [Int], Failure> { input, context throws(Failure) in
                context.append(input)
                throw .stopped
            }
            let second = Renderer.Witness<Int, [Int], Failure> { input, context in context.append(input + 1) }
            var context: [Int] = []
            #expect(throws: Failure.stopped) {
                try Pair(first, second).render(1, into: &context)
            }
            #expect(context == [1])
        }

        @Test func `Noncopyable inputs and renderers are borrowed`() {
            let renderer = Pair(Owned.Writer(), Owned.Writer())
            let input = Owned.Input(value: "a")
            var context = ""
            renderer.render(input, into: &context)
            renderer.render(input, into: &context)
            #expect(context == "aaaa")
        }
    }
}
