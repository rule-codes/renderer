# renderer

Use this package when a value must be written into a target the caller owns, such as a string, a byte buffer, an event log, or a ~Copyable or ~Escapable context, by an operation kept apart from the value.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/renderer", branch: "main")`
- `.product(name: "Renderer", package: "renderer")`
- `.product(name: "Renderer Document", package: "renderer")`
- `.product(name: "Renderer Document Test Support", package: "renderer")`

## Products

- `Renderer` (library)
- `Renderer Document` (library)
- `Renderer Document Test Support` (library)

## Traits

- `Byte`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Renderer

- `Array.Context` (typealias)
- `Array.Failure` (typealias)
- `Array.Input` (typealias)
- `Empty.Renderer` (struct)
- `Optional.Context` (typealias)
- `Optional.Failure` (typealias)
- `Optional.Input` (typealias)
- `Pair.Context` (typealias)
- `Pair.Failure` (typealias)
- `Pair.Input` (typealias)
- `Renderer` (enum)
- `Renderer.Protocol` (protocol)
- `Renderer.Renderable` (protocol)
- `Renderer.Witness` (struct)

### Renderer_Document

- `Array.Body` (typealias)
- `Never.Body` (typealias)
- `Optional.Body` (typealias)
- `Renderer.Document` (enum)
- `Renderer.Document.Action` (enum)
- `Renderer.Document.Action.Break` (enum)
- `Renderer.Document.Action.Pop` (enum)
- `Renderer.Document.Action.Push` (enum)
- `Renderer.Document.Arriving` (struct)
- `Renderer.Document.Arriving.Body` (typealias)
- `Renderer.Document.Awaited` (struct)
- `Renderer.Document.Awaited.Body` (typealias)
- `Renderer.Document.Break` (struct)
- `Renderer.Document.Builder` (enum)
- `Renderer.Document.Conditional` (enum)
- `Renderer.Document.Conditional.Body` (typealias)
- `Renderer.Document.Context` (struct)
- `Renderer.Document.Element` (enum)
- `Renderer.Document.Element.Display` (enum)
- `Renderer.Document.Element.Kind` (enum)
- `Renderer.Document.Element.Whitespace` (enum)
- `Renderer.Document.Empty` (struct)
- `Renderer.Document.Empty.Body` (typealias)
- `Renderer.Document.Event` (struct)
- `Renderer.Document.ForEach` (struct)
- `Renderer.Document.ForEach.Body` (typealias)
- `Renderer.Document.Group` (struct)
- `Renderer.Document.Identity` (struct)
- `Renderer.Document.Indirect` (class)
- `Renderer.Document.Listener` (struct)
- `Renderer.Document.Machine` (enum)
- `Renderer.Document.Pair` (struct)
- `Renderer.Document.Pair.Body` (typealias)
- `Renderer.Document.Pop` (struct)
- `Renderer.Document.Push` (struct)
- `Renderer.Document.Rendering` (struct)
- `Renderer.Document.Rendering.Failure` (enum)
- `Renderer.Document.Rendering.Stop` (enum)
- `Renderer.Document.Semantic` (enum)
- `Renderer.Document.Semantic.Block` (enum)
- `Renderer.Document.Semantic.Inline` (enum)
- `Renderer.Document.Semantic.List` (enum)
- `Renderer.Document.Speculative` (struct)
- `Renderer.Document.Style` (struct)
- `Renderer.Document.Style.Color` (enum)
- `Renderer.Document.Style.Font` (struct)
- `Renderer.Document.Style.Font.Weight` (enum)
- `Renderer.Document.View` (protocol)

### Renderer_Document_Test_Support

- `Fixture` (enum)
- `Fixture.Block` (struct)
- `Fixture.Block.Body` (typealias)
- `Fixture.Break` (struct)
- `Fixture.Break.Body` (typealias)
- `Fixture.Nested` (struct)
- `Fixture.Nested.Body` (typealias)
- `Fixture.Text` (struct)
- `Fixture.Text.Body` (typealias)
- `Renderer.Document.Recording` (enum)
- `Renderer.Document.Recording.Event` (enum)
- `Renderer.Document.Recording.Event.Break` (enum)
- `Renderer.Document.Recording.State` (class)
