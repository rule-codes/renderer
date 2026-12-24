#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Renderer
    import Renderer_Document
    import Testing

    extension Allocations {
        @Test
        func `views that await`() {
            Self.record("Renderer.Document.Awaited.init(content:placeholder:)", expected: 0) {
                Benchmark.consume(Renderer.Document.Awaited { Renderer.Document.Empty() })
            }
            let elements = AsyncStream<Int> { $0.finish() }
            Self.record("Renderer.Document.Arriving.init(_:content:placeholder:)", expected: 0) {
                Benchmark.consume(Renderer.Document.Arriving(elements) { _ in Renderer.Document.Empty() })
            }
        }

        @Test
        func `a rendering in steps`() {
            Self.record("Renderer.Document.Rendering.init(_:into:)", expected: 0) {
                _ = Renderer.Document.Rendering(Renderer.Document.Empty(), into: Self.context())
            }
            var rendering = Renderer.Document.Rendering(Renderer.Document.Empty(), into: Self.context())
            Self.record("Renderer.Document.Rendering.advance(until:)", expected: 0) {
                do throws(Renderer.Document.Rendering.Failure) { Benchmark.consume(try rendering.advance(until: { false })) } catch { Issue.record(error) }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a wait where nothing is awaited`() {
            // CEILING: the frames of the asynchronous call.
            Self.record("Renderer.Document.Rendering.wait()", expected: 2) {
                var rendering = Renderer.Document.Rendering(Renderer.Document.Empty(), into: Self.context())
                do throws(Renderer.Document.Rendering.Failure) { try await rendering.wait() } catch { Issue.record(error) }
            }
        }
    }
#endif
