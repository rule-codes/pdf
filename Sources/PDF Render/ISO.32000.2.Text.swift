#if Render
    import Byte
    public import ISO
    public import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Text
    import ISO_32000_2_Character_sets_and_encodings
    public import PDF

    extension ISO.`32000`.`2`.Text {

        public init(_ string: String, fallback: PDF.Fallback, state: State = .init()) {
            let encoded = [Byte].replacing(
                string,
                encoding: ISO.`32000`.`2`.WinAnsiEncoding.self,
                fallback: fallback,
                controls: .encoded
            )
            self.init(bytes: encoded.bytes, state: state)
            self.unencodable = encoded.unencodable
        }
    }
#endif
