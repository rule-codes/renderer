#if Byte
    public import Renderer

    extension Renderer.Document.Action {

        public enum Pop: Sendable, Hashable {
            case block
            case inline
            case list
            case item
            case link
            case attributes
            case element(isBlock: Bool)
            case style
            case identity
        }
    }
#endif
