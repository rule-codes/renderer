public import Empty

extension Empty where Element: Renderer::Renderer.Renderable & ~Copyable {
    public struct Renderer: Renderer::Renderer.`Protocol` {
        public init() {}
    }
}

extension Empty.Renderer where Element: ~Copyable {
    public borrowing func render(
        _ input: borrowing Empty<Element>,
        into context: inout Element.Operation.Context
    ) throws(Element.Operation.Failure) {}
}

extension Empty.Renderer: Swift.Equatable where Element: ~Copyable {}
extension Empty.Renderer: Swift.Hashable where Element: ~Copyable {}

extension Empty.Renderer: Swift.Sendable {}
