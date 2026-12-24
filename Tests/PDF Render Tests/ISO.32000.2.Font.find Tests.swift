#if Render
    import Byte
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Syntax
    import ISO_32000_2_Text
    import PDF_Render
    import Testing

    @Suite
    struct `ISO.32000.2.Font.find Tests` {

        typealias Font = ISO.`32000`.`2`.Font

        @Test
        func `The standard fonts are found by family, weight and style`() {
            #expect(Font.helvetica.bold.weight == .bold)
            #expect(Font.helvetica.bold.family == .helvetica)
            #expect(Font.times.italic.style == .italic)
            #expect(Font.times.italic.family == .times)
            #expect(Font.helvetica.italic.style == .oblique)
            #expect(Font.helvetica.italic.family == .helvetica)
            #expect(Font.helvetica.bold.regular == .helvetica)
            #expect(Font.helvetica.bold.bold == Font.helvetica.bold)
            #expect(Font.times.italic.italic == Font.times.italic)
            #expect(Font.symbol.bold == .symbol)
            #expect(Font.symbol.italic == .symbol)
            #expect(Font.symbol.regular == .symbol)
        }

        @Test
        func `A family without a regular face keeps its own`() throws {
            let font = Font(
                baseFontName: try ISO.`32000`.`2`.COS.Name("Mine"),
                resourceName: try ISO.`32000`.`2`.COS.Name("F98"),
                metrics: .courier,
                pitch: .fixed,
                weight: .bold,
                style: .normal,
                family: .custom
            )
            #expect(font.regular.weight == .bold)
        }

        @Test
        func `an arrow and a check mark measure the fallback bytes they are drawn with`() throws {
            let drawn = try [Byte](winAnsi: "a\u{2192}\u{2713}", fallback: .enabled)
            #expect(drawn == [0x61, 0x2D, 0x3E, 0x2A].map(Byte.init(bitPattern:)))
            let arrow = try [Byte](winAnsi: "\u{2192}", fallback: .enabled)
            let check = try [Byte](winAnsi: "\u{2713}", fallback: .enabled)
            #expect(Font.helvetica.winAnsi.width(of: arrow, atSize: 1000).underlying == 917)
            #expect(Font.helvetica.winAnsi.width(of: check, atSize: 1000).underlying == 389)
        }
    }
#endif
