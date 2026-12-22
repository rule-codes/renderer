#if Byte
    public import Renderer

    extension Renderer.Document {

        public struct Style: Hashable, Sendable {

            public var font: Font

            public var color: Color?

            public var margin: Float?

            public init(
                font: Font = Font(),
                color: Color? = nil,
                margin: Float? = nil
            ) {
                self.font = font
                self.color = color
                self.margin = margin
            }
        }
    }

    extension Renderer.Document.Style {
        public static let empty = Self()
    }
#endif
