#if HTML
    import HTML
    import HTML_CSS
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Text
    @testable import PDF_HTML_Render
    import PDF_Render
    import Renderer
    import Renderer_Document
    import Testing

    private func table(_ cells: [Renderer.Document.Action]) -> [Renderer.Document.Action] {
        Drawing.element("table", Drawing.element("tr", cells))
    }

    private func only(_ actions: [Renderer.Document.Action]) throws -> Drawing {
        let pages = try Drawing.pages(actions)
        #expect(pages.count == 1)
        return try #require(pages.first)
    }

    @Suite
    struct `PDF.HTML.Render.Context Tests` {

        @Test
        func `text in a cell that no built-in encoding holds is refused`() {
            #expect(throws: PDF.Render.Text.Error.unencodable(["中", "文"])) {
                try Drawing.pages(table(Drawing.element("td", [.text("a 中文 中")])))
            }
        }

        @Test
        func `an image without a text of its own is named image`() throws {
            #expect(try only([.image(source: "a.png", alt: "")]).texts.keys.sorted() == ["[image]"])
        }

        @Test
        func `an image whose text no built-in encoding holds is refused`() {
            #expect(throws: PDF.Render.Text.Error.unencodable(["中"])) {
                try Drawing.pages([.image(source: "a.png", alt: "中")])
            }
        }

        @Test
        func `a colspan that is taken away again spans one column`() throws {
            let removed: [Renderer.Document.Action] = [.attribute(set: "colspan", value: "2"), .attribute(set: "colspan", value: nil)]
            let wide = try only(table(removed + Drawing.element("td", [.text("A")]) + Drawing.element("td", [.text("B")])))
            let plain = try only(table(Drawing.element("td", [.text("A")]) + Drawing.element("td", [.text("B")])))
            #expect(wide.texts == plain.texts)
        }

        @Test
        func `a class, raw bytes, a style sheet and an identity draw nothing`() {
            var context = PDF.HTML.Render.prepareContext(configuration: .init())
            context.interpret(.text("A"))
            for action: Renderer.Document.Action in [
                .class(add: "wide"), .raw([]), .style(register: "a", atRule: nil, selector: nil, pseudo: nil),
                .push(.identity(.init(1))), .pop(.identity),
            ] {
                context.interpret(action)
            }
            context.interpret(.text("B"))
            context.pdf.flush.inline()
            let drawing = context.pdf.pages.map(Drawing.init)
            #expect(drawing.map { $0.texts.keys.sorted() } == [["A", "B"]])
            #expect(drawing.first?.texts["A"]?.y == drawing.first?.texts["B"]?.y)
        }

        @Test
        func `a row or a cell outside a table draws its text as a block`() throws {
            let row = try only(Drawing.element("tr", [.text("ROW")]) + Drawing.element("td", [.text("CELL")]))
            #expect(row.isAbove("ROW", "CELL"))
            #expect(row.lines.isEmpty)
        }

        @Test
        func `an end without a beginning changes nothing`() throws {
            let ends: [Renderer.Document.Action] = [.pop(.element(isBlock: true)), .pop(.attributes), .pop(.style)]
            #expect(try only(ends + [.text("A")]).texts == (try only([.text("A")])).texts)
        }

        @Test
        func `a line break ends the line and a second one leaves a line empty`() throws {
            #expect(
                try only([.text("A"), .break(.line), .break(.line), .text("B")]).texts
                    == only([.text("A")] + Drawing.element("br", isVoid: true) + Drawing.element("br", isVoid: true) + [.text("B")]).texts
            )
            let br = Drawing.element("br", isBlock: false, isVoid: true)
            let once = try only([.text("A")] + br + [.text("B")])
            let twice = try only([.text("A")] + br + br + [.text("B")])
            let step = { (drawing: Drawing) in try #require(drawing.texts["A"]).y - #require(drawing.texts["B"]).y }
            #expect(once.isAbove("A", "B"))
            #expect(abs(try step(twice) - 2 * step(once)) < 0.1)
        }

        @Test
        func `an empty element that is no line break or rule draws nothing`() throws {
            let image = try only([.text("A")] + Drawing.element("wbr", isBlock: false, isVoid: true) + [.text("B")])
            #expect(image.texts["A"]?.y == image.texts["B"]?.y)
            #expect(image.lines.isEmpty)
        }

        @Test
        func `a rule element draws the line of a thematic break`() throws {
            let element = try only([.text("A")] + Drawing.element("hr", isVoid: true) + [.text("B")])
            let action = try only([.text("A"), .break(.thematic), .text("B")])
            #expect(element.operators == action.operators)
            #expect(element.lines.count == 1)
        }

        @Test
        func `a style that is not there changes nothing`() throws {
            let none: W3C.CSS.Width? = nil
            let plain = try PDF.HTML.Render.pages { WHATWG.HTML.Paragraph.Element { "A" } }
            let styled = try PDF.HTML.Render.pages { WHATWG.HTML.Paragraph.Element { "A" }.inline(style: none) }
            #expect(styled.map(\.contents) == plain.map(\.contents))
        }

        @Test
        func `a cell past the last column is drawn without a border of its own`() throws {
            let row = Drawing.element("tr", Drawing.element("td", [.text("A")]))
            let long = Drawing.element("tr", Drawing.element("td", [.text("B")]) + Drawing.element("td", [.text("C")]))
            var configuration = PDF.HTML.Render.Configuration()
            configuration.table.border.width = 1
            let drawing = try #require(try Drawing.pages(configuration: configuration, Drawing.element("table", row + long)).first)
            #expect(drawing.isAbove("A", "B"))
            #expect(drawing.texts["C"] != nil)
            #expect(drawing.lines.count == 6)
        }

        private func height(from first: String, to second: String, in drawing: Drawing) throws -> Double {
            let height = try #require(drawing.texts[first]).y - #require(drawing.texts[second]).y
            return (height * 100).rounded() / 100
        }

        @Test
        func `a rule, an image and a block each end the line before them`() throws {
            let rule = try only([.text("A"), .break(.thematic), .text("B")])
            #expect(try height(from: "A", to: "B", in: rule) == 26.4)
            #expect(abs(try #require(rule.texts["A"]).y - #require(rule.lines.first).from.y - 10.4) < 0.01)
            let image = try only([.text("A"), .image(source: "a.png", alt: "I"), .text("B")])
            #expect(image.isAbove("A", "[I]"))
            #expect(image.isAbove("[I]", "B"))
            let block = try only(
                [.text("A"), .push(.block(role: nil, style: .empty)), .text("B"), .pop(.block), .text("C")]
            )
            #expect(block.isAbove("A", "B"))
            #expect(block.isAbove("B", "C"))
            let element = try only([.text("A")] + Drawing.element("div", [.text("B")]) + [.text("C")])
            #expect(element.isAbove("A", "B"))
            #expect(element.isAbove("B", "C"))
        }

        @Test
        func `text before a page break stays on its page`() throws {
            let pages = try Drawing.pages([.text("A"), .break(.page), .text("B")])
            #expect(pages.map { $0.texts.keys.sorted() } == [["A"], ["B"]])
        }

        @Test
        func `margins between blocks do not add up, and a table and a list start afresh`() throws {
            let p = { Drawing.element("p", [.text($0)]) }
            #expect(try height(from: "A", to: "B", in: only(p("A") + p("B"))) == 26.4)
            #expect(try height(from: "A", to: "B", in: only([.text("A")] + p("B"))) == 26.4)
            let big = Drawing.element("h1", [.text("H")])
            let row = Drawing.element("tr", Drawing.element("td", [.text("T")]))
            #expect(try height(from: "T", to: "B", in: only(big + Drawing.element("table", row) + p("B"))) == 30.4)
        }

        @Test
        func `a list ends with the place and the margin of what is around it`() throws {
            let inner = Drawing.element("ul", Drawing.element("li", [.text("C")]))
            let list = Drawing.element("ul", Drawing.element("li", [.text("B")] + inner))
            let drawing = try only([.text("A")] + list + Drawing.element("p", [.text("D")]))
            #expect(drawing.isAbove("A", "D"))
            #expect(try height(from: "A", to: "B", in: drawing) == 26.4)
            #expect(try height(from: "B", to: "C", in: drawing) == 14.4)
            #expect(try height(from: "C", to: "D", in: drawing) == 26.4)
        }

        @Test
        func `text after a list in the same element ends the last item first`() throws {
            let list = Drawing.element("ol", Drawing.element("li", [.text("A")]) + [.text("B")])
            let drawing = try only(list + [.text("C")])
            #expect(drawing.isAbove("B", "C") == false)
            #expect(try height(from: "A", to: "B", in: drawing) == 14.4)
            #expect(try height(from: "B", to: "C", in: drawing) == 14.4)
        }

        @Test
        func `a quotation stands between quotation marks`() throws {
            let quote = Drawing.element("q", isBlock: false, [.text("A")])
            let bytes = try PDF.HTML.Render.pages { Drawing.Content(actions: quote) }.flatMap(\.contents).flatMap { $0.data }
            #expect(bytes.filter { [0x93, 0x94].contains($0.underlying) }.count == 2 || String(decoding: bytes, as: UTF8.self).contains("\\223"))
        }

        @Test
        func `a heading whose line does not fit goes to the next page`() throws {
            let filler = (1...53).flatMap { Drawing.element("div", [.text("\($0)")]) }
            let result = try PDF.HTML.Render.render { Drawing.Content(actions: filler + Drawing.element("h6", [.text("H")])) }
            #expect(result.pages.count == 2)
            #expect(result.headings.map(\.page) == [2])
        }

        @Test
        func `a style is handled when the page can show it`() {
            var context = PDF.HTML.Render.prepareContext(configuration: .init())
            let handled = [W3C.CSS.FontWeight.bold, W3C.CSS.BreakInside.avoid, "bold", W3C.CSS.FontWeight?.none as Any].map {
                context.apply(inlineStyle: $0)
            }
            #expect(handled == [true, true, false, false])
            PDF.HTML.Render.Context._pushElement(&context, tagName: "table", isBlock: true, isVoid: false, isPreElement: false)
            let recorded = context.apply(inlineStyle: "bold")
            #expect(recorded)
        }

        @Test
        func `text before a forced page break stays on its page`() throws {
            let pages = try PDF.HTML.Render.pages {
                "A".inline(style: W3C.CSS.BreakAfter.page)
                "B"
            }
            #expect(pages.map { Drawing($0).texts.keys.sorted() } == [["A"], ["B"]])
        }

        @Test
        func `text in a row beside its cells stands on a line between the rows`() throws {
            let row = Drawing.element("tr", Drawing.element("td", [.text("A")]) + [.text("B")])
            let next = Drawing.element("tr", Drawing.element("td", [.text("C")]))
            let drawing = try only(Drawing.element("table", row + next))
            #expect(try height(from: "A", to: "B", in: drawing) == 18.4)
            #expect(try height(from: "B", to: "C", in: drawing) == 18.4)
        }
    }
#endif
