#if Render
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Text
    import PDF_Render
    import Testing

    @Suite
    struct `ISO.32000.2.Font.Metrics Tests` {

        static let ten = ISO.`32000`.`2`.UserSpace.Size<1>(.init(10))

        static let metrics = ISO.`32000`.`2`.Font.Metrics(
            widths: [65: 700],
            defaultWidth: 500,
            ascender: 800,
            descender: -200,
            capHeight: 700,
            xHeight: 400,
            leading: 100
        )

        @Test
        func `A metric gives its line heights at a size and as multiples of the size`() {
            let metrics = Self.metrics
            #expect(metrics.lineHeight.underlying == 1000)
            #expect(metrics.normalLineHeight.underlying == 1100)
            #expect(metrics.lineHeight(atSize: Self.ten) == .quantized(10))
            #expect(metrics.normalLineHeight(atSize: Self.ten) == .quantized(11))
            #expect(metrics.line.height.value == 1)
            #expect(metrics.line.normal.value == 1.1)
            #expect(PDF.Render.Line.Multiplier(1.5).value == 1.5)
        }

        @Test
        func `A bullet measures the default width where the font names none`() throws {
            #expect(try Self.metrics.bullet.width.underlying == 500)
            #expect(try Self.metrics.bullet.width(atSize: Self.ten) == .quantized(5))
            #expect(try ISO.`32000`.`2`.Font.helvetica.metrics.bullet.width.underlying == 350)
        }
    }
#endif
