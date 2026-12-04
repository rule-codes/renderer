#if Byte
    public import Renderer

    extension Renderer.Document {
        public struct Push {
            @usableFromInline var _block: (_ role: Renderer.Document.Semantic.Block?, _ style: Renderer.Document.Style) -> Void
            @usableFromInline var _inline: (_ role: Renderer.Document.Semantic.Inline?, _ style: Renderer.Document.Style) -> Void
            @usableFromInline var _list: (_ kind: Renderer.Document.Semantic.List, _ start: Int?) -> Void
            @usableFromInline var _item: () -> Void
            @usableFromInline var _link: (_ destination: String) -> Void
            @usableFromInline var _attributes: () -> Void
            @usableFromInline var _element: (_ tagName: String, _ isBlock: Bool, _ isVoid: Bool, _ isPreElement: Bool) -> Void
            @usableFromInline var _style: () -> Void
            @usableFromInline var _identity: (_ identity: Renderer.Document.Identity) -> Void

            @inlinable
            public init(
                block: @escaping (_ role: Renderer.Document.Semantic.Block?, _ style: Renderer.Document.Style) -> Void,
                inline: @escaping (_ role: Renderer.Document.Semantic.Inline?, _ style: Renderer.Document.Style) -> Void,
                list: @escaping (_ kind: Renderer.Document.Semantic.List, _ start: Int?) -> Void,
                item: @escaping () -> Void,
                link: @escaping (_ destination: String) -> Void,
                attributes: @escaping () -> Void = {},
                element:
                    @escaping (_ tagName: String, _ isBlock: Bool, _ isVoid: Bool, _ isPreElement: Bool)
                    -> Void = { _, _, _, _ in },
                style: @escaping () -> Void = {},
                identity: @escaping (_ identity: Renderer.Document.Identity) -> Void = { _ in }
            ) {
                self._block = block
                self._inline = inline
                self._list = list
                self._item = item
                self._link = link
                self._attributes = attributes
                self._element = element
                self._style = style
                self._identity = identity
            }
        }
    }

    extension Renderer.Document.Push {
        @inlinable public func block(role: Renderer.Document.Semantic.Block?, style: Renderer.Document.Style) {
            _block(role, style)
        }

        @inlinable public func inline(role: Renderer.Document.Semantic.Inline?, style: Renderer.Document.Style) {
            _inline(role, style)
        }

        @inlinable public func list(kind: Renderer.Document.Semantic.List) { _list(kind, nil) }

        /// A list whose first item has the number `start`.
        @inlinable public func list(kind: Renderer.Document.Semantic.List, start: some BinaryInteger) {
            _list(kind, Int(clamping: start))
        }

        @available(
            *,
            deprecated,
            message: "use list(kind:) for no start and list(kind:start:) with a number; an optional start is unwrapped first"
        )
        @inlinable public func list(kind: Renderer.Document.Semantic.List, start: Int?) { _list(kind, start) }

        @inlinable public func item() { _item() }

        @inlinable public func link(_ destination: String) { _link(destination) }

        @inlinable public func attributes() { _attributes() }

        @inlinable public func element(
            tagName: String,
            display: Renderer.Document.Element.Display,
            kind: Renderer.Document.Element.Kind,
            whitespace: Renderer.Document.Element.Whitespace
        ) { _element(tagName, display == .block, kind == .void, whitespace == .preserved) }

        @available(
            *,
            deprecated,
            message: "rewrite: element(tagName: $0, display: $1 ? .block : .inline, kind: $2 ? .void : .normal, whitespace: $3 ? .preserved : .collapsed)"
        )
        @inlinable public func element(
            tagName: String,
            block isBlock: Bool,
            void isVoid: Bool,
            preformatted: Bool
        ) {
            element(
                tagName: tagName,
                display: isBlock ? .block : .inline,
                kind: isVoid ? .void : .normal,
                whitespace: preformatted ? .preserved : .collapsed
            )
        }

        @inlinable public func style() { _style() }

        @inlinable public func identity(_ identity: Renderer.Document.Identity) { _identity(identity) }
    }
#endif
