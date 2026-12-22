#if Render
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions

    extension PDF.Render {

        public struct Margin: Sendable, Equatable {
            public var top: ISO.`32000`.UserSpace.Height?
            public var right: ISO.`32000`.UserSpace.Width?
            public var bottom: ISO.`32000`.UserSpace.Height?
            public var left: ISO.`32000`.UserSpace.Width?
            public init() {}
        }
    }

    extension PDF.Render.Margin: Swift.Hashable {}
#endif
