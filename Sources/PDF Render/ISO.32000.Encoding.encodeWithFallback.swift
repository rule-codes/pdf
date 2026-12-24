#if Render
    public import Byte
    public import ISO
    public import ISO_32000
    import ISO_32000_3_Terms_and_definitions
    public import ISO_32000_Annex_D
    import PDF

    extension ISO.`32000`.Encoding {

        public static func encodeWithFallback<Scalars: Swift.Sequence>(
            _ scalars: Scalars
        ) throws(ISO.`32000`.Unencodable) -> [Byte] where Scalars.Element == Unicode.Scalar {
            let encoded = [Byte].replacing(scalars, encoding: Self.self, fallback: .enabled, controls: .encoded)
            guard encoded.unencodable.isEmpty else { throw ISO.`32000`.Unencodable(encoded.unencodable) }
            return encoded.bytes
        }
    }
#endif
