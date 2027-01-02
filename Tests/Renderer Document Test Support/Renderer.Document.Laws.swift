#if Byte
    public import Renderer_Document

    extension Renderer.Document {
        public enum Laws {}
    }

    extension Renderer.Document.Laws {
        public static func repeats<V: Renderer.Document.View & ~Copyable>(_ view: borrowing V) -> Bool {
            render(view) == render(view)
        }

        public static func composes<V: Renderer.Document.View>(_ view: V) -> Bool {
            render(Composite(body: view)) == render(view)
        }

        private struct Composite<Body: Renderer.Document.View>: Renderer.Document.View {
            let body: Body
        }
    }
#endif
