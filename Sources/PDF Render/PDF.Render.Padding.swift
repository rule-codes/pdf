#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions

    extension PDF.Render {

        public struct Padding: Sendable, Equatable {
            public var top: ISO.`32000`.`2`.UserSpace.Height?
            public var right: ISO.`32000`.`2`.UserSpace.Width?
            public var bottom: ISO.`32000`.`2`.UserSpace.Height?
            public var left: ISO.`32000`.`2`.UserSpace.Width?
            public init() {}
        }
    }

    extension PDF.Render.Padding: Swift.Hashable {}
#endif
