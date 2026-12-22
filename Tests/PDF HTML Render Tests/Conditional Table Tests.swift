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

    enum `ConditionalTable Tests` {}

    extension `ConditionalTable Tests` {
        @Suite
        struct `Conditional Table Tests` {

            @Test
            func `Conditional TableRow inside TableBody`() throws {
                struct TestTable: WHATWG.HTML.View {
                    let showExtraRow = true
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.Table.Element {
                            WHATWG.HTML.TableBody.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element { "Always shown" }
                                }
                                if showExtraRow {
                                    WHATWG.HTML.TableRow.Element {
                                        WHATWG.HTML.TableDataCell.Element { "Conditionally shown" }
                                    }
                                }
                            }
                        }
                    }
                }

                let document = try ISO.`32000`.Document {
                    WHATWG.HTML.Document { TestTable() }
                }
                let _ = try [Byte](document)
            }

            @Test
            func `Conditional content inside TableDataCell`() throws {
                struct TestTable: WHATWG.HTML.View {
                    let useAlternateText = true
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.Table.Element {
                            WHATWG.HTML.TableBody.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element {
                                        if useAlternateText {
                                            "Option A"
                                        } else {
                                            "Option B"
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                let document = try ISO.`32000`.Document {
                    WHATWG.HTML.Document { TestTable() }
                }
                let _ = try [Byte](document)
            }

            @Test
            func `Conditional TableRow with styled content inside TableBody`() throws {
                struct TestChecklist: WHATWG.HTML.View {
                    let showSCorpRow = true
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.Table.Element {
                            WHATWG.HTML.TableHead.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableHeader.Element { "☐" }
                                    WHATWG.HTML.TableHeader.Element { "Task" }
                                    WHATWG.HTML.TableHeader.Element { "Fee" }
                                    WHATWG.HTML.TableHeader.Element { "Deadline" }
                                    WHATWG.HTML.TableHeader.Element { "Notes" }
                                }
                            }
                            WHATWG.HTML.TableBody.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element { "☐" }
                                    WHATWG.HTML.TableDataCell.Element {
                                        WHATWG.HTML.StrongImportance.Element { "Apply for EIN (Form SS-4)" }
                                    }
                                    WHATWG.HTML.TableDataCell.Element { "Free" }
                                    WHATWG.HTML.TableDataCell.Element { "Before banking" }
                                    WHATWG.HTML.TableDataCell.Element { "Apply online at www.irs.gov" }
                                }
                                if showSCorpRow {
                                    WHATWG.HTML.TableRow.Element {
                                        WHATWG.HTML.TableDataCell.Element { "☐" }
                                        WHATWG.HTML.TableDataCell.Element {
                                            WHATWG.HTML.StrongImportance.Element { "File Form 2553 (S-Corp Election)" }
                                        }
                                        WHATWG.HTML.TableDataCell.Element { "Free" }
                                        WHATWG.HTML.TableDataCell.Element { "Within 75 days" }
                                        WHATWG.HTML.TableDataCell.Element { "All shareholders must consent" }
                                    }
                                }
                            }
                        }
                    }
                }

                let document = try ISO.`32000`.Document {
                    WHATWG.HTML.Document { TestChecklist() }
                }
                let _ = try [Byte](document)
            }

            @Test
            func `Conditional styled content inside TableDataCell`() throws {
                struct TestTable: WHATWG.HTML.View {
                    let isSCorp = true
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.Table.Element {
                            WHATWG.HTML.TableBody.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element {
                                        WHATWG.HTML.StrongImportance.Element { "Federal Tax Return" }
                                    }
                                    WHATWG.HTML.TableDataCell.Element { "Annually" }
                                    WHATWG.HTML.TableDataCell.Element { "Varies" }
                                    WHATWG.HTML.TableDataCell.Element {
                                        if isSCorp {
                                            "Form 1120-S (S-Corp)"
                                        } else {
                                            "Form 1120 (C-Corp)"
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                let document = try ISO.`32000`.Document {
                    WHATWG.HTML.Document { TestTable() }
                }
                let _ = try [Byte](document)
            }

            @Test
            func `Multiple conditional sections in table`() throws {
                struct TestTable: WHATWG.HTML.View {
                    let showSection1 = true
                    let showSection2 = false
                    let showSection3 = true
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.Table.Element {
                            WHATWG.HTML.TableBody.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element { "Header" }
                                }
                                if showSection1 {
                                    WHATWG.HTML.TableRow.Element {
                                        WHATWG.HTML.TableDataCell.Element {
                                            WHATWG.HTML.StrongImportance.Element { "Section 1" }
                                        }
                                    }
                                }
                                if showSection2 {
                                    WHATWG.HTML.TableRow.Element {
                                        WHATWG.HTML.TableDataCell.Element {
                                            WHATWG.HTML.Emphasis.Element { "Section 2" }
                                        }
                                    }
                                }
                                if showSection3 {
                                    WHATWG.HTML.TableRow.Element {
                                        WHATWG.HTML.TableDataCell.Element {
                                            WHATWG.HTML.StrongImportance.Element { "Section 3" }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                let document = try ISO.`32000`.Document {
                    WHATWG.HTML.Document { TestTable() }
                }
                let _ = try [Byte](document)
            }

            @Test
            func `Optional TableRow inside HTML.TableBody.Element (if without else)`() throws {
                struct TestChecklist: WHATWG.HTML.View {
                    let showSCorpRow = true
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.Table.Element {
                            WHATWG.HTML.TableHead.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableHeader.Element { "Task" }
                                    WHATWG.HTML.TableHeader.Element { "Fee" }
                                    WHATWG.HTML.TableHeader.Element { "Deadline" }
                                }
                            }
                            WHATWG.HTML.TableBody.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element {
                                        WHATWG.HTML.StrongImportance.Element { "Apply for EIN" }
                                    }
                                    WHATWG.HTML.TableDataCell.Element { "Free" }
                                    WHATWG.HTML.TableDataCell.Element { "Before banking" }
                                }

                                if showSCorpRow {
                                    WHATWG.HTML.TableRow.Element {
                                        WHATWG.HTML.TableDataCell.Element {
                                            WHATWG.HTML.StrongImportance.Element { "File Form 2553 (S-Corp Election)" }
                                        }
                                        WHATWG.HTML.TableDataCell.Element { "Free" }
                                        WHATWG.HTML.TableDataCell.Element { "Within 75 days" }
                                    }
                                }
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element {
                                        WHATWG.HTML.StrongImportance.Element { "Open Business Bank Account" }
                                    }
                                    WHATWG.HTML.TableDataCell.Element { "Varies" }
                                    WHATWG.HTML.TableDataCell.Element { "After EIN" }
                                }
                            }
                        }
                    }
                }

                let document = try ISO.`32000`.Document {
                    WHATWG.HTML.Document { TestChecklist() }
                }
                let _ = try [Byte](document)
            }

            @Test
            func `Optional TableRow with false condition (nil case)`() throws {
                struct TestTable: WHATWG.HTML.View {
                    let showOptionalRow = false
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.Table.Element {
                            WHATWG.HTML.TableBody.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element { "Always shown" }
                                }
                                if showOptionalRow {
                                    WHATWG.HTML.TableRow.Element {
                                        WHATWG.HTML.TableDataCell.Element {
                                            WHATWG.HTML.StrongImportance.Element { "This should not appear" }
                                        }
                                    }
                                }
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element { "Also always shown" }
                                }
                            }
                        }
                    }
                }

                let document = try ISO.`32000`.Document {
                    WHATWG.HTML.Document { TestTable() }
                }
                let _ = try [Byte](document)
            }
        }
    }
#endif
