#if Byte
    public import Renderer

    extension Renderer.Document.Element {
        public enum Kind: Sendable, Hashable {
            case normal
            case void
        }
    }
#endif
