#if HTML
    import CSS
    import CSS_HTML_Render
    import WHATWG_HTML_Render
    import ISO
    import ISO_32000
    import ISO_32000_12_Interactive_features
    import ISO_32000_9_Text
    import PDF_HTML_Render
    import PDF_Render
    import Renderer
    import Renderer_Document
    import Testing

    private func stream(_ pages: [ISO.`32000`.Page]) -> String {
        pages.map { String(decoding: $0.contents.flatMap { $0.data }, as: UTF8.self) }
            .joined(separator: "\n")
    }

    private struct Actions: Renderer.Document.View {
        let actions: [Renderer.Document.Action]

        var body: Never { fatalError("rendering is performed by _render") }

        static func _render(_ view: borrowing Self, context: inout Renderer.Document.Context) {
            context.interpret(view.actions)
        }
    }

    private struct Speculative: Renderer.Document.View {
        let minimum: Cardinal

        var body: Never { fatalError("rendering is performed by _render") }

        static func _render(_ view: borrowing Self, context: inout Renderer.Document.Context) {
            context.text("BEFORE")
            context.`break`.line()
            context.speculative.begin()
            context.text("AFTER")
            context.speculative.check(minimum: view.minimum)
        }
    }

    private let semantic: [Renderer.Document.Action] = [
        .push(.block(role: nil, style: .empty)),
        .text("ALPHA"),
        .break(.line),
        .push(.inline(role: nil, style: .empty)),
        .text("BETA"),
        .pop(.inline),
        .pop(.block),
        .break(.thematic),
        .image(source: "logo.png", alt: "LOGO"),
        .push(.list(kind: .ordered, start: 3)),
        .push(.item),
        .text("THIRD"),
        .pop(.item),
        .pop(.list),
        .push(.list(kind: .ordered, start: nil)),
        .push(.item),
        .text("FIRST"),
        .pop(.item),
        .pop(.list),
        .push(.link(destination: "https://example.com")),
        .text("LINK"),
        .pop(.link),
        .break(.page),
        .text("OMEGA"),
    ]

    private func element(
        _ tag: String,
        _ content: [Renderer.Document.Action]
    )
        -> [Renderer.Document.Action]
    {
        [.push(.element(tagName: tag, isBlock: true, isVoid: false, isPreElement: false))]
            + content
            + [.pop(.element(isBlock: true))]
    }

    @Suite
    struct `Document Action Tests` {

        @Test
        func `semantic actions draw their text, rule, image, list, link style and page`() throws {
            let pages = try PDF.HTML.Render.pages { Actions(actions: semantic) }
            let content = stream(pages)

            for text in ["(ALPHA)", "(BETA)", "([LOGO])", "(3.)", "(THIRD)", "(1.)", "(FIRST)", "(LINK)", "(OMEGA)"] {
                #expect(content.contains(text), "\(text) missing")
            }
            #expect(content.contains("0.5 0.5 0.5 RG") || content.contains("0.5 G"))
            #expect(content.contains("0 0 0.8 rg"))
            #expect(pages.count == 2)
        }

        @Test
        func `semantic actions inside a table cell are replayed`() throws {
            let cell = element("table", element("tr", element("td", semantic)))
            let content = stream(try PDF.HTML.Render.pages { Actions(actions: cell) })

            for text in ["ALPHA", "BETA", "THIRD", "LINK", "OMEGA"] {
                #expect(content.contains(text), "\(text) missing")
            }
        }

        @Test
        func `speculative content that does not fit is replayed on a new page`() throws {
            let fits = try PDF.HTML.Render.pages { Speculative(minimum: 1) }
            let moved = try PDF.HTML.Render.pages { Speculative(minimum: 100_000) }

            #expect(fits.count == 1)
            #expect(moved.count == 2)
            #expect(stream([moved[1]]).contains("(AFTER)"))
            #expect(!stream([moved[1]]).contains("(BEFORE)"))
        }

        @Test
        func `an unreadable or removed span attribute spans one cell`() throws {
            let cell = element(
                "td",
                [.attribute(set: "colspan", value: "x"), .attribute(set: "colspan", value: nil)]
                    + [.text("ONE")]
            )
            let rows = element("tr", cell + element("td", [.text("TWO")]))
            let table = element("table", rows + rows)
            let content = stream(try PDF.HTML.Render.pages { Actions(actions: table) })

            #expect(content.contains("(ONE)"))
            #expect(content.contains("(TWO)"))
        }
    }
#endif
