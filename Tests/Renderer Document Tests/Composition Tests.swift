#if Byte
    import Renderer_Document
    import Renderer_Document_Test_Support
    import Testing

    @Suite
    struct `Composition Tests` {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension `Composition Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Composition Tests`.Unit {
        @Test
        func `_Tuple with two elements renders in order`() {
            let tuple = Renderer.Document._Tuple(Fixture.Text("a"), Fixture.Text("b"))
            let events = render(tuple)
            #expect(events == [.text("a"), .text("b")])
        }

        @Test
        func `_Tuple with five elements renders all`() {
            let tuple = Renderer.Document._Tuple(
                Fixture.Text("1"),
                Fixture.Text("2"),
                Fixture.Text("3"),
                Fixture.Text("4"),
                Fixture.Text("5")
            )
            let events = render(tuple)
            #expect(events.count == 5)
            #expect(events[0] == .text("1"))
            #expect(events[4] == .text("5"))
        }
    }

    extension `Composition Tests`.Unit {
        @Test
        func `Conditional first case renders first`() {
            let cond: Renderer.Document.Conditional<Fixture.Text, Fixture.Text> = .first(Fixture.Text("yes"))
            let events = render(cond)
            #expect(events == [.text("yes")])
        }

        @Test
        func `Conditional second case renders second`() {
            let cond: Renderer.Document.Conditional<Fixture.Text, Fixture.Text> = .second(Fixture.Text("no"))
            let events = render(cond)
            #expect(events == [.text("no")])
        }
    }

    extension `Composition Tests`.Unit {
        @Test
        func `Pair renders first then second`() {
            let pair = Renderer.Document.Pair(
                first: Fixture.Text("one"),
                second: Fixture.Text("two")
            )
            let events = render(pair)
            #expect(events == [.text("one"), .text("two")])
        }
    }

    extension `Composition Tests`.Unit {
        @Test
        func `Optional some renders content`() {
            let opt: Fixture.Text? = Fixture.Text("present")
            let events = render(opt)
            #expect(events == [.text("present")])
        }

        @Test
        func `Optional none produces no events`() {
            let opt: Fixture.Text? = nil
            let events = render(opt)
            #expect(events.isEmpty)
        }
    }

    extension `Composition Tests`.Unit {
        @Test
        func `Array renders all elements in order`() {
            let array = [Fixture.Text("a"), Fixture.Text("b"), Fixture.Text("c")]
            let events = render(array)
            #expect(events == [.text("a"), .text("b"), .text("c")])
        }

        @Test
        func `Array empty produces no events`() {
            let array: [Fixture.Text] = []
            let events = render(array)
            #expect(events.isEmpty)
        }
    }

    extension `Composition Tests`.Unit {
        @Test
        func `Array renders all elements from mapped collection`() {
            let view = ["x", "y", "z"].map { Fixture.Text($0) }
            let events = render(view)
            #expect(events == [.text("x"), .text("y"), .text("z")])
        }
    }

    extension `Composition Tests`.Unit {
        @Test
        func `Group transparently delegates to content`() {
            let view = Renderer.Document.Group {
                Fixture.Text("grouped")
            }
            let events = render(view)
            #expect(events == [.text("grouped")])
        }
    }

    extension `Composition Tests`.Unit {
        @Test
        func `Empty produces no events`() {
            let events = render(Renderer.Document.Empty())
            #expect(events.isEmpty)
        }
    }

    extension `Composition Tests`.`Edge Case` {
        @Test
        func `_Tuple with single element behaves like passthrough`() {
            let tuple = Renderer.Document._Tuple(Fixture.Text("solo"))
            let events = render(tuple)
            #expect(events == [.text("solo")])
        }

        @Test
        func `Conditional with heterogeneous types renders correct branch`() {
            let cond: Renderer.Document.Conditional<Fixture.Text, Fixture.Break> = .second(Fixture.Break())
            let events = render(cond)
            #expect(events == [.break(.line)])
        }

        @Test
        func `Array with single element`() {
            let view = [Fixture.Text("only")]
            let events = render(view)
            #expect(events == [.text("only")])
        }

        @Test
        func `deeply nested Groups produce flat events`() {
            let view = Renderer.Document.Group {
                Renderer.Document.Group {
                    Renderer.Document.Group {
                        Renderer.Document.Group {
                            Fixture.Text("bottom")
                        }
                    }
                }
            }
            let events = render(view)
            #expect(events == [.text("bottom")])
        }

        @Test
        func `Pair with bracketed child in first position closes before second renders`() {
            let view = Renderer.Document.Pair(
                first: Fixture.Block(role: .blockquote) { Fixture.Text("quote") },
                second: Fixture.Text("plain")
            )
            let events = render(view)
            #expect(
                events == [
                    .pushBlock(role: .blockquote, style: .empty),
                    .text("quote"),
                    .popBlock,
                    .text("plain"),
                ]
            )
        }

        @Test
        func `Pair with bracketed child in second position closes after opening`() {
            let view = Renderer.Document.Pair(
                first: Fixture.Text("plain"),
                second: Fixture.Block(role: .blockquote) { Fixture.Text("quote") }
            )
            let events = render(view)
            #expect(
                events == [
                    .text("plain"),
                    .pushBlock(role: .blockquote, style: .empty),
                    .text("quote"),
                    .popBlock,
                ]
            )
        }

        @Test
        func `nested Pair with bracketed grandchildren preserves sibling structure`() {

            let view = Renderer.Document.Pair(
                first: Renderer.Document.Pair(
                    first: Fixture.Block(role: .heading(level: 1)) { Fixture.Text("title") },
                    second: Fixture.Block(role: .paragraph) { Fixture.Text("intro") }
                ),
                second: Fixture.Block(role: .blockquote) { Fixture.Text("quote") }
            )
            let events = render(view)
            #expect(
                events == [
                    .pushBlock(role: .heading(level: 1), style: .empty),
                    .text("title"),
                    .popBlock,
                    .pushBlock(role: .paragraph, style: .empty),
                    .text("intro"),
                    .popBlock,
                    .pushBlock(role: .blockquote, style: .empty),
                    .text("quote"),
                    .popBlock,
                ]
            )
        }
    }

    extension `Composition Tests`.Integration {
        @Test
        func `_Tuple containing Conditional renders correct branch`() {
            let view = Renderer.Document._Tuple(
                Fixture.Text("before"),
                Renderer.Document.Conditional<Fixture.Text, Fixture.Text>.first(Fixture.Text("chosen")),
                Fixture.Text("after")
            )
            let events = render(view)
            #expect(events == [.text("before"), .text("chosen"), .text("after")])
        }

        @Test
        func `nested Groups flatten transparently`() {
            let view = Renderer.Document.Group {
                Renderer.Document.Group {
                    Fixture.Text("deep")
                }
            }
            let events = render(view)
            #expect(events == [.text("deep")])
        }

        @Test
        func `Array inside _Tuple`() {
            let view = Renderer.Document._Tuple(
                Fixture.Text("header"),
                ["a", "b"].map { Fixture.Text($0) }
            )
            let events = render(view)
            #expect(events == [.text("header"), .text("a"), .text("b")])
        }

        @Test
        func `Pair with block wrappers preserves structure`() {

            let view = Renderer.Document.Pair(
                first: Fixture.Block(role: .paragraph) { Fixture.Text("p1") },
                second: Fixture.Block(role: .paragraph) { Fixture.Text("p2") }
            )
            let events = render(view)
            #expect(
                events == [
                    .pushBlock(role: .paragraph, style: .empty),
                    .text("p1"),
                    .popBlock,
                    .pushBlock(role: .paragraph, style: .empty),
                    .text("p2"),
                    .popBlock,
                ]
            )
        }

        @Test
        func `Optional containing _Tuple renders when present`() {
            let view: Renderer.Document._Tuple<Fixture.Text, Fixture.Text>? =
                Renderer.Document._Tuple(Fixture.Text("a"), Fixture.Text("b"))
            let events = render(view)
            #expect(events == [.text("a"), .text("b")])
        }

        @Test
        func `Array of _Tuples renders all in order`() {
            let array = [
                Renderer.Document._Tuple(Fixture.Text("1a"), Fixture.Text("1b")),
                Renderer.Document._Tuple(Fixture.Text("2a"), Fixture.Text("2b")),
            ]
            let events = render(array)
            #expect(events == [.text("1a"), .text("1b"), .text("2a"), .text("2b")])
        }
    }
#endif
