# renderer

Use this package when a value must be written into a target the caller owns, such as a string, a byte buffer, an event log, or a `~Copyable` or `~Escapable` context, by an operation kept apart from the value. Start from ``Renderer.`Protocol` `` for the operation, `Renderer.Renderable` for a type that names its own operation, and `Renderer.Witness` for an operation made from a closure. To build a document from views and replay it to a backend as push, pop, text and break calls, use swift-renderer-document.

## Laws

- `Swift.Array`, `Swift.Optional` and `Pair.Pair<First, Second>` run their operations in order (array index, then `first` before `second`). Each operation gets the same borrowed input and the same context.
- Pair composition is associative. An empty array or a `nil` optional is a left and right identity. Regrouping pairs, or flattening them into an array, gives the same effects and the same failure.
- The first failure stops a composition: later operations do not run. Effects already written to the context stay there, because nothing is rolled back.
- A present optional behaves exactly like the operation it wraps, failure included.
- `Renderer.Witness` calls its closure exactly once per `render`.
- `Empty.Empty<Element>.Renderer` never writes and never throws. It never reads `Element.renderer`, so the element's operation is never constructed or invoked. Composed with a pair over the same input, it is an identity.
