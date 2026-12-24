#if Render
    import Byte
    import ISO
    import ISO_32000
    import ISO_32000_Annex_D
    import PDF_Render
    import Testing

    @Suite
    struct `ISO.32000.Encoding.encodeWithFallback Tests` {

        @Test
        func `encodeWithFallback substitutes like the fallback initializer`() throws {
            let text = "x \u{2192} \u{2713}"
            let scalars: [Unicode.Scalar] = ["x", " ", "\u{2192}", " ", "\u{2713}"]
            #expect(
                try ISO.`32000`.WinAnsiEncoding.encodeWithFallback(scalars)
                    == [Byte](winAnsi: text, fallback: .enabled)
            )
        }
    }
#endif
