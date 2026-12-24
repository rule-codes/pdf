#if Render
    import Byte
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text
    import PDF_Render
    import Testing

    @Suite
    struct `ISO.32000.2.Content.Stream.Builder Tests` {

        @Test
        func `A circle is a move, four curves and a close`() throws {
            let circle = try ISO.`32000`.`2`.UserSpace.Circle(
                center: .init(x: .quantized(0), y: .quantized(0)),
                radius: .quantized(10)
            )
            let stream = ISO.`32000`.`2`.Content.Stream { $0.circle(circle) }
            var bytes: [Byte] = []
            ISO.`32000`.`2`.Content.Stream.serialize(stream, into: &bytes)
            let lines = String(decoding: bytes.map(\.underlying), as: UTF8.self).split(separator: "\n")
            #expect(lines.count == 6)
            #expect(lines.first == "10 0 m")
            #expect(lines.dropFirst().dropLast().allSatisfy { $0.hasSuffix(" c") })
            #expect(lines.last == "h")
        }
    }
#endif
