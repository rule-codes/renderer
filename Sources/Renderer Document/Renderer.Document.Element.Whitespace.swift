#if Byte
    public import Renderer

    extension Renderer.Document.Element {
        /// What happens to the white space inside an element: collapsed, as in running text, or preserved, as in `pre`.
        public enum Whitespace: Sendable, Hashable {
            case collapsed
            case preserved
        }
    }
#endif
