#if Byte
    public import Renderer

    extension Renderer.Document {

        @usableFromInline
        @unsafe enum Work {
            case render(pointer: UnsafeMutableRawPointer, thunk: Renderer.Document.Thunk)
            case action(Renderer.Document.Action)
            case frame(Renderer.Document.Machine.Frame)
            #if !hasFeature(Embedded)
                case resume((inout Renderer.Document.Context) -> Void)
                case awaited(() async throws(Renderer.Document.Rendering.Failure) -> (inout Renderer.Document.Context) -> Void)
            #endif
        }
    }
#endif
