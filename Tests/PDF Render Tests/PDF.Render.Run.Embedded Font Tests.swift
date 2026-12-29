#if Render
    import Byte
    import ISO
    import ISO_14496_22
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Syntax
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text
    import ISO_32000_2_Character_sets_and_encodings
    import Testing

    @testable import PDF_Render

    extension PDF.Render.Run {
        @Suite
        struct `Embedded Font` {

            @Test
            func `A run in an embedded font holds one glyph code for each character`() throws {
                let font = try Fixture.font()
                let run = try PDF.Render.Run(encoding: "Привет мир", font: font, size: 12, color: .black)

                #expect(run.scalars.count == 10)
                #expect(run.bytes.count == 20)
            }

            @Test
            func `A run in an embedded font names each character that no glyph covers`() throws {
                let font = try Fixture.font()
                #expect(throws: PDF.Render.Text.Error.unencodable(["中", "文"])) {
                    try PDF.Render.Run.runs(encoding: "мир 中文 中", font: font, size: 12, color: .black)
                }
            }

            @Test
            func `Text outside the built-in encodings is drawn with an embedded subset font and reads back`() throws {
                let font = try Fixture.font()
                let lines = ["Привет мир", "Łódź Привет"]

                var context = PDF.Render(x: 72, y: 72, availableWidth: 400, availableHeight: 700, paper: .letter)
                for line in lines {
                    context.append(inline: try PDF.Render.Run(encoding: line + "\n", font: font, size: 12, color: .black))
                }
                context.flush.inline()

                var writer = ISO.`32000`.`2`.Writer()
                let pdf = try writer.write(ISO.`32000`.`2`.Document(pages: context.pages))

                let text = String(String.UnicodeScalarView(pdf.map { Unicode.Scalar($0.underlying) }))
                #expect(text.contains("/Subtype /Type0"))
                #expect(text.contains("/FontFile2"))

                let read = Reader(pdf: pdf.map(\.underlying))
                #expect(read.words == ["Привет", "мир", "Łódź", "Привет"])
                #expect(read.words.joined(separator: " ") == lines.joined(separator: " "))
            }

            @Test
            func `A paragraph in an embedded font over two pages gives each page its own text`() throws {
                let font = try Fixture.font()
                var context = PDF.Render(x: 72, y: 72, availableWidth: 50, availableHeight: 20, paper: .letter)
                context.append(inline: try PDF.Render.Run(encoding: "Привет мир", font: font, size: 12, color: .black))
                context.flush.inline()

                let spans = context.pages.map { page in
                    page.contents.map { String(decoding: $0.data.map(\.underlying), as: UTF8.self).split(separator: "\n").first }
                }
                #expect(spans == [[Self.span("Привет ")], [Self.span("мир")]])
            }

            private static func span(_ text: String) -> Substring? {
                var builder = ISO.`32000`.`2`.Content.Stream.Builder()
                builder.beginActualTextSpan(text)
                return String(decoding: builder.data.map(\.underlying), as: UTF8.self)[...]
            }

            @Test
            func `A document in an embedded font keeps text that the font does not cover out`() throws {
                let font = try Fixture.font()
                #expect(throws: PDF.Render.Text.Error.unencodable(["中"])) {
                    try PDF.Render.Run(encoding: "мир 中", font: font, size: 12, color: .black)
                }
            }

            @Test
            func `Text in an embedded font is one run with a glyph code for each character`() throws {
                let font = try Fixture.font()
                let runs = try PDF.Render.Run.runs(encoding: "мир", font: font, size: 12, color: .black)

                #expect(runs == [try PDF.Render.Run(encoding: "мир", font: font, size: 12, color: .black)])
                #expect(runs.map(\.scalars) == [["м", "и", "р"]])
            }

            @Test
            func `Glyph codes without their characters are shown as one word`() throws {
                let font = try Fixture.font()
                let encoded = try PDF.Render.Run(encoding: "a b", font: font, size: 12, color: .black)
                var context = Self.page()
                context.append(inline: PDF.Render.Run(bytes: encoded.bytes, font: font, size: 12, color: .black))
                context.flush.inline()

                var expected = Self.page()
                expected.emit.text(encoded.bytes, at: .init(x: 1, y: 1), font: font, size: 12, color: .black)
                #expect(Self.shown(context).count == 1)
                #expect(Self.shown(context) == Self.shown(expected))
            }

            @Test
            func `A last byte that is half a glyph code is not shown`() throws {
                let font = try Fixture.font()
                let encoded = try PDF.Render.Run(encoding: "ab", font: font, size: 12, color: .black)
                let half = PDF.Render.Run(
                    bytes: encoded.bytes + [Byte(bitPattern: 0x00)],
                    scalars: encoded.scalars,
                    font: font,
                    size: 12,
                    color: .black
                )
                var context = Self.page()
                context.append(inline: half)
                context.flush.inline()
                var expected = Self.page()
                expected.append(inline: encoded)
                expected.flush.inline()
                #expect(context.stream.data == expected.stream.data)
            }

            @Test
            func `A string and a text view in an embedded font show its glyph codes`() throws {
                let font = try Fixture.font()
                let codes = try PDF.Render.Run(encoding: "ab", font: font, size: 12, color: .black).bytes
                var expected = Self.page()
                expected.emit.text(codes, at: .init(x: 1, y: 1), font: font, size: 12, color: .black)

                var string = Self.page()
                try string.emit.text("ab", at: .init(x: 1, y: 1), font: font, size: 12, color: .black)
                #expect(string.stream.data == expected.stream.data)

                var view = Self.page()
                view.style.font = font
                try ISO.`32000`.`2`.Text("ab").render(context: &view)
                #expect(Self.shown(view) == Self.shown(expected))
            }

            @Test
            func `A text view in an embedded font names what the font does not cover`() throws {
                var context = Self.page()
                context.style.font = try Fixture.font()
                #expect(throws: PDF.Render.Text.Error.unencodable(["é"])) {
                    try ISO.`32000`.`2`.Text("é").render(context: &context)
                }
                #expect(throws: PDF.Render.Text.Error.unencodable(["\u{FFFD}"])) {
                    try ISO.`32000`.`2`.Text(bytes: [Byte(bitPattern: 0x81)]).render(context: &context)
                }
            }

            private static func page() -> PDF.Render {
                PDF.Render(x: 10, y: 10, availableWidth: 200, availableHeight: 400, paper: .letter)
            }

            private static func shown(_ context: PDF.Render) -> [ArraySlice<Byte>] {
                context.stream.data.split(separator: Byte(UInt8(ascii: "\n"))).filter { line in
                    line.suffix(2).elementsEqual("Tj".utf8.map(Byte.init(bitPattern:)))
                }
            }
        }

        private enum Fixture {

            static let characters: [Unicode.Scalar] = (Array(0x20...0x7E) + Array(0x410...0x44F) + [0xD3, 0xF3, 0x141, 0x17A, 0x17B])
                .compactMap { Unicode.Scalar($0) }

            static func bytes() -> [Byte] {
                var mapping: [UInt32: UInt16] = [:]
                for scalar in characters where mapping[scalar.value] == nil {
                    mapping[scalar.value] = UInt16(mapping.count + 1)
                }
                let count = mapping.count + 1
                let simple = [0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x64, 0x00, 0x64, 0x00, 0x00].map(Byte.init(bitPattern:))
                let offsets = (0...count).map { UInt32($0 * simple.count) }
                let font = ISO.`14496`.`22`.FontFile(
                    data: [],
                    head: ISO.`14496`.`22`.HeadTable(),
                    hhea: ISO.`14496`.`22`.HheaTable(
                        ascender: 800,
                        descender: -200,
                        lineGap: 0,
                        advanceWidthMax: 700,
                        numberOfHMetrics: UInt16(count)
                    ),
                    hmtx: ISO.`14496`.`22`.HmtxTable(
                        hMetrics: (0..<count).map {
                            ISO.`14496`.`22`.LongHorMetric(advanceWidth: 500 + UInt16($0 % 20) * 10, leftSideBearing: 0)
                        },
                        leftSideBearings: [],
                        numberOfHMetrics: UInt16(count)
                    ),
                    maxp: ISO.`14496`.`22`.MaxpTable(numGlyphs: UInt16(count)),
                    cmap: ISO.`14496`.`22`.CmapTable(version: 0, encodingRecords: [], unicodeMapping: mapping),
                    name: ISO.`14496`.`22`.NameTable(format: 0, nameRecords: [], strings: [.postScriptName: "Fixture-Regular"]),
                    post: ISO.`14496`.`22`.PostTable(
                        version: ISO.`14496`.`22`.Fixed(integer: 3, fraction: 0),
                        italicAngle: 0,
                        underlinePosition: -100,
                        underlineThickness: 50,
                        isFixedPitch: false
                    ),
                    loca: ISO.`14496`.`22`.LocaTable(offsets: offsets),
                    glyf: ISO.`14496`.`22`.GlyfTable(data: Array(repeating: simple, count: count).flatMap { $0 }, tableOffset: 0)
                )
                var all = Set<Character>()
                for scalar in characters {
                    all.insert(Character(scalar))
                }
                do throws(ISO.`14496`.`22`.FontSubsetter.SubsetError) {
                    return try ISO.`14496`.`22`.FontSubsetter(fontFile: font).subset(characters: all)
                } catch {
                    return []
                }
            }

            static func font() throws -> ISO.`32000`.`2`.Font {
                try ISO.`32000`.`2`.Font(data: bytes(), resourceName: try ISO.`32000`.`2`.COS.Name("CF1"))
            }
        }

        private struct Reader {

            let words: [String]

            init(pdf: [UInt8]) {
                let latin1 = String(String.UnicodeScalarView(pdf.map { Unicode.Scalar($0) }))

                var unicodeOfCode: [UInt16: String] = [:]
                var inGroup = false
                for line in latin1.split(separator: "\n") {
                    if line.hasSuffix("beginbfchar") {
                        inGroup = true
                    } else if line == "endbfchar" {
                        inGroup = false
                    } else if inGroup {
                        let parts = line.split(separator: " ").map { $0.dropFirst().dropLast() }
                        guard parts.count == 2, let code = UInt16(parts[0], radix: 16) else { continue }
                        var units: [UInt16] = []
                        var digits = parts[1]
                        while digits.count >= 4 {
                            units.append(UInt16(digits.prefix(4), radix: 16) ?? 0xFFFD)
                            digits = digits.dropFirst(4)
                        }
                        unicodeOfCode[code] = String(decoding: units, as: UTF16.self)
                    }
                }

                var found: [String] = []
                var index = 0
                while index < pdf.count {
                    guard pdf[index] == UInt8(ascii: "(") else {
                        index += 1
                        continue
                    }
                    var string: [UInt8] = []
                    var cursor = index + 1
                    while cursor < pdf.count, pdf[cursor] != UInt8(ascii: ")") {
                        if pdf[cursor] == UInt8(ascii: "\\"), cursor + 1 < pdf.count {
                            cursor += 1
                            switch pdf[cursor] {
                            case UInt8(ascii: "n"): string.append(0x0A)
                            case UInt8(ascii: "r"): string.append(0x0D)
                            case UInt8(ascii: "t"): string.append(0x09)
                            case UInt8(ascii: "b"): string.append(0x08)
                            case UInt8(ascii: "f"): string.append(0x0C)
                            default: string.append(pdf[cursor])
                            }
                        } else {
                            string.append(pdf[cursor])
                        }
                        cursor += 1
                    }
                    let isShown = cursor + 1 < pdf.count && pdf[(cursor + 1)...].starts(with: Array(" Tj".utf8))
                    if isShown {
                        var word = ""
                        var position = 0
                        while position + 1 < string.count {
                            let code = UInt16(string[position]) << 8 | UInt16(string[position + 1])
                            word += unicodeOfCode[code] ?? "\u{FFFD}"
                            position += 2
                        }
                        found.append(word)
                    }
                    index = cursor + 1
                }
                self.words = found
            }
        }
    }
#endif
