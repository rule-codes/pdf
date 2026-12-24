#if Render
    import Byte
    public import ISO
    public import ISO_32000
    import ISO_32000_3_Terms_and_definitions
    public import ISO_32000_9_Text
    import ISO_32000_Annex_D
    public import PDF

    extension ISO.`32000`.Text {

        public init(_ string: String, fallback: PDF.Fallback, state: State = .init()) {
            let encoded = [Byte].replacing(
                string,
                encoding: ISO.`32000`.WinAnsiEncoding.self,
                fallback: fallback,
                controls: .encoded
            )
            self.init(bytes: encoded.bytes, state: state)
            self.unencodable = encoded.unencodable
        }
    }
#endif
