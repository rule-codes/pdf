#if HTML
    import HTML
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Graphics
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Text
    import PDF_HTML_Render
    import PDF_Render
    import Renderer_Document
    import Testing

    @Suite
    struct `Table Layout Tests` {

        @Test
        func `a column is wide enough for its text and its padding`() throws {
            let drawing = try table([[cell("One two"), cell("Three four")]])

            #expect(Set(try ["One", "two", "Three", "four"].map { try #require(drawing.texts[$0]).y }).count == 1)
        }

        @Test(arguments: ["th", "h2"])
        func `text is measured in the style it is drawn in`(style: String) throws {
            let content: [Renderer.Document.Action] =
                style == "th"
                ? Drawing.element("th", [.text("Minimum amount")])
                : Drawing.element("td", Drawing.element(style, [.text("Minimum amount")]))
            let drawing = try table([[content, cell("x")]], padding: 0)

            #expect(try #require(drawing.texts["Minimum"]).y == #require(drawing.texts["amount"]).y)
        }

        @Test
        func `words that were measured to fit a line stay on it`() throws {
            let words =
                Drawing.element("span", isBlock: false, [.text("A")]) + [.text(" ")]
                + Drawing.element("u", isBlock: false, [.text("B")])
            let drawing = try table([[Drawing.element("td", words)]], padding: 0)

            #expect(try #require(drawing.texts["A"]).y == #require(drawing.texts["B"]).y)
        }

        @Test
        func `a row with the most cells says how many columns a table has`() throws {
            let drawing = try table([[cell("A")], [cell("B"), cell("C"), cell("D")]])

            let places = try ["B", "C", "D"].map { try #require(drawing.texts[$0]).x }
            #expect(places == places.sorted())
            #expect(Set(places).count == 3)
        }

        @Test
        func `a column that a cell from above covers is counted`() throws {
            let tall = Drawing.element("td", attributes: [("rowspan", "2")], [.text("A")])
            let drawing = try table([[tall, cell("B")], [cell("C"), cell("D")]])

            let places = try ["A", "B", "C", "D"].map { try #require(drawing.texts[$0]).x }
            #expect(places[1] == places[2])
            #expect(places[3] > places[2])
        }

        @Test
        func `the width of a cell beside a covered column belongs to its own column`() throws {
            let tall = Drawing.element("td", attributes: [("rowspan", "2")], [.text("A")])
            let drawing = try table([[tall, cell("B")], [cell("Extraordinarily")]])

            let first = try #require(drawing.texts["A"]).x
            #expect(try #require(drawing.texts["B"]).x - first < 30)
            #expect(try #require(drawing.texts["Extraordinarily"]).x == #require(drawing.texts["B"]).x)
        }

        @Test
        func `a header cell has the header background under its text`() throws {
            let header = Drawing.element("th", [.text("H")])
            let drawing = try table([[header], [cell("A")]])

            let fill = try #require(drawing.operators.firstIndex { $0.hasSuffix(" re") })
            let text = try #require(drawing.operators.firstIndex { $0 == "(H) Tj" })
            #expect(fill < text)
            #expect(drawing.operators[fill - 1] == "0.9 g")
            #expect(drawing.operators.filter { $0.hasSuffix(" re") }.count == 1)
        }

        @Test
        func `every other row has the stripe background under its text`() throws {
            var configuration = PDF.HTML.Render.Configuration()
            configuration.table.stripe = .gray(0.5)
            let rows = ["A", "B", "C", "D"].map { Drawing.element("tr", cell($0)) }
            let drawing = try #require(
                try Drawing.pages(configuration: configuration, Drawing.element("table", rows.flatMap { $0 })).first
            )

            let fills = drawing.operators.indices.filter { drawing.operators[$0].hasSuffix(" re") }
            #expect(fills.count == 2)
            #expect(fills.allSatisfy { drawing.operators[$0 - 1] == "0.5 g" })
            let second = try #require(drawing.operators.firstIndex { $0 == "(B) Tj" })
            #expect(try #require(fills.first) < second)
        }

        @Test
        func `a table without a header color or a stripe fills nothing`() throws {
            var configuration = PDF.HTML.Render.Configuration()
            configuration.table.header = nil
            let row = Drawing.element("tr", Drawing.element("th", [.text("H")]))
            let drawing = try #require(
                try Drawing.pages(configuration: configuration, Drawing.element("table", row)).first
            )

            #expect(!drawing.operators.contains { $0.hasSuffix(" re") })
        }

        private func cell(_ text: String) -> [Renderer.Document.Action] {
            Drawing.element("td", [.text(text)])
        }

        private func table(
            _ rows: [[[Renderer.Document.Action]]],
            padding: ISO.`32000`.`2`.UserSpace.Size<1> = 4
        ) throws -> Drawing {
            var configuration = PDF.HTML.Render.Configuration()
            configuration.table.padding = padding
            let content = rows.flatMap { Drawing.element("tr", $0.flatMap { $0 }) }
            return try #require(try Drawing.pages(configuration: configuration, Drawing.element("table", content)).first)
        }
    }
#endif
