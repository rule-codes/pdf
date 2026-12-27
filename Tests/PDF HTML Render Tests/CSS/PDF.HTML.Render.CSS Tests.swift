#if HTML
    import HTML
    import HTML_CSS
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text
    import PDF_HTML_Render
    import PDF_Render
    import Testing

    private func stream(_ view: some HTML.View) throws -> String {
        try PDF.HTML.Render.pages { view }
            .map { String(decoding: $0.contents.flatMap { $0.data }, as: UTF8.self) }
            .joined(separator: "\n")
    }

    private struct Inset: Equatable, CustomStringConvertible {
        var top: Double
        var right: Double
        var bottom: Double
        var left: Double

        init(_ top: Double, _ right: Double, _ bottom: Double, _ left: Double) {
            (self.top, self.right, self.bottom, self.left) = (top, right, bottom, left)
        }

        var description: String { "\(top) \(right) \(bottom) \(left)" }
    }

    private func hundredths(_ value: Double) -> Double { (value * 100).rounded() / 100 }

    private func lines(_ content: String, _ operation: String) -> [[Double]] {
        content.split(separator: "\n").filter { $0.hasSuffix(" \(operation)") }
            .map { $0.split(separator: " ").dropLast().compactMap { Double($0) } }
    }

    private struct Boxed<First: W3C.CSS.Property, Second: W3C.CSS.Property>: HTML.View {
        let first: First
        let second: Second

        var body: some HTML.View {
            WHATWG.HTML.ContentDivision.Element {
                WHATWG.HTML.ContentDivision.Element { WHATWG.HTML.ThematicBreak.Element() }
                    .css.inlineStyle(first).inlineStyle(second)
            }
            .css.fontSize(.lengthPercentage(.length(.pt(20))))
            WHATWG.HTML.ThematicBreak.Element()
        }
    }

    private func inset(
        _ first: some W3C.CSS.Property,
        _ second: some W3C.CSS.Property = W3C.CSS.BorderCollapse.collapse
    ) throws -> Inset {
        func edges(_ view: some HTML.View) throws -> (left: Double, top: Double, right: Double, next: Double) {
            let content = try stream(view)
            let starts = lines(content, "m")
            let ends = lines(content, "l")
            return (starts[0][0], starts[0][1], ends[0][0], starts[1][1])
        }
        let plain = try edges(Boxed(first: W3C.CSS.BorderCollapse.collapse, second: W3C.CSS.BorderCollapse.collapse))
        let styled = try edges(Boxed(first: first, second: second))
        return Inset(
            hundredths(plain.top - styled.top),
            hundredths(plain.right - styled.right),
            hundredths((styled.top - styled.next) - (plain.top - plain.next)),
            hundredths(styled.left - plain.left)
        )
    }

    private func size(_ value: W3C.CSS.FontSize) throws -> String? {
        try stream(
            WHATWG.HTML.ContentDivision.Element {
                WHATWG.HTML.ContentDivision.Element { "TEXT" }.css.inlineStyle(value)
            }
            .css.fontSize(.lengthPercentage(.length(.pt(20))))
        )
        .split(separator: "\n").first { $0.hasSuffix(" Tf") }
        .flatMap { $0.split(separator: " ").dropFirst().first }.map(String.init)
    }

    private func authored(_ css: String) throws -> String {
        try stream(
            HTML.Document {
                WHATWG.HTML.Paragraph.Element {
                    "ONE"
                    WHATWG.HTML.BR.Element()
                    "TWO"
                }
            } head: {
                WHATWG.HTML.Style.Element { HTML.Text(css) }
            }
        )
    }

    private func authoredSize(_ value: String) throws -> String? {
        try authored("p { font-size: \(value) }")
            .split(separator: "\n").first { $0.hasSuffix(" Tf") }
            .flatMap { $0.split(separator: " ").dropFirst().first }.map(String.init)
    }

    @Suite
    struct `PDF.HTML.Render.CSS Tests` {

        @Test
        func `each unit of length has its size in points`() throws {
            let sizes: [(W3C.CSS.Length.Unit, Double)] = [
                (.pt, 2), (.px, 1.5), (.pc, 24), (.in, 144), (.cm, 56.69), (.mm, 5.67), (.q, 1.42),
                (.em, 40), (.ic, 40), (.ex, 20), (.ch, 20), (.cap, 28), (.lh, 48),
                (.rem, 24), (.rlh, 28.8),
                (.vw, 20), (.vh, 20), (.vmin, 20), (.vmax, 20),
                (.dvw, 20), (.dvh, 20), (.svw, 20), (.svh, 20), (.lvw, 20), (.lvh, 20),
            ]
            for (unit, points) in sizes {
                #expect(try inset(W3C.CSS.PaddingTop.lengthPercentage(.length(.length(2, unit)))) == Inset(points, 0, 0, 0), "\(unit)")
            }
        }

        @Test
        func `a length with no number is one em`() throws {
            let values: [W3C.CSS.LengthPercentage] = [
                .length(.auto), .length(.global(.inherit)), .length(.calculation(.substitution("--a"))),
                .calculation(.substitution("--a")), .percentage(.calculation(.substitution("--a"))),
            ]
            for value in values {
                #expect(try inset(W3C.CSS.PaddingLeft.lengthPercentage(value)) == Inset(0, 0, 0, 20), "\(value)")
            }
        }

        @Test
        func `margins move the edges of the content`() throws {
            #expect(try inset(W3C.CSS.MarginTop.lengthPercentage(.px(4))) == Inset(3, 0, 0, 0))
            #expect(try inset(W3C.CSS.MarginRight.lengthPercentage(.px(4))) == Inset(0, 3, 0, 0))
            #expect(try inset(W3C.CSS.MarginBottom.lengthPercentage(.px(4))) == Inset(0, 0, 3, 0))
            #expect(try inset(W3C.CSS.MarginLeft.lengthPercentage(.px(4))) == Inset(0, 0, 0, 3))
            #expect(try inset(W3C.CSS.Margin.all(.px(4))) == Inset(3, 3, 3, 3))
            #expect(try inset(W3C.CSS.Margin.verticalHorizontal(.px(4), .px(8))) == Inset(3, 6, 3, 6))
            #expect(
                try inset(
                    W3C.CSS.Margin.topHorizontalBottom(.lengthPercentage(.px(4)), .px(8), .lengthPercentage(.px(12)))
                ) == Inset(3, 6, 9, 6)
            )
            #expect(
                try inset(
                    W3C.CSS.Margin.sides(
                        .lengthPercentage(.px(4)),
                        .lengthPercentage(.px(8)),
                        .lengthPercentage(.px(12)),
                        .lengthPercentage(.px(16))
                    )
                ) == Inset(3, 6, 9, 12)
            )
            #expect(try inset(W3C.CSS.Margin.global(.inherit)) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.MarginTop.global(.inherit)) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.MarginRight.global(.inherit)) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.MarginBottom.global(.inherit)) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.MarginLeft.global(.inherit)) == Inset(0, 0, 0, 0))
        }

        @Test
        func `padding moves the edges of the content`() throws {
            #expect(try inset(W3C.CSS.PaddingTop.lengthPercentage(.px(4))) == Inset(3, 0, 0, 0))
            #expect(try inset(W3C.CSS.PaddingRight.lengthPercentage(.px(4))) == Inset(0, 3, 0, 0))
            #expect(try inset(W3C.CSS.PaddingBottom.lengthPercentage(.px(4))) == Inset(0, 0, 3, 0))
            #expect(try inset(W3C.CSS.PaddingLeft.lengthPercentage(.px(4))) == Inset(0, 0, 0, 3))
            #expect(try inset(W3C.CSS.Padding.all(.px(4))) == Inset(3, 3, 3, 3))
            #expect(try inset(W3C.CSS.Padding.verticalHorizontal(.px(4), .px(8))) == Inset(3, 6, 3, 6))
            #expect(try inset(W3C.CSS.Padding.topHorizontalBottom(.px(4), .px(8), .px(12))) == Inset(3, 6, 9, 6))
            #expect(try inset(W3C.CSS.Padding.sides(.px(4), .px(8), .px(12), .px(16))) == Inset(3, 6, 9, 12))
            #expect(
                try inset(W3C.CSS.Padding.named(.init(top: .px(4), right: .px(8), bottom: .px(12), left: .px(16))))
                    == Inset(3, 6, 9, 12)
            )
            #expect(try inset(W3C.CSS.Padding.global(.inherit)) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.PaddingTop.global(.inherit)) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.PaddingRight.global(.inherit)) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.PaddingBottom.global(.inherit)) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.PaddingLeft.global(.inherit)) == Inset(0, 0, 0, 0))
        }

        @Test
        func `a width sets the right edge and auto keeps it`() throws {
            #expect(try inset(W3C.CSS.Width.lengthPercentage(.percentage(75))) == Inset(0, 130.82, 0, 0))
            #expect(try inset(W3C.CSS.Width.lengthPercentage(.length(.pt(500)))) == Inset(0, 23.28, 0, 0))
            #expect(try inset(W3C.CSS.Width.auto) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.Width.maxContent) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.Width.global(.inherit)) == Inset(0, 0, 0, 0))
            #expect(try inset(W3C.CSS.Height.lengthPercentage(.px(100))) == Inset(0, 0, 0, 0))
        }

        @Test
        func `an auto margin takes the place of the margin around it`() throws {
            let outer = W3C.CSS.Margin.all(.px(4))
            #expect(try inset(W3C.CSS.Margin.auto, outer) == Inset(3, 3, 3, 3))
            #expect(try inset(W3C.CSS.MarginTop.auto, W3C.CSS.MarginTop.lengthPercentage(.px(4))) == Inset(3, 0, 0, 0))
            #expect(try inset(W3C.CSS.MarginRight.auto, W3C.CSS.MarginRight.lengthPercentage(.px(4))) == Inset(0, 3, 0, 0))
            #expect(try inset(W3C.CSS.MarginBottom.auto, W3C.CSS.MarginBottom.lengthPercentage(.px(4))) == Inset(0, 0, 3, 0))
            #expect(try inset(W3C.CSS.MarginLeft.auto, W3C.CSS.MarginLeft.lengthPercentage(.px(4))) == Inset(0, 0, 0, 3))
        }

        @Test
        func `each font size has its size in points`() throws {
            let sizes: [(W3C.CSS.FontSize, String)] = [
                (.xxSmall, "7.2"), (.xSmall, "9"), (.small, "10.68"), (.medium, "12"),
                (.large, "14.4"), (.xLarge, "18"), (.xxLarge, "24"), (.xxxLarge, "36"),
                (.smaller, "16.66667"), (.larger, "24"),
                (.lengthPercentage(.percentage(50)), "10"), (.math, "20"), (.global(.inherit), "20"),
            ]
            for (value, points) in sizes {
                #expect(try size(value) == points, "\(value)")
            }
        }

        @Test
        func `an author font size reads keywords percentages and lengths`() throws {
            let sizes = [
                "xx-small": "7.2", "x-small": "9", "small": "10.68", "medium": "12", "large": "14.4",
                "x-large": "18", "xx-large": "24", "xxx-large": "36", "smaller": "10", "larger": "14.4",
                "50%": "6", "20pt": "20", "+20PT": "20", "2.5em": "30", ".5em": "6",
            ]
            for (value, points) in sizes {
                #expect(try authoredSize(value) == points, "\(value)")
            }
            #expect(try authored("p { font-size: 20pt } p { font-size: medium }").contains(" 12 Tf"))
            for value in ["", "20", "pt", "20 pt", "1-2pt", "20qq", "%", "nan%", "infinity%", "0x10pt"] {
                #expect(try authoredSize(value) == "12", "\(value)")
            }
        }

        @Test
        func `a length past what a page can hold is drawn at the largest one`() throws {
            let digits = String(repeating: "9", count: 400)
            #expect(try authoredSize("\(digits)pt") == "1000000000")
            #expect(try authoredSize("\(digits)em") == "1000000000")
            #expect(try authoredSize("\(digits)%") == "1000000000")
            #expect(try size(.lengthPercentage(.length(.length(.nan, .pt)))) == "0")
            #expect(try !stream(Boxed(first: W3C.CSS.Width.lengthPercentage(.percentage(.literal(.infinity))), second: W3C.CSS.Margin.all(.px(-.infinity)))).isEmpty)
        }

        private func drawn(_ style: some W3C.CSS.Property) throws -> String {
            try stream(WHATWG.HTML.ContentDivision.Element { "A" }.css.inlineStyle(style))
                .split(separator: "\n").dropFirst().joined(separator: " ")
        }

        private let plain = "BT 0 g /F5 12 Tf 36 795.89 Td (A) Tj EMC ET"

        @Test
        func `a color fills the text and a background fills behind it`() throws {
            #expect(try drawn(W3C.CSS.Color.Property.color(.named(.lime))) == "BT 0 1 0 rg /F5 12 Tf 36 795.89 Td (A) Tj EMC ET")
            #expect(try drawn(W3C.CSS.Color.Property.global(.inherit)) == plain)
            #expect(
                try drawn(W3C.CSS.BackgroundColor.color(W3C.CSS.Color.named(.lime)))
                    == "0 1 0 rg 36 792.29 8.66 13.8 re f \(plain)"
            )
            #expect(try drawn(W3C.CSS.BackgroundColor.color(W3C.CSS.Color.currentColor)) == plain)
            #expect(try drawn(W3C.CSS.BackgroundColor.global(.inherit)) == plain)
        }

        @Test
        func `a font style and a weight choose the face`() throws {
            let italic = "BT 0 g /F7 12 Tf 36 795.89 Td (A) Tj EMC ET"
            let bold = "BT 0 g /F6 12 Tf 36 795.89 Td (A) Tj EMC ET"
            #expect(try drawn(W3C.CSS.FontStyle.italic) == italic)
            #expect(try drawn(W3C.CSS.FontStyle.oblique) == italic)
            #expect(try drawn(W3C.CSS.FontStyle.normal) == plain)
            #expect(try drawn(W3C.CSS.FontStyle.global(.inherit)) == plain)
            #expect(try drawn(W3C.CSS.FontWeight.bold) == bold)
            #expect(try drawn(W3C.CSS.FontWeight.bolder) == bold)
            #expect(try drawn(W3C.CSS.FontWeight.number(600)) == bold)
            #expect(try drawn(W3C.CSS.FontWeight.number(599)) == plain)
            #expect(try drawn(W3C.CSS.FontWeight.lighter) == plain)
            #expect(try drawn(W3C.CSS.FontWeight.global(.inherit)) == plain)
        }

        @Test
        func `text alignment places the line`() throws {
            let places: [(W3C.CSS.TextAlign, String)] = [
                (.left, "36"), (.start, "36"), (.justify, "36"), (.matchParent, "550.62"),
                (.center, "293.31"), (.right, "550.62"), (.end, "550.62"),
            ]
            for (alignment, x) in places {
                let view = WHATWG.HTML.ContentDivision.Element {
                    WHATWG.HTML.ContentDivision.Element { "A" }.css.inlineStyle(alignment)
                }
                .css.textAlign(.right)
                #expect(try lines(stream(view), "Td").first?.first == Double(x), "\(alignment)")
            }
        }

        @Test
        func `white space decides which spaces and line breaks are kept`() throws {
            func text(_ value: W3C.CSS.WhiteSpace, around: W3C.CSS.WhiteSpace) throws -> [[Double]] {
                let view = WHATWG.HTML.ContentDivision.Element {
                    WHATWG.HTML.ContentDivision.Element { "A  B C" }.css.width(.lengthPercentage(.length(.pt(25)))).whiteSpace(value)
                }
                .css.whiteSpace(around)
                return try Array(lines(stream(view), "Td").dropFirst())
            }
            for around in [W3C.CSS.WhiteSpace.normal, .pre] {
                for value in [W3C.CSS.WhiteSpace.normal, .preLine] {
                    #expect(try text(value, around: around) == [[11.66, 0], [-11.66, -14.4]], "\(value) \(around)")
                }
                for value in [W3C.CSS.WhiteSpace.preWrap, .breakSpaces] {
                    #expect(try text(value, around: around) == [[14.66, 0], [-14.66, -14.4]], "\(value) \(around)")
                }
                #expect(try text(.nowrap, around: around) == [[11.66, 0], [11, 0]])
                #expect(try text(.pre, around: around) == [[14.66, 0], [11, 0]])
            }
            #expect(try text(.global(.inherit), around: .pre) == [[14.66, 0], [11, 0]])
        }

        @Test
        func `line height sets the distance between lines`() throws {
            func distance(_ value: W3C.CSS.LineHeight) throws -> Double? {
                let view = WHATWG.HTML.ContentDivision.Element {
                    WHATWG.HTML.ContentDivision.Element {
                        "A"
                        WHATWG.HTML.BR.Element()
                        "B"
                    }
                    .css.lineHeight(value)
                }
                .css.lineHeight(.multiple(3))
                return try lines(stream(view), "Td").last?.last
            }
            #expect(try distance(.normal) == -14.4)
            #expect(try distance(.multiple(2)) == -24)
            #expect(try distance(.lengthPercentage(.percentage(150))) == -18)
            for value in [
                W3C.CSS.LineHeight.global(.inherit), .lengthPercentage(.px(4)), .lengthPercentage(.calculation(.substitution("--a"))),
                .lengthPercentage(.percentage(.calculation(.substitution("--a")))),
            ] {
                #expect(try distance(value) == -36, "\(value)")
            }
            #expect(try distance(.multiple(.nan)) == 0)
        }

        @Test
        func `an author line height reads normal a number and a percentage`() throws {
            for (value, y) in ["normal": -14.4, " 2 ": -24, "150%": -18, "nan": -14.4, "x%": -14.4, "inf": -14.4] {
                #expect(try lines(authored("p { line-height: \(value) }"), "Td").last?.last == y, "\(value)")
            }
            #expect(try lines(authored("br { line-height: 2 } p { line-height: 3 } p { line-height: normal }"), "Td").last?.last == -14.4)
        }

        @Test
        func `an author font weight reads keywords and numbers`() throws {
            for (value, font) in [
                "bold": "/F6", "bolder": "/F6", "600": "/F6", "normal": "/F5", "lighter": "/F5", "599": "/F5", "x": "/F5",
            ] {
                #expect(try authored("p { font-weight: \(value) }").contains("\(font) 12 Tf"), "\(value)")
            }
        }

        private func pages(_ view: some HTML.View) throws -> [[String]] {
            try PDF.HTML.Render.pages { view }.map { page in
                String(decoding: page.contents.flatMap { $0.data }, as: UTF8.self)
                    .split(separator: "\n").filter { $0.hasSuffix(" Tj") }.map { String($0.dropLast(3)) }
            }
        }

        private func breaks(before style: some W3C.CSS.Property) throws -> [[String]] {
            try pages(
                HTML.Group {
                    WHATWG.HTML.ContentDivision.Element { "A" }.css.inlineStyle(style)
                    WHATWG.HTML.ContentDivision.Element { "B" }.css.inlineStyle(style)
                }
            )
        }

        private func breaks(after style: some W3C.CSS.Property) throws -> [[String]] {
            try pages(
                HTML.Group {
                    WHATWG.HTML.ContentDivision.Element { "A" }.css.inlineStyle(style)
                    WHATWG.HTML.ContentDivision.Element { "B" }
                }
            )
        }

        private let apart = [["(A)"], ["(B)"]]
        private let together = [["(A)", "(B)"]]

        @Test
        func `a break before starts a page unless the page is empty`() throws {
            for value in [W3C.CSS.BreakBefore.always, .all, .page, .left, .right, .recto, .verso] {
                #expect(try breaks(before: value) == apart, "\(value)")
            }
            for value in [W3C.CSS.BreakBefore.auto, .avoid, .avoidPage, .avoidColumn, .column, .avoidRegion, .region] {
                #expect(try breaks(before: value) == together, "\(value)")
            }
            for value in [W3C.CSS.PageBreakBefore.always, .left, .right] {
                #expect(try breaks(before: value) == apart, "\(value)")
            }
            for value in [W3C.CSS.PageBreakBefore.auto, .avoid, .global(.inherit)] {
                #expect(try breaks(before: value) == together, "\(value)")
            }
        }

        @Test
        func `a break after ends the page`() throws {
            for value in [W3C.CSS.BreakAfter.always, .all, .page, .left, .right, .recto, .verso] {
                #expect(try breaks(after: value) == apart, "\(value)")
            }
            for value in [W3C.CSS.BreakAfter.auto, .avoid, .avoidPage, .avoidColumn, .column, .avoidRegion, .region] {
                #expect(try breaks(after: value) == together, "\(value)")
            }
            for value in [W3C.CSS.PageBreakAfter.always, .left, .right] {
                #expect(try breaks(after: value) == apart, "\(value)")
            }
            for value in [W3C.CSS.PageBreakAfter.auto, .avoid, .global(.inherit)] {
                #expect(try breaks(after: value) == together, "\(value)")
            }
        }

        private func filled(_ height: Double, _ view: some HTML.View) throws -> [[String]] {
            try pages(
                HTML.Group {
                    WHATWG.HTML.ContentDivision.Element { "0" }.css.paddingBottom(.length(.pt(height)))
                    view
                    WHATWG.HTML.Paragraph.Element { "B" }
                }
            )
        }

        @Test
        func `a block that avoids a break after it moves along when the next does not fit`() throws {
            let block = WHATWG.HTML.ContentDivision.Element { "A" }
            let split = [["(0)", "(A)"], ["(B)"]]
            let moved = [["(0)"], ["(A)", "(B)"]]

            #expect(try filled(720, block) == split)
            #expect(try filled(720, block.css.inlineStyle(W3C.CSS.BreakAfter.auto)) == split)
            #expect(try filled(720, block.css.inlineStyle(W3C.CSS.BreakAfter.avoid)) == moved)
            #expect(try filled(720, block.css.inlineStyle(W3C.CSS.BreakAfter.avoidPage)) == moved)
            #expect(try filled(720, block.css.inlineStyle(W3C.CSS.PageBreakAfter.avoid)) == moved)
            #expect(try filled(600, block.css.inlineStyle(W3C.CSS.BreakAfter.avoid)) == [["(0)", "(A)", "(B)"]])
        }

        @Test
        func `a heading stays with three lines of the next block`() throws {
            let heading = WHATWG.HTML.H4.Element { "A" }
            #expect(try filled(669, heading) == [["(0)", "(A)", "(B)"]])
            #expect(try filled(671, heading) == [["(0)"], ["(A)", "(B)"]])
            #expect(
                try filled(
                    671,
                    HTML.Group {
                        heading
                        heading
                    }
                ) == [["(0)"], ["(A)", "(A)", "(B)"]]
            )
        }

        @Test
        func `styles without an effect on a page change nothing`() throws {
            for value in [W3C.CSS.BreakInside.avoid, .avoidPage, .avoidColumn, .avoidRegion, .auto] {
                #expect(try drawn(value) == plain, "\(value)")
            }
            #expect(try drawn(W3C.CSS.PageBreakInside.avoid) == plain)
            #expect(try drawn(W3C.CSS.PageBreakInside.auto) == plain)
            #expect(try drawn(W3C.CSS.Height.lengthPercentage(.px(100))) == plain)
        }

        private func strokes(_ view: some HTML.View) throws -> [String] {
            var configuration = PDF.HTML.Render.Configuration()
            configuration.table.border = .init(color: .black, width: 2)
            return try PDF.HTML.Render.pages(configuration: configuration) { view }.flatMap { page in
                String(decoding: page.contents.flatMap { $0.data }, as: UTF8.self).split(separator: "\n").map(String.init)
            }
            .filter { $0.hasSuffix(" w") || $0.hasSuffix(" RG") || $0.hasSuffix(" G") }
        }

        private func styled(_ style: some W3C.CSS.Property) throws -> [String] {
            try strokes(
                WHATWG.HTML.Table.Element {
                    WHATWG.HTML.TableRow.Element { WHATWG.HTML.TableDataCell.Element { "A" } }
                }
                .css.inlineStyle(style)
            )
        }

        private func laterCell(_ style: some W3C.CSS.Property) throws -> [String] {
            try strokes(
                WHATWG.HTML.Table.Element {
                    WHATWG.HTML.TableRow.Element { WHATWG.HTML.TableDataCell.Element { "A" } }
                    WHATWG.HTML.TableRow.Element { WHATWG.HTML.TableDataCell.Element { "B" }.css.inlineStyle(style) }
                }
            )
        }

        private func edges(_ count: Int, _ color: String, _ width: String) -> [String] {
            Array(repeating: [color, width], count: count).flatMap(\.self)
        }

        @Test
        func `a table border has the color and width of its style`() throws {
            let plain = edges(4, "0 G", "2 w")
            #expect(try styled(W3C.CSS.BorderCollapse.collapse) == plain)
            #expect(try styled(W3C.CSS.BorderColor(lime)) == edges(4, "0 1 0 RG", "2 w"))
            #expect(try styled(W3C.CSS.BorderColor(.currentColor)) == plain)
            #expect(try styled(W3C.CSS.BorderColor.global(.inherit)) == plain)
            #expect(try styled(W3C.CSS.BorderWidth.thin) == edges(4, "0 G", "0.75 w"))
            #expect(try styled(W3C.CSS.BorderWidth.medium) == edges(4, "0 G", "2.25 w"))
            #expect(try styled(W3C.CSS.BorderWidth.length(.pt(5))) == edges(4, "0 G", "5 w"))
            #expect(try styled(W3C.CSS.BorderWidth.global(.inherit)) == plain)
            #expect(try styled(W3C.CSS.BorderStyle.all(.solid)) == plain)
            #expect(try styled(W3C.CSS.BorderStyle.all(.none)).isEmpty)
            #expect(try styled(W3C.CSS.BorderStyle.all(.hidden)).isEmpty)
            #expect(try styled(W3C.CSS.BorderStyle.global(.inherit)) == plain)
            #expect(try styled(W3C.CSS.Border.properties(width: .thick, style: .solid, color: lime)) == edges(4, "0 1 0 RG", "3.75 w"))
            #expect(try styled(W3C.CSS.Border.properties(width: nil, style: nil, color: nil)) == plain)
            #expect(try styled(W3C.CSS.Border.properties(width: .thick, style: .hidden, color: lime)).isEmpty)
            #expect(try styled(W3C.CSS.Border.properties(width: .thick, style: W3C.CSS.LineStyle.none, color: lime)).isEmpty)
            #expect(try styled(W3C.CSS.Border.properties(width: .global(.inherit), style: .solid, color: nil)) == plain)
            #expect(try styled(W3C.CSS.Border.global(.inherit)) == plain)
        }

        @Test
        func `a border style inside a table holds from its row on`() throws {
            let first = edges(2, "0 G", "2 w")
            #expect(try laterCell(W3C.CSS.BorderCollapse.collapse) == first + edges(4, "0 G", "2 w"))
            #expect(try laterCell(W3C.CSS.BorderColor(lime)) == first + edges(4, "0 1 0 RG", "2 w"))
            #expect(try laterCell(W3C.CSS.BorderWidth.length(.pt(5))) == first + edges(4, "0 G", "5 w"))
            #expect(try laterCell(W3C.CSS.BorderStyle.all(.none)) == first)
            #expect(try laterCell(W3C.CSS.Border.properties(width: .thick, style: .solid, color: lime)) == first + edges(4, "0 1 0 RG", "3.75 w"))
        }

        @Test
        func `a side border with a share keyword draws nothing`() throws {
            let plain = try laterCell(W3C.CSS.BorderCollapse.collapse)
            #expect(try laterCell(W3C.CSS.BorderTop.global(.inherit)) == plain)
            #expect(try laterCell(W3C.CSS.BorderRight.global(.inherit)) == plain)
            #expect(try laterCell(W3C.CSS.BorderBottom.global(.inherit)) == plain)
            #expect(try laterCell(W3C.CSS.BorderLeft.global(.inherit)) == plain)
            #expect(try laterCell(W3C.CSS.BorderTop(.global(.inherit), .solid, lime)) == plain)
        }

        private let lime = W3C.CSS.Color.named(.lime)
    }
#endif
