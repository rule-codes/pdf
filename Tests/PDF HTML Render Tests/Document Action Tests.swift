#if HTML
    import HTML
    import HTML_CSS
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Text
    import PDF_HTML_Render
    import PDF_Render
    import Renderer
    import Renderer_Document
    import Testing

    private func stream(_ pages: [ISO.`32000`.`2`.Page]) -> String {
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

    private struct Moved: Renderer.Document.View {
        let before: [Renderer.Document.Action]
        let actions: [Renderer.Document.Action]

        var body: Never { fatalError("rendering is performed by _render") }

        static func _render(_ view: borrowing Self, context: inout Renderer.Document.Context) {
            context.interpret(view.before)
            context.speculative.begin()
            context.interpret(view.actions)
            context.speculative.check(minimum: 100_000)
        }
    }

    private struct Nested: Renderer.Document.View {
        let beginnings: Set<Int>

        var body: Never { fatalError("rendering is performed by _render") }

        static func _render(_ view: borrowing Self, context: inout Renderer.Document.Context) {
            if !view.beginnings.isEmpty { context.text("BEFORE") }
            for (index, text) in ["A", "B"].enumerated() {
                if view.beginnings.contains(index) { context.speculative.begin() }
                context.text(text)
            }
            context.speculative.check(minimum: 100_000)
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

        private let bold = Renderer.Document.Style(font: .init(size: 20, weight: .bold), color: nil)

        private var kinds: [(String, [Renderer.Document.Action])] {
            [
                ("text", [.text("A")]),
                ("line", [.text("A"), .break(.line), .text("B")]),
                ("thematic", [.break(.thematic)]),
                ("page", [.text("A"), .break(.page), .text("B")]),
                ("image", [.image(source: "a.png", alt: "A")]),
                ("block", [.push(.block(role: .blockquote, style: bold)), .text("A"), .pop(.block), .text("B")]),
                ("inline", [.push(.inline(role: .emphasis, style: bold)), .text("A"), .pop(.inline), .text("B")]),
                (
                    "list",
                    [
                        .push(.list(kind: .ordered, start: 3)), .push(.item), .text("A"), .pop(.item), .push(.item), .text("B"), .pop(.item),
                        .pop(.list), .text("C"),
                    ]
                ),
                (
                    "text and list",
                    [.text("A"), .push(.list(kind: .unordered, start: nil)), .push(.item), .text("B"), .pop(.item), .pop(.list)]
                ),
                ("item", [.push(.list(kind: .unordered, start: nil)), .push(.item), .text("A"), .pop(.item), .text("B"), .pop(.list)]),
                ("link", [.push(.link(destination: "https://a.example")), .text("A"), .pop(.link), .text("B")]),
                (
                    "attributes",
                    [.push(.attributes), .attribute(set: "href", value: "https://a.example")] + anchor("A") + [.pop(.attributes)] + anchor("B")
                ),
                ("element", element("h2", [.text("A")]) + anchor("B")),
                ("style", [.push(.style), .push(.inline(role: nil, style: bold)), .text("A"), .pop(.style), .text("B")]),
            ]
        }

        private func anchor(_ text: String) -> [Renderer.Document.Action] {
            [.push(.element(tagName: "a", isBlock: false, isVoid: false, isPreElement: false)), .text(text), .pop(.element(isBlock: false))]
        }

        @Test
        func `each action draws the same after it moved to the next page`() throws {
            for (name, actions) in kinds {
                let direct = try PDF.HTML.Render.pages { Actions(actions: actions) }
                let moved = try PDF.HTML.Render.pages { Moved(before: [.text("BEFORE")], actions: actions) }
                #expect(moved.map(\.contents).dropFirst() == direct.map(\.contents)[...], "\(name)")
                #expect(moved.map(\.annotations).dropFirst() == direct.map(\.annotations)[...], "\(name)")
                #expect(stream([moved[0]]).contains("(BEFORE)"), "\(name)")
            }
        }

        private func marks(_ drawing: Drawing) -> [String] {
            drawing.operators.filter { $0 != "ET" && !$0.hasSuffix(" l") }
        }

        @Test
        func `each action draws the same inside a table cell`() throws {
            var configuration = PDF.HTML.Render.Configuration()
            configuration.table.padding = 0
            for (name, actions) in kinds {
                let direct = try Drawing.pages(actions).map { marks($0) }
                let wide = element("tr", element("td", [.text(String(repeating: "W", count: 40))]))
                let cell = try Drawing.pages(
                    configuration: configuration,
                    element("table", element("tr", element("td", actions)) + wide)
                ).map { marks($0) }
                #expect(cell.count == direct.count, "\(name)")
                for (cell, direct) in zip(cell, direct) {
                    #expect(cell.prefix(direct.count) == direct[...], "\(name)")
                }
            }
        }

        @Test
        func `text after an item stands on a line of its own`() throws {
            let actions = try #require(kinds.first { $0.0 == "item" }).1
            let moves = stream(try PDF.HTML.Render.pages { Actions(actions: actions) }).split(separator: "\n").filter { $0.hasSuffix(" Td") }
            #expect(moves == ["41 795.89 Td", "15 0 Td", "56 781.49 Td"])
        }

        @Test
        func `a check without a beginning moves nothing and a second beginning keeps the first`() throws {
            let checked = try PDF.HTML.Render.pages { Nested(beginnings: []) }
            #expect(checked.map { texts($0) } == [["(A)", "(B)"]])
            let twice = try PDF.HTML.Render.pages { Nested(beginnings: [0, 1]) }
            #expect(twice.map { texts($0) } == [["(BEFORE)"], ["(A)", "(B)"]])
        }

        private func texts(_ page: ISO.`32000`.`2`.Page) -> [String] {
            stream([page]).split(separator: "\n").filter { $0.hasSuffix(" Tj") }.map { String($0.dropLast(3)) }
        }

        @Test
        func `each action draws its own marks`() throws {
            let line = ["0.6 w", "36 794.09 m", "44.66 794.09 l"]
            let marks = [
                "text": ["0 g", "/F5 12 Tf", "36 795.89 Td", "(A) Tj"],
                "thematic": ["0.5 G", "1 w", "36 799.89 m", "559.28 799.89 l"],
                "page": ["0 g", "/F5 12 Tf", "36 795.89 Td", "(A) Tj", "0 g", "/F5 12 Tf", "36 795.89 Td", "(B) Tj"],
                "image": ["0.5 g", "/F7 12 Tf", "36 795.89 Td", "([A]) Tj"],
                "block": ["0.4 g", "/F6 20 Tf", "56 789.23 Td", "(A) Tj", "0 g", "/F5 12 Tf", "36 771.89 Td", "(B) Tj"],
                "inline": ["0 g", "/F8 20 Tf", "36 795.89 Td", "(A) Tj", "/F5 12 Tf", "14.44 0 Td", "(B) Tj"],
                "list": [
                    "0 g", "/F5 12 Tf", "41 795.89 Td", "(3.) Tj", "15 0 Td", "(A) Tj", "0 g", "/F5 12 Tf", "41 781.49 Td", "(4.) Tj", "15 0 Td", "(B) Tj",
                    "0 g", "/F5 12 Tf", "36 767.09 Td", "(C) Tj",
                ],
                "link": ["0 0 0.8 rg", "/F5 12 Tf", "36 795.89 Td", "(A) Tj", "0 0 0.8 RG"] + line
                    + ["0 g", "/F5 12 Tf", "44.66 795.89 Td", "(B) Tj"],
                "style": ["0 g", "/F6 20 Tf", "36 795.89 Td", "(A) Tj", "/F5 12 Tf", "14.44 0 Td", "(B) Tj"],
            ]
            for (name, actions) in kinds {
                let pages = try PDF.HTML.Render.pages { Actions(actions: actions) }
                let drawn = stream(pages).split(separator: "\n").map(String.init)
                    .filter { !$0.contains("/Span") && !["BT", "ET", "EMC", "S"].contains($0) }
                if let marks = marks[name] { #expect(drawn == marks, "\(name)") }
                #expect(pages.map(\.annotations.count).reduce(0, +) == (name == "attributes" ? 1 : 0), "\(name)")
            }
        }

        @Test
        func `a line break puts the text after it lower at the same place`() throws {
            let content = stream(try PDF.HTML.Render.pages { Actions(actions: [.text("A"), .break(.line), .text("B")]) })
            let places = content.split(separator: "\n").filter { $0.hasSuffix(" Td") }
            #expect(places == ["36 795.89 Td", "36 781.49 Td"])
        }
    }
#endif
