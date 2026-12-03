#if Byte
    public import Renderer

    extension Renderer.Document.Style.Font {
        public enum Weight: Sendable { case normal, bold }
    }
#endif
