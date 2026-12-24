#if Byte
    public import Byte
    public import Renderer

    extension Renderer.Document {

        @safe public struct Context: ~Copyable {

            @usableFromInline var _stack: [Renderer.Document.Work] = unsafe []

            @usableFromInline var _waiting: Renderer.Document.Waiting = .never

            public var text: (String) -> Void

            public var image: (_ source: String, _ alt: String) -> Void

            public var push: Renderer.Document.Push

            public var pop: Renderer.Document.Pop

            public var `break`: Renderer.Document.Break

            public var speculative: Renderer.Document.Speculative

            @usableFromInline var _setAttribute: (_ name: String, _ value: String?) -> Void
            @usableFromInline var _addClass: (String) -> Void
            @usableFromInline var _writeRaw: ([Byte]) -> Void
            @usableFromInline var _registerStyle:
                (_ declaration: String, _ atRule: String?, _ selector: String?, _ pseudo: String?) ->
                    String?
            @usableFromInline var _applyInlineStyle: (Any) -> Bool

            @usableFromInline var _spliceActions: ([Renderer.Document.Action]) -> Void

            @usableFromInline var _listen: (Renderer.Document.Listener) -> Void

            public init(
                text: @escaping (String) -> Void,
                `break`: Renderer.Document.Break,
                image: @escaping (_ source: String, _ alt: String) -> Void,
                push: Renderer.Document.Push,
                pop: Renderer.Document.Pop,
                setAttribute: @escaping (_ name: String, _ value: String?) -> Void = { _, _ in },
                addClass: @escaping (String) -> Void = { _ in },
                writeRaw: @escaping ([Byte]) -> Void = { _ in },
                registerStyle:
                    @escaping (
                        _ declaration: String, _ atRule: String?, _ selector: String?, _ pseudo: String?
                    ) -> String? = { _, _, _, _ in nil },
                applyInlineStyle: @escaping (Any) -> Bool = { _ in false },
                speculative: Renderer.Document.Speculative = .init(),
                spliceActions: @escaping ([Renderer.Document.Action]) -> Void = { _ in },
                listen: @escaping (Renderer.Document.Listener) -> Void = { _ in }
            ) {
                self.text = text
                self.`break` = `break`
                self.image = image
                self.push = push
                self.pop = pop
                self._setAttribute = setAttribute
                self._addClass = addClass
                self._writeRaw = writeRaw
                self._registerStyle = registerStyle
                self._applyInlineStyle = applyInlineStyle
                self.speculative = speculative
                self._spliceActions = spliceActions
                self._listen = listen
            }
        }
    }

    extension Renderer.Document.Context {

        @inlinable
        public func set(attribute name: String, _ value: String?) {
            _setAttribute(name, value)
        }

        @inlinable
        public func add(`class` name: String) {
            _addClass(name)
        }

        @inlinable
        public func write(raw bytes: [Byte]) {
            _writeRaw(bytes)
        }

        @inlinable
        public func register(
            style declaration: String,
            atRule: String?,
            selector: String?,
            pseudo: String?
        ) -> String? {
            _registerStyle(declaration, atRule, selector, pseudo)
        }

        @inlinable
        public func apply(inlineStyle property: Any) -> Bool {
            _applyInlineStyle(property)
        }

        @inlinable
        public func splice(_ actions: [Renderer.Document.Action]) {
            _spliceActions(actions)
        }

        @inlinable
        public func listen(_ listener: Renderer.Document.Listener) {
            _listen(listener)
        }
    }

    extension Renderer.Document.Context {

        @inlinable
        public mutating func interpret(_ action: Renderer.Document.Action) {
            switch action {
            case .text(let content): text(content)

            case .break(let kind):
                switch kind {
                case .line: self.`break`.line()
                case .thematic: self.`break`.thematic()
                case .page: self.`break`.page()
                }

            case .image(let source, let alt): image(source, alt)
            case .attribute(let name, let value): _setAttribute(name, value)
            case .class(let name): _addClass(name)
            case .raw(let bytes): _writeRaw(bytes)

            case .style(let declaration, let atRule, let selector, let pseudo):
                _ = _registerStyle(declaration, atRule, selector, pseudo)

            case .push(let push):
                switch push {
                case .block(let role, let style): self.push.block(role: role, style: style)
                case .inline(let role, let style): self.push.inline(role: role, style: style)

                case .list(let kind, let start):
                    if let start { self.push.list(kind: kind, start: start) } else { self.push.list(kind: kind) }

                case .item: self.push.item()
                case .link(let destination): self.push.link(destination)
                case .attributes: self.push.attributes()

                case .element(let tagName, let isBlock, let isVoid, let isPreElement):
                    self.push.element(
                        tagName: tagName,
                        display: isBlock ? .block : .inline,
                        kind: isVoid ? .void : .normal,
                        whitespace: isPreElement ? .preserved : .collapsed
                    )

                case .style: self.push.style()
                case .identity(let identity): self.push.identity(identity)
                }

            case .pop(let pop):
                switch pop {
                case .block: self.pop.block()
                case .inline: self.pop.inline()
                case .list: self.pop.list()
                case .item: self.pop.item()
                case .link: self.pop.link()
                case .attributes: self.pop.attributes()
                case .element(let isBlock): self.pop.element(display: isBlock ? .block : .inline)
                case .style: self.pop.style()
                case .identity: self.pop.identity()
                }
            }
        }

        @inlinable
        public mutating func interpret(_ actions: [Renderer.Document.Action]) {
            for action in actions { interpret(action) }
        }
    }

    extension Renderer.Document.Context {

        @inlinable
        public mutating func render<V: Renderer.Document.View & ~Copyable>(_ view: borrowing V) {
            let marker = unsafe _stack.count
            unsafe _stack.reserveCapacity(marker + 64)
            let waiting = _nest()
            defer {
                _cleanupStack(above: marker)
                _unnest(waiting)
            }
            V._render(view, context: &self)
            _drain(above: marker)
        }

        @inlinable
        mutating func _nest() -> Renderer.Document.Waiting {
            let waiting = _waiting
            if waiting == .possible { _waiting = .nested }
            return waiting
        }

        @inlinable
        mutating func _unnest(_ waiting: Renderer.Document.Waiting) {
            if _waiting == .nested { _waiting = waiting }
        }

        mutating func _canWait() -> Bool {
            if _waiting == .nested { _waiting = .missed }
            return _waiting == .possible
        }

        @usableFromInline
        mutating func _drain(above marker: Int) {
            while unsafe _stack.count > marker { _step() }
        }

        @inline(__always)
        mutating func _step() {
            let work = unsafe _stack.removeLast()
            switch unsafe work {
            case .render(let pointer, let thunk):
                unsafe thunk.dispatch(pointer, &self)
                unsafe thunk.destroy(pointer)

            case .action(let action):
                interpret(action)

            case .frame(let frame):
                switch frame {
                case .closeScope(let action):
                    interpret(action)
                }

            #if !hasFeature(Embedded)
                case .resume(let render):
                    render(&self)

                case .awaited:
                    _waiting = .missed
            #endif
            }
        }

        @usableFromInline
        mutating func _cleanupStack(above marker: Int) {
            for unsafe work in unsafe _stack[marker...] {
                if case .render(let pointer, let thunk) = unsafe work {
                    unsafe thunk.destroy(pointer)
                }
            }
            unsafe _stack.removeSubrange(marker...)
        }

        @inlinable
        public mutating func open(
            push: Renderer.Document.Action.Push,
            pop: Renderer.Document.Action.Pop
        ) {
            interpret(.push(push))
            unsafe _stack.append(.frame(.closeScope(.pop(pop))))
        }

        @usableFromInline
        var _stackDepth: Int { unsafe _stack.count }

        @usableFromInline
        mutating func _reverseAbove(_ marker: Int) {
            unsafe _stack[marker...].reverse()
        }
    }
#endif
