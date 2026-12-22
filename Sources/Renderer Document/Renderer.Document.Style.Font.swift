#if Byte
    public import Renderer

    extension Renderer.Document.Style {

        public struct Font: Hashable, Sendable {

            public var size: Float?

            public var weight: Weight?

            public init(size: Float? = nil, weight: Weight? = nil) {
                self.size = size
                self.weight = weight
            }
        }
    }
#endif
