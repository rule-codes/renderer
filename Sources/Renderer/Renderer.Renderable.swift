extension Renderer {
    /// A type that names its own operation: `renderer` writes a value of the type into its context.
    public protocol Renderable: ~Copyable {
        associatedtype Operation: Renderer.`Protocol` & ~Copyable
        where Operation.Input == Self, Operation.Context: ~Copyable & ~Escapable
        static var renderer: Operation { get }
    }
}

extension Renderer.Renderable where Self: ~Copyable {
    public borrowing func render(into context: inout Operation.Context) throws(Operation.Failure) {
        try Self.renderer.render(self, into: &context)
    }
}
