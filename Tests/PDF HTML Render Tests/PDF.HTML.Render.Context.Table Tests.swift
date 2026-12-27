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

    private func cell(_ text: String, _ attributes: (String, String)...) -> [Renderer.Document.Action] {
        Drawing.element("td", attributes: attributes, [.text(text)])
    }

    private func row(_ cells: [Renderer.Document.Action]...) -> [Renderer.Document.Action] {
        Drawing.element("tr", cells.flatMap { $0 })
    }

    private func bordered(_ content: [Renderer.Document.Action]...) throws -> [Drawing] {
        var configuration = PDF.HTML.Render.Configuration()
        configuration.table.border.width = 1
        return try Drawing.pages(configuration: configuration, Drawing.element("table", content.flatMap { $0 }))
    }

    private func gap(_ first: String, _ second: String, in drawing: Drawing) throws -> Double {
        let gap = try #require(drawing.texts[second]).x - #require(drawing.texts[first]).x
        return (gap * 100).rounded() / 100
    }

    private func draw(_ content: [Renderer.Document.Action]...) throws -> Drawing {
        try #require(try Drawing.pages(Drawing.element("table", content.flatMap { $0 })).first)
    }

    @Suite
    struct `PDF.HTML.Render.Context.Table Tests` {

        @Test(arguments: ["9223372036854775807", "99999999999999999999", "65534", "3"])
        func `a rowspan past the last row covers the rows there are`(rowspan: String) throws {
            let drawing = try draw(
                row(cell("A", ("rowspan", rowspan)), cell("B")),
                row(cell("C"))
            )
            #expect(drawing.isAbove("B", "C"))
        }

        @Test(arguments: ["9223372036854775807", "99999999999999999999", "1000", "2"])
        func `a colspan past the last column covers the columns there are`(colspan: String) throws {
            let drawing = try draw(
                row(cell("A"), cell("B")),
                row(cell("C", ("colspan", colspan))),
                row(cell("D"), cell("E", ("colspan", colspan)))
            )
            #expect(drawing.isAbove("A", "C"))
            #expect(drawing.isAbove("A", "D"))
            #expect(drawing.isAbove("B", "E"))
        }

        @Test(arguments: ["9223372036854775807", "1001"])
        func `a colspan in the first row makes at most a thousand columns`(colspan: String) throws {
            let limit = try draw(row(cell("A", ("colspan", "1000")), cell("B")))
            let over = try draw(row(cell("A", ("colspan", colspan)), cell("B")))
            #expect(over.texts == limit.texts)
        }

        @Test(arguments: ["0", "-1", "-9223372036854775808", "x", ""])
        func `a colspan that is no positive number spans one column`(colspan: String) throws {
            let drawing = try draw(
                row(cell("A", ("colspan", colspan)), cell("B")),
                row(cell("C", ("colspan", colspan)), cell("D"))
            )
            #expect(drawing.isAbove("A", "C"))
            #expect(drawing.isAbove("B", "D"))
        }

        @Test(arguments: ["1", "-1", "-9223372036854775808", "x", ""])
        func `a rowspan that is no positive number spans one row`(rowspan: String) throws {
            let drawing = try draw(row(cell("A", ("rowspan", rowspan)), cell("B")), row(cell("C")))
            #expect(drawing.isAbove("A", "C"))
        }

        @Test
        func `a rowspan covers its rows and no more`() throws {
            let drawing = try draw(
                row(cell("A", ("rowspan", "3")), cell("B")),
                row(cell("C")),
                row(cell("D")),
                row(cell("E"), cell("F"))
            )
            #expect(drawing.isAbove("B", "C"))
            #expect(drawing.isAbove("C", "D"))
            #expect(drawing.isAbove("A", "E"))
            #expect(drawing.isAbove("D", "F"))
        }

        @Test
        func `a rowspan of zero covers the rest of its row group`() throws {
            let drawing = try draw(
                Drawing.element("tbody", row(cell("A", ("rowspan", "0")), cell("B")) + row(cell("C")) + row(cell("D"))),
                Drawing.element("tbody", row(cell("E"), cell("F")))
            )
            #expect(drawing.isAbove("B", "C"))
            #expect(drawing.isAbove("C", "D"))
            #expect(drawing.isAbove("A", "E"))
            #expect(drawing.isAbove("D", "F"))
        }

        @Test
        func `a cell stops at a column that a cell above still covers`() throws {
            let drawing = try draw(
                row(cell("A"), cell("B", ("rowspan", "2")), cell("C")),
                row(cell("D", ("colspan", "2")), cell("E"))
            )
            #expect(drawing.isAbove("A", "D"))
            #expect(drawing.isAbove("C", "E"))
        }

        @Test
        func `the spans of a table inside a cell are its own`() throws {
            let inner = Drawing.element("table", row(cell("X", ("colspan", "2"), ("rowspan", "2")), cell("Y")))
            let drawing = try draw(
                row(Drawing.element("td", inner), cell("A"), cell("B")),
                row(Drawing.element("td", attributes: [("colspan", "2")], inner), cell("C")),
                row(cell("D"), cell("E"), cell("F"))
            )
            #expect(drawing.isAbove("A", "E"))
            #expect(drawing.isAbove("B", "C"))
            #expect(drawing.isAbove("C", "F"))
        }

        @Test(arguments: [Double.infinity, -.infinity, .nan, -50, 1e300])
        func `a cell width that no page holds does not stop the program`(percent: Double) throws {
            let content = WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableRow.Element {
                    WHATWG.HTML.TableDataCell.Element { "A" }
                        .inline(style: W3C.CSS.Width.lengthPercentage(.percentage(.literal(percent))))
                        .css.paddingLeft(.px(percent))
                    WHATWG.HTML.TableDataCell.Element { "B" }
                }
            }
            let drawing = Drawing(try #require(try PDF.HTML.Render.pages { content }.first))
            #expect(drawing.texts.values.allSatisfy { $0.x.isFinite && $0.y.isFinite })
            #expect(drawing.texts["A"] != nil)
        }

        @Test
        func `a colspan in the first row leaves room for the cells below it`() throws {
            let drawing = try draw(
                row(cell("A", ("colspan", "2")), cell("B")),
                row(cell("C"), cell("D"), cell("E"))
            )
            #expect(drawing.isAbove("A", "C"))
            #expect(drawing.isAbove("B", "E"))
            #expect(try gap("C", "D", in: drawing) > 0)
            #expect(try gap("D", "B", in: drawing) > 0)
        }

        @Test
        func `a column is as wide as the widest line in it`() throws {
            let next = { (rows: [Renderer.Document.Action]...) in
                try #require(try draw(rows.flatMap { $0 }).texts["B"]).x
            }
            let one = try next(row(cell("A"), cell("B")))
            let three = try next(row(cell("AAA"), cell("B")), row(cell("A"), cell("C")))
            #expect(abs(three - one - 17.33) < 0.02)
            #expect(abs(try next(row(cell("A A"), cell("B"))) - one - 11.66) < 0.02)
            #expect(try next(row(cell("A"), cell("B")), row(cell("AAA"), cell("C"))) == three)
            let lines = Drawing.element("td", [.text("AA"), .break(.line), .text("AAA"), .break(.line), .text("A")])
            #expect(try next(row(lines, cell("B"))) == three)
            let parts = Drawing.element("td", [.text("A")] + Drawing.element("b", isBlock: false, [.text("AA")]))
            #expect(try next(row(parts, cell("B"))) == three)
            let inner = { (texts: [String]) in
                row(Drawing.element("td", Drawing.element("table", texts.flatMap { row(cell($0)) })), cell("B"))
            }
            #expect(try next(inner(["AA", "AAA", "A"])) == next(inner(["AAA"])))
        }

        @Test
        func `a column of a table that is too wide keeps its longest word whole`() throws {
            let word = String(repeating: "A", count: 30)
            let text = Array(repeating: "BB", count: 400).joined(separator: " ")
            let drawing = try draw(row(cell(word), cell(text)), row(cell("C"), cell("D")))
            #expect(try gap("C", "D", in: drawing) >= 259.92)
        }

        @Test
        func `the columns of a table without text are equally wide`() throws {
            let empty = Drawing.element("td")
            let drawing = try #require(try bordered(row(empty, empty)).first)
            #expect(Set(drawing.lines.filter(\.isVertical).map { ($0.from.x * 100).rounded() / 100 }) == [36, 297.64, 559.28])
        }

        @Test
        func `the left border of a cell goes on through each row it covers`() throws {
            let drawing = try #require(
                try bordered(
                    row(cell("A"), cell("B", ("rowspan", "2"), ("colspan", "2")), cell("C")),
                    row(cell("D"), cell("E"))
                ).first
            )
            let left = try #require(drawing.texts["B"]).x - 4
            let lines = drawing.lines.filter { $0.isVertical && abs($0.from.x - left) < 0.02 }
            #expect(lines.count == 2)
            #expect(lines.first?.to.y == lines.last?.from.y)
            #expect(drawing.lines.count == 13)
        }

        @Test
        func `a row is as high as its highest cell, and a cell over more rows does not count`() throws {
            let br = Drawing.element("br", isBlock: false, isVoid: true)
            let high = [.text("A")] + br + [.text("B")] + br + [.text("C")]
            let step = { (drawing: Drawing) in
                let step = try #require(drawing.texts["X"]).y - #require(drawing.texts["Y"]).y
                return (step * 100).rounded() / 100
            }
            #expect(try step(draw(row(cell("X"), cell("Z")), row(cell("Y")))) == 22.4)
            #expect(try step(draw(row(cell("X"), Drawing.element("td", high)), row(cell("Y")))) == 51.2)
            #expect(try step(draw(row(Drawing.element("td", high), cell("X")), row(cell("Z"), cell("Y")))) == 51.2)
            let over = Drawing.element("td", attributes: [("rowspan", "2")], high)
            #expect(try step(draw(row(cell("X"), over), row(cell("Y")))) == 22.4)
        }

        @Test
        func `the text of a header cell is bold`() throws {
            let header = try draw(row(Drawing.element("th", [.text("A")])))
            let data = try draw(row(cell("A")))
            #expect(header.operators.contains("/F6 12 Tf"))
            #expect(!data.operators.contains("/F6 12 Tf"))
        }

        @Test
        func `a row group ends the cells that reach out of it`() throws {
            let after = try draw(
                Drawing.element("thead", row(cell("A", ("rowspan", "3")), cell("B"))),
                row(cell("C"), cell("D"))
            )
            #expect(after.isAbove("A", "C"))
            #expect(after.isAbove("B", "D"))
            let before = try draw(
                row(cell("A", ("rowspan", "3")), cell("B")),
                Drawing.element("tfoot", row(cell("C"), cell("D")))
            )
            #expect(before.isAbove("A", "C"))
            #expect(before.isAbove("B", "D"))
        }

        @Test
        func `a row that does not fit goes to the next page, and the table is closed on both`() throws {
            let rows = (1...40).flatMap { row(cell("\($0)")) }
            let pages = try bordered(rows)
            #expect(pages.count == 2)
            #expect(pages.first?.texts.count == 34)
            #expect(pages.last?.texts.count == 6)
            #expect(pages.last?.texts["35"]?.y == pages.first?.texts["1"]?.y)
            for page in pages {
                let right = page.lines.filter { $0.isVertical && $0.from.x > 559 }
                #expect(right.count == 1)
                #expect(page.lines.count == 2 * page.texts.count + 2)
            }
        }

        @Test
        func `a table that starts on the next page leaves no line behind`() throws {
            let filler = (1...53).flatMap { Drawing.element("div", [.text("\($0)")]) }
            var configuration = PDF.HTML.Render.Configuration()
            configuration.table.border.width = 1
            let pages = try Drawing.pages(configuration: configuration, filler + Drawing.element("table", row(cell("A"))))
            #expect(pages.count == 2)
            #expect(pages.first?.lines.isEmpty == true)
            #expect(pages.last?.lines.count == 4)
        }
    }
#endif
