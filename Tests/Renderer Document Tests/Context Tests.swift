#if Byte
    import Byte
    import Renderer_Document
    import Renderer_Document_Test_Support
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `Renderer.Document.Context Tests` {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension `Renderer.Document.Context Tests` {
        @Suite struct `Edge Case` {}

        @Suite struct Interpret {}
    }

    extension `Renderer.Document.Context Tests`.Unit {
        @Test
        func `text appends text event`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.text("hello")
            #expect(state.events == [.text("hello")])
        }

        @Test
        func `pushBlock and popBlock pair correctly`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.block(role: .paragraph, style: .empty)
            ctx.pop.block()
            #expect(
                state.events == [
                    .pushBlock(role: .paragraph, style: .empty),
                    .popBlock,
                ]
            )
        }

        @Test
        func `pushInline and popInline pair correctly`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.inline(role: .strong, style: .empty)
            ctx.pop.inline()
            #expect(
                state.events == [
                    .pushInline(role: .strong, style: .empty),
                    .popInline,
                ]
            )
        }

        @Test
        func `pushList and popList pair correctly`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.list(kind: .ordered, start: 1)
            ctx.pop.list()
            #expect(
                state.events == [
                    .pushList(kind: .ordered, start: 1),
                    .popList,
                ]
            )
        }

        @Test
        func `pushItem and popItem pair correctly`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.item()
            ctx.pop.item()
            #expect(state.events == [.pushItem, .popItem])
        }

        @Test
        func `lineBreak appends break line event`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.`break`.line()
            #expect(state.events == [.break(.line)])
        }

        @Test
        func `thematicBreak appends break thematic event`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.`break`.thematic()
            #expect(state.events == [.break(.thematic)])
        }

        @Test
        func `image records source and alt`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.image("photo.png", "A photo")
            #expect(state.events == [.image(source: "photo.png", alt: "A photo")])
        }

        @Test
        func `pushLink and popLink pair correctly`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.link("https://example.com")
            ctx.pop.link()
            #expect(
                state.events == [
                    .pushLink(destination: "https://example.com"),
                    .popLink,
                ]
            )
        }

        @Test
        func `pageBreak appends break page event`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.`break`.page()
            #expect(state.events == [.break(.page)])
        }

        @Test
        func `block roles are recorded correctly`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.block(role: .heading(level: 2), style: .empty)
            ctx.pop.block()
            #expect(state.events[0] == .pushBlock(role: .heading(level: 2), style: .empty))
        }

        @Test
        func `nil role is recorded`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.block(role: nil, style: .empty)
            #expect(state.events[0] == .pushBlock(role: nil, style: .empty))
        }

        @Test
        func `styles are recorded correctly`() {
            let style = Renderer.Document.Style(font: .init(size: 16, weight: .bold), color: .red, margin: 8)
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.block(role: .paragraph, style: style)
            #expect(state.events[0] == .pushBlock(role: .paragraph, style: style))
        }

        @Test
        func `unordered list kind is recorded`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.list(kind: .unordered)
            #expect(state.events[0] == .pushList(kind: .unordered, start: nil))
        }

        @Test
        func `pushAttributes and popAttributes pair correctly`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.attributes()
            ctx.pop.attributes()
            #expect(state.events == [.pushAttributes, .popAttributes])
        }

        @Test
        func `pushElement and popElement pair correctly`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.element(tagName: "section", display: .block, kind: .normal, whitespace: .collapsed)
            ctx.pop.element(display: .block)
            #expect(
                state.events == [
                    .pushElement(tagName: "section", isBlock: true, isVoid: false, isPreElement: false),
                    .popElement(isBlock: true),
                ]
            )
        }

        @Test
        func `pushStyle and popStyle pair correctly`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.style()
            ctx.pop.style()
            #expect(state.events == [.pushStyle, .popStyle])
        }

        @Test
        func `setAttribute records name and value`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.set(attribute: "href", "https://example.com")
            #expect(state.events == [.setAttribute(name: "href", value: "https://example.com")])
        }

        @Test
        func `addClass records class name`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.add(class: "bold")
            #expect(state.events == [.addClass("bold")])
        }

        @Test
        func `writeRaw records bytes`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.write(raw: [Byte](utf8: "Hi"))
            #expect(state.events == [.writeRaw([Byte](utf8: "Hi"))])
        }

        @Test
        func `inline styles, splices and speculation reach the operations the context was given`() {
            var styles: [String] = []
            var spliced = 0
            var speculation: [Int] = []
            let context = Renderer.Document.Context(
                text: { _ in },
                break: .init(line: {}, thematic: {}, page: {}),
                image: { _, _ in },
                push: .init(block: { _, _ in }, inline: { _, _ in }, list: { _, _ in }, item: {}, link: { _ in }),
                pop: .init(block: {}, inline: {}, list: {}, item: {}, link: {}),
                applyInlineStyle: { property in
                    guard let style = property as? String else { return false }
                    styles.append(style)
                    return true
                },
                speculative: .init(begin: { speculation.append(0) }, check: { speculation.append($0) }),
                spliceActions: { spliced += $0.count }
            )
            let applied = [context.apply(inlineStyle: "color:red"), context.apply(inlineStyle: 1)]
            #expect(applied == [true, false])
            #expect(styles == ["color:red"])
            context.splice([.text("a"), .text("b")])
            #expect(spliced == 2)
            context.speculative.begin()
            context.speculative.check(minimum: 3)
            #expect(speculation == [0, 3])
        }

        @Test
        func `registerStyle records declaration`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            let result = ctx.register(style: "color: red", atRule: nil, selector: nil, pseudo: nil)
            #expect(result == nil)
            #expect(
                state.events == [
                    .registerStyle(declaration: "color: red", atRule: nil, selector: nil, pseudo: nil)
                ]
            )
        }
    }

    extension `Renderer.Document.Context Tests`.`Edge Case` {
        @Test
        func `empty string text event is preserved`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.text("")
            #expect(state.events == [.text("")])
        }

        @Test
        func `heading level zero is recorded`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.block(role: .heading(level: 0), style: .empty)
            #expect(state.events[0] == .pushBlock(role: .heading(level: 0), style: .empty))
        }

        @Test
        func `style with all nil fields`() {
            let style = Renderer.Document.Style()
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.inline(role: nil, style: style)
            #expect(state.events[0] == .pushInline(role: nil, style: style))
        }

        @Test
        func `ordered list with nil start`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.list(kind: .ordered)
            #expect(state.events[0] == .pushList(kind: .ordered, start: nil))
        }

        @Test
        func `a context with only the required operations ignores the optional ones`() {
            var texts: [String] = []
            var context = Renderer.Document.Context(
                text: { texts.append($0) },
                break: .init(line: {}, thematic: {}, page: {}),
                image: { _, _ in },
                push: .init(block: { _, _ in }, inline: { _, _ in }, list: { _, _ in }, item: {}, link: { _ in }),
                pop: .init(block: {}, inline: {}, list: {}, item: {}, link: {})
            )
            context.interpret([
                .text("before"),
                .push(.attributes), .attribute(set: "id", value: "a"), .class(add: "b"), .pop(.attributes),
                .push(.element(tagName: "p", isBlock: true, isVoid: false, isPreElement: false)), .raw([Byte(0x20)]),
                .pop(.element(isBlock: true)),
                .push(.style), .style(register: "color:red", atRule: nil, selector: nil, pseudo: nil), .pop(.style),
                .push(.identity(Renderer.Document.Identity(1))), .pop(.identity),
            ])
            context.speculative.begin()
            context.speculative.check(minimum: 3)
            context.splice([.text("spliced")])
            context.text("after")
            let name = context.register(style: "color:red", atRule: nil, selector: nil, pseudo: nil)
            #expect(name == nil)
            let applied = context.apply(inlineStyle: "color:red")
            #expect(!applied)
            #expect(texts == ["before", "after"])
        }

        @Test
        func `void element records all flags`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.element(tagName: "br", display: .inline, kind: .void, whitespace: .collapsed)
            #expect(
                state.events == [
                    .pushElement(tagName: "br", isBlock: false, isVoid: true, isPreElement: false)
                ]
            )
        }

        @Test
        func `preformatted element records flag`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.element(tagName: "pre", display: .block, kind: .normal, whitespace: .preserved)
            ctx.pop.element(display: .block)
            #expect(
                state.events == [
                    .pushElement(tagName: "pre", isBlock: true, isVoid: false, isPreElement: true),
                    .popElement(isBlock: true),
                ]
            )
        }
    }

    extension `Renderer.Document.Context Tests`.Integration {
        @Test
        func `multiple events preserve insertion order`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.text("first")
            ctx.`break`.line()
            ctx.text("second")
            ctx.`break`.thematic()
            ctx.`break`.page()
            #expect(
                state.events == [
                    .text("first"),
                    .break(.line),
                    .text("second"),
                    .break(.thematic),
                    .break(.page),
                ]
            )
        }

        @Test
        func `nested block and inline structure`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.block(role: .paragraph, style: .empty)
            ctx.push.inline(role: .emphasis, style: .empty)
            ctx.text("emphasized")
            ctx.pop.inline()
            ctx.pop.block()
            #expect(
                state.events == [
                    .pushBlock(role: .paragraph, style: .empty),
                    .pushInline(role: .emphasis, style: .empty),
                    .text("emphasized"),
                    .popInline,
                    .popBlock,
                ]
            )
        }

        @Test
        func `list with items structure`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.list(kind: .unordered)
            ctx.push.item()
            ctx.text("item 1")
            ctx.pop.item()
            ctx.push.item()
            ctx.text("item 2")
            ctx.pop.item()
            ctx.pop.list()
            #expect(
                state.events == [
                    .pushList(kind: .unordered, start: nil),
                    .pushItem,
                    .text("item 1"),
                    .popItem,
                    .pushItem,
                    .text("item 2"),
                    .popItem,
                    .popList,
                ]
            )
        }

        @Test
        func `document structure with heading paragraph and list`() {
            let state = Renderer.Document.Recording.State()
            let ctx = Renderer.Document.Context.recording(into: state)
            ctx.push.block(role: .heading(level: 1), style: .empty)
            ctx.text("Title")
            ctx.pop.block()
            ctx.push.block(role: .paragraph, style: .empty)
            ctx.text("Introduction")
            ctx.pop.block()
            ctx.push.list(kind: .ordered, start: 1)
            ctx.push.item()
            ctx.text("First")
            ctx.pop.item()
            ctx.push.item()
            ctx.text("Second")
            ctx.pop.item()
            ctx.pop.list()
            #expect(
                state.events == [
                    .pushBlock(role: .heading(level: 1), style: .empty),
                    .text("Title"),
                    .popBlock,
                    .pushBlock(role: .paragraph, style: .empty),
                    .text("Introduction"),
                    .popBlock,
                    .pushList(kind: .ordered, start: 1),
                    .pushItem,
                    .text("First"),
                    .popItem,
                    .pushItem,
                    .text("Second"),
                    .popItem,
                    .popList,
                ]
            )
        }
    }

    extension `Renderer.Document.Context Tests`.Interpret {
        @Test
        func `interpret text action`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(.text("hello"))
            #expect(state.events == [.text("hello")])
        }

        @Test
        func `interpret leaf actions`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(.break(.line))
            ctx.interpret(.break(.thematic))
            ctx.interpret(.break(.page))
            ctx.interpret(.image(source: "img.png", alt: "photo"))
            #expect(
                state.events == [
                    .break(.line),
                    .break(.thematic),
                    .break(.page),
                    .image(source: "img.png", alt: "photo"),
                ]
            )
        }

        @Test
        func `interpret push and pop block`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(.push(.block(role: .paragraph, style: .empty)))
            ctx.interpret(.text("content"))
            ctx.interpret(.pop(.block))
            #expect(
                state.events == [
                    .pushBlock(role: .paragraph, style: .empty),
                    .text("content"),
                    .popBlock,
                ]
            )
        }

        @Test
        func `interpret push and pop inline`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(.push(.inline(role: .strong, style: .empty)))
            ctx.interpret(.text("bold"))
            ctx.interpret(.pop(.inline))
            #expect(
                state.events == [
                    .pushInline(role: .strong, style: .empty),
                    .text("bold"),
                    .popInline,
                ]
            )
        }

        @Test
        func `interpret push and pop list with items`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(.push(.list(kind: .unordered, start: nil)))
            ctx.interpret(.push(.item))
            ctx.interpret(.text("one"))
            ctx.interpret(.pop(.item))
            ctx.interpret(.pop(.list))
            #expect(
                state.events == [
                    .pushList(kind: .unordered, start: nil),
                    .pushItem,
                    .text("one"),
                    .popItem,
                    .popList,
                ]
            )
        }

        @Test
        func `interpret push and pop link`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(.push(.link(destination: "https://example.com")))
            ctx.interpret(.text("click"))
            ctx.interpret(.pop(.link))
            #expect(
                state.events == [
                    .pushLink(destination: "https://example.com"),
                    .text("click"),
                    .popLink,
                ]
            )
        }

        @Test
        func `interpret push and pop attributes`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(.push(.attributes))
            ctx.interpret(.pop(.attributes))
            #expect(state.events == [.pushAttributes, .popAttributes])
        }

        @Test
        func `interpret push and pop element`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(
                .push(.element(tagName: "div", isBlock: true, isVoid: false, isPreElement: false))
            )
            ctx.interpret(.pop(.element(isBlock: true)))
            #expect(
                state.events == [
                    .pushElement(tagName: "div", isBlock: true, isVoid: false, isPreElement: false),
                    .popElement(isBlock: true),
                ]
            )
        }

        @Test
        func `interpret push and pop style`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(.push(.style))
            ctx.interpret(.pop(.style))
            #expect(state.events == [.pushStyle, .popStyle])
        }

        @Test
        func `interpret attribute actions`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(.attribute(set: "id", value: "main"))
            ctx.interpret(.class(add: "highlight"))
            ctx.interpret(.raw([Byte](utf8: "<br>")))
            ctx.interpret(.style(register: "color: blue", atRule: nil, selector: nil, pseudo: nil))
            #expect(
                state.events == [
                    .setAttribute(name: "id", value: "main"),
                    .addClass("highlight"),
                    .writeRaw([Byte](utf8: "<br>")),
                    .registerStyle(declaration: "color: blue", atRule: nil, selector: nil, pseudo: nil),
                ]
            )
        }

        @Test
        func `interpret action array`() {
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret([
                .push(.block(role: .heading(level: 1), style: .empty)),
                .text("Title"),
                .pop(.block),
            ])
            #expect(
                state.events == [
                    .pushBlock(role: .heading(level: 1), style: .empty),
                    .text("Title"),
                    .popBlock,
                ]
            )
        }
    }

    extension `Renderer.Document.Context Tests`.Integration {
        @Test
        func `nested render leaves the outer render's pending work in place`() {
            let view = Fixture.Block(role: .paragraph) {
                Fixture.Nested(tail: "tail") {
                    Fixture.Text("i1")
                    Fixture.Text("i2")
                }
                Fixture.Text("after")
            }
            #expect(
                render(view) == [
                    .pushBlock(role: .paragraph, style: .empty),
                    .text("i1"),
                    .text("i2"),
                    .text("tail"),
                    .text("after"),
                    .popBlock,
                ]
            )
        }
    }

    extension `Renderer.Document.Context Tests`.Interpret {
        @Test
        func `interpret keeps the start of a list and the kind of an element`() {
            let actions: [Renderer.Document.Action] = [
                .push(.list(kind: .ordered, start: 3)), .pop(.list),
                .push(.element(tagName: "br", isBlock: false, isVoid: true, isPreElement: true)),
                .pop(.element(isBlock: false)),
            ]
            let state = Renderer.Document.Recording.State()
            var ctx = Renderer.Document.Context.recording(into: state)
            ctx.interpret(actions)
            #expect(
                state.events == [
                    .pushList(kind: .ordered, start: 3), .popList,
                    .pushElement(tagName: "br", isBlock: false, isVoid: true, isPreElement: true),
                    .popElement(isBlock: false),
                ]
            )
        }
    }

    private final class Holder {
        var context: Renderer.Document.Context
        init(_ context: consuming Renderer.Document.Context) { self.context = context }
    }

    private struct Exchange<Content: Renderer.Document.View>: Renderer.Document.View {
        let holder: Holder
        let content: Content

        typealias Body = Never

        static func _render(_ view: borrowing Self, context: inout Renderer.Document.Context) {
            Content._render(view.content, context: &context)
            swap(&view.holder.context, &context)
        }
    }

    extension `Renderer.Document.Context Tests`.`Edge Case` {
        @Test
        func `a view that puts another context in place writes on into that one`() {
            let before = Renderer.Document.Recording.State()
            let after = Renderer.Document.Recording.State()
            let exchange = Exchange(holder: Holder(.recording(into: after)), content: Fixture.Text("inner"))
            var context = Renderer.Document.Context.recording(into: before)
            context.render(
                build {
                    Fixture.Nested(tail: "tail") { exchange }
                    Fixture.Text("pending")
                }
            )
            #expect(before.events == [.text("inner")])
            #expect(after.events == [.text("tail")])
        }

        #if !hasFeature(Embedded)
            @Test
            func `a context rendered in one go passes over content it still awaits`() {
                let state = Renderer.Document.Recording.State()
                let holder = Holder(.recording(into: state))
                let awaited = Renderer.Document.Awaited { Fixture.Text("content") }
                _ = Renderer.Document.Rendering(Exchange(holder: holder, content: awaited), into: .recording(into: state))
                var context = Renderer.Document.Context.recording(into: state)
                context.render(Exchange(holder: holder, content: Fixture.Text("text")))
                #expect(state.events == [.text("text")])
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.hang)
            func `a view without a body stops the process when its body is asked`() async {
                await #expect(processExitsWith: .failure) { _ = [Fixture.Text("a")].body }
            }
        #endif
    }
#endif
