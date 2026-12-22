#if Render
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions

    extension PDF.Render {

        public struct Constraint: Sendable, Equatable {
            public var width: ISO.`32000`.UserSpace.Width?
            public var height: ISO.`32000`.UserSpace.Height?
            public init() {}
        }
    }

    extension PDF.Render.Constraint: Swift.Hashable {}
#endif
