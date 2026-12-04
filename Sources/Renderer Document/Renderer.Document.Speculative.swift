#if Byte
    public import Cardinal
    public import Renderer

    extension Renderer.Document {
        public struct Speculative {
            @usableFromInline var _begin: () -> Void
            @usableFromInline var _check: (_ minimumRequired: Int) -> Void

            @inlinable
            public init(
                begin: @escaping () -> Void = {},
                check: @escaping (_ minimumRequired: Int) -> Void = { _ in }
            ) {
                self._begin = begin
                self._check = check
            }
        }
    }

    extension Renderer.Document.Speculative {
        @inlinable public func begin() { _begin() }

        /// Checks that at least `minimum` is left.
        @inlinable public func check(minimum: Cardinal) { _check(Int(clamping: minimum)) }

        @available(*, deprecated, message: "rewrite: check(minimum: Cardinal(UInt(clamping: $0)))")
        @inlinable public func check(fit minimumRequired: Int) { _check(minimumRequired) }
    }
#endif
