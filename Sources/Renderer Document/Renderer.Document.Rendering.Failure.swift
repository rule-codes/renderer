#if Byte && !hasFeature(Embedded)
    public import Renderer

    extension Renderer.Document.Rendering {

        public enum Failure: Swift.Error {

            case content(any Swift.Error)

            case cancelled

            case nested
        }
    }
#endif
