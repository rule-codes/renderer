#if Byte
    public import Renderer

    extension Renderer.Document.Element {
        /// Whether an element can have content: a normal element can, a void element (`br`, `img`) has none and
        /// no end tag.
        public enum Kind: Sendable, Hashable {
            case normal
            case void
        }
    }
#endif
