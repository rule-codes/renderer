#if Byte
    import Renderer_Document
    import Renderer_Document_Test_Support
    import Testing

    private struct NonCopyableLeaf: Renderer.Document.View, ~Copyable {
        let tag: String

        init(_ tag: String) { self.tag = tag }

        typealias Body = Never
        var body: Never { fatalError("body is never evaluated; rendering is performed by _render") }

        static func _render(
            _ view: borrowing Self,
            context: inout Renderer.Document.Context
        ) {
            context.text(view.tag)
        }
    }

    @Suite
    struct `Noncopyable Tests` {
        @Suite struct Unit {}
    }

    extension `Noncopyable Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Noncopyable Tests`.Unit {
        @Test
        func `Pair renders two noncopyable views`() {
            let pair = Renderer.Document.Pair(
                first: NonCopyableLeaf("first"),
                second: NonCopyableLeaf("second")
            )
            let events = render(pair)
            #expect(events == [.text("first"), .text("second")])
        }

        @Test
        func `Conditional first renders noncopyable first`() {
            let cond = Renderer.Document.Conditional<NonCopyableLeaf, NonCopyableLeaf>
                .first(NonCopyableLeaf("chosen"))
            let events = render(cond)
            #expect(events == [.text("chosen")])
        }

        @Test
        func `Conditional second renders noncopyable second`() {
            let cond = Renderer.Document.Conditional<NonCopyableLeaf, NonCopyableLeaf>
                .second(NonCopyableLeaf("alternate"))
            let events = render(cond)
            #expect(events == [.text("alternate")])
        }

        @Test
        func `Conditional with copyable types is copyable`() {
            let original: Renderer.Document.Conditional<Fixture.Text, Fixture.Text> =
                .first(Fixture.Text("copyable"))
            let copied = original
            let events = render(copied)
            #expect(events == [.text("copyable")])
        }

        @Test
        func `Pair with copyable types is copyable`() {
            let original = Renderer.Document.Pair(
                first: Fixture.Text("a"),
                second: Fixture.Text("b")
            )
            let copied = original
            let events = render(copied)
            #expect(events == [.text("a"), .text("b")])
        }

        @Test
        func `nested Pair with noncopyable inner renders correctly`() {
            let view = Renderer.Document.Pair(
                first: Renderer.Document.Pair(
                    first: NonCopyableLeaf("inner1"),
                    second: NonCopyableLeaf("inner2")
                ),
                second: NonCopyableLeaf("outer")
            )
            let events = render(view)
            #expect(events == [.text("inner1"), .text("inner2"), .text("outer")])
        }
    }

    extension `Noncopyable Tests`.`Edge Case` {
        @Test
        func `Pair with mixed copyable and noncopyable`() {
            let view = Renderer.Document.Pair(
                first: Fixture.Text("copyable"),
                second: NonCopyableLeaf("noncopyable")
            )
            let events = render(view)
            #expect(events == [.text("copyable"), .text("noncopyable")])
        }

        @Test
        func `Conditional with first noncopyable and second copyable`() {
            let cond = Renderer.Document.Conditional<NonCopyableLeaf, Fixture.Text>
                .first(NonCopyableLeaf("nc"))
            let events = render(cond)
            #expect(events == [.text("nc")])
        }
    }
#endif
