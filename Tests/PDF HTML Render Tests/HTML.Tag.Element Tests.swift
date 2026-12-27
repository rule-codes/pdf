#if HTML
    import HTML
    import HTML_CSS
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Text
    import PDF_HTML_Render
    import PDF_Render
    import Testing

    private func content(
        _ view: some HTML.View,
        _ configuration: PDF.HTML.Render.Configuration = .init()
    ) throws -> [String] {
        try PDF.HTML.Render.pages(configuration: configuration) { view }
            .flatMap { page in
                String(decoding: page.contents.flatMap { $0.data }, as: UTF8.self).split(separator: "\n").map(String.init)
            }
    }

    @Suite
    struct `HTML.Tag.Element Tests` {

        @Test
        func `each element has its own font size color and place`() throws {
            let elements = [
                "div": "0 g /F5 12 36 795.89",
                "h1": "0 g /F6 24 36 769.82", "h2": "0 g /F6 18 36 775.96", "h3": "0 g /F6 14.04 36 780.15",
                "h4": "0 g /F6 12 36 779.93", "h5": "0 g /F6 9.96 36 780.96", "h6": "0 g /F6 8.04 36 780.46",
                "strong": "0 g /F6 12 36 795.89", "b": "0 g /F6 12 36 795.89",
                "em": "0 g /F7 12 36 795.89", "i": "0 g /F7 12 36 795.89", "cite": "0 g /F7 12 36 795.89",
                "dfn": "0 g /F7 12 36 795.89", "var": "0 g /F7 12 36 795.89",
                "code": "0 g /F9 10.8 36 795.89", "kbd": "0 g /F9 10.8 36 795.89", "samp": "0 g /F9 10.8 36 795.89",
                "pre": "0 g /F9 10.8 36 786.06",
                "sub": "0 g /F5 9.96 36 793.49", "sup": "0 g /F5 9.96 36 800.69", "small": "0 g /F5 9.96 36 795.89",
                "a": "0 0 1 rg /F5 12 36 795.89",
                "p": "0 g /F5 12 36 783.89", "blockquote": "0 g /F5 12 66 783.89", "dd": "0 g /F5 12 66 795.89",
                "figure": "0 g /F5 12 76 795.89", "ul": "0 g /F5 12 66 783.89", "ol": "0 g /F5 12 66 783.89",
            ]
            for (tag, place) in elements {
                let content = try content(HTML.Tag.Element(tag: tag) { "x" })
                let start = try #require(content.firstIndex(of: "BT"))
                let state = content[(start + 1)...].prefix(3).map { $0.replacing(" Tf", with: "").replacing(" Td", with: "") }
                #expect(state.joined(separator: " ") == place, "\(tag)")
            }
        }

        @Test
        func `an element that marks its text draws a line or a fill`() throws {
            let through = ["0 G", "0.6 w", "36 798.59 m", "42 798.59 l", "S"]
            let under = ["0 G", "0.6 w", "36 794.09 m", "42 794.09 l", "S"]
            for (tag, line) in ["s": through, "strike": through, "del": through, "u": under, "ins": under] {
                #expect(try content(HTML.Tag.Element(tag: tag) { "x" }).dropLast().suffix(5) == line[...], "\(tag)")
            }
            #expect(try content(WHATWG.HTML.Anchor.Element { "x" }).dropLast().suffix(5) == (["0 0 1 RG"] + under.dropFirst())[...])
            #expect(try content(HTML.Tag.Element(tag: "mark") { "x" }).prefix(4).suffix(3) == ["1 1 0 rg", "36 792.29 6 13.8 re", "f"])
        }

        @Test
        func `preformatted text keeps its spaces`() throws {
            #expect(try content(WHATWG.HTML.PreformattedText.Element { "a  b" }).filter { $0.hasSuffix("Td") } == ["36 786.06 Td", "19.44 0 Td"])
        }

        @Test
        func `a figure is narrower on both sides`() throws {
            #expect(
                try content(WHATWG.HTML.Figure.Element { WHATWG.HTML.ThematicBreak.Element() })
                    == ["0.5 G", "1 w", "76 799.89 m", "519.28 799.89 l", "S"]
            )
        }

        @Test
        func `an item has the marker of its list and depth`() throws {
            func texts(_ tag: String) throws -> [String] {
                try content(
                    HTML.Tag.Element(tag: tag) {
                        WHATWG.HTML.ListItem.Element { "x" }
                        WHATWG.HTML.ListItem.Element { "y" }
                    }
                )
                .filter { $0.hasSuffix("Tj") }
            }
            #expect(try texts("ol") == ["(1.) Tj", "(x) Tj", "(2.) Tj", "(y) Tj"])
            #expect(try texts("ul").count == 4)
        }

        @Test
        func `a table draws each edge once in the width of its border`() throws {
            var configuration = PDF.HTML.Render.Configuration()
            configuration.table.border.width = 2
            let table = WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableRow.Element { WHATWG.HTML.TableDataCell.Element { "x" } }
            }
            .css.width(.lengthPercentage(.percentage(100)))
            let edges = ["36 805.89 m", "36 783.49 l", "36 805.89 m", "559.28 805.89 l", "559.28 805.89 m", "559.28 783.49 l", "36 783.49 m", "559.28 783.49 l"]
            #expect(try content(table, configuration).filter { $0.hasSuffix(" m") || $0.hasSuffix(" l") } == edges)
            #expect(try !content(table).contains("S"))
            #expect(try content(WHATWG.HTML.Table.Element { HTML.Empty() }, configuration).isEmpty)
        }
    }
#endif
