#if Byte
    import Renderer_Document
    import Renderer_Document_Test_Support
    import Standard_Library_Extensions_Test_Support
    import Testing

    private final class MutableBox {
        var value: Int = 0
    }

    @Suite
    struct `Renderer.Document.Indirect Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }

    extension `Renderer.Document.Indirect Tests`.Unit {

        @Test(.hang)
        func `Indirect over Sendable content crosses an isolation boundary`() async {
            let indirect = Renderer.Document.Indirect(42)
            let task = Task { @Sendable in indirect.value }
            let result = await task.value
            #expect(result == 42)
        }
    }

    extension `Renderer.Document.Indirect Tests`.`Edge Case` {

        @Test
        func `Indirect over non-Sendable content remains usable within a single isolation domain`() {
            let indirect = Renderer.Document.Indirect(MutableBox())
            indirect.value.value = 1
            #expect(indirect.value.value == 1)
        }
    }
#endif
