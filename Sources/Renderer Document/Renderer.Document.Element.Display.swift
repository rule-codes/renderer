#if Byte
    public import Renderer

    extension Renderer.Document.Element {
        /// How an element flows: as a block of its own, or inline in the text around it.
        public enum Display: Sendable, Hashable {
            case block
            case inline
        }
    }
#endif
