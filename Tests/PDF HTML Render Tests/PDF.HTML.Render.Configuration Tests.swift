#if HTML
    import HTML
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Syntax
    import ISO_32000_2_Text
    @testable import PDF_HTML_Render
    import PDF_Render
    import Testing

    private func font(ascender: Int, descender: Int, leading: Int) throws -> ISO.`32000`.`2`.Font {
        ISO.`32000`.`2`.Font(
            baseFontName: try .init("Sample"),
            resourceName: try .init("F99"),
            metrics: .init(
                widths: [:],
                defaultWidth: 500,
                ascender: ascender,
                descender: descender,
                capHeight: 700,
                xHeight: 500,
                leading: leading
            ),
            pitch: .varied,
            weight: .regular,
            style: .normal,
            family: .custom
        )
    }

    private func distance(_ font: ISO.`32000`.`2`.Font, _ leading: W3C.CSS.LineHeight) throws -> Double? {
        try PDF.HTML.Render.pages(configuration: .init(text: .init(font: font, leading: leading))) {
            "A"
            WHATWG.HTML.BR.Element()
            "B"
        }
        .flatMap { page in
            String(decoding: page.contents.flatMap { $0.data }, as: UTF8.self).split(separator: "\n")
        }
        .last { $0.hasSuffix(" Td") }
        .flatMap { $0.split(separator: " ").dropFirst().first }
        .flatMap { Double($0) }
    }

    @Suite
    struct `PDF.HTML.Render.Configuration Tests` {

        @Test
        func `normal leading is the font's own with at least a fifth where the font states no gap`() throws {
            #expect(try distance(.times, .normal) == -14.4)
            #expect(try distance(font(ascender: 1000, descender: -500, leading: 0), .normal) == -18)
            #expect(try distance(font(ascender: 800, descender: -200, leading: 100), .normal) == -13.2)
        }

        @Test
        func `leading reads each way a line height is written`() throws {
            let font = try font(ascender: 900, descender: -300, leading: 200)
            let heights: [(W3C.CSS.LineHeight, Double)] = [
                (.multiple(2), -24),
                (.lengthPercentage(.percentage(150)), -18),
                (.lengthPercentage(.px(30)), -22.5),
                (.lengthPercentage(.calculation(.substitution("--a"))), -16.8),
                (.lengthPercentage(.percentage(.calculation(.substitution("--a")))), -16.8),
                (.global(.inherit), -16.8),
                (.multiple(.nan), 0),
            ]
            for (value, expected) in heights {
                #expect(try distance(font, value) == expected, "\(value)")
            }
        }

        @Test
        func `text of size zero has lines without height`() throws {
            let configuration = PDF.HTML.Render.Configuration(text: .init(size: 0, leading: .lengthPercentage(.px(30))))
            #expect(try PDF.HTML.Render.pages(configuration: configuration) { "A" }.count == 1)
        }

        @Test
        func `a level or tag that is no heading has the size and margin of text`() {
            let configuration = PDF.HTML.Render.Configuration()
            #expect(configuration.headingSize(level: 7) == 12)
            #expect(configuration.headingMarginEm(for: "p").value == 1)
            #expect(HTML.Tag.Element<Never>.listType(for: "p") == nil)
        }
    }
#endif
