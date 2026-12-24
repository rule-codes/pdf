#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    public import Ordinal

    extension PDF.Render {

        public struct Reference: Sendable, Equatable {

            public let anchor: String

            public let page: Ordinal

            public let bounds: ISO.`32000`.`2`.UserSpace.Rectangle

            public init(anchor: String, page: Ordinal, bounds: ISO.`32000`.`2`.UserSpace.Rectangle) {
                self.anchor = anchor
                self.page = page
                self.bounds = bounds
            }
        }
    }

    extension PDF.Render.Reference: Swift.Hashable {}
#endif
