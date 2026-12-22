#if HTML
    import WHATWG_HTML_Render
    import PDF_Render
    import Testing

    @testable import PDF_HTML_Render

    @Suite
    struct `Unencodable Tests` {

        @Test
        func `Pages throw for text no built-in encoding holds`() {
            #expect(throws: PDF.Render.Text.Error.unencodable(["中", "文"])) {
                try PDF.HTML.Render.pages { "a 中文 中" }
            }
        }

        @Test
        func `A rendered result throws for the same text`() {
            #expect(throws: PDF.Render.Text.Error.unencodable(["Ж"])) {
                try PDF.HTML.Render.render { "aЖb" }
            }
        }

        @Test
        func `Text every encoding holds still renders`() throws {
            let pages = try PDF.HTML.Render.pages { "Café “quoted” ✈" }
            #expect(pages.count == 1)
        }

        @Test
        func `Table cell text with octets of 0x80 or more renders`() throws {
            let pages = try PDF.HTML.Render.pages {
                WHATWG.HTML.Table.Element {
                    WHATWG.HTML.TableBody.Element {
                        WHATWG.HTML.TableRow.Element {
                            WHATWG.HTML.TableDataCell.Element { "Café ÿ “quoted” naïve" }
                        }
                    }
                }
            }
            #expect(pages.count == 1)
        }
    }
#endif
