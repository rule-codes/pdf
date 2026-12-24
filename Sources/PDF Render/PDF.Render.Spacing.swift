#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions

    extension PDF.Render {

        public struct Spacing: Sendable, Equatable {

            public var vertical: ISO.`32000`.`2`.UserSpace.Height?

            public var horizontal: ISO.`32000`.`2`.UserSpace.Width?
            public init() {}
        }
    }

    extension PDF.Render.Spacing {

        public var isHorizontal: Bool { horizontal != nil }
    }

    extension PDF.Render.Spacing: Swift.Hashable {}
#endif
