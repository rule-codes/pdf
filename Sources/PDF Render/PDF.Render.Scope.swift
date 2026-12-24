#if Render
    public import IETF_RFC_3986
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    import Layout

    extension PDF.Render {

        public struct Scope: Sendable {
            public let style: Style
            public let llx: ISO.`32000`.`2`.UserSpace.X
            public let preformatted: Bool
            public let nowrap: Bool
            public let uri: IETF.RFC.`3986`.URI?
        }
    }

    extension PDF.Render.Scope: Swift.Equatable {}
    extension PDF.Render.Scope: Swift.Hashable {}
#endif
