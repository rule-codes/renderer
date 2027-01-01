#if Byte && !hasFeature(Embedded)
    import Renderer_Document
    import Renderer_Document_Test_Support
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite(.hang)
    struct `Renderer.Document.Rendering Tests` {}

    private struct Refused: Swift.Error, Equatable {}

    private final class Marker {}

    private struct Holding: Renderer.Document.View {
        let marker: Marker
        var body: Fixture.Text { Fixture.Text("held") }
    }

    private func events<V: Renderer.Document.View>(
        awaiting view: V
    ) async throws(Renderer.Document.Rendering.Failure) -> [Renderer.Document.Recording.Event] {
        let state = Renderer.Document.Recording.State()
        var rendering = Renderer.Document.Rendering(view, into: .recording(into: state))
        while try rendering.advance(until: { false }) != .end { try await rendering.wait() }
        return state.events
    }

    private func numbers(_ values: Int..., then failure: Refused? = nil) -> AsyncThrowingStream<Int, any Swift.Error> {
        AsyncThrowingStream { continuation in
            for value in values { continuation.yield(value) }
            continuation.finish(throwing: failure)
        }
    }

    extension `Renderer.Document.Rendering Tests` {
        @Test
        func `it stops where the caller has enough and goes on from there`() throws {
            let state = Renderer.Document.Recording.State()
            let view = build {
                Fixture.Text("a")
                Fixture.Text("b")
                Fixture.Text("c")
            }
            var rendering = Renderer.Document.Rendering(view, into: .recording(into: state))
            #expect(try rendering.advance(until: { state.events.count == 1 }) == .enough)
            #expect(state.events == [.text("a")])
            #expect(try rendering.advance(until: { false }) == .end)
            #expect(state.events == [.text("a"), .text("b"), .text("c")])
        }

        @Test
        func `it stops at awaited content with what stands before it rendered`() async throws {
            let state = Renderer.Document.Recording.State()
            let view = Fixture.Block {
                Fixture.Text("before")
                Renderer.Document.Awaited { Fixture.Text("content") }
                Fixture.Text("after")
            }
            var rendering = Renderer.Document.Rendering(view, into: .recording(into: state))
            #expect(try rendering.advance(until: { false }) == .awaited)
            #expect(state.events == [.pushBlock(role: nil, style: .empty), .text("before")])
            try await rendering.wait()
            #expect(try rendering.advance(until: { false }) == .end)
            #expect(state.events.dropFirst(2) == [.text("content"), .text("after"), .popBlock])
        }

        @Test
        func `elements are rendered one after the other as they arrive`() async throws {
            let (elements, arrivals) = AsyncStream.makeStream(of: Int.self)
            let state = Renderer.Document.Recording.State()
            let view = Renderer.Document.Arriving(elements) { Fixture.Text("\($0)") }
            var rendering = Renderer.Document.Rendering(view, into: .recording(into: state))
            for number in 1...3 {
                #expect(try rendering.advance(until: { false }) == .awaited)
                arrivals.yield(number)
                try await rendering.wait()
                #expect(state.events.last == .text("\(number)"))
                #expect(state.events.count == number)
            }
            arrivals.finish()
            #expect(try rendering.advance(until: { false }) == .awaited)
            try await rendering.wait()
            #expect(try rendering.advance(until: { false }) == .end)
        }

        @Test
        func `a rendering that cannot wait renders the placeholder`() {
            let awaited = Renderer.Document.Awaited(content: { Fixture.Text("content") }, placeholder: { Fixture.Text("soon") })
            let arriving = Renderer.Document.Arriving(numbers(1), content: { Fixture.Text("\($0)") }, placeholder: { Fixture.Text("none") })
            #expect(render(awaited) == [.text("soon")])
            #expect(render(arriving) == [.text("none")])
            #expect(render(Renderer.Document.Awaited { Fixture.Text("content") }).isEmpty)
        }

        @Test
        func `a caller that waits where nothing is awaited changes nothing`() async throws {
            let state = Renderer.Document.Recording.State()
            var rendering = Renderer.Document.Rendering(Holding(marker: Marker()), into: .recording(into: state))
            try await rendering.wait()
            #expect(state.events.isEmpty)
            #expect(try rendering.advance(until: { false }) == .end)
            #expect(state.events == [.text("held")])
        }
    }

    extension `Renderer.Document.Rendering Tests` {
        @Test
        func `each row of a collection awaits its own content`() async throws {
            let rows = Renderer.Document.ForEach([1, 2], id: \.self) { number in
                Fixture.Text("row \(number)")
                Renderer.Document.Awaited { Fixture.Text("content \(number)") }
            }
            let first = Renderer.Document.Identity(1)
            let second = Renderer.Document.Identity(2)
            #expect(
                try await events(awaiting: rows) == [
                    .pushIdentity(first), .text("row 1"), .text("content 1"), .popIdentity,
                    .pushIdentity(second), .text("row 2"), .text("content 2"), .popIdentity,
                ]
            )
        }

        @Test
        func `a collection stops between two rows and renders the same as at once`() async throws {
            let rows = Renderer.Document.ForEach(Array(1...40), id: \.self) { number in
                Fixture.Block { Fixture.Text("\(number)") }
            }
            let state = Renderer.Document.Recording.State()
            var rendering = Renderer.Document.Rendering(rows, into: .recording(into: state))
            #expect(try rendering.advance(until: { state.events.count >= 10 }) == .enough)
            #expect(state.events.count < 15)
            #expect(try rendering.advance(until: { false }) == .end)
            #expect(state.events == render(rows))
        }

        @Test
        func `awaited content can await further content`() async throws {
            let view = Renderer.Document.Awaited {
                Fixture.Text("outer")
                Renderer.Document.Awaited { Renderer.Document.Arriving(numbers(1, 2)) { Fixture.Text("\($0)") } }
            }
            #expect(try await events(awaiting: view) == [.text("outer"), .text("1"), .text("2")])
        }
    }

    extension `Renderer.Document.Rendering Tests` {
        @Test
        func `a sequence that throws half-way ends the rendering with its error`() async throws {
            let state = Renderer.Document.Recording.State()
            let view = Renderer.Document.Arriving(numbers(1, 2, then: Refused())) { Fixture.Text("\($0)") }
            var rendering = Renderer.Document.Rendering(view, into: .recording(into: state))
            var thrown: Renderer.Document.Rendering.Failure?
            do throws(Renderer.Document.Rendering.Failure) {
                while try rendering.advance(until: { false }) != .end { try await rendering.wait() }
            } catch {
                thrown = error
            }
            guard case .content(let error)? = thrown else {
                Issue.record("the content's error is missing")
                return
            }
            #expect(error as? Refused == Refused())
            #expect(state.events == [.text("1"), .text("2")])
        }

        @Test
        func `awaited content inside a view that renders in one go is a failure`() async {
            let inner = Renderer.Document.Awaited { Fixture.Text("content") }
            let nested = Fixture.Nested(tail: "tail") { inner }
            let pair = Renderer.Document.Pair(first: Fixture.Text("a"), second: inner)
            await #expect(throws: Renderer.Document.Rendering.Failure.self) { try await events(awaiting: nested) }
            await #expect(throws: Renderer.Document.Rendering.Failure.self) { try await events(awaiting: pair) }
        }

        @Test
        func `a view that renders in one go stands beside awaited content`() async throws {
            let view = build {
                Fixture.Nested(tail: "tail") { Fixture.Text("inner") }
                Renderer.Document.Awaited { Fixture.Text("content") }
            }
            #expect(try await events(awaiting: view) == [.text("inner"), .text("tail"), .text("content")])
        }

        @Test
        func `a cancelled task awaits no content`() async {
            let task = Task { () -> Bool in
                unsafe withUnsafeCurrentTask { unsafe $0?.cancel() }
                do throws(Renderer.Document.Rendering.Failure) {
                    _ = try await events(awaiting: Renderer.Document.Awaited { Fixture.Text("content") })
                    return false
                } catch {
                    guard case .cancelled = error else { return false }
                    return true
                }
            }
            #expect(await task.value)
        }

        @Test
        func `a rendering left half-way lets go of its views`() throws {
            weak var left: Marker?
            do {
                let marker = Marker()
                left = marker
                let state = Renderer.Document.Recording.State()
                let view = Renderer.Document._Tuple(Fixture.Text("a"), Holding(marker: marker))
                var rendering = Renderer.Document.Rendering(view, into: .recording(into: state))
                #expect(try rendering.advance(until: { !state.events.isEmpty }) == .enough)
            }
            #expect(left == nil)
        }
    }

    private struct Around<Content: Renderer.Document.View>: Renderer.Document.View {
        let content: Content
        var body: Content { content }
    }

    private func text(cancelling: Bool, throwing: Bool) throws(Refused) -> Fixture.Text {
        if cancelling { unsafe withUnsafeCurrentTask { unsafe $0?.cancel() } }
        if throwing { throw Refused() }
        return Fixture.Text("content")
    }

    private func failure<V: Renderer.Document.View>(awaiting view: V) async -> Renderer.Document.Rendering.Failure? {
        do throws(Renderer.Document.Rendering.Failure) {
            _ = try await events(awaiting: view)
            return nil
        } catch {
            return error
        }
    }

    extension `Renderer.Document.Rendering Tests` {
        @Test
        func `awaited content in one go leaves its placeholder and says that it is nested`() throws {
            let state = Renderer.Document.Recording.State()
            let awaited = Renderer.Document.Awaited(content: { Fixture.Text("content") }, placeholder: { Fixture.Text("soon") })
            var rendering = Renderer.Document.Rendering(Fixture.Nested(tail: "tail") { awaited }, into: .recording(into: state))
            var isNested = false
            do throws(Renderer.Document.Rendering.Failure) {
                _ = try rendering.advance(until: { false })
            } catch {
                if case .nested = error { isNested = true }
            }
            #expect(isNested)
            #expect(state.events == [.text("soon"), .text("tail")])
        }

        @Test
        func `neither half of a pair can await, however deep the content stands`() async {
            let deep = Around(content: Renderer.Document.Awaited { Fixture.Text("content") })
            let first = await failure(awaiting: Renderer.Document.Pair(first: deep, second: Fixture.Text("b")))
            let second = await failure(awaiting: Renderer.Document.Pair(first: Fixture.Text("a"), second: deep))
            for failure in [first, second] {
                guard case .nested? = failure else {
                    Issue.record("the pair awaited its content")
                    continue
                }
            }
        }

        @Test
        func `content after a pair is awaited`() async throws {
            let view = build {
                Renderer.Document.Pair(first: Fixture.Text("a"), second: Fixture.Text("b"))
                Renderer.Document.Awaited { Fixture.Text("content") }
            }
            #expect(try await events(awaiting: view) == [.text("a"), .text("b"), .text("content")])
        }

        @Test
        func `awaited content that throws ends the rendering with its error`() async {
            let view = Renderer.Document.Awaited { () async throws(Refused) in try text(cancelling: false, throwing: true) }
            guard case .content(let error)? = await failure(awaiting: view) else {
                Issue.record("the content's error is missing")
                return
            }
            #expect(error as? Refused == Refused())
        }

        @Test(arguments: [false, true])
        func `a task cancelled while it awaits content ends as cancelled`(throwing: Bool) async {
            let task = Task { () -> Bool in
                let view = Renderer.Document.Awaited { () async throws(Refused) in try text(cancelling: true, throwing: throwing) }
                guard case .cancelled? = await failure(awaiting: view) else { return false }
                return true
            }
            #expect(await task.value)
        }
    }
#endif
