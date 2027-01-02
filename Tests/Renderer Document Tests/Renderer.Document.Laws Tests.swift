#if Byte
    import Renderer_Document
    import Renderer_Document_Test_Support
    import Testing

    @Suite
    struct `Renderer.Document.Laws Tests` {

        @Test
        func `A view renders the same events each time`() {
            #expect(Renderer.Document.Laws.repeats(Fixture.Block(role: .paragraph) { Fixture.Text("a") }))
        }

        @Test
        func `A view whose body is another view renders as that view`() {
            #expect(Renderer.Document.Laws.composes(Fixture.Text("a")))
            #expect(Renderer.Document.Laws.composes(Fixture.Block(role: .paragraph) { Fixture.Text("a") }))
        }
    }
#endif
