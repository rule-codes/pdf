#if Render
    public import Byte
    public import ISO
    public import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Character_sets_and_encodings
    public import PDF

    extension Array where Element == Byte {

        public init<E: ISO.`32000`.`2`.Encoding>(
            _ string: some StringProtocol,
            encoding: E.Type,
            fallback: PDF.Fallback,
            controls: ISO.`32000`.`2`.Controls = .encoded
        ) throws(ISO.`32000`.`2`.Unencodable) {
            let encoded = Self.replacing(string, encoding: encoding, fallback: fallback, controls: controls)
            guard encoded.unencodable.isEmpty else { throw ISO.`32000`.`2`.Unencodable(encoded.unencodable) }
            self = encoded.bytes
        }

        public init(
            winAnsi string: some StringProtocol,
            fallback: PDF.Fallback,
            controls: ISO.`32000`.`2`.Controls = .encoded
        ) throws(ISO.`32000`.`2`.Unencodable) {
            try self.init(string, encoding: ISO.`32000`.`2`.WinAnsiEncoding.self, fallback: fallback, controls: controls)
        }

        static func replacing<E: ISO.`32000`.`2`.Encoding>(
            _ string: some StringProtocol,
            encoding: E.Type,
            fallback: PDF.Fallback,
            controls: ISO.`32000`.`2`.Controls
        ) -> (bytes: [Byte], unencodable: [Unicode.Scalar]) {
            replacing(string.unicodeScalars, encoding: encoding, fallback: fallback, controls: controls)
        }

        static func replacing<E: ISO.`32000`.`2`.Encoding>(
            _ scalars: some Swift.Sequence<Unicode.Scalar>,
            encoding: E.Type,
            fallback: PDF.Fallback,
            controls: ISO.`32000`.`2`.Controls
        ) -> (bytes: [Byte], unencodable: [Unicode.Scalar]) {
            var bytes: [Byte] = []
            bytes.reserveCapacity(scalars.underestimatedCount)
            var unencodable: [Unicode.Scalar] = []
            for scalar in scalars {
                if controls == .preserved && scalar.value < 0x20 {
                    bytes.append(Byte(UInt8(scalar.value)))
                } else if let byte = E.encode(scalar) {
                    bytes.append(byte)
                } else if fallback == .enabled, let lookalike = PDF.unicodeFallbackMap[scalar.value] {
                    bytes.append(contentsOf: lookalike)
                } else if !unencodable.contains(scalar) {
                    unencodable.append(scalar)
                }
            }
            return (bytes, unencodable)
        }
    }
#endif
