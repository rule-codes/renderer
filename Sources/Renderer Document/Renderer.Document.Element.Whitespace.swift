#if Byte
    public import Renderer

    extension Renderer.Document.Element {
        public enum Whitespace: Sendable, Hashable {
            case collapsed
            case preserved
        }
    }
#endif
