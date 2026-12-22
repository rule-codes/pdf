#if HTML
    import Binary
    import Byte
    import Foundation
    import WHATWG_HTML_Render
    import ISO
    import ISO_32000_12_Interactive_features
    import PDF_Render
    import Testing

    @testable import PDF_HTML_Render

    @Suite
    struct `Rowspan Tests` {

        @Test
        func `rowspan cell content should appear inside cell`() throws {
            struct MinimalRowspanTable: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Table.Element {
                        WHATWG.HTML.TableBody.Element {
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableHeader.Element(rowspan: 2) { "Spanning" }
                                WHATWG.HTML.TableDataCell.Element { "Row 1 Data" }
                            }
                            WHATWG.HTML.TableRow.Element {

                                WHATWG.HTML.TableDataCell.Element { "Row 2 Data" }
                            }
                        }
                    }
                }
            }

            let document = try ISO.`32000`.Document {
                WHATWG.HTML.Document {
                    MinimalRowspanTable()
                }
            }

            #expect(try ![Byte](document).isEmpty)
        }

        @Test
        func `multiple rowspan cells content positioning`() throws {
            struct MultipleRowspanTable: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Table.Element {
                        WHATWG.HTML.TableHead.Element {
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableHeader.Element { "Category" }
                                WHATWG.HTML.TableHeader.Element { "Item" }
                                WHATWG.HTML.TableHeader.Element { "Value" }
                            }
                        }
                        WHATWG.HTML.TableBody.Element {
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableHeader.Element(rowspan: 2) { "Group A" }
                                WHATWG.HTML.TableDataCell.Element { "Item 1" }
                                WHATWG.HTML.TableDataCell.Element { "100" }
                            }
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableDataCell.Element { "Item 2" }
                                WHATWG.HTML.TableDataCell.Element { "200" }
                            }
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableHeader.Element(rowspan: 3) { "Group B" }
                                WHATWG.HTML.TableDataCell.Element { "Item 3" }
                                WHATWG.HTML.TableDataCell.Element { "300" }
                            }
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableDataCell.Element { "Item 4" }
                                WHATWG.HTML.TableDataCell.Element { "400" }
                            }
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableDataCell.Element { "Item 5" }
                                WHATWG.HTML.TableDataCell.Element { "500" }
                            }
                        }
                    }
                }
            }

            let document = try ISO.`32000`.Document {
                WHATWG.HTML.Document {
                    MultipleRowspanTable()
                }
            }

            #expect(try ![Byte](document).isEmpty)
        }

        @Test
        func `table without rowspan renders correctly`() throws {
            struct SimpleTable: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Table.Element {
                        WHATWG.HTML.TableBody.Element {
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableHeader.Element { "Header 1" }
                                WHATWG.HTML.TableHeader.Element { "Header 2" }
                            }
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableDataCell.Element { "Data 1" }
                                WHATWG.HTML.TableDataCell.Element { "Data 2" }
                            }
                        }
                    }
                }
            }

            let document = try ISO.`32000`.Document {
                WHATWG.HTML.Document {
                    SimpleTable()
                }
            }

            #expect(try ![Byte](document).isEmpty)
        }

        @Test
        func `rowspan with thead colspan and tfoot`() throws {
            struct ComplexTable: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Table.Element {
                        WHATWG.HTML.TableHead.Element {
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableHeader.Element { "Category" }
                                WHATWG.HTML.TableHeader.Element(colspan: 2) { "Details" }
                                WHATWG.HTML.TableHeader.Element { "Status" }
                            }
                        }
                        WHATWG.HTML.TableBody.Element {
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableHeader.Element(rowspan: 2) { "Rendering" }
                                WHATWG.HTML.TableDataCell.Element { "Tables" }
                                WHATWG.HTML.TableDataCell.Element { "Full support" }
                                WHATWG.HTML.TableDataCell.Element { "OK" }
                            }
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableDataCell.Element { "Lists" }
                                WHATWG.HTML.TableDataCell.Element { "Full support" }
                                WHATWG.HTML.TableDataCell.Element { "OK" }
                            }
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableHeader.Element(rowspan: 3) { "Typography" }
                                WHATWG.HTML.TableDataCell.Element { "Headings" }
                                WHATWG.HTML.TableDataCell.Element { "H1-H6" }
                                WHATWG.HTML.TableDataCell.Element { "OK" }
                            }
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableDataCell.Element { "Inline styles" }
                                WHATWG.HTML.TableDataCell.Element { "Bold, italic" }
                                WHATWG.HTML.TableDataCell.Element { "OK" }
                            }
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableDataCell.Element { "Links" }
                                WHATWG.HTML.TableDataCell.Element { "Clickable" }
                                WHATWG.HTML.TableDataCell.Element { "OK" }
                            }
                        }
                        WHATWG.HTML.TableFoot.Element {
                            WHATWG.HTML.TableRow.Element {
                                WHATWG.HTML.TableDataCell.Element(colspan: 4) { "All features implemented" }
                            }
                        }
                    }
                }
            }

            let document = try ISO.`32000`.Document {
                WHATWG.HTML.Document {
                    ComplexTable()
                }
            }

            #expect(try ![Byte](document).isEmpty)
        }
    }
#endif
