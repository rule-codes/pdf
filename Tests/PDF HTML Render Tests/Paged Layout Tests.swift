#if HTML
    import Geometry
    import HTML
    import HTML_CSS
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Terms_and_definitions
    import PDF_HTML_Render
    import PDF_Render
    import Renderer
    import Renderer_Document
    import Testing

    enum `Paged Layout Tests` {}

    extension `Paged Layout Tests` {

        static var small: PDF.HTML.Render.Configuration {
            var configuration = PDF.HTML.Render.Configuration()
            configuration.paper = .init(x: .quantized(0), y: .quantized(0), width: .quantized(300), height: .quantized(100))
            configuration.margins = .init(all: 0)
            return configuration
        }

        static func drawings<V: HTML.View>(
            _ configuration: PDF.HTML.Render.Configuration = .init(),
            @HTML.Builder _ content: () -> V
        ) throws -> [Drawing] {
            try PDF.HTML.Render.pages(configuration: configuration, content: content).map(Drawing.init)
        }
    }

    extension `Paged Layout Tests` {
        @Suite
        struct `Box Model` {

            @Test
            func `a style of its own does not repeat the margin around it`() throws {
                let plain = try drawings {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.ContentDivision.Element { WHATWG.HTML.ThematicBreak.Element() }
                        WHATWG.HTML.ContentDivision.Element { "AFTER" }
                    }
                    .css.margin(.px(4))
                    WHATWG.HTML.ContentDivision.Element { "LAST" }
                }
                let styled = try drawings {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.ContentDivision.Element { WHATWG.HTML.ThematicBreak.Element() }
                            .css.borderCollapse(.collapse)
                        WHATWG.HTML.ContentDivision.Element { "AFTER" }
                            .css.borderCollapse(.collapse)
                    }
                    .css.margin(.px(4))
                    WHATWG.HTML.ContentDivision.Element { "LAST" }
                }

                #expect(!plain[0].lines.isEmpty)
                #expect(styled[0].lines == plain[0].lines)
                #expect(styled[0].texts == plain[0].texts)
            }

            @Test
            func `a style of its own does not repeat the padding around it`() throws {
                let plain = try drawings {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.ContentDivision.Element { "INNER" }
                    }
                    .css.padding(.px(8))
                    WHATWG.HTML.ContentDivision.Element { "LAST" }
                }
                let styled = try drawings {
                    WHATWG.HTML.ContentDivision.Element {
                        WHATWG.HTML.ContentDivision.Element { "INNER" }
                            .css.borderCollapse(.collapse)
                    }
                    .css.padding(.px(8))
                    WHATWG.HTML.ContentDivision.Element { "LAST" }
                }

                #expect(styled[0].texts == plain[0].texts)
            }

            @Test
            func `a margin counts once beside another style of the same element`() throws {
                let plain = try drawings {
                    WHATWG.HTML.ContentDivision.Element { "TEXT" }
                        .css.marginLeft(.px(8))
                }
                let styled = try drawings {
                    WHATWG.HTML.ContentDivision.Element { "TEXT" }
                        .css.marginLeft(.px(8))
                        .css.borderCollapse(.collapse)
                }

                #expect(styled[0].texts == plain[0].texts)
            }
        }
    }

    extension `Paged Layout Tests` {
        @Suite
        struct `Links` {

            @Test
            func `a link to a place counts its height from the bottom of the page`() throws {
                let pages = try PDF.HTML.Render.pages {
                    WHATWG.HTML.Paragraph.Element {
                        WHATWG.HTML.Anchor.Element(href: "#target") { "Jump" }
                    }
                    WHATWG.HTML.Paragraph.Element { "Target" }
                        .attribute("id", "target")
                }
                let tops = pages.flatMap(\.annotations).compactMap { annotation -> Double? in
                    guard case .link(let link) = annotation.content,
                        case .destination(let destination) = link.target,
                        case .xyz(_, _, let top, _) = destination
                    else { return nil }
                    return top?.underlying
                }

                #expect(tops.count == 1)
                #expect(tops.allSatisfy { $0 > 700 && $0 < 842 })
            }
        }
    }

    extension `Paged Layout Tests` {
        @Suite
        struct `Table Widths` {

            @Test(arguments: [Double.infinity, -.infinity, .nan, .greatestFiniteMagnitude])
            func `a cell with a percentage that no page holds is drawn`(percent: Double) throws {
                let pages = try drawings {
                    WHATWG.HTML.Table.Element {
                        WHATWG.HTML.TableRow.Element {
                            WHATWG.HTML.TableDataCell.Element { "A" }
                                .inline(style: W3C.CSS.Width.lengthPercentage(.percentage(.literal(percent))))
                            WHATWG.HTML.TableDataCell.Element { "B" }
                        }
                    }
                }

                #expect(pages[0].texts["A"] != nil)
                #expect(pages[0].texts["B"] != nil)
            }
        }
    }

    extension `Paged Layout Tests` {
        @Suite
        struct `Kept Blocks` {

            static func lines(_ names: [String]) -> some HTML.View {
                WHATWG.HTML.ContentDivision.Element {
                    HTML.ForEach(names, id: \.self) { name in
                        WHATWG.HTML.ContentDivision.Element { "\(name)" }
                    }
                }
            }

            static let filler = (1...5).map { "FILL\($0)" }
            static let block = (1...4).map { "KEPT\($0)" }

            @Test
            func `break-inside avoid moves a block whole to the next page`() throws {
                let pages = try drawings(small) {
                    Self.lines(Self.filler)
                    WHATWG.HTML.ContentDivision.Element { Self.lines(Self.block) }
                        .css.breakInside(.avoid)
                    WHATWG.HTML.ContentDivision.Element { "NEXT" }
                }

                #expect(pages.count == 2)
                #expect(Set(pages[0].texts.keys) == Set(Self.filler))
                #expect(Set(pages[1].texts.keys) == Set(Self.block + ["NEXT"]))
            }

            @Test
            func `page-break-inside avoid moves a block whole to the next page`() throws {
                let pages = try drawings(small) {
                    Self.lines(Self.filler)
                    WHATWG.HTML.ContentDivision.Element { Self.lines(Self.block) }
                        .css.pageBreakInside(.avoid)
                }

                #expect(pages.count == 2)
                #expect(Set(pages[1].texts.keys) == Set(Self.block))
            }

            @Test
            func `a block that fits stays where it is`() throws {
                let pages = try drawings(small) {
                    WHATWG.HTML.ContentDivision.Element { Self.lines(Self.block) }
                        .css.breakInside(.avoid)
                }

                #expect(pages.count == 1)
            }

            @Test
            func `a block higher than a page starts where it stands`() throws {
                let tall = (1...10).map { "TALL\($0)" }
                let pages = try drawings(small) {
                    Self.lines(["FILL1", "FILL2"])
                    WHATWG.HTML.ContentDivision.Element { Self.lines(tall) }
                        .css.breakInside(.avoid)
                }

                #expect(pages.count == 2)
                #expect(pages[0].texts["TALL1"] != nil)
                #expect(pages[1].texts["TALL10"] != nil)
            }

            @Test
            func `a heading moves with the kept block after it`() throws {
                var configuration = small
                configuration.paper = .init(x: .quantized(0), y: .quantized(0), width: .quantized(300), height: .quantized(130))
                let pages = try drawings(configuration) {
                    Self.lines(["FILL1", "FILL2"])
                    WHATWG.HTML.H4.Element { "HEADING" }
                    WHATWG.HTML.ContentDivision.Element { Self.lines(Self.block + ["KEPT5"]) }
                        .css.breakInside(.avoid)
                }

                #expect(pages.count == 2)
                #expect(pages[1].texts["HEADING"] != nil)
                #expect(pages[1].texts["KEPT1"] != nil)
            }

            @Test
            func `content that moves to the next page keeps its inline styles`() throws {
                let pages = try drawings(small) {
                    Self.lines(["FILL1", "FILL2", "FILL3"])
                    WHATWG.HTML.H4.Element { "HEADING" }
                    WHATWG.HTML.ContentDivision.Element { "INDENTED" }
                        .css.marginLeft(.px(40))
                    WHATWG.HTML.ContentDivision.Element { "PLAIN" }
                }

                #expect(pages.count == 2)
                let indented = try #require(pages[1].texts["INDENTED"])
                let heading = try #require(pages[1].texts["HEADING"])
                #expect(indented.x > heading.x + 20)
            }

            @Test
            func `break-after avoid keeps a block with the block after it`() throws {
                let pages = try drawings(small) {
                    Self.lines(["FILL1", "FILL2", "FILL3"])
                    WHATWG.HTML.ContentDivision.Element { "LEAD" }
                        .css.breakAfter(.avoid)
                    WHATWG.HTML.ContentDivision.Element {
                        "ONE"
                        WHATWG.HTML.BR.Element()
                        "TWO"
                        WHATWG.HTML.BR.Element()
                        "THREE"
                    }
                }

                #expect(pages.count == 2)
                #expect(pages[1].texts["LEAD"] != nil)
                #expect(pages[1].texts["ONE"] != nil)
            }
        }
    }

    extension `Paged Layout Tests` {
        @Suite
        struct `White Space` {

            private static func lines(of page: Drawing) -> [[String]] {
                Swift.Dictionary(grouping: page.texts, by: \.value.y)
                    .sorted { $0.key > $1.key }
                    .map { $0.value.sorted { $0.value.x < $1.value.x }.map(\.key) }
            }

            @Test(arguments: [W3C.CSS.WhiteSpace.normal, .nowrap])
            func `a line break in the source is a space`(whiteSpace: W3C.CSS.WhiteSpace) throws {
                let pages = try drawings {
                    WHATWG.HTML.Paragraph.Element { "ONE  TWO\nSIX" }
                        .inline(style: whiteSpace)
                }

                #expect(Self.lines(of: pages[0]) == [["ONE", "TWO", "SIX"]])
            }

            @Test
            func `a line break in the source is a space without a style`() throws {
                let pages = try drawings {
                    WHATWG.HTML.Paragraph.Element { "ONE  TWO\nSIX" }
                }

                #expect(Self.lines(of: pages[0]) == [["ONE", "TWO", "SIX"]])
            }

            @Test(arguments: [W3C.CSS.WhiteSpace.pre, .preWrap, .preLine])
            func `a line break in the source stays where white space says so`(whiteSpace: W3C.CSS.WhiteSpace) throws {
                let pages = try drawings {
                    WHATWG.HTML.Paragraph.Element { "ONE\nSIX" }
                        .inline(style: whiteSpace)
                    WHATWG.HTML.Paragraph.Element { "TWO\nTEN" }
                }

                #expect(Self.lines(of: pages[0]) == [["ONE"], ["SIX"], ["TWO", "TEN"]])
            }
        }
    }
#endif
