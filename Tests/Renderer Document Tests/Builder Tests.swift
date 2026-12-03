#if Byte
    import Renderer_Document
    import Renderer_Document_Test_Support
    import Testing

    @Suite
    struct `Renderer.Document.Builder Tests` {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension `Renderer.Document.Builder Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Renderer.Document.Builder Tests`.Unit {
        @Test
        func `buildBlock passes through single element`() {
            let leaf = Fixture.Text("test")
            let result = Renderer.Document.Builder.buildBlock(leaf)
            let events = render(result)
            #expect(events == [.text("test")])
        }

        @Test
        func `buildBlock creates _Tuple from two elements`() {
            let tuple = Renderer.Document.Builder.buildBlock(Fixture.Text("a"), Fixture.Text("b"))
            let events = render(tuple)
            #expect(events == [.text("a"), .text("b")])
        }

        @Test
        func `a _Tuple is one reference whatever its elements hold`() {
            struct Wide: Renderer.Document.View {
                var words = (0, 1, 2, 3, 4, 5, 6, 7)
                var body: Fixture.Text { Fixture.Text("w") }
            }
            let tuple = Renderer.Document.Builder.buildBlock(Wide(), Wide())
            #expect(MemoryLayout.size(ofValue: tuple) == MemoryLayout<Int>.size)
            #expect(render(tuple) == [.text("w"), .text("w")])
        }

        @Test
        func `buildBlock creates _Tuple from five elements`() {
            let tuple = Renderer.Document.Builder.buildBlock(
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

        @Test
        func `buildOptional passes through some value`() {
            let result = Renderer.Document.Builder.buildOptional(Fixture.Text("present"))
            #expect(result != nil)
        }

        @Test
        func `buildOptional passes through nil`() {
            let result: Fixture.Text? = Renderer.Document.Builder.buildOptional(nil)
            #expect(result == nil)
        }

        @Test
        func `buildEither first creates first case`() {
            let result: Renderer.Document.Conditional<Fixture.Text, Fixture.Text> =
                Renderer.Document.Builder.buildEither(first: Fixture.Text("first"))
            if case .first(let v) = result {
                let events = render(v)
                #expect(events == [.text("first")])
            } else {
                Issue.record("Expected .first case")
            }
        }

        @Test
        func `buildEither second creates second case`() {
            let result: Renderer.Document.Conditional<Fixture.Text, Fixture.Text> =
                Renderer.Document.Builder.buildEither(second: Fixture.Text("second"))
            if case .second(let v) = result {
                let events = render(v)
                #expect(events == [.text("second")])
            } else {
                Issue.record("Expected .second case")
            }
        }

        @Test
        func `buildArray passes through array`() {
            let items = [Fixture.Text("a"), Fixture.Text("b"), Fixture.Text("c")]
            let result = Renderer.Document.Builder.buildArray(items)
            #expect(result.count == 3)
        }
    }

    extension `Renderer.Document.Builder Tests`.`Edge Case` {
        @Test
        func `buildBlock with single Empty produces no events`() {
            let result = Renderer.Document.Builder.buildBlock(Renderer.Document.Empty())
            let events = render(result)
            #expect(events.isEmpty)
        }

        @Test
        func `buildOptional nil renders no events`() {
            let opt: Fixture.Text? = nil
            let events = render(opt)
            #expect(events.isEmpty)
        }

        @Test
        func `buildArray empty collection produces no events`() {
            let result = Renderer.Document.Builder.buildArray([Fixture.Text]())
            let events = render(result)
            #expect(events.isEmpty)
        }
    }

    extension `Renderer.Document.Builder Tests`.Integration {
        @Test
        func `builder closure with two elements renders in order`() {
            let view = build {
                Fixture.Text("a")
                Fixture.Text("b")
            }
            let events = render(view)
            #expect(events == [.text("a"), .text("b")])
        }

        @Test
        func `builder closure with if-else renders correct branch`() {
            let flag = true
            let view = build {
                if flag {
                    Fixture.Text("yes")
                } else {
                    Fixture.Text("no")
                }
            }
            let events = render(view)
            #expect(events == [.text("yes")])
        }

        @Test
        func `builder closure with optional renders when present`() {
            let value: String? = "here"
            let view = build {
                if let value {
                    Fixture.Text(value)
                }
            }
            let events = render(view)
            #expect(events == [.text("here")])
        }

        @Test
        func `builder closure with optional renders nothing when nil`() {
            let value: String? = nil
            let view = build {
                if let value {
                    Fixture.Text(value)
                }
            }
            let events = render(view)
            #expect(events.isEmpty)
        }

        @Test
        func `builder closure with for loop renders all elements`() {
            let items = ["x", "y", "z"]
            let view = build {
                for item in items {
                    Fixture.Text(item)
                }
            }
            let events = render(view)
            #expect(events == [.text("x"), .text("y"), .text("z")])
        }

        @Test
        func `builder closure with fifteen elements renders all in order`() {
            let view = build {
                Fixture.Text("1")
                Fixture.Text("2")
                Fixture.Text("3")
                Fixture.Text("4")
                Fixture.Text("5")
                Fixture.Text("6")
                Fixture.Text("7")
                Fixture.Text("8")
                Fixture.Text("9")
                Fixture.Text("10")
                Fixture.Text("11")
                Fixture.Text("12")
                Fixture.Text("13")
                Fixture.Text("14")
                Fixture.Text("15")
            }
            let events = render(view)
            #expect(events.count == 15)
            #expect(events[0] == .text("1"))
            #expect(events[7] == .text("8"))
            #expect(events[14] == .text("15"))
        }

        @Test
        func `builder closure with mixed control flow`() {
            let showHeader = true
            let items = ["a", "b"]
            let view = build {
                if showHeader {
                    Fixture.Text("header")
                }
                for item in items {
                    Fixture.Text(item)
                }
                Fixture.Text("footer")
            }
            let events = render(view)
            #expect(
                events == [
                    .text("header"),
                    .text("a"),
                    .text("b"),
                    .text("footer"),
                ]
            )
        }
    }
#endif
