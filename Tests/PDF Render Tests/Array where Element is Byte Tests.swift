#if Render
    import Byte
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Character_sets_and_encodings
    import PDF_Render
    import Testing

    @Suite
    struct `Array where Element is Byte Tests` {

        @Test
        func `Fallback substitutes a look-alike, and a character neither holds throws`() throws {
            let ascii: (String) -> [Byte] = { $0.utf8.map(Byte.init(bitPattern:)) }
            #expect(try [Byte](winAnsi: "a\u{2192}b", fallback: .enabled) == ascii("a->b"))
            #expect(throws: ISO.`32000`.`2`.Unencodable(["\u{2192}"])) {
                try [Byte](winAnsi: "a\u{2192}b", fallback: .disabled)
            }
            #expect(throws: ISO.`32000`.`2`.Unencodable(["\u{4E00}", "\u{0416}"])) {
                try [Byte](winAnsi: "\u{4E00}a\u{0416}\u{4E00}", fallback: .enabled)
            }
        }

        @Test
        func `A fallback writes what WinAnsi can spell and keeps controls on request`() throws {
            #expect(
                try [Byte](winAnsi: "A\n", fallback: .disabled, controls: .preserved)
                    == [0x41, 0x0A].map(Byte.init(bitPattern:))
            )
            #expect(
                try [Byte]("A", encoding: ISO.`32000`.`2`.WinAnsiEncoding.self, fallback: .enabled)
                    == [Byte(bitPattern: 0x41)]
            )
        }
    }
#endif
