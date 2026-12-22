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
    import Testing

    private func stream(_ pages: [ISO.`32000`.Page]) -> String {
        pages.map { String(decoding: $0.contents.flatMap { $0.data }, as: UTF8.self) }
            .joined(separator: "\n")
    }

    private struct Grid: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableRow.Element {
                    WHATWG.HTML.TableDataCell.Element { "CELL" }
                    WHATWG.HTML.TableDataCell.Element { "NEXT" }
                }
            }
        }
    }

    private struct Sided<Property: W3C.CSS.Property>: WHATWG.HTML.View {
        let value: String

        var body: some WHATWG.HTML.View {
            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableRow.Element {
                    WHATWG.HTML.TableDataCell.Element { "CELL" }
                        .inline(style: WHATWG.HTML.Style.Raw<Property>(value))
                }
            }
        }
    }

    private func sided<Property: W3C.CSS.Property>(
        _ property: Property.Type,
        _ value: String
    ) throws -> String {
        stream(try PDF.HTML.Render.pages { Sided<Property>(value: value) })
    }

    @Suite
    struct `Table Style Tests` {

        private let red = "1 0 0 RG"

        @Test
        func `a side border shorthand draws that side in its width and color`() throws {
            let sides = [
                try sided(W3C.CSS.BorderTop.self, "3px solid #ff0000"),
                try sided(W3C.CSS.BorderRight.self, "3px solid #ff0000"),
                try sided(W3C.CSS.BorderBottom.self, "3px solid #ff0000"),
                try sided(W3C.CSS.BorderLeft.self, "3px solid #ff0000"),
            ]

            for content in sides {
                #expect(content.contains("\(red)\n2.25 w"))
            }
            #expect(Set(sides).count == 4)
        }

        @Test
        func `a double side border draws two thinner lines`() throws {
            for content in [
                try sided(W3C.CSS.BorderLeft.self, "6px double #ff0000"),
                try sided(W3C.CSS.BorderTop.self, "6px double #ff0000"),
            ] {
                #expect(content.split(separator: "\(red)\n1.5 w").count == 3)
            }
        }

        @Test
        func `a side border without a style or a color draws nothing`() throws {
            let plain = stream(try PDF.HTML.Render.pages { Grid() })

            #expect(!plain.contains(red))
            for value in ["3px #ff0000", "none 3px #ff0000", "solid 3px", "solid #ff0000"] {
                #expect(!(try sided(W3C.CSS.BorderTop.self, value).contains(red)), "\(value)")
                #expect(!(try sided(W3C.CSS.BorderRight.self, value).contains(red)), "\(value)")
                #expect(!(try sided(W3C.CSS.BorderBottom.self, value).contains(red)), "\(value)")
                #expect(!(try sided(W3C.CSS.BorderLeft.self, value).contains(red)), "\(value)")
            }
        }

        @Test
        func `table border color and width reach the drawn lines`() throws {
            let content = stream(
                try PDF.HTML.Render.pages { Grid().css.borderColor(.red).css.borderWidth(.thick) }
            )

            #expect(content.contains("\(red)\n3.75 w"))
        }

        @Test
        func `the border shorthand sets the table width and color`() throws {
            let content = stream(
                try PDF.HTML.Render.pages {
                    Grid().css.border(.properties(width: .init(W3C.CSS.BorderWidth.Width.thin), style: .solid, color: .red))
                }
            )

            #expect(content.contains("0.8 0.2 0.2 RG\n0.75 w"))
        }

        @Test
        func `a border style of none removes the table lines`() throws {
            let thick = stream(try PDF.HTML.Render.pages { Grid().css.borderWidth(.thick) })
            let none = stream(
                try PDF.HTML.Render.pages { Grid().css.borderStyle(.none).css.borderWidth(.thick) }
            )

            let hidden = stream(
                try PDF.HTML.Render.pages { Grid().css.borderStyle(.hidden).css.borderWidth(.thick) }
            )

            #expect(thick.contains("3.75 w"))
            #expect(!none.contains("3.75 w"))
            #expect(!hidden.contains("3.75 w"))
        }

        @Test
        func `a color with no fixed value keeps the surrounding color`() throws {
            let content = stream(
                try PDF.HTML.Render.pages {
                    WHATWG.HTML.Paragraph.Element { "TEXT" }.inline(style: W3C.CSS.Color.Property.color(.currentColor))
                }
            )

            #expect(content.contains("0 g"))
        }

        @Test
        func `a column the first row does not measure still gets a width`() throws {
            let content = stream(
                try PDF.HTML.Render.pages {
                    WHATWG.HTML.Table.Element {
                        WHATWG.HTML.TableRow.Element {
                            WHATWG.HTML.TableDataCell.Element(colspan: 2) { "WIDE" }
                            WHATWG.HTML.TableDataCell.Element { "LAST" }
                        }
                    }
                }
            )

            #expect(content.contains("(WIDE)"))
            #expect(content.contains("(LAST)"))
        }

        @Test
        func `text of size zero takes no paragraph margin`() throws {
            let content = stream(
                try PDF.HTML.Render.pages {
                    WHATWG.HTML.Paragraph.Element { "NONE" }.inline(style: W3C.CSS.FontSize.length(.px(0)))
                }
            )

            #expect(content.contains("0 Tf"))
        }

        @Test
        func `horizontal cell padding widens the column that asks for it`() throws {
            struct Padded: WHATWG.HTML.View {
                let padding: Double

                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Table.Element {
                        WHATWG.HTML.TableRow.Element {
                            WHATWG.HTML.TableDataCell.Element { "CELL" }
                                .css.paddingLeft(.px(padding)).css.paddingRight(.px(padding))
                            WHATWG.HTML.TableDataCell.Element { "NEXT" }
                        }
                    }
                }
            }

            let narrow = stream(try PDF.HTML.Render.pages { Padded(padding: 0) })
            let wide = stream(try PDF.HTML.Render.pages { Padded(padding: 60) })

            #expect(narrow != wide)
        }

        @Test
        func `the border shorthand reads each way a width and a color are written`() throws {
            let cases: [(String, String)] = [
                ("thin solid #ff0000", "1 0 0 RG\n0.75 w"),
                ("medium solid #ff0000", "1 0 0 RG\n2.25 w"),
                ("thick solid #ff0000", "1 0 0 RG\n3.75 w"),
                ("2em solid #ff0000", "1 0 0 RG\n24 w"),
                ("1rem solid rgb(255, 0, 0)", "1 0 0 RG\n12 w"),
                ("2pt solid rgba(255,0,0,0.5)", "1 0 0 RG\n2 w"),
                ("2pt solid red", "1 0 0 RG\n2 w"),
            ]

            for (value, drawn) in cases {
                let content = try sided(W3C.CSS.BorderTop.self, value)
                #expect(content.contains(drawn), "\(value): \(content)")
            }
            let unread = try sided(W3C.CSS.BorderTop.self, "bogus solid rgb(1,2) 3qq")
            #expect(!unread.contains(" w\n"))
        }

        @Test
        func `relative font sizes scale the surrounding size`() throws {
            let smaller = stream(
                try PDF.HTML.Render.pages {
                    WHATWG.HTML.Paragraph.Element { "TEXT" }.inline(style: W3C.CSS.FontSize.smaller)
                }
            )
            let larger = stream(
                try PDF.HTML.Render.pages {
                    WHATWG.HTML.Paragraph.Element { "TEXT" }.inline(style: W3C.CSS.FontSize.larger)
                }
            )

            #expect(smaller.contains("10 Tf"))
            #expect(larger.contains("14.4 Tf"))
        }

        @Test
        func `an author font weight reaches the drawn font`() throws {
            func rendered(_ css: String) throws -> String {
                stream(
                    try PDF.HTML.Render.pages {
                        WHATWG.HTML.Document {
                            WHATWG.HTML.Paragraph.Element { "TEXT" }
                        } head: {
                            WHATWG.HTML.Style.Element { WHATWG.HTML.Text(css) }
                        }
                    }
                )
            }

            let plain = try rendered("p { font-weight: normal }")

            #expect(try rendered("p { font-weight: bold }") != plain)
            #expect(try rendered("p { font-weight: 700 }") != plain)
            #expect(try rendered("p { font-weight: heavy }") == plain)
        }
    }
#endif
