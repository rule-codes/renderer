public import Empty

extension Empty where Element: Renderer::Renderer.Renderable & ~Copyable {
    public struct Renderer: Renderer::Renderer.`Protocol` {
        public typealias Input = Empty<Element>
        public typealias Context = Element.Operation.Context
        public typealias Failure = Element.Operation.Failure

        public init() {}

        public borrowing func render(_ input: borrowing Input, into context: inout Context) throws(Failure) {}
    }
}
