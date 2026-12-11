#if Byte
    public import Renderer

    extension Renderer.Document.Element {
        public enum Display: Sendable, Hashable {
            case block
            case inline
        }
    }
#endif
