#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Empty
    import Pair
    import Renderer
    import Testing

    extension Allocations {
        struct Mark: Renderer.Renderable {
            static var renderer: Renderer.Witness<Mark, Int, Never> {
                Renderer.Witness { _, count in count += 1 }
            }
        }

        @Test
        func `renderable and empty renderer`() {
            var count = 0
            Self.record("Renderer.Renderable.render(into:)", expected: 0) {
                Mark().render(into: &count)
            }
            Self.record("Empty.renderer", expected: 0) {
                Benchmark.consume(Empty<Mark>.renderer)
            }
            Self.record("Empty.Renderer.init()", expected: 0) {
                Benchmark.consume(Empty<Mark>.Renderer())
            }
            Self.record("Empty.Renderer.render(_:into:)", expected: 0) {
                Empty<Mark>.Renderer().render(Empty<Mark>(), into: &count)
            }
            Benchmark.consume(count)
        }

        @Test
        func `composed renderers`() {
            var count = 0
            let pair = Pair(Mark.renderer, Mark.renderer)
            let array = [Mark.renderer, Mark.renderer]
            let optional: Renderer.Witness<Mark, Int, Never>? = Mark.renderer
            Self.record("Pair.render(_:into:)", expected: 0) {
                pair.render(Mark(), into: &count)
            }
            Self.record("Swift.Array.render(_:into:)", expected: 0) {
                array.render(Mark(), into: &count)
            }
            Self.record("Swift.Optional.render(_:into:)", expected: 0) {
                optional.render(Mark(), into: &count)
            }
            Benchmark.consume(count)
        }
    }
#endif
