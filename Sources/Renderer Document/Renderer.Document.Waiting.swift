#if Byte
    public import Renderer

    extension Renderer.Document {

        @usableFromInline
        enum Waiting {

            case never

            case possible

            case nested

            case missed
        }
    }
#endif
