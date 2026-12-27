#if HTML
    import HTML
    import HTML_CSS
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Text
    import PDF_HTML_Render
    import PDF_Render
    import Testing

    private func text(_ page: ISO.`32000`.`2`.Page) -> String {
        String(decoding: page.contents.flatMap { $0.data }, as: UTF8.self)
    }

    private struct Two: HTML.View {
        var body: some HTML.View {
            WHATWG.HTML.H1.Element { "FIRST" }.css.breakAfter(.page)
            WHATWG.HTML.H2.Element { "SECOND" }
        }
    }

    @Suite
    struct `PDF.HTML.Render Tests` {

        @Test
        func `content that draws nothing has no pages`() throws {
            #expect(try PDF.HTML.Render.pages { HTML.Empty() }.isEmpty)
            #expect(try PDF.HTML.Render.render { HTML.Empty() }.pages.isEmpty)
        }

        @Test
        func `each page has its header above and its footer below the content`() throws {
            var configuration = PDF.HTML.Render.Configuration()
            configuration.title = "TITLE"
            configuration.header.height = .init(20)
            configuration.footer.height = .init(30)

            let pages = try PDF.HTML.Render.pages(configuration: configuration) {
                Two()
            } header: { info in
                WHATWG.HTML.Code.Element { "\(info.title ?? "") \(info.section ?? "")" }
            } footer: { info in
                "\(info.number) of \(info.count)"
            }

            #expect(pages.count == 2)
            for (page, (title, size, y, footer)) in zip(pages, [("FIRST", "24", "749.82", "1"), ("SECOND", "18", "754.82", "2")]) {
                let lines = text(page).split(separator: "\n")
                #expect(lines.filter { $0.hasSuffix(" Tj") }.map { $0.dropLast(3) } == ["(TITLE)", "(\(title))", "(\(title))", "(\(footer))", "(of)", "(2)"])
                #expect(lines.filter { $0.hasSuffix(" Tf") } == ["/F9 10.8 Tf", "/F6 \(size) Tf", "/F5 12 Tf"])
                #expect(lines.filter { $0.hasPrefix("36 ") } == ["36 795.89 Td", "36 \(y) Td", "36 56 Td"])
                #expect(page.resources.fonts.count == 3)
            }
        }

        @Test
        func `headings and named elements keep their page and place`() throws {
            let result = try PDF.HTML.Render.render {
                WHATWG.HTML.Paragraph.Element { "x" }.css.breakAfter(.page)
                WHATWG.HTML.H2.Element { "SECOND" }.id("here")
            }
            #expect(result.pages.count == 2)
            #expect(result.headings.map(\.text) == ["SECOND"])
            #expect(result.headings.map(\.level) == [2])
            #expect(result.headings.map(\.page) == [2])
            #expect(result.headings.map(\.y) == [50.94])
            #expect(result.destinations.mapValues(\.page) == ["here": 2])
            #expect(result.destinations.mapValues(\.y) == ["here": 36])
        }

        @Test
        func `a document keeps its outline and viewer settings`() throws {
            let plain = try ISO.`32000`.`2`.Document { Two() }
            #expect(plain.outline == nil)
            #expect(plain.viewer == nil)

            var configuration = PDF.HTML.Render.Configuration(outline: .init())
            configuration.viewer.fitWindow = true
            let document = try ISO.`32000`.`2`.Document(configuration: configuration) { Two() }
            #expect(document.viewer == configuration.viewer)
            #expect(document.pages.count == 2)

            let first = try #require(document.outline?.items.first)
            #expect(first.title == "FIRST")
            let paper = configuration.paper.ury
            let headings = try PDF.HTML.Render.render { Two() }.headings
            #expect(headings.map(\.page) == [1, 2])
            #expect(
                [first.target] + first.children.map(\.target)
                    == headings.map { .destination(.xyz(page: $0.page - 1, left: nil, top: paper - ($0.y - .zero), zoom: nil)) }
            )
            #expect(headings.allSatisfy { $0.y < 60 })

            #expect(try ISO.`32000`.`2`.Document(configuration: configuration) { "x" }.outline == nil)
        }

        @Test
        func `each level of heading is kept with its level`() throws {
            let headings = try PDF.HTML.Render.render {
                WHATWG.HTML.H1.Element { "a" }
                WHATWG.HTML.H2.Element { "b" }
                WHATWG.HTML.H3.Element { "c" }
                WHATWG.HTML.H4.Element { "d" }
                WHATWG.HTML.H5.Element { "e" }
                WHATWG.HTML.H6.Element { "f" }
            }
            .headings
            #expect(headings.map(\.level) == [1, 2, 3, 4, 5, 6])
            #expect(headings.map(\.text) == ["a", "b", "c", "d", "e", "f"])
        }

        @Test
        func `text that no font can draw is refused in the header and the footer too`() {
            #expect(throws: PDF.Render.Text.Error.unencodable(["中"])) {
                try PDF.HTML.Render.pages {
                    "x"
                } header: { _ in
                    "中"
                }
            }
            #expect(throws: PDF.Render.Text.Error.unencodable(["中"])) {
                try PDF.HTML.Render.pages {
                    "x"
                } footer: { _ in
                    "中"
                }
            }
        }
    }
#endif
