#if Render
    import ASCII
    public import Byte
    import Cardinal
    public import IETF_RFC_3986
    public import ISO
    import ISO_14496_22
    public import ISO_32000_2
    public import ISO_32000_2_Interactive_features
    public import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Graphics
    public import ISO_32000_2_Text
    import ISO_32000_2_Character_sets_and_encodings

    extension PDF.Render {

        public struct Run: Sendable {

            public let bytes: [Byte]

            public let scalars: [Unicode.Scalar]

            public let font: ISO.`32000`.`2`.Font

            public let size: ISO.`32000`.`2`.UserSpace.Size<1>

            public let color: ISO.`32000`.`2`.Color

            public let markup: ISO.`32000`.`2`.Annotation.Text.Markup.Kind?

            public let rise: ISO.`32000`.`2`.UserSpace.Height

            public let uri: IETF.RFC.`3986`.URI?

            public let anchor: String?

            public init(
                bytes: [Byte],
                scalars: [Unicode.Scalar] = [],
                font: ISO.`32000`.`2`.Font,
                size: ISO.`32000`.`2`.UserSpace.Size<1>,
                color: ISO.`32000`.`2`.Color,
                markup: ISO.`32000`.`2`.Annotation.Text.Markup.Kind? = .none,
                rise: ISO.`32000`.`2`.UserSpace.Height = .quantized(0),
                uri: IETF.RFC.`3986`.URI? = nil,
                anchor: String? = nil
            ) {
                self.bytes = bytes
                self.scalars = scalars
                self.font = font
                self.size = size
                self.color = color
                self.markup = markup
                self.rise = rise
                self.uri = uri
                self.anchor = anchor
            }
        }
    }

    extension PDF.Render.Run {

        public init(
            encoding text: String,
            font: ISO.`32000`.`2`.Font,
            size: ISO.`32000`.`2`.UserSpace.Size<1>,
            color: ISO.`32000`.`2`.Color,
            markup: ISO.`32000`.`2`.Annotation.Text.Markup.Kind? = .none,
            rise: ISO.`32000`.`2`.UserSpace.Height = .quantized(0),
            uri: IETF.RFC.`3986`.URI? = nil,
            anchor: String? = nil
        ) throws(PDF.Render.Text.Error) {
            if let embedded = font.embeddedSource {
                let glyphs = try Self.glyphs(of: text, in: embedded)
                self.init(
                    bytes: glyphs.bytes,
                    scalars: glyphs.scalars,
                    font: font,
                    size: size,
                    color: color,
                    markup: markup,
                    rise: rise,
                    uri: uri,
                    anchor: anchor
                )
                return
            }
            var bytes: [Byte] = []
            bytes.reserveCapacity(text.utf8.count)
            var unencodable: [Unicode.Scalar] = []
            for scalar in text.unicodeScalars {
                if scalar.value < 0x20 {
                    bytes.append(Byte(UInt8(scalar.value)))
                } else if let byte = ISO.`32000`.`2`.WinAnsiEncoding.encode(scalar) {
                    bytes.append(byte)
                } else if let fallback = PDF.unicodeFallbackMap[scalar.value] {
                    bytes.append(contentsOf: fallback)
                } else if !unencodable.contains(scalar) {
                    unencodable.append(scalar)
                }
            }
            guard unencodable.isEmpty else { throw .unencodable(unencodable) }
            self.init(
                bytes: bytes,
                font: font,
                size: size,
                color: color,
                markup: markup,
                rise: rise,
                uri: uri,
                anchor: anchor
            )
        }

        public static func runs(
            encoding text: String,
            font: ISO.`32000`.`2`.Font,
            size: ISO.`32000`.`2`.UserSpace.Size<1>,
            color: ISO.`32000`.`2`.Color,
            markup: ISO.`32000`.`2`.Annotation.Text.Markup.Kind? = .none,
            rise: ISO.`32000`.`2`.UserSpace.Height = .quantized(0),
            uri: IETF.RFC.`3986`.URI? = nil,
            anchor: String? = nil
        ) throws(PDF.Render.Text.Error) -> [Self] {
            if let embedded = font.embeddedSource {
                let glyphs = try Self.glyphs(of: text, in: embedded)
                return [
                    Self(
                        bytes: glyphs.bytes,
                        scalars: glyphs.scalars,
                        font: font,
                        size: size,
                        color: color,
                        markup: markup,
                        rise: rise,
                        uri: uri,
                        anchor: anchor
                    )
                ]
            }
            var unencodable: [Unicode.Scalar] = []
            let parts = Self.segments(of: text, unencodable: &unencodable)
            guard unencodable.isEmpty else { throw .unencodable(unencodable) }
            return parts.map { segment in
                Self(
                    bytes: segment.bytes,
                    font: segment.dingbats ? .zapfDingbats : font,
                    size: size,
                    color: color,
                    markup: markup,
                    rise: rise,
                    uri: uri,
                    anchor: anchor
                )
            }
        }
    }

    extension PDF.Render.Run {

        private static func glyphs(
            of text: String,
            in embedded: ISO.`32000`.`2`.Font.Embedded
        ) throws(PDF.Render.Text.Error) -> (bytes: [Byte], scalars: [Unicode.Scalar]) {
            var bytes: [Byte] = []
            var scalars: [Unicode.Scalar] = []
            var unencodable: [Unicode.Scalar] = []
            for scalar in text.unicodeScalars {
                scalars.append(scalar)
                let glyph = embedded.glyph(of: scalar)
                if glyph == nil, scalar.value > 0x20, !unencodable.contains(scalar) {
                    unencodable.append(scalar)
                }
                let code = glyph ?? 0
                bytes.append(Byte(UInt8(truncatingIfNeeded: code >> 8)))
                bytes.append(Byte(UInt8(truncatingIfNeeded: code)))
            }
            guard unencodable.isEmpty else { throw .unencodable(unencodable) }
            return (bytes, scalars)
        }

        private static func segments(
            of text: String,
            unencodable: inout [Unicode.Scalar]
        ) -> [(bytes: [Byte], dingbats: Bool)] {
            var segments: [(bytes: [Byte], dingbats: Bool)] = []

            func append(_ bytes: some Swift::Collection<Byte>, dingbats: Bool) {
                if let last = segments.indices.last, segments[last].dingbats == dingbats {
                    segments[last].bytes.append(contentsOf: bytes)
                } else {
                    segments.append(([Byte](bytes), dingbats))
                }
            }

            for scalar in text.unicodeScalars {
                if scalar.value < 0x20 {
                    append(CollectionOfOne(Byte(UInt8(scalar.value))), dingbats: false)
                } else if let byte = ISO.`32000`.`2`.WinAnsiEncoding.encode(scalar) {
                    append(CollectionOfOne(byte), dingbats: false)
                } else if let byte = ISO.`32000`.`2`.ZapfDingbatsEncoding.encode(scalar) {
                    append(CollectionOfOne(byte), dingbats: true)
                } else if let fallback = PDF.unicodeFallbackMap[scalar.value] {
                    append(fallback, dingbats: false)
                } else {
                    if !unencodable.contains(scalar) {
                        unencodable.append(scalar)
                    }
                }
            }

            return segments
        }
    }

    extension PDF.Render.Run {

        internal func width(of codes: ArraySlice<Byte>) -> ISO.`32000`.`2`.UserSpace.Width {
            guard let embedded = font.embeddedSource else {
                return font.winAnsi.width(of: codes, atSize: size)
            }
            var total = 0
            var index = codes.startIndex
            while index + 1 < codes.endIndex {
                let glyph = UInt16(codes[index].underlying) << 8 | UInt16(codes[index + 1].underlying)
                total += Int(embedded.fontFile.hmtx.advanceWidth(for: glyph))
                index += 2
            }
            return ISO.`32000`.`2`.FontDesign.Width(total).scaled(
                by: size,
                unitsPerEm: Cardinal(UInt(clamping: embedded.metrics.unitsPerEm))
            )
        }
    }

    extension PDF.Render.Run: Swift.Equatable {}
    extension PDF.Render.Run: Swift.Hashable {}
#endif
