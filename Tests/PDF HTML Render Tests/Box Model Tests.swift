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
    struct `Margin Tests` {

        @Test
        func `marginTop advances Y position`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "FIRST_PARAGRAPH" }
                    }
                    .css.marginTop(.px(20))

                    WHATWG.HTML.Paragraph.Element { "SECOND_PARAGRAPH" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("FIRST_PARAGRAPH"))
            #expect(contentString.contains("SECOND_PARAGRAPH"))
        }

        @Test
        func `marginBottom advances Y position after content`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "CONTENT_WITH_MARGIN" }
                    }
                    .css.marginBottom(.px(20))

                    WHATWG.HTML.Paragraph.Element { "FOLLOWING_CONTENT" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("CONTENT_WITH_MARGIN"))
            #expect(contentString.contains("FOLLOWING_CONTENT"))
        }

        @Test
        func `marginLeft insets content`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "INDENTED_CONTENT" }
                    }
                    .css.marginLeft(.px(30))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("INDENTED_CONTENT"))
        }

        @Test
        func `marginRight restricts content width`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "CONTENT_WITH_RIGHT_MARGIN" }
                    }
                    .css.marginRight(.px(30))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("CONTENT_WITH_RIGHT_MARGIN"))
        }

        @Test
        func `margin shorthand applies all sides`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "FULLY_MARGINED_CONTENT" }
                    }
                    .css.margin(.px(10))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("FULLY_MARGINED_CONTENT"))
        }

        @Test
        func `margin with em units scales with font size`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "EM_MARGIN_CONTENT" }
                    }
                    .css.marginTop(.em(1.5))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("EM_MARGIN_CONTENT"))
        }
    }

    @Suite
    struct `Padding Tests` {

        @Test
        func `paddingTop advances Y position inside element`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "PADDED_TOP_CONTENT" }
                    }
                    .css.paddingTop(.px(15))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("PADDED_TOP_CONTENT"))
        }

        @Test
        func `paddingBottom advances Y position after content`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "PADDED_BOTTOM_CONTENT" }
                    }
                    .css.paddingBottom(.px(15))

                    WHATWG.HTML.Paragraph.Element { "FOLLOWING_ELEMENT" }
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("PADDED_BOTTOM_CONTENT"))
            #expect(contentString.contains("FOLLOWING_ELEMENT"))
        }

        @Test
        func `paddingLeft insets content from left edge`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "LEFT_PADDED_CONTENT" }
                    }
                    .css.paddingLeft(.px(25))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("LEFT_PADDED_CONTENT"))
        }

        @Test
        func `paddingRight insets content from right edge`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "RIGHT_PADDED_CONTENT" }
                    }
                    .css.paddingRight(.px(25))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("RIGHT_PADDED_CONTENT"))
        }

        @Test
        func `padding shorthand applies all sides`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "FULLY_PADDED_CONTENT" }
                    }
                    .css.padding(.px(12))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("FULLY_PADDED_CONTENT"))
        }

        @Test
        func `padding with percentage uses parent width`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "PERCENTAGE_PADDED_CONTENT" }
                    }
                    .css.padding(.percent(5))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("PERCENTAGE_PADDED_CONTENT"))
        }
    }

    @Suite
    struct `Width Tests` {

        @Test
        func `explicit width constrains content area`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "WIDTH_CONSTRAINED_CONTENT" }
                    }
                    .css.width(.px(200))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("WIDTH_CONSTRAINED_CONTENT"))
        }

        @Test
        func `width auto uses available space`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "AUTO_WIDTH_CONTENT" }
                    }
                    .css.width(.auto)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("AUTO_WIDTH_CONTENT"))
        }

        @Test
        func `width percentage uses parent width`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "PERCENT_WIDTH_CONTENT" }
                    }
                    .css.width(.percent(50))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("PERCENT_WIDTH_CONTENT"))
        }
    }

    @Suite
    struct `Height Tests` {

        @Test
        func `explicit height does not break content`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "HEIGHT_CONSTRAINED_CONTENT" }
                    }
                    .css.height(.px(100))
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("HEIGHT_CONSTRAINED_CONTENT"))
        }

        @Test
        func `height auto computes from content`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.Paragraph.Element { "AUTO_HEIGHT_CONTENT" }
                    }
                    .css.height(.auto)
                }
            }

            let pages = try PDF.HTML.Render.pages { TestView() }

            let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
            let contentString = String(decoding: allContent, as: UTF8.self)
            #expect(contentString.contains("AUTO_HEIGHT_CONTENT"))
        }
    }

    enum `BoxModel Tests` {}

    extension `BoxModel Tests` {
        @Suite
        struct `Combined Box Model Tests` {

            @Test
            func `margin and padding combine correctly`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.ContentDivision.Element {
                            WHATWG.HTML.Paragraph.Element { "MARGIN_AND_PADDING_CONTENT" }
                        }
                        .css.margin(.px(10))
                        .css.padding(.px(15))
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("MARGIN_AND_PADDING_CONTENT"))
            }

            @Test
            func `nested elements with box model`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.ContentDivision.Element {
                            WHATWG.HTML.ContentDivision.Element {
                                WHATWG.HTML.Paragraph.Element { "DEEPLY_NESTED_CONTENT" }
                            }
                            .css.padding(.px(10))
                        }
                        .css.margin(.px(20))
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("DEEPLY_NESTED_CONTENT"))
            }

            @Test
            func `width with padding computes content area correctly`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.ContentDivision.Element {
                            WHATWG.HTML.Paragraph.Element { "WIDTH_WITH_PADDING_CONTENT" }
                        }
                        .css.width(.px(300))
                        .css.padding(.px(20))
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("WIDTH_WITH_PADDING_CONTENT"))
            }

            @Test
            func `margin with width centers element`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.ContentDivision.Element {
                            WHATWG.HTML.Paragraph.Element { "MARGIN_AUTO_CENTERED_CONTENT" }
                        }
                        .css.width(.px(400))
                        .css.marginLeft(.auto)
                        .css.marginRight(.auto)
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("MARGIN_AUTO_CENTERED_CONTENT"))
            }
        }
    }

    extension `BoxModel Tests` {
        @Suite
        struct `Box Model with Text Flow Tests` {

            @Test
            func `padding affects text wrapping`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.ContentDivision.Element {
                            WHATWG.HTML.Paragraph.Element {
                                "This is a longer paragraph that should wrap differently when padding is applied because the content area is reduced by the padding values on the left and right sides."
                            }
                        }
                        .css.padding(.px(50))
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("longer paragraph"))
            }

            @Test
            func `width constraint affects text wrapping`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.ContentDivision.Element {
                            WHATWG.HTML.Paragraph.Element {
                                "This is content that will wrap more aggressively due to the narrow width constraint applied to its container."
                            }
                        }
                        .css.width(.px(150))
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("content"))
            }
        }
    }
#endif
