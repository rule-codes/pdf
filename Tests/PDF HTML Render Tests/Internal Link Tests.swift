#if HTML
    import WHATWG_HTML_Render
    import ISO
    import ISO_32000
    import ISO_32000_12_Interactive_features
    import PDF_Render
    import Testing

    @testable import PDF_HTML_Render

    enum `Internal Link Tests` {}

    extension `Internal Link Tests` {
        @Suite
        struct `Fragment Links` {

            @Test
            func `render resolves a fragment link to a destination, not a URI`() throws {
                let result = try PDF.HTML.Render.render {
                    WHATWG.HTML.Paragraph.Element {
                        WHATWG.HTML.Anchor.Element(href: "#target") { "Jump" }
                    }
                    WHATWG.HTML.Paragraph.Element { "Target" }
                        .attribute("id", "target")
                }

                let links = Self.links(in: result.pages)
                #expect(links.count == 1)
                #expect(links.allSatisfy(Self.isDestination))
            }

            @Test
            func `pages resolves a fragment link to a destination, not a URI`() throws {
                let pages = try PDF.HTML.Render.pages {
                    WHATWG.HTML.Paragraph.Element {
                        WHATWG.HTML.Anchor.Element(href: "#target") { "Jump" }
                    }
                    WHATWG.HTML.Paragraph.Element { "Target" }
                        .attribute("id", "target")
                }

                let links = Self.links(in: pages)
                #expect(links.count == 1)
                #expect(links.allSatisfy(Self.isDestination))
            }

            @Test
            func `an external link stays a URI`() throws {
                let result = try PDF.HTML.Render.render {
                    WHATWG.HTML.Paragraph.Element {
                        WHATWG.HTML.Anchor.Element(href: "https://example.com") { "Example" }
                    }
                }

                let links = Self.links(in: result.pages)
                #expect(links.count == 1)
                #expect(!links.contains(where: Self.isDestination))
            }

            private static func links(in pages: [ISO.`32000`.Page]) -> [ISO.`32000`.Annotation.Link] {
                pages.flatMap(\.annotations).compactMap { annotation in
                    guard case .link(let link) = annotation.content else { return nil }
                    return link
                }
            }

            private static func isDestination(_ link: ISO.`32000`.Annotation.Link) -> Bool {
                guard case .destination = link.target else { return false }
                return true
            }
        }
    }
#endif
