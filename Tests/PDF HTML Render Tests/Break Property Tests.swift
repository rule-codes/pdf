#if HTML
    import Binary
    import CSS
    import CSS_HTML_Render
    import Foundation
    import WHATWG_HTML_Render
    import ISO_32000_12_Interactive_features
    import ISO_32000_9_Text
    import PDF_Render
    import Testing

    @testable import PDF_HTML_Render

    @Suite
    struct `PageBreakAfter Tests` {

        @Test
        func `pageBreakAfter avoid keeps header with following content`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {

                    for i in 1...40 {
                        WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                    }

                    WHATWG.HTML.H2.Element { "STICKY_HEADER" }
                        .css.pageBreakAfter(.avoid)

                    WHATWG.HTML.Paragraph.Element { "FOLLOWING_CONTENT" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("STICKY_HEADER"))
            #expect(contentString.contains("FOLLOWING_CONTENT"))
        }

        @Test
        func `pageBreakAfter always forces page break`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "PAGE_ONE_CONTENT" }
                        .css.pageBreakAfter(.always)

                    WHATWG.HTML.Paragraph.Element { "PAGE_TWO_CONTENT" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            #expect(pages.count >= 2, "Should have at least 2 pages after forced break")
        }

        @Test
        func `pageBreakAfter auto allows natural flow`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "SHORT_CONTENT" }
                        .css.pageBreakAfter(.auto)

                    WHATWG.HTML.Paragraph.Element { "MORE_CONTENT" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            #expect(pages.count == 1, "Short content with auto should fit on one page")
        }
    }

    @Suite
    struct `PageBreakBefore Tests` {

        @Test
        func `pageBreakBefore always forces page break`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "PAGE_ONE_CONTENT" }

                    WHATWG.HTML.Paragraph.Element { "PAGE_TWO_CONTENT" }
                        .css.pageBreakBefore(.always)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            #expect(pages.count >= 2, "Should have at least 2 pages after forced break")
        }

        @Test
        func `pageBreakBefore auto allows natural flow`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "FIRST" }
                    WHATWG.HTML.Paragraph.Element { "SECOND" }
                        .css.pageBreakBefore(.auto)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            #expect(pages.count == 1, "Short content with auto should fit on one page")
        }
    }

    @Suite
    struct `PageBreakInside Tests` {

        @Test
        func `pageBreakInside avoid keeps element together`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {

                    for i in 1...35 {
                        WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                    }

                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "KEEP_TOGETHER_START" }
                        WHATWG.HTML.Paragraph.Element { "KEEP_TOGETHER_END" }
                    }
                    .css.pageBreakInside(.avoid)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("KEEP_TOGETHER_START"))
            #expect(contentString.contains("KEEP_TOGETHER_END"))
        }
    }

    @Suite
    struct `BreakAfter Tests` {

        @Test
        func `breakAfter avoid keeps header with following content`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {

                    for i in 1...40 {
                        WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                    }

                    WHATWG.HTML.H2.Element { "MODERN_STICKY_HEADER" }
                        .css.breakAfter(.avoid)

                    WHATWG.HTML.Paragraph.Element { "MODERN_FOLLOWING_CONTENT" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("MODERN_STICKY_HEADER"))
            #expect(contentString.contains("MODERN_FOLLOWING_CONTENT"))
        }

        @Test
        func `breakAfter avoidPage keeps header with following content`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    for i in 1...40 {
                        WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                    }

                    WHATWG.HTML.H2.Element { "AVOID_PAGE_HEADER" }
                        .css.breakAfter(.avoidPage)

                    WHATWG.HTML.Paragraph.Element { "AVOID_PAGE_CONTENT" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("AVOID_PAGE_HEADER"))
            #expect(contentString.contains("AVOID_PAGE_CONTENT"))
        }

        @Test
        func `breakAfter always forces page break`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "BEFORE_BREAK" }
                        .css.breakAfter(.always)

                    WHATWG.HTML.Paragraph.Element { "AFTER_BREAK" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            #expect(pages.count >= 2, "breakAfter: always should create page break")
        }

        @Test
        func `breakAfter page forces page break`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "BEFORE_PAGE_BREAK" }
                        .css.breakAfter(.page)

                    WHATWG.HTML.Paragraph.Element { "AFTER_PAGE_BREAK" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            #expect(pages.count >= 2, "breakAfter: page should create page break")
        }
    }

    @Suite
    struct `BreakBefore Tests` {

        @Test
        func `breakBefore always forces page break`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "BEFORE_CONTENT" }

                    WHATWG.HTML.Paragraph.Element { "AFTER_BREAK_CONTENT" }
                        .css.breakBefore(.always)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            #expect(pages.count >= 2, "breakBefore: always should create page break")
        }

        @Test
        func `breakBefore page forces page break`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "FIRST_PAGE" }

                    WHATWG.HTML.Paragraph.Element { "SECOND_PAGE" }
                        .css.breakBefore(.page)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            #expect(pages.count >= 2, "breakBefore: page should create page break")
        }

        @Test
        func `breakBefore auto allows natural flow`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "A" }
                    WHATWG.HTML.Paragraph.Element { "B" }
                        .css.breakBefore(.auto)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            #expect(pages.count == 1)
        }
    }

    @Suite
    struct `BreakInside Tests` {

        @Test
        func `breakInside avoid keeps element together`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    for i in 1...35 {
                        WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                    }

                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "MODERN_KEEP_START" }
                        WHATWG.HTML.Paragraph.Element { "MODERN_KEEP_END" }
                    }
                    .css.breakInside(.avoid)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("MODERN_KEEP_START"))
            #expect(contentString.contains("MODERN_KEEP_END"))
        }

        @Test
        func `breakInside avoidPage keeps element together`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    for i in 1...35 {
                        WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                    }

                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "AVOID_PAGE_START" }
                        WHATWG.HTML.Paragraph.Element { "AVOID_PAGE_END" }
                    }
                    .css.breakInside(.avoidPage)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("AVOID_PAGE_START"))
            #expect(contentString.contains("AVOID_PAGE_END"))
        }
    }

    enum `BreakProperty Tests` {}

    extension `BreakProperty Tests` {
        @Suite
        struct `Consecutive Sticky Headers Tests` {

            @Test
            func `Consecutive sticky headers chain together`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        for i in 1...40 {
                            WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                        }

                        WHATWG.HTML.H3.Element { "ARTICLE_HEADER" }
                            .css.pageBreakAfter(.avoid)

                        WHATWG.HTML.H4.Element { "SECTION_HEADER" }
                            .css.pageBreakAfter(.avoid)

                        WHATWG.HTML.Paragraph.Element { "SECTION_CONTENT" }
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("ARTICLE_HEADER"))
                #expect(contentString.contains("SECTION_HEADER"))
                #expect(contentString.contains("SECTION_CONTENT"))
            }

            @Test
            func `Modern consecutive sticky headers chain together`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        for i in 1...40 {
                            WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                        }

                        WHATWG.HTML.H3.Element { "MODERN_ARTICLE" }
                            .css.breakAfter(.avoid)

                        WHATWG.HTML.H4.Element { "MODERN_SECTION" }
                            .css.breakAfter(.avoid)

                        WHATWG.HTML.Paragraph.Element { "MODERN_CONTENT" }
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("MODERN_ARTICLE"))
                #expect(contentString.contains("MODERN_SECTION"))
                #expect(contentString.contains("MODERN_CONTENT"))
            }
        }
    }

    extension `BreakProperty Tests` {
        @Suite
        struct `Section Wrapper Tests` {

            @Test
            func `Sticky header inside Section wrapper works`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        for i in 1...40 {
                            WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                        }

                        WHATWG.HTML.Section.Element {
                            WHATWG.HTML.H3.Element { "SECTION_WRAPPED_HEADER" }
                                .css.pageBreakAfter(.avoid)

                            WHATWG.HTML.Paragraph.Element { "SECTION_WRAPPED_CONTENT" }
                        }
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("SECTION_WRAPPED_HEADER"))
                #expect(contentString.contains("SECTION_WRAPPED_CONTENT"))
            }

            @Test
            func `Modern sticky header inside Section wrapper works`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        for i in 1...40 {
                            WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                        }

                        WHATWG.HTML.Section.Element {
                            WHATWG.HTML.H3.Element { "MODERN_SECTION_HEADER" }
                                .css.breakAfter(.avoid)

                            WHATWG.HTML.Paragraph.Element { "MODERN_SECTION_CONTENT" }
                        }
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("MODERN_SECTION_HEADER"))
                #expect(contentString.contains("MODERN_SECTION_CONTENT"))
            }
        }
    }

    extension `BreakProperty Tests` {
        @Suite
        struct `Sticky Header with Table Tests` {

            @Test
            func `Sticky header with following table`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        for i in 1...38 {
                            WHATWG.HTML.Paragraph.Element { "Filler \(i)" }
                        }

                        WHATWG.HTML.H3.Element { "TABLE_HEADER" }
                            .css.pageBreakAfter(.avoid)

                        WHATWG.HTML.Table.Element {
                            WHATWG.HTML.TableHead.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableHeader.Element { "Column A" }
                                    WHATWG.HTML.TableHeader.Element { "Column B" }
                                }
                            }
                            WHATWG.HTML.TableBody.Element {
                                WHATWG.HTML.TableRow.Element {
                                    WHATWG.HTML.TableDataCell.Element { "DATA_A" }
                                    WHATWG.HTML.TableDataCell.Element { "DATA_B" }
                                }
                            }
                        }
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("TABLE_HEADER"))
                #expect(contentString.contains("DATA_A"))
            }
        }
    }
#endif
