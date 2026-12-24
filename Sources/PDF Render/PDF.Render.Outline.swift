#if Render
    public import Cardinal
    public import IEC
    public import IEC_61966
    public import IEC_61966_2_1
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Interactive_features

    extension PDF.Render {

        public struct Outline: Sendable {

            public var open: Cardinal

            public var color: IEC.`61966`.`2`.`1`.SRGB?

            public var flags: ISO.`32000`.`2`.Outline.ItemOptions

            public init(
                open: Cardinal = 1,
                color: IEC.`61966`.`2`.`1`.SRGB? = nil,
                flags: ISO.`32000`.`2`.Outline.ItemOptions = []
            ) {
                self.open = open
                self.color = color
                self.flags = flags
            }
        }
    }

    extension PDF.Render.Outline: Swift.Equatable {}
    extension PDF.Render.Outline: Swift.Hashable {}
#endif
