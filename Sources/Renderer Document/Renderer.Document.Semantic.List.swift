#if Byte
    public import Renderer

    extension Renderer.Document.Semantic {

        public enum List: Sendable {
            case ordered
            case unordered
        }
    }
#endif
