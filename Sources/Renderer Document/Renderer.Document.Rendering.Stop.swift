#if Byte && !hasFeature(Embedded)
    public import Renderer

    extension Renderer.Document.Rendering {

        public enum Stop: Sendable, Hashable {

            case enough

            case awaited

            case end
        }
    }
#endif
