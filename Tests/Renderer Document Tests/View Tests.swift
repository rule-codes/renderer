#if Byte
    import Renderer_Document
    import Renderer_Document_Test_Support
    import Testing

    @Suite
    struct `Renderer.Document.View Tests` {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension `Renderer.Document.View Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Renderer.Document.View Tests`.Unit {
        @Test
        func `leaf view emits text event through _render`() {
            let events = render(Fixture.Text("hello"))
            #expect(events == [.text("hello")])
        }

        @Test
        func `composite view delegates _render to body`() {
            struct Composite: Renderer.Document.View {
                var body: Fixture.Text { Fixture.Text("delegated") }
            }
            let events = render(Composite())
            #expect(events == [.text("delegated")])
        }

        @Test
        func `nested composite views delegate through body chain`() {
            struct Inner: Renderer.Document.View {
                var body: Fixture.Text { Fixture.Text("inner") }
            }
            struct Outer: Renderer.Document.View {
                var body: Inner { Inner() }
            }
            let events = render(Outer())
            #expect(events == [.text("inner")])
        }

        @Test
        func `leaf view with Never body uses custom _render`() {
            let events = render(Fixture.Break())
            #expect(events == [.break(.line)])
        }

        @Test
        func `Fixture.Block wraps content in push and pop`() {
            let view = Fixture.Block(role: .paragraph) {
                Fixture.Text("content")
            }
            let events = render(view)
            #expect(
                events == [
                    .pushBlock(role: .paragraph, style: .empty),
                    .text("content"),
                    .popBlock,
                ]
            )
        }
    }

    extension `Renderer.Document.View Tests`.`Edge Case` {
        @Test
        func `the body of an empty view is empty too`() {
            #expect(render(Renderer.Document.Empty().body).isEmpty)
        }

        @Test
        func `empty string text leaf produces text event with empty string`() {
            let events = render(Fixture.Text(""))
            #expect(events == [.text("")])
        }

        @Test
        func `unicode content preserved through rendering`() {
            let events = render(Fixture.Text("héllo 世界 🌍"))
            #expect(events == [.text("héllo 世界 🌍")])
        }

        @Test
        func `very long string preserved through rendering`() {
            let long = String(repeating: "abcdefghij", count: 1000)
            let events = render(Fixture.Text(long))
            #expect(events.count == 1)
            if case .text(let s) = events[0] {
                #expect(s.count == 10_000)
            } else {
                Issue.record("Expected text event")
            }
        }
    }

    extension `Renderer.Document.View Tests`.Integration {
        @Test
        func `composite view with styled block content`() {
            struct StyledParagraph: Renderer.Document.View {
                let text: String
                var body: some Renderer.Document.View {
                    Fixture.Block(role: .paragraph, style: .init(color: .blue)) {
                        Fixture.Text(text)
                    }
                }
            }
            let events = render(StyledParagraph(text: "styled"))
            #expect(
                events == [
                    .pushBlock(role: .paragraph, style: .init(color: .blue)),
                    .text("styled"),
                    .popBlock,
                ]
            )
        }

        @Test
        func `multiple leaf views rendered through builder`() {
            let view = build {
                Fixture.Text("one")
                Fixture.Break()
                Fixture.Text("two")
            }
            let events = render(view)
            #expect(events == [.text("one"), .break(.line), .text("two")])
        }
    }
#endif
