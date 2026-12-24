#if Render
    import Byte
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Text
    import PDF_Render
    import Testing

    @Suite
    struct `ISO.32000.2.Text Tests` {

        @Test
        func `Text with a fallback writes the look-alike and keeps what has none`() {
            let text = ISO.`32000`.`2`.Text("a\u{2192}\u{4E00}", fallback: .enabled)
            #expect(text.content == [0x61, 0x2D, 0x3E].map(Byte.init(bitPattern:)))
            #expect(text.unencodable == ["\u{4E00}"])
        }

        @Test
        func `Text without a fallback refuses what WinAnsi lacks`() {
            #expect(ISO.`32000`.`2`.Text("a\u{2192}", fallback: .disabled).unencodable == ["\u{2192}"])
        }
    }
#endif
