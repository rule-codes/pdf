#if HTML
    import Binary
    import Byte
    import CSS
    import CSS_HTML_Render
    import Foundation
    import Geometry
    import WHATWG_HTML_Render
    import ISO
    import ISO_32000_12_Interactive_features
    import ISO_32000_3_Terms_and_definitions
    import ISO_32000_8_Graphics
    import ISO_32000_9_Text
    import PDF_Render
    import Testing

    @testable import PDF_HTML_Render

    @Suite
    struct `PDF.HTML.View Tests` {

        @Test
        func `String transforms to PDF content`() throws {
            let html = "Hello, World!"
            let pages = try PDF.HTML.Render.pages {
                html
            }

            #expect(pages.count >= 1)
        }

        @Test
        func `Paragraph transforms with spacing`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "Test paragraph" }
                }
            }

            let pages = try PDF.HTML.Render.pages(configuration: .init(), content: TestView.init)

            #expect(pages.count >= 1)
            #expect(!pages[0].contents.isEmpty)
        }

        @Test
        func `Heading transforms`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.H1.Element { "Big Heading" }
                }
            }

            let pages = try PDF.HTML.Render.pages(configuration: .init(), content: TestView.init)
            #expect(pages.count >= 1)
            #expect(!pages[0].contents.isEmpty)
        }

        @Test
        func `Inline elements render together`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element {
                        "Normal "
                        WHATWG.HTML.StrongImportance.Element { "bold" }
                        " normal"
                    }
                }
            }

            let pages = try PDF.HTML.Render.pages(configuration: .init(), content: TestView.init)
            #expect(pages.count >= 1)

            let contentData = pages[0].contents.first?.data ?? []
            let contentString = String(decoding: contentData, as: UTF8.self)
            #expect(contentString.contains("Normal"))
            #expect(contentString.contains("bold"))
        }

        @Test
        func `PDF.Document can be created from HTML`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.H1.Element { "Title" }
                    WHATWG.HTML.Paragraph.Element { "Content" }
                }
            }

            let doc = try ISO.`32000`.Document(info: .init(title: "Test")) {
                TestView()
            }

            #expect(doc.pages.count >= 1)
            #expect(doc.info?.title == "Test")
        }

        @Test
        func `PDF bytes can be generated from HTML`() throws {
            struct TestView: WHATWG.HTML.View {
                var body: some WHATWG.HTML.View {
                    WHATWG.HTML.Paragraph.Element { "Hello PDF" }
                }
            }

            let doc = try ISO.`32000`.Document { TestView() }
            let bytes = try [Byte](doc)

            #expect(!bytes.isEmpty)
            #expect(bytes.starts(with: [.ascii.percentSign, .ascii.P, .ascii.D, .ascii.F]))
        }

        @Test
        func `Configuration affects heading sizes`() {
            let config = PDF.HTML.Render.Configuration(text: .init(size: 14))

            #expect(config.headingSize(level: 1) == 28)
            #expect(config.headingSize(level: 2) == 21)
            #expect(config.headingSize(level: 3) == config.text.size * 1.17)
        }

        @Test
        func `Configuration affects content dimensions`() {
            let config = PDF.HTML.Render.Configuration(
                paper: .a4,
                margins: .init(top: 72, leading: 72, bottom: 72, trailing: 72)
            )

            #expect(abs(config.content.width - (ISO.`32000`.UserSpace.Rectangle.a4.width - 144)) < 0.001)
            #expect(abs(config.content.height - (ISO.`32000`.UserSpace.Rectangle.a4.height - 144)) < 0.001)
        }
    }

    enum `Refactor Tests` {}

    extension `Refactor Tests` {
        @Suite
        struct `Sticky Header Tests` {

            @Test
            func `Basic sticky header document renders`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {

                        WHATWG.HTML.Paragraph.Element { "Filler 1" }
                        WHATWG.HTML.Paragraph.Element { "Filler 2" }
                        WHATWG.HTML.Paragraph.Element { "Filler 3" }
                        WHATWG.HTML.Paragraph.Element { "Filler 4" }
                        WHATWG.HTML.Paragraph.Element { "Filler 5" }
                        WHATWG.HTML.Paragraph.Element { "Filler 6" }
                        WHATWG.HTML.Paragraph.Element { "Filler 7" }
                        WHATWG.HTML.Paragraph.Element { "Filler 8" }
                        WHATWG.HTML.Paragraph.Element { "Filler 9" }
                        WHATWG.HTML.Paragraph.Element { "Filler 10" }
                        WHATWG.HTML.Paragraph.Element { "Filler 11" }
                        WHATWG.HTML.Paragraph.Element { "Filler 12" }
                        WHATWG.HTML.Paragraph.Element { "Filler 13" }
                        WHATWG.HTML.Paragraph.Element { "Filler 14" }
                        WHATWG.HTML.Paragraph.Element { "Filler 15" }
                        WHATWG.HTML.Paragraph.Element { "Filler 16" }
                        WHATWG.HTML.Paragraph.Element { "Filler 17" }
                        WHATWG.HTML.Paragraph.Element { "Filler 18" }
                        WHATWG.HTML.Paragraph.Element { "Filler 19" }
                        WHATWG.HTML.Paragraph.Element { "Filler 20" }
                        WHATWG.HTML.Paragraph.Element { "Filler 21" }
                        WHATWG.HTML.Paragraph.Element { "Filler 22" }
                        WHATWG.HTML.Paragraph.Element { "Filler 23" }
                        WHATWG.HTML.Paragraph.Element { "Filler 24" }
                        WHATWG.HTML.Paragraph.Element { "Filler 25" }
                        WHATWG.HTML.Paragraph.Element { "Filler 26" }
                        WHATWG.HTML.Paragraph.Element { "Filler 27" }
                        WHATWG.HTML.Paragraph.Element { "Filler 28" }
                        WHATWG.HTML.Paragraph.Element { "Filler 29" }
                        WHATWG.HTML.Paragraph.Element { "Filler 30" }
                        WHATWG.HTML.Paragraph.Element { "Filler 31" }
                        WHATWG.HTML.Paragraph.Element { "Filler 32" }
                        WHATWG.HTML.Paragraph.Element { "Filler 33" }
                        WHATWG.HTML.Paragraph.Element { "Filler 34" }
                        WHATWG.HTML.Paragraph.Element { "Filler 35" }
                        WHATWG.HTML.Paragraph.Element { "Filler 36" }
                        WHATWG.HTML.Paragraph.Element { "Filler 37" }
                        WHATWG.HTML.Paragraph.Element { "Filler 38" }
                        WHATWG.HTML.Paragraph.Element { "Filler 39" }
                        WHATWG.HTML.Paragraph.Element { "Filler 40" }

                        WHATWG.HTML.H2.Element { "STICKY_HEADER" }
                            .css.pageBreakAfter(.avoid)

                        WHATWG.HTML.Paragraph.Element { "FOLLOWING_CONTENT" }
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                #expect(pages.count >= 1)

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("STICKY_HEADER"))
                #expect(contentString.contains("FOLLOWING_CONTENT"))
            }

            @Test
            func `Sticky header at document end renders`() throws {
                struct TestView: WHATWG.HTML.View {
                    var body: some WHATWG.HTML.View {
                        WHATWG.HTML.Paragraph.Element { "Some content" }

                        WHATWG.HTML.H2.Element { "ORPHAN_HEADER" }
                            .css.pageBreakAfter(.avoid)
                    }
                }

                let pages = try PDF.HTML.Render.pages { TestView() }

                let allContent = pages.flatMap { $0.contents }.flatMap { $0.data }
                let contentString = String(decoding: allContent, as: UTF8.self)
                #expect(contentString.contains("ORPHAN_HEADER"), "Orphan sticky header should be rendered")
            }
        }
    }

    extension `Refactor Tests` {
        @Suite
        struct `Comprehensive PDF.HTML.View Tests` {

            @Test
            func `document showing all elements and properties with outline`() throws {
                let doc = try ISO.`32000`.Document(
                    info: .init(
                        title: "All Elements Demo",
                        author: "Test Suite"
                    ),
                    configuration: .init(outline: .init())
                ) {
                    ComplexView()
                }

                let bytes = try [Byte](doc)

                #expect(!bytes.isEmpty)

                #expect(doc.pages.count >= 1)
                #expect(bytes.count > 1000, "Complex document should have substantial content")

                #expect(doc.outline != nil, "Document should have outline/bookmarks")
                if let outline = doc.outline {
                    #expect(!outline.items.isEmpty, "Outline should have items from H1-H6 headings")
                }
            }

            @Test
            func `document with nested collapsible outline structure`() throws {
                let doc = try ISO.`32000`.Document(
                    info: .init(
                        title: "Technical Specification",
                        author: "Test Suite"
                    ),
                    configuration: .init(outline: .init())
                ) {
                    TechnicalSpecificationView()
                }

                let bytes = try [Byte](doc)

                #expect(!bytes.isEmpty)

                #expect(doc.pages.count >= 1)

                #expect(doc.outline != nil, "Document should have outline/bookmarks")

                if let outline = doc.outline {

                    print("Outline structure:")
                    printOutline(outline.items, indent: 0)

                    #expect(!outline.items.isEmpty, "Outline should have top-level items")
                }
            }
        }
    }

    private func printOutline(_ items: [ISO.`32000`.Outline.Item], indent: Int) {
        let prefix = String(repeating: "  ", count: indent)
        for item in items {
            print("\(prefix)- \(item.title)")
            if !item.children.isEmpty {
                printOutline(item.children, indent: indent + 1)
            }
        }
    }

    private struct TechnicalSpecificationView: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {

            WHATWG.HTML.H1.Element { "Technical Specification XYZ-2024" }
                .css.textAlign(.center)
            WHATWG.HTML.Paragraph.Element { "A comprehensive guide to the XYZ standard." }

            WHATWG.HTML.H1.Element { "1 Scope" }
            WHATWG.HTML.Paragraph.Element { "This document specifies the requirements for XYZ systems." }

            WHATWG.HTML.H1.Element { "2 Normative references" }
            WHATWG.HTML.Paragraph.Element { "The following documents are referred to in the text." }

            WHATWG.HTML.H1.Element { "3 Terms and definitions" }
            WHATWG.HTML.Paragraph.Element { "For the purposes of this document, the following terms apply." }

            WHATWG.HTML.H1.Element { "4 Notation" }
            WHATWG.HTML.Paragraph.Element { "This section describes the notation used throughout the document." }

            WHATWG.HTML.H2.Element { "4.1 General" }
            WHATWG.HTML.Paragraph.Element { "General notation conventions are described here." }

            WHATWG.HTML.H2.Element { "4.2 Established notations" }
            WHATWG.HTML.Paragraph.Element { "Industry-standard notations that are adopted." }

            WHATWG.HTML.H2.Element { "4.3 Special symbols" }
            WHATWG.HTML.Paragraph.Element { "Special symbols used in this specification." }

            WHATWG.HTML.H3.Element { "4.3.1 Mathematical symbols" }
            WHATWG.HTML.Paragraph.Element { "Symbols used for mathematical expressions." }

            WHATWG.HTML.H3.Element { "4.3.2 Logical symbols" }
            WHATWG.HTML.Paragraph.Element { "Symbols used for logical operations." }

            WHATWG.HTML.H1.Element { "5 Version designations" }
            WHATWG.HTML.Paragraph.Element { "How versions are designated in this standard." }

            WHATWG.HTML.H1.Element { "6 Conformance" }
            WHATWG.HTML.Paragraph.Element { "Requirements for conformance to this specification." }

            WHATWG.HTML.H2.Element { "6.1 Conformance levels" }
            WHATWG.HTML.Paragraph.Element { "Different levels of conformance are defined." }

            WHATWG.HTML.H3.Element { "6.1.1 Basic conformance" }
            WHATWG.HTML.Paragraph.Element { "Minimum requirements for basic conformance." }

            WHATWG.HTML.H3.Element { "6.1.2 Full conformance" }
            WHATWG.HTML.Paragraph.Element { "Requirements for full conformance." }

            WHATWG.HTML.H4.Element { "6.1.2.1 Mandatory features" }
            WHATWG.HTML.Paragraph.Element { "Features that must be implemented." }

            WHATWG.HTML.H4.Element { "6.1.2.2 Optional features" }
            WHATWG.HTML.Paragraph.Element { "Features that may optionally be implemented." }

            WHATWG.HTML.H2.Element { "6.2 Conformance testing" }
            WHATWG.HTML.Paragraph.Element { "How conformance is verified." }

            WHATWG.HTML.H1.Element { "7 Syntax" }
            WHATWG.HTML.Paragraph.Element { "The syntax of the XYZ language." }

            WHATWG.HTML.H2.Element { "7.1 Lexical elements" }
            WHATWG.HTML.Paragraph.Element { "Basic lexical elements of the language." }

            WHATWG.HTML.H2.Element { "7.2 Expressions" }
            WHATWG.HTML.Paragraph.Element { "How expressions are formed." }

            WHATWG.HTML.H2.Element { "7.3 Statements" }
            WHATWG.HTML.Paragraph.Element { "Statement syntax and semantics." }

            WHATWG.HTML.H1.Element { "8 Graphics" }
            WHATWG.HTML.Paragraph.Element { "Graphics capabilities of the system." }

            WHATWG.HTML.H2.Element { "8.1 Coordinate systems" }
            WHATWG.HTML.Paragraph.Element { "How coordinates are specified." }

            WHATWG.HTML.H2.Element { "8.2 Transformations" }
            WHATWG.HTML.Paragraph.Element { "Geometric transformations supported." }

            WHATWG.HTML.H1.Element { "9 Text" }
            WHATWG.HTML.Paragraph.Element { "Text handling capabilities." }

            WHATWG.HTML.H2.Element { "9.1 General" }
            WHATWG.HTML.Paragraph.Element { "Overview of text handling." }

            WHATWG.HTML.H2.Element { "9.2 Organisation and use of fonts" }
            WHATWG.HTML.Paragraph.Element { "How fonts are organized and used." }

            WHATWG.HTML.H3.Element { "9.2.1 Font types" }
            WHATWG.HTML.Paragraph.Element { "Different types of fonts supported." }

            WHATWG.HTML.H3.Element { "9.2.2 Font embedding" }
            WHATWG.HTML.Paragraph.Element { "How fonts are embedded in documents." }

            WHATWG.HTML.H2.Element { "9.3 Text state parameters and operators" }
            WHATWG.HTML.Paragraph.Element { "Parameters that control text rendering." }

            WHATWG.HTML.H2.Element { "9.4 Text objects" }
            WHATWG.HTML.Paragraph.Element { "How text objects are defined." }

            WHATWG.HTML.H2.Element { "9.5 Introduction to font data structures" }
            WHATWG.HTML.Paragraph.Element { "Overview of font data structures." }

            WHATWG.HTML.H2.Element { "9.6 Simple fonts" }
            WHATWG.HTML.Paragraph.Element { "Simple font types and their properties." }

            WHATWG.HTML.H3.Element { "9.6.1 Type 1 fonts" }
            WHATWG.HTML.Paragraph.Element { "Adobe Type 1 font format." }

            WHATWG.HTML.H3.Element { "9.6.2 TrueType fonts" }
            WHATWG.HTML.Paragraph.Element { "TrueType font format." }

            WHATWG.HTML.H2.Element { "9.7 Composite fonts" }
            WHATWG.HTML.Paragraph.Element { "Composite font architecture." }

            WHATWG.HTML.H2.Element { "9.8 Font descriptors" }
            WHATWG.HTML.Paragraph.Element { "Metadata about fonts." }

            WHATWG.HTML.H1.Element { "Annex A (normative) Implementation notes" }
            WHATWG.HTML.Paragraph.Element { "Notes for implementers of this specification." }

            WHATWG.HTML.H1.Element { "Annex B (informative) Examples" }
            WHATWG.HTML.Paragraph.Element { "Example implementations and use cases." }

            WHATWG.HTML.H2.Element { "B.1 Basic example" }
            WHATWG.HTML.Paragraph.Element { "A simple example demonstrating core features." }

            WHATWG.HTML.H2.Element { "B.2 Advanced example" }
            WHATWG.HTML.Paragraph.Element { "A complex example showing advanced features." }
        }
    }

    private struct ComplexView: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            TextStylingDemo()
            LinksDemo()
            BlockElementsDemo()
            ListsDemo()
            HeadingsDemo()
            TableDemo()
            DescriptionListDemo()
            SemanticDemo()
            FigureDemo()
            NestedListDemo()
            InlineStyleDemo()
            WHATWG.HTML.Paragraph.Element { WHATWG.HTML.Emphasis.Element { "End of demo." } }
            NDADemo()
        }
    }

    private struct TextStylingDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.H1.Element { "All HTML Elements Demo" }
            WHATWG.HTML.H2.Element { "1. Text Styling" }
            WHATWG.HTML.Paragraph.Element {
                "Normal, "
                WHATWG.HTML.StrongImportance.Element { "bold" }
                ", "
                WHATWG.HTML.Emphasis.Element { "italic" }
                ", "
                WHATWG.HTML.Code.Element { "code" }
                "."
            }
            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.Mark.Element { "highlighted" }
                ", "
                WHATWG.HTML.Strikethrough.Element { "strikethrough" }
                ", "
                WHATWG.HTML.UnarticulatedAnnotation.Element { "underline" }
                "."
            }
            WHATWG.HTML.Paragraph.Element {
                "H"
                WHATWG.HTML.Subscript.Element { "2" }
                "O, E=mc"
                WHATWG.HTML.Superscript.Element { "2" }
                "."
            }
            WHATWG.HTML.Paragraph.Element {
                "Read "
                WHATWG.HTML.Cite.Element { "1984" }
                " by George Orwell."
            }
            WHATWG.HTML.Paragraph.Element {
                "Press "
                WHATWG.HTML.KeyboardInput.Element { "Ctrl+C" }
                " to copy."
            }
            WHATWG.HTML.Paragraph.Element {
                "Output: "
                WHATWG.HTML.Samp.Element { "Hello, World!" }
            }
            WHATWG.HTML.Paragraph.Element {
                "Let "
                WHATWG.HTML.Variable.Element { "x" }
                " = 5."
            }
            WHATWG.HTML.Paragraph.Element {
                "The "
                WHATWG.HTML.Definition.Element { "DOM" }
                " is the Document Object Model."
            }
            WHATWG.HTML.Paragraph.Element {
                "The "
                WHATWG.HTML.Abbreviation.Element { "HTML" }
                " specification."
            }
            WHATWG.HTML.Paragraph.Element {
                "She said, "
                WHATWG.HTML.InlineQuotation.Element { "Hello!" }
            }
            WHATWG.HTML.Paragraph.Element {
                "Line 1"
                WHATWG.HTML.BR.Element()
                "Line 2 (after BR)"
            }
            WHATWG.HTML.Paragraph.Element {
                "Meeting at "
                WHATWG.HTML.Time.Element { "2024-01-15" }
                "."
            }
        }
    }

    private struct LinksDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.H2.Element { "2. Links" }
            WHATWG.HTML.Paragraph.Element {
                "Visit "
                WHATWG.HTML.Anchor.Element(href: "https://example.com") { "Example Website" }
                " for more info."
            }
            WHATWG.HTML.Paragraph.Element {
                "Contact: "
                WHATWG.HTML.Anchor.Element(href: "mailto:test@example.com") { "test@example.com" }
            }
        }
    }

    private struct BlockElementsDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.H2.Element { "3. Block Elements" }
            WHATWG.HTML.BlockQuote.Element {
                WHATWG.HTML.Paragraph.Element { "This is a block quotation." }
            }
            WHATWG.HTML.PreformattedText.Element {
                "func hello() {\n    print(\"Hello\")\n}"
            }

        }
    }

    private struct ListsDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.H2.Element { "4. Lists" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.H3.Element { "4.1 Simple Unordered List" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.UnorderedList.Element {
                WHATWG.HTML.ListItem.Element { "First bullet point" }
                WHATWG.HTML.ListItem.Element { "Second bullet point" }
                WHATWG.HTML.ListItem.Element { "Third bullet point" }
            }

            WHATWG.HTML.H3.Element { "4.2 Simple Ordered List" }
            WHATWG.HTML.OrderedList.Element {
                WHATWG.HTML.ListItem.Element { "First numbered item" }
                WHATWG.HTML.ListItem.Element { "Second numbered item" }
                WHATWG.HTML.ListItem.Element { "Third numbered item" }
            }

            WHATWG.HTML.H3.Element { "4.3 List Items with Wrapping Text" }
            WHATWG.HTML.OrderedList.Element {
                WHATWG.HTML.ListItem.Element {
                    "This is a longer list item that should wrap to multiple lines to test how the list marker aligns with multi-line content in an ordered list."
                }
                WHATWG.HTML.ListItem.Element {
                    "Another lengthy item with sufficient text to cause line wrapping and verify proper indentation is maintained throughout."
                }
                WHATWG.HTML.ListItem.Element { "Short item." }
            }

            WHATWG.HTML.H3.Element { "4.4 List Items with Inline Formatting" }
            WHATWG.HTML.UnorderedList.Element {
                WHATWG.HTML.ListItem.Element {
                    WHATWG.HTML.StrongImportance.Element { "Bold text" }
                    " followed by normal text"
                }
                WHATWG.HTML.ListItem.Element {
                    "Normal text with "
                    WHATWG.HTML.Emphasis.Element { "italic" }
                    " in the middle"
                }
                WHATWG.HTML.ListItem.Element {
                    WHATWG.HTML.Code.Element { "inline code" }
                    " mixed with regular text"
                }
                WHATWG.HTML.ListItem.Element {
                    "Link: "
                    WHATWG.HTML.Anchor.Element(href: "https://example.com") { "Example Website" }
                }
            }

            WHATWG.HTML.H3.Element { "4.5 Nested Lists" }
            WHATWG.HTML.UnorderedList.Element {
                WHATWG.HTML.ListItem.Element { "Level 1 - Item A" }
                WHATWG.HTML.ListItem.Element {
                    "Level 1 - Item B with nested list:"
                    WHATWG.HTML.UnorderedList.Element {
                        WHATWG.HTML.ListItem.Element { "Level 2 - Nested item 1" }
                        WHATWG.HTML.ListItem.Element { "Level 2 - Nested item 2" }
                        WHATWG.HTML.ListItem.Element {
                            "Level 2 - Item with deeper nesting:"
                            WHATWG.HTML.UnorderedList.Element {
                                WHATWG.HTML.ListItem.Element { "Level 3 - Deep nested item" }
                            }
                        }
                    }
                }
                WHATWG.HTML.ListItem.Element { "Level 1 - Item C" }
            }

            WHATWG.HTML.H3.Element { "4.6 Mixed Nested Lists" }
            WHATWG.HTML.OrderedList.Element {
                WHATWG.HTML.ListItem.Element { "First main item" }
                WHATWG.HTML.ListItem.Element {
                    "Second main item with sub-points:"
                    WHATWG.HTML.UnorderedList.Element {
                        WHATWG.HTML.ListItem.Element { "Sub-point A" }
                        WHATWG.HTML.ListItem.Element { "Sub-point B" }
                        WHATWG.HTML.ListItem.Element { "Sub-point C" }
                    }
                }
                WHATWG.HTML.ListItem.Element {
                    "Third main item with numbered sub-items:"
                    WHATWG.HTML.OrderedList.Element {
                        WHATWG.HTML.ListItem.Element { "Sub-item 1" }
                        WHATWG.HTML.ListItem.Element { "Sub-item 2" }
                    }
                }
            }

            WHATWG.HTML.H3.Element { "4.7 List with Many Items" }
            WHATWG.HTML.OrderedList.Element {
                WHATWG.HTML.ListItem.Element { "Item one" }
                WHATWG.HTML.ListItem.Element { "Item two" }
                WHATWG.HTML.ListItem.Element { "Item three" }
                WHATWG.HTML.ListItem.Element { "Item four" }
                WHATWG.HTML.ListItem.Element { "Item five" }
                WHATWG.HTML.ListItem.Element { "Item six" }
                WHATWG.HTML.ListItem.Element { "Item seven" }
                WHATWG.HTML.ListItem.Element { "Item eight" }
                WHATWG.HTML.ListItem.Element { "Item nine" }
                WHATWG.HTML.ListItem.Element { "Item ten" }
                WHATWG.HTML.ListItem.Element { "Item eleven" }
                WHATWG.HTML.ListItem.Element { "Item twelve" }
            }

            WHATWG.HTML.H3.Element { "4.8 List Spacing" }
            WHATWG.HTML.Paragraph.Element {
                "This paragraph comes before a list. There should be appropriate spacing between this text and the list below."
            }
            WHATWG.HTML.UnorderedList.Element {
                WHATWG.HTML.ListItem.Element { "First item after paragraph" }
                WHATWG.HTML.ListItem.Element { "Second item" }
            }
            WHATWG.HTML.Paragraph.Element {
                "This paragraph comes after the list. Spacing should also be appropriate here."
            }

            WHATWG.HTML.H3.Element { "4.9 Single Item Lists" }
            WHATWG.HTML.UnorderedList.Element {
                WHATWG.HTML.ListItem.Element { "Only item in unordered list" }
            }
            WHATWG.HTML.OrderedList.Element {
                WHATWG.HTML.ListItem.Element { "Only item in ordered list" }
            }
        }
    }

    private struct HeadingsDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.H2.Element { "5. Headings" }
            WHATWG.HTML.H1.Element { "H1" }
            WHATWG.HTML.H2.Element { "H2" }
            WHATWG.HTML.H3.Element { "H3" }
            WHATWG.HTML.H4.Element { "H4" }
            WHATWG.HTML.H5.Element { "H5" }
            WHATWG.HTML.H6.Element { "H6" }
        }
    }

    private struct TableDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.H2.Element { "6. Tables" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.H3.Element { "6.1 Simple Data Table" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Table.Element {
                WHATWG.HTML.Caption.Element { "Employee Directory" }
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
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Diana" }
                        WHATWG.HTML.TableDataCell.Element { "28" }
                        WHATWG.HTML.TableDataCell.Element { "Houston" }
                    }
                }
            }

            WHATWG.HTML.H3.Element { "6.2 Product Inventory" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableHead.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "SKU" }
                        WHATWG.HTML.TableHeader.Element { "Product Name" }
                        WHATWG.HTML.TableHeader.Element { "Category" }
                        WHATWG.HTML.TableHeader.Element { "Price" }
                        WHATWG.HTML.TableHeader.Element { "Stock" }
                    }
                }
                WHATWG.HTML.TableBody.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "A001" }
                        WHATWG.HTML.TableDataCell.Element { "Wireless Mouse" }
                        WHATWG.HTML.TableDataCell.Element { "Electronics" }
                        WHATWG.HTML.TableDataCell.Element { "$29.99" }
                        WHATWG.HTML.TableDataCell.Element { "150" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "A002" }
                        WHATWG.HTML.TableDataCell.Element { "USB-C Hub" }
                        WHATWG.HTML.TableDataCell.Element { "Electronics" }
                        WHATWG.HTML.TableDataCell.Element { "$49.99" }
                        WHATWG.HTML.TableDataCell.Element { "75" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "B001" }
                        WHATWG.HTML.TableDataCell.Element { "Ergonomic Chair" }
                        WHATWG.HTML.TableDataCell.Element { "Furniture" }
                        WHATWG.HTML.TableDataCell.Element { "$299.00" }
                        WHATWG.HTML.TableDataCell.Element { "25" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "B002" }
                        WHATWG.HTML.TableDataCell.Element { "Standing Desk" }
                        WHATWG.HTML.TableDataCell.Element { "Furniture" }
                        WHATWG.HTML.TableDataCell.Element { "$450.00" }
                        WHATWG.HTML.TableDataCell.Element { "12" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "C001" }
                        WHATWG.HTML.TableDataCell.Element { "Notebook Set" }
                        WHATWG.HTML.TableDataCell.Element { "Office Supplies" }
                        WHATWG.HTML.TableDataCell.Element { "$12.99" }
                        WHATWG.HTML.TableDataCell.Element { "500" }
                    }
                }
            }

            WHATWG.HTML.H3.Element { "6.3 Table with Formatted Content" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableHead.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "Feature" }
                        WHATWG.HTML.TableHeader.Element { "Status" }
                        WHATWG.HTML.TableHeader.Element { "Notes" }
                    }
                }
                WHATWG.HTML.TableBody.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element {
                            WHATWG.HTML.StrongImportance.Element { "Authentication" }
                        }
                        WHATWG.HTML.TableDataCell.Element { "Complete" }
                        WHATWG.HTML.TableDataCell.Element {
                            "Supports "
                            WHATWG.HTML.Code.Element { "OAuth 2.0" }
                            " and "
                            WHATWG.HTML.Code.Element { "JWT" }
                        }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element {
                            WHATWG.HTML.StrongImportance.Element { "API Gateway" }
                        }
                        WHATWG.HTML.TableDataCell.Element { "In Progress" }
                        WHATWG.HTML.TableDataCell.Element {
                            WHATWG.HTML.Emphasis.Element { "Expected Q2 2025" }
                        }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element {
                            WHATWG.HTML.StrongImportance.Element { "Dashboard" }
                        }
                        WHATWG.HTML.TableDataCell.Element { "Planned" }
                        WHATWG.HTML.TableDataCell.Element { "See roadmap for details" }
                    }
                }
            }

            WHATWG.HTML.H3.Element { "6.4 Financial Summary with Footer" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableHead.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "Quarter" }
                        WHATWG.HTML.TableHeader.Element { "Revenue" }
                        WHATWG.HTML.TableHeader.Element { "Expenses" }
                        WHATWG.HTML.TableHeader.Element { "Profit" }
                    }
                }
                WHATWG.HTML.TableBody.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Q1 2024" }
                        WHATWG.HTML.TableDataCell.Element { "$125,000" }
                        WHATWG.HTML.TableDataCell.Element { "$95,000" }
                        WHATWG.HTML.TableDataCell.Element { "$30,000" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Q2 2024" }
                        WHATWG.HTML.TableDataCell.Element { "$142,000" }
                        WHATWG.HTML.TableDataCell.Element { "$98,000" }
                        WHATWG.HTML.TableDataCell.Element { "$44,000" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Q3 2024" }
                        WHATWG.HTML.TableDataCell.Element { "$158,000" }
                        WHATWG.HTML.TableDataCell.Element { "$102,000" }
                        WHATWG.HTML.TableDataCell.Element { "$56,000" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Q4 2024" }
                        WHATWG.HTML.TableDataCell.Element { "$175,000" }
                        WHATWG.HTML.TableDataCell.Element { "$110,000" }
                        WHATWG.HTML.TableDataCell.Element { "$65,000" }
                    }
                }
                WHATWG.HTML.TableFoot.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "Total" }
                        WHATWG.HTML.TableDataCell.Element { "$600,000" }
                        WHATWG.HTML.TableDataCell.Element { "$405,000" }
                        WHATWG.HTML.TableDataCell.Element {
                            WHATWG.HTML.StrongImportance.Element { "$195,000" }
                        }
                    }
                }
            }

            WHATWG.HTML.H3.Element { "6.5 Key-Value Table" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableBody.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "Version" }
                        WHATWG.HTML.TableDataCell.Element { "2.4.1" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "Release Date" }
                        WHATWG.HTML.TableDataCell.Element { "December 10, 2024" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "License" }
                        WHATWG.HTML.TableDataCell.Element { "MIT" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "Author" }
                        WHATWG.HTML.TableDataCell.Element { "Coen ten Thije Boonkkamp" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "Repository" }
                        WHATWG.HTML.TableDataCell.Element { "github.com/coenttb/swift-pdf-html-rendering" }
                    }
                }
            }

            WHATWG.HTML.H3.Element { "6.6 Colspan/Rowspan Table" }
                .css.pageBreakAfter(.avoid)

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
                        WHATWG.HTML.TableDataCell.Element { "✓" }
                    }
                    WHATWG.HTML.TableRow.Element {

                        WHATWG.HTML.TableDataCell.Element { "Lists" }
                        WHATWG.HTML.TableDataCell.Element { "Full support" }
                        WHATWG.HTML.TableDataCell.Element { "✓" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element(rowspan: 3) { "Typography" }
                        WHATWG.HTML.TableDataCell.Element { "Headings" }
                        WHATWG.HTML.TableDataCell.Element { "H1-H6" }
                        WHATWG.HTML.TableDataCell.Element { "✓" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Inline styles" }
                        WHATWG.HTML.TableDataCell.Element { "Bold, italic, etc." }
                        WHATWG.HTML.TableDataCell.Element { "✓" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Links" }
                        WHATWG.HTML.TableDataCell.Element { "Clickable URLs" }
                        WHATWG.HTML.TableDataCell.Element { "✓" }
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element(colspan: 3) { "Combined colspan example spanning three columns" }
                        WHATWG.HTML.TableDataCell.Element { "OK" }
                    }
                }
                WHATWG.HTML.TableFoot.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element(colspan: 4) { "All features implemented and tested" }
                    }
                }
            }

            WHATWG.HTML.H3.Element { "6.7 Text Alignment (CSS)" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Table.Element {
                WHATWG.HTML.TableHead.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element { "Product" }
                        WHATWG.HTML.TableHeader.Element { "Quantity" }
                            .css.textAlign(.right)
                        WHATWG.HTML.TableHeader.Element { "Price" }
                            .css.textAlign(.right)
                        WHATWG.HTML.TableHeader.Element { "Total" }
                            .css.textAlign(.right)
                    }
                }
                WHATWG.HTML.TableBody.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Widget A" }
                        WHATWG.HTML.TableDataCell.Element { "10" }
                            .css.textAlign(.right)
                        WHATWG.HTML.TableDataCell.Element { "$5.00" }
                            .css.textAlign(.right)
                        WHATWG.HTML.TableDataCell.Element { "$50.00" }
                            .css.textAlign(.right)
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Widget B" }
                        WHATWG.HTML.TableDataCell.Element { "25" }
                            .css.textAlign(.right)
                        WHATWG.HTML.TableDataCell.Element { "$3.50" }
                            .css.textAlign(.right)
                        WHATWG.HTML.TableDataCell.Element { "$87.50" }
                            .css.textAlign(.right)
                    }
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableDataCell.Element { "Service Fee" }
                        WHATWG.HTML.TableDataCell.Element { "—" }
                            .css.textAlign(.center)
                        WHATWG.HTML.TableDataCell.Element { "—" }
                            .css.textAlign(.center)
                        WHATWG.HTML.TableDataCell.Element { "$15.00" }
                            .css.textAlign(.right)
                    }
                }
                WHATWG.HTML.TableFoot.Element {
                    WHATWG.HTML.TableRow.Element {
                        WHATWG.HTML.TableHeader.Element(colspan: 3) { "Grand Total" }
                            .css.textAlign(.right)
                        WHATWG.HTML.TableDataCell.Element { "$152.50" }
                            .css.textAlign(.right)
                    }
                }
            }
        }
    }

    private struct DescriptionListDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.DescriptionList.Element {
                WHATWG.HTML.DescriptionTerm.Element { "HTML" }
                WHATWG.HTML.DescriptionDetails.Element { "HyperText Markup Language" }
                WHATWG.HTML.DescriptionTerm.Element { "CSS" }
                WHATWG.HTML.DescriptionDetails.Element { "Cascading Style Sheets" }
                WHATWG.HTML.DescriptionTerm.Element { "PDF" }
                WHATWG.HTML.DescriptionDetails.Element { "Portable Document Format" }
            }
        }
    }

    private struct SemanticDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.Article.Element {
                WHATWG.HTML.Header.Element {
                    WHATWG.HTML.H3.Element { "Article Title" }
                }
                WHATWG.HTML.Section.Element {
                    WHATWG.HTML.Paragraph.Element { "Main content of the article." }
                }
                WHATWG.HTML.Footer.Element {
                    WHATWG.HTML.Paragraph.Element { WHATWG.HTML.Small.Element { "Author: Test Suite" } }
                }
            }
        }
    }

    private struct FigureDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.Figure.Element {
                WHATWG.HTML.Paragraph.Element { "[Image placeholder]" }
                WHATWG.HTML.FigureCaption.Element { "Figure 1: Sample figure." }
            }
        }
    }

    private struct NestedListDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.UnorderedList.Element {
                WHATWG.HTML.ListItem.Element { "Item 1" }
                WHATWG.HTML.ListItem.Element {
                    "Item 2 with nested:"
                    WHATWG.HTML.UnorderedList.Element {
                        WHATWG.HTML.ListItem.Element { "Nested 2.1" }
                        WHATWG.HTML.ListItem.Element { "Nested 2.2" }
                    }
                }
                WHATWG.HTML.ListItem.Element { "Item 3" }
            }
        }
    }

    private struct NDADemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {

            WHATWG.HTML.ContentDivision.Element {
                WHATWG.HTML.H1.Element { "NON-DISCLOSURE AGREEMENT" }
                    .css.textAlign(.center)
            }
            .css.pageBreakBefore(.always)

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "THIS NON-DISCLOSURE AGREEMENT" }
                " (the \"Agreement\") is entered into as of "
                WHATWG.HTML.ContentSpan.Element { "[DATE]" }
                    .css.textDecoration(.underline)
                " by and between:"
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "DISCLOSING PARTY:" }
                WHATWG.HTML.BR.Element()
                "[Company Name], a [State] corporation, with its principal place of business at [Address] (\"Discloser\")"
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "RECEIVING PARTY:" }
                WHATWG.HTML.BR.Element()
                "[Recipient Name], an individual/entity located at [Address] (\"Recipient\")"
            }

            WHATWG.HTML.Paragraph.Element {
                "(Discloser and Recipient are collectively referred to as the \"Parties\")"
            }

            WHATWG.HTML.H2.Element { "RECITALS" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "WHEREAS" }
                ", the Discloser possesses certain confidential and proprietary information relating to [describe business/technology/project] (the \"Purpose\"); and"
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "WHEREAS" }
                ", the Recipient desires to receive certain Confidential Information for the Purpose; and"
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "NOW, THEREFORE" }
                ", in consideration of the mutual covenants and agreements set forth herein, and for other good and valuable consideration, the receipt and sufficiency of which are hereby acknowledged, the Parties agree as follows:"
            }

            WHATWG.HTML.H2.Element { "ARTICLE 1: DEFINITIONS" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "1.1 \"Confidential Information\"" }
                " means any and all information or data, whether oral, written, electronic, or visual, that is disclosed by the Discloser to the Recipient, including but not limited to:"
            }

            WHATWG.HTML.OrderedList.Element {
                WHATWG.HTML.ListItem.Element {
                    "Trade secrets, inventions, ideas, processes, formulas, source code, and software;"
                }
                WHATWG.HTML.ListItem.Element { "Business plans, financial information, and customer lists;" }
                WHATWG.HTML.ListItem.Element { "Technical data, know-how, and research findings;" }
                WHATWG.HTML.ListItem.Element {
                    "Any other information designated as \"Confidential\" at the time of disclosure."
                }
            }

            WHATWG.HTML.H2.Element { "ARTICLE 2: OBLIGATIONS OF RECIPIENT" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "2.1 Non-Disclosure." }
                " The Recipient agrees to hold and maintain the Confidential Information in strict confidence and shall not, without the prior written approval of the Discloser:"
            }

            WHATWG.HTML.OrderedList.Element {
                WHATWG.HTML.ListItem.Element { "Disclose any Confidential Information to any third parties;" }
                WHATWG.HTML.ListItem.Element { "Use the Confidential Information for any purpose other than the Purpose;" }
                WHATWG.HTML.ListItem.Element {
                    "Copy or reproduce the Confidential Information except as necessary for the Purpose."
                }
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "2.2 Standard of Care." }
                " The Recipient shall protect the Confidential Information using the same degree of care it uses to protect its own confidential information, but in no event less than reasonable care."
            }

            WHATWG.HTML.H2.Element { "ARTICLE 3: TERM AND TERMINATION" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "3.1 Term." }
                " This Agreement shall remain in effect for a period of "
                WHATWG.HTML.ContentSpan.Element { "[NUMBER]" }
                    .css.textDecoration(.underline)
                " years from the Effective Date, unless earlier terminated in accordance with this Agreement."
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "3.2 Survival." }
                " The confidentiality obligations under this Agreement shall survive termination and continue for a period of "
                WHATWG.HTML.ContentSpan.Element { "[NUMBER]" }
                    .css.textDecoration(.underline)
                " years following termination."
            }

            WHATWG.HTML.H2.Element { "ARTICLE 4: GENERAL PROVISIONS" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "4.1 Governing Law." }
                " This Agreement shall be governed by and construed in accordance with the laws of the State of "
                WHATWG.HTML.ContentSpan.Element { "[STATE]" }
                    .css.textDecoration(.underline)
                ", without regard to its conflict of laws principles."
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "4.2 Entire Agreement." }
                " This Agreement constitutes the entire agreement between the Parties with respect to the subject matter hereof and supersedes all prior negotiations, representations, or agreements relating thereto."
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "4.3 Amendments." }
                " This Agreement may not be amended or modified except by a written instrument signed by both Parties."
            }

            WHATWG.HTML.H2.Element { "SIGNATURES" }
                .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "IN WITNESS WHEREOF" }
                ", the Parties have executed this Non-Disclosure Agreement as of the date first written above."
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "DISCLOSER:" }
            }
            .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.BR.Element()
                "________________________________"
                WHATWG.HTML.BR.Element()
                "Name: [Authorized Representative]"
                WHATWG.HTML.BR.Element()
                "Title: [Title]"
                WHATWG.HTML.BR.Element()
                "Date: _______________"
            }

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.StrongImportance.Element { "RECIPIENT:" }
            }
            .css.pageBreakAfter(.avoid)

            WHATWG.HTML.Paragraph.Element {
                WHATWG.HTML.BR.Element()
                "________________________________"
                WHATWG.HTML.BR.Element()
                "Name: [Recipient Name]"
                WHATWG.HTML.BR.Element()
                "Title: [Title]"
                WHATWG.HTML.BR.Element()
                "Date: _______________"
            }
        }
    }

    private struct InlineStyleDemo: WHATWG.HTML.View {
        var body: some WHATWG.HTML.View {
            WHATWG.HTML.H2.Element { "10. CSS Styling" }
            WHATWG.HTML.Paragraph.Element {
                "Color: "
                WHATWG.HTML.ContentSpan.Element { "red" }
                    .css.color(.red)
                ", "
                WHATWG.HTML.ContentSpan.Element { "blue" }
                    .css.color(.blue)
                ", "
                WHATWG.HTML.ContentSpan.Element { "green" }
                    .css.color(.green)
                "."
            }
            WHATWG.HTML.Paragraph.Element {
                "Background: "
                WHATWG.HTML.ContentSpan.Element { " highlighted " }
                    .css.backgroundColor(.yellow)
                " text."
            }
            WHATWG.HTML.Paragraph.Element {
                "Font weight: "
                WHATWG.HTML.ContentSpan.Element { "bold" }
                    .css.fontWeight(.bold)
                ", "
                WHATWG.HTML.ContentSpan.Element { "normal" }
                    .css.fontWeight(.normal)
                "."
            }
            WHATWG.HTML.Paragraph.Element {
                "Font style: "
                WHATWG.HTML.ContentSpan.Element { "italic" }
                    .css.fontStyle(.italic)
                ", "
                WHATWG.HTML.ContentSpan.Element { "normal" }
                    .css.fontStyle(.normal)
                "."
            }
            WHATWG.HTML.Paragraph.Element {
                "Font size: "
                WHATWG.HTML.ContentSpan.Element { "small" }
                    .css.fontSize(.absoluteSize(.small))
                ", "
                WHATWG.HTML.ContentSpan.Element { "large" }
                    .css.fontSize(.absoluteSize(.large))
                ", "
                WHATWG.HTML.ContentSpan.Element { "x-large" }
                    .css.fontSize(.absoluteSize(.xLarge))
                "."
            }
            WHATWG.HTML.ContentDivision.Element {
                WHATWG.HTML.Paragraph.Element { "Content in a div." }
            }
        }
    }
#endif
