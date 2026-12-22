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
    struct `PDFOutput Tests` {
        @Test
        func `Writes Basic HTMLTo PDF`() throws {
            struct SampleDocument: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.H1.Element { "HTML to PDF Test Document" }

                        WHATWG.HTML.Paragraph.Element {
                            "This document demonstrates basic HTML to PDF rendering."
                        }

                        WHATWG.HTML.H2.Element { "Text Formatting" }

                        WHATWG.HTML.Paragraph.Element {
                            "Normal text with "
                            WHATWG.HTML.StrongImportance.Element { "bold" }
                            " and "
                            WHATWG.HTML.Emphasis.Element { "italic" }
                            " formatting."
                        }

                        WHATWG.HTML.H2.Element { "Lists" }

                        WHATWG.HTML.UnorderedList.Element {
                            WHATWG.HTML.ListItem.Element { "First item" }
                            WHATWG.HTML.ListItem.Element { "Second item" }
                            WHATWG.HTML.ListItem.Element { "Third item" }
                        }

                        WHATWG.HTML.H2.Element { "Ordered List" }

                        WHATWG.HTML.OrderedList.Element {
                            WHATWG.HTML.ListItem.Element { "Step one" }
                            WHATWG.HTML.ListItem.Element { "Step two" }
                            WHATWG.HTML.ListItem.Element { "Step three" }
                        }
                    }
                }
            }

            let document = try ISO.`32000`.Document {
                WHATWG.HTML.Document {
                    SampleDocument()
                }
            }

            let bytes = try [Byte](document)
            #expect(!bytes.isEmpty)
        }

        @Test
        func `Writes Table To PDF`() throws {
            struct TableDocument: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.H1.Element { "Table Test" }

                        WHATWG.HTML.Table.Element {
                            WHATWG.HTML.TableHead.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableHeader.Element { "Name" }
                                    WHATWG.HTML.TableHeader.Element { "Age" }
                                    WHATWG.HTML.TableHeader.Element { "City" }
                                }
                            }
                            WHATWG.HTML.TableBody.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element { "Alice" }
                                    WHATWG.HTML.TableDataCell.Element { "30" }
                                    WHATWG.HTML.TableDataCell.Element { "New York" }
                                }
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element { "Bob" }
                                    WHATWG.HTML.TableDataCell.Element { "25" }
                                    WHATWG.HTML.TableDataCell.Element { "Los Angeles" }
                                }
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element { "Charlie" }
                                    WHATWG.HTML.TableDataCell.Element { "35" }
                                    WHATWG.HTML.TableDataCell.Element { "Chicago" }
                                }
                            }
                        }
                    }
                }
            }

            let document = try ISO.`32000`.Document {
                WHATWG.HTML.Document {
                    TableDocument()
                }
            }

            let bytes = try [Byte](document)
            #expect(!bytes.isEmpty)
        }

        @Test
        func `Writes Multi Page To PDF`() throws {
            struct MultiPageDocument: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.H1.Element { "Multi-Page Document" }

                        for i in 1...30 {
                            WHATWG.HTML.Paragraph.Element {
                                "Paragraph \(i): This is some sample content that helps fill the page. When enough paragraphs accumulate, the content will flow onto subsequent pages. This tests the page break handling in the HTML to PDF renderer."
                            }
                        }
                    }
                }
            }

            let document = try ISO.`32000`.Document {
                WHATWG.HTML.Document {
                    MultiPageDocument()
                }
            }

            let bytes = try [Byte](document)
            #expect(!bytes.isEmpty)
        }

        @Test
        func `Writes Styled HTMLTo PDF`() throws {
            struct StyledDocument: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.H1.Element { "Styled Document" }
                            .css
                            .color(.hex("#333"))

                        WHATWG.HTML.Paragraph.Element {
                            "This paragraph has custom styling applied."
                        }
                        .css
                        .padding(.px(10))
                        .backgroundColor(.hex("#f0f0f0"))

                        WHATWG.HTML.ContentDivision.Element {
                            WHATWG.HTML.Paragraph.Element { "Box with border" }
                        }
                        .css

                        .padding(.px(20))
                        .margin(.px(10))
                    }
                }
            }

            let document = try ISO.`32000`.Document {
                WHATWG.HTML.Document {
                    StyledDocument()
                }
            }

            let bytes = try [Byte](document)
            #expect(!bytes.isEmpty)
        }
    }
#endif
