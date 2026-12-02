#if Byte
    import Renderer_Document
    import Renderer_Document_Test_Support
    import Testing

    @Suite
    struct CompositionTests {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension CompositionTests {
        @Suite struct EdgeCase {}
    }

    extension CompositionTests.Unit {
        @Test
        func `_Tuple with two elements renders in order`() {
            let tuple = Renderer.Document._Tuple(TextLeaf("a"), TextLeaf("b"))
            let events = render(tuple)
            #expect(events == [.text("a"), .text("b")])
        }

        @Test
        func `_Tuple with five elements renders all`() {
            let tuple = Renderer.Document._Tuple(
                TextLeaf("1"),
                TextLeaf("2"),
                TextLeaf("3"),
                TextLeaf("4"),
                TextLeaf("5")
            )
            let events = render(tuple)
            #expect(events.count == 5)
            #expect(events[0] == .text("1"))
            #expect(events[4] == .text("5"))
        }
    }

    extension CompositionTests.Unit {
        @Test
        func `Conditional first case renders first`() {
            let cond: Renderer.Document.Conditional<TextLeaf, TextLeaf> = .first(TextLeaf("yes"))
            let events = render(cond)
            #expect(events == [.text("yes")])
        }

        @Test
        func `Conditional second case renders second`() {
            let cond: Renderer.Document.Conditional<TextLeaf, TextLeaf> = .second(TextLeaf("no"))
            let events = render(cond)
            #expect(events == [.text("no")])
        }
    }

    extension CompositionTests.Unit {
        @Test
        func `Pair renders first then second`() {
            let pair = Renderer.Document.Pair(
                first: TextLeaf("one"),
                second: TextLeaf("two")
            )
            let events = render(pair)
            #expect(events == [.text("one"), .text("two")])
        }
    }

    extension CompositionTests.Unit {
        @Test
        func `Optional some renders content`() {
            let opt: TextLeaf? = TextLeaf("present")
            let events = render(opt)
            #expect(events == [.text("present")])
        }

        @Test
        func `Optional none produces no events`() {
            let opt: TextLeaf? = nil
            let events = render(opt)
            #expect(events.isEmpty)
        }
    }

    extension CompositionTests.Unit {
        @Test
        func `Array renders all elements in order`() {
            let array = [TextLeaf("a"), TextLeaf("b"), TextLeaf("c")]
            let events = render(array)
            #expect(events == [.text("a"), .text("b"), .text("c")])
        }

        @Test
        func `Array empty produces no events`() {
            let array: [TextLeaf] = []
            let events = render(array)
            #expect(events.isEmpty)
        }
    }

    extension CompositionTests.Unit {
        @Test
        func `Array renders all elements from mapped collection`() {
            let view = ["x", "y", "z"].map { TextLeaf($0) }
            let events = render(view)
            #expect(events == [.text("x"), .text("y"), .text("z")])
        }
    }

    extension CompositionTests.Unit {
        @Test
        func `Group transparently delegates to content`() {
            let view = Renderer.Document.Group {
                TextLeaf("grouped")
            }
            let events = render(view)
            #expect(events == [.text("grouped")])
        }
    }

    extension CompositionTests.Unit {
        @Test
        func `Empty produces no events`() {
            let events = render(Renderer.Document.Empty())
            #expect(events.isEmpty)
        }
    }

    extension CompositionTests.EdgeCase {
        @Test
        func `_Tuple with single element behaves like passthrough`() {
            let tuple = Renderer.Document._Tuple(TextLeaf("solo"))
            let events = render(tuple)
            #expect(events == [.text("solo")])
        }

        @Test
        func `Conditional with heterogeneous types renders correct branch`() {
            let cond: Renderer.Document.Conditional<TextLeaf, LineBreakLeaf> = .second(LineBreakLeaf())
            let events = render(cond)
            #expect(events == [.break(.line)])
        }

        @Test
        func `Array with single element`() {
            let view = [TextLeaf("only")]
            let events = render(view)
            #expect(events == [.text("only")])
        }

        @Test
        func `deeply nested Groups produce flat events`() {
            let view = Renderer.Document.Group {
                Renderer.Document.Group {
                    Renderer.Document.Group {
                        Renderer.Document.Group {
                            TextLeaf("bottom")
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
                first: BlockWrapper(role: .blockquote) { TextLeaf("quote") },
                second: TextLeaf("plain")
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
                first: TextLeaf("plain"),
                second: BlockWrapper(role: .blockquote) { TextLeaf("quote") }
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
                    first: BlockWrapper(role: .heading(level: 1)) { TextLeaf("title") },
                    second: BlockWrapper(role: .paragraph) { TextLeaf("intro") }
                ),
                second: BlockWrapper(role: .blockquote) { TextLeaf("quote") }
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

    extension CompositionTests.Integration {
        @Test
        func `_Tuple containing Conditional renders correct branch`() {
            let view = Renderer.Document._Tuple(
                TextLeaf("before"),
                Renderer.Document.Conditional<TextLeaf, TextLeaf>.first(TextLeaf("chosen")),
                TextLeaf("after")
            )
            let events = render(view)
            #expect(events == [.text("before"), .text("chosen"), .text("after")])
        }

        @Test
        func `nested Groups flatten transparently`() {
            let view = Renderer.Document.Group {
                Renderer.Document.Group {
                    TextLeaf("deep")
                }
            }
            let events = render(view)
            #expect(events == [.text("deep")])
        }

        @Test
        func `Array inside _Tuple`() {
            let view = Renderer.Document._Tuple(
                TextLeaf("header"),
                ["a", "b"].map { TextLeaf($0) }
            )
            let events = render(view)
            #expect(events == [.text("header"), .text("a"), .text("b")])
        }

        @Test
        func `Pair with block wrappers preserves structure`() {

            let view = Renderer.Document.Pair(
                first: BlockWrapper(role: .paragraph) { TextLeaf("p1") },
                second: BlockWrapper(role: .paragraph) { TextLeaf("p2") }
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
            let view: Renderer.Document._Tuple<TextLeaf, TextLeaf>? =
                Renderer.Document._Tuple(TextLeaf("a"), TextLeaf("b"))
            let events = render(view)
            #expect(events == [.text("a"), .text("b")])
        }

        @Test
        func `Array of _Tuples renders all in order`() {
            let array = [
                Renderer.Document._Tuple(TextLeaf("1a"), TextLeaf("1b")),
                Renderer.Document._Tuple(TextLeaf("2a"), TextLeaf("2b")),
            ]
            let events = render(array)
            #expect(events == [.text("1a"), .text("1b"), .text("2a"), .text("2b")])
        }
    }
#endif
