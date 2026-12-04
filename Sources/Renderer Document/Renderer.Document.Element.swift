#if Byte
    public import Renderer

    extension Renderer.Document {
        /// What a pushed or popped element is, besides its tag name: how it flows, whether it has content, and
        /// whether its white space is kept.
        public enum Element {}
    }
#endif
