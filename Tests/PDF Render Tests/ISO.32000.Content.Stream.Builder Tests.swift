#if Render
    import Byte
    import ISO
    import ISO_32000
    import ISO_32000_8_Graphics
    import ISO_32000_9_Text
    import PDF_Render
    import Testing

    @Suite
    struct `ISO.32000.Content.Stream.Builder Tests` {

        @Test
        func `A circle is a move, four curves and a close`() throws {
            let circle = try ISO.`32000`.UserSpace.Circle(
                center: .init(x: .quantized(0), y: .quantized(0)),
                radius: .quantized(10)
            )
            let stream = ISO.`32000`.Content.Stream { $0.circle(circle) }
            var bytes: [Byte] = []
            ISO.`32000`.Content.Stream.serialize(stream, into: &bytes)
            let lines = String(decoding: bytes.map(\.underlying), as: UTF8.self).split(separator: "\n")
            #expect(lines.count == 6)
            #expect(lines.first == "10 0 m")
            #expect(lines.dropFirst().dropLast().allSatisfy { $0.hasSuffix(" c") })
            #expect(lines.last == "h")
        }
    }
#endif
