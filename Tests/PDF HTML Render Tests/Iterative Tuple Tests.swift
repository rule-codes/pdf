#if HTML
    import Binary
    import Byte
    import WHATWG_HTML_Render
    import ISO
    import ISO_32000_12_Interactive_features
    import PDF_Render
    import Testing

    @testable import PDF_HTML_Render

    enum `IterativeTuple Tests` {}

    extension `IterativeTuple Tests` {
        @Suite
        struct `Iterative Tuple Tests` {

            private func render<V: WHATWG.HTML.View>(_ view: V) throws -> [Byte] {
                let document = try ISO.`32000`.Document {
                    WHATWG.HTML.Document { view }
                }
                return try [Byte](document)
            }

            @Test
            func `10x10 table renders without stack overflow`() throws {
                let bytes = try render(Table10x10())
                #expect(!bytes.isEmpty)
            }

            @Test
            func `10x30 table renders without stack overflow`() throws {
                let bytes = try render(Table10x30())
                #expect(!bytes.isEmpty)
            }

            @Test
            func `5-column styled table renders without stack overflow`() throws {
                let bytes = try render(StyledTable5x10())
                #expect(!bytes.isEmpty)
            }

            @Test
            func `30-element flat view body renders without stack overflow`() throws {
                let bytes = try render(FlatView30())
                #expect(!bytes.isEmpty)
            }

            @Test
            func `50-element flat view body renders without stack overflow`() throws {
                let bytes = try render(FlatView50())
                #expect(!bytes.isEmpty)
            }
        }
    }

    private struct Row10: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.TableRow.Element {
                WHATWG.HTML.TableDataCell.Element { "C1" }
                WHATWG.HTML.TableDataCell.Element { "C2" }
                WHATWG.HTML.TableDataCell.Element { "C3" }
                WHATWG.HTML.TableDataCell.Element { "C4" }
                WHATWG.HTML.TableDataCell.Element { "C5" }
                WHATWG.HTML.TableDataCell.Element { "C6" }
                WHATWG.HTML.TableDataCell.Element { "C7" }
                WHATWG.HTML.TableDataCell.Element { "C8" }
                WHATWG.HTML.TableDataCell.Element { "C9" }
                WHATWG.HTML.TableDataCell.Element { "C10" }
            }
        }
    }

    private struct Rows10x10: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            Row10()
            Row10()
            Row10()
            Row10()
            Row10()
            Row10()
            Row10()
            Row10()
            Row10()
            Row10()
        }
    }

    private struct Table10x10: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableHead.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "H1" }
                        WHATWG.HTML.TableHeader.Element { "H2" }
                        WHATWG.HTML.TableHeader.Element { "H3" }
                        WHATWG.HTML.TableHeader.Element { "H4" }
                        WHATWG.HTML.TableHeader.Element { "H5" }
                        WHATWG.HTML.TableHeader.Element { "H6" }
                        WHATWG.HTML.TableHeader.Element { "H7" }
                        WHATWG.HTML.TableHeader.Element { "H8" }
                        WHATWG.HTML.TableHeader.Element { "H9" }
                        WHATWG.HTML.TableHeader.Element { "H10" }
                    }
                }
                WHATWG.HTML.TableBody.Element {
                    Rows10x10()
                }
            }
        }
    }

    private struct Table10x30: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableHead.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "H1" }
                        WHATWG.HTML.TableHeader.Element { "H2" }
                        WHATWG.HTML.TableHeader.Element { "H3" }
                        WHATWG.HTML.TableHeader.Element { "H4" }
                        WHATWG.HTML.TableHeader.Element { "H5" }
                        WHATWG.HTML.TableHeader.Element { "H6" }
                        WHATWG.HTML.TableHeader.Element { "H7" }
                        WHATWG.HTML.TableHeader.Element { "H8" }
                        WHATWG.HTML.TableHeader.Element { "H9" }
                        WHATWG.HTML.TableHeader.Element { "H10" }
                    }
                }
                WHATWG.HTML.TableBody.Element {
                    Rows10x10()
                    Rows10x10()
                    Rows10x10()
                }
            }
        }
    }

    private struct StyledTable5x10: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableHead.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "Name" }
                        WHATWG.HTML.TableHeader.Element { "Age" }
                        WHATWG.HTML.TableHeader.Element { "City" }
                        WHATWG.HTML.TableHeader.Element { "Role" }
                        WHATWG.HTML.TableHeader.Element { "Status" }
                    }
                }
                WHATWG.HTML.TableBody.Element {
                    StyledRow5()
                    StyledRow5()
                    StyledRow5()
                    StyledRow5()
                    StyledRow5()
                    StyledRow5()
                    StyledRow5()
                    StyledRow5()
                    StyledRow5()
                    StyledRow5()
                }
            }
        }
    }

    private struct StyledRow5: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.TableRow.Element {
                WHATWG.HTML.TableDataCell.Element { "Alice" }
                WHATWG.HTML.TableDataCell.Element { "30" }
                WHATWG.HTML.TableDataCell.Element { "Amsterdam" }
                WHATWG.HTML.TableDataCell.Element { "Engineer" }
                WHATWG.HTML.TableDataCell.Element { "Active" }
            }
        }
    }

    private struct FlatView30: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.Paragraph.Element { "Line 1" }
            WHATWG.HTML.Paragraph.Element { "Line 2" }
            WHATWG.HTML.Paragraph.Element { "Line 3" }
            WHATWG.HTML.Paragraph.Element { "Line 4" }
            WHATWG.HTML.Paragraph.Element { "Line 5" }
            WHATWG.HTML.Paragraph.Element { "Line 6" }
            WHATWG.HTML.Paragraph.Element { "Line 7" }
            WHATWG.HTML.Paragraph.Element { "Line 8" }
            WHATWG.HTML.Paragraph.Element { "Line 9" }
            WHATWG.HTML.Paragraph.Element { "Line 10" }
            WHATWG.HTML.Paragraph.Element { "Line 11" }
            WHATWG.HTML.Paragraph.Element { "Line 12" }
            WHATWG.HTML.Paragraph.Element { "Line 13" }
            WHATWG.HTML.Paragraph.Element { "Line 14" }
            WHATWG.HTML.Paragraph.Element { "Line 15" }
            WHATWG.HTML.Paragraph.Element { "Line 16" }
            WHATWG.HTML.Paragraph.Element { "Line 17" }
            WHATWG.HTML.Paragraph.Element { "Line 18" }
            WHATWG.HTML.Paragraph.Element { "Line 19" }
            WHATWG.HTML.Paragraph.Element { "Line 20" }
            WHATWG.HTML.Paragraph.Element { "Line 21" }
            WHATWG.HTML.Paragraph.Element { "Line 22" }
            WHATWG.HTML.Paragraph.Element { "Line 23" }
            WHATWG.HTML.Paragraph.Element { "Line 24" }
            WHATWG.HTML.Paragraph.Element { "Line 25" }
            WHATWG.HTML.Paragraph.Element { "Line 26" }
            WHATWG.HTML.Paragraph.Element { "Line 27" }
            WHATWG.HTML.Paragraph.Element { "Line 28" }
            WHATWG.HTML.Paragraph.Element { "Line 29" }
            WHATWG.HTML.Paragraph.Element { "Line 30" }
        }
    }

    private struct FlatView50: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            FlatView30()
            WHATWG.HTML.Paragraph.Element { "Line 31" }
            WHATWG.HTML.Paragraph.Element { "Line 32" }
            WHATWG.HTML.Paragraph.Element { "Line 33" }
            WHATWG.HTML.Paragraph.Element { "Line 34" }
            WHATWG.HTML.Paragraph.Element { "Line 35" }
            WHATWG.HTML.Paragraph.Element { "Line 36" }
            WHATWG.HTML.Paragraph.Element { "Line 37" }
            WHATWG.HTML.Paragraph.Element { "Line 38" }
            WHATWG.HTML.Paragraph.Element { "Line 39" }
            WHATWG.HTML.Paragraph.Element { "Line 40" }
            WHATWG.HTML.Paragraph.Element { "Line 41" }
            WHATWG.HTML.Paragraph.Element { "Line 42" }
            WHATWG.HTML.Paragraph.Element { "Line 43" }
            WHATWG.HTML.Paragraph.Element { "Line 44" }
            WHATWG.HTML.Paragraph.Element { "Line 45" }
            WHATWG.HTML.Paragraph.Element { "Line 46" }
            WHATWG.HTML.Paragraph.Element { "Line 47" }
            WHATWG.HTML.Paragraph.Element { "Line 48" }
            WHATWG.HTML.Paragraph.Element { "Line 49" }
            WHATWG.HTML.Paragraph.Element { "Line 50" }
        }
    }
#endif
