#if Render
    import ASCII
    import Byte
    public import ISO
    public import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Text
    import ISO_32000_2_Character_sets_and_encodings
    import Layout

    extension ISO.`32000`.`2`.Text: PDF.Render.View {

        public var body: Never { Self.unrendered }

        public static func _render(_ text: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {

            guard text.unencodable.isEmpty else { throw .unencodable(text.unencodable) }

            let font = text.state.font.flatMap { context.fonts[$0.name] } ?? context.style.font
            let size = text.state.fontSize ?? context.style.size

            if context.spacing.isHorizontal {
                try _renderHorizontal(text, font: font, size: size, context: &context)
            } else {
                try _renderVertical(text, font: font, size: size, context: &context)
            }
        }

        private static func _renderVertical(
            _ text: Self,
            font: ISO.`32000`.`2`.Font,
            size: ISO.`32000`.`2`.UserSpace.Size<1>,
            context: inout PDF.Render
        ) throws(PDF.Render.Text.Error) {

            try forEachLine(
                of: text.content,
                font: font,
                size: size,
                maxWidth: context.layout.box.width
            ) { line throws(PDF.Render.Text.Error) in

                context.page.ensure(height: context.style.line.height)

                let baselineY: ISO.`32000`.`2`.UserSpace.Y =
                    context.layout.box.lly + font.metrics.ascender(atSize: size)

                context.emit.text(
                    try shown(line, font: font),
                    at: ISO.`32000`.`2`.UserSpace.Coordinate(x: context.layout.box.llx, y: baselineY),
                    font: font,
                    size: size,
                    color: context.style.color
                )

                context.advance.line()
            }
        }

        private static func _renderHorizontal(
            _ text: Self,
            font: ISO.`32000`.`2`.Font,
            size: ISO.`32000`.`2`.UserSpace.Size<1>,
            context: inout PDF.Render
        ) throws(PDF.Render.Text.Error) {

            context.page.ensure(height: context.style.line.height)

            let textWidth = font.winAnsi.width(of: text.content, atSize: size)

            let baselineY = context.layout.box.lly + font.metrics.ascender(atSize: size)

            context.emit.text(
                try shown(text.content, font: font),
                at: ISO.`32000`.`2`.UserSpace.Coordinate(x: context.layout.box.llx, y: baselineY),
                font: font,
                size: size,
                color: context.style.color
            )

            context.advance.x(textWidth)
            context.advance.line()
        }

        private static func shown(
            _ bytes: [Byte],
            font: ISO.`32000`.`2`.Font
        ) throws(PDF.Render.Text.Error) -> [Byte] {
            guard let embedded = font.embeddedSource else { return bytes }
            var scalars = String.UnicodeScalarView()
            for byte in bytes {
                if let scalar = ISO.`32000`.`2`.WinAnsiEncoding.decode(byte) {
                    scalars.append(scalar)
                } else {
                    scalars.append("\u{FFFD}")
                }
            }
            do throws(ISO.`32000`.`2`.Unencodable) {
                return try embedded.glyphCodes(of: String(scalars))
            } catch {
                throw .unencodable(error.scalars)
            }
        }

        private static func forEachLine(
            of bytes: [Byte],
            font: ISO.`32000`.`2`.Font,
            size: ISO.`32000`.`2`.UserSpace.Size<1>,
            maxWidth: ISO.`32000`.`2`.UserSpace.Width,
            _ body: ([Byte]) throws(PDF.Render.Text.Error) -> Void
        ) throws(PDF.Render.Text.Error) {
            let spaceByte = Byte(UInt8.ascii.space)

            let spaceWidth = font.winAnsi.width(of: CollectionOfOne(spaceByte), atSize: size)

            var isBlank = true
            var currentLine: [Byte] = []
            var currentLineWidth: ISO.`32000`.`2`.UserSpace.Width = .zero

            var rest = ArraySlice(bytes)
            while !rest.isEmpty {
                let word = rest.prefix { $0 != spaceByte }
                rest = rest[word.endIndex...].dropFirst()
                guard !word.isEmpty else { continue }
                isBlank = false

                let wordWidth = font.winAnsi.width(of: word, atSize: size)
                let potentialWidth = currentLineWidth + spaceWidth + wordWidth

                if currentLine.isEmpty, wordWidth > maxWidth {
                    try body([Byte](word))
                } else if currentLine.isEmpty {
                    currentLine = [Byte](word)
                    currentLineWidth = wordWidth
                } else if potentialWidth <= maxWidth {
                    currentLine.append(spaceByte)
                    currentLine.append(contentsOf: word)
                    currentLineWidth = potentialWidth
                } else {
                    currentLine.append(spaceByte)
                    try body(currentLine)
                    currentLine = [Byte](word)
                    currentLineWidth = wordWidth
                }
            }

            if isBlank || !currentLine.isEmpty {
                try body(currentLine)
            }
        }
    }
#endif
