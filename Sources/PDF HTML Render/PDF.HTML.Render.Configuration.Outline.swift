#if HTML
    public import Cardinal
    public import IEC
    public import IEC_61966_2_1
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Interactive_features

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Outline: Equatable {

            public var expanded: Cardinal

            public var color: IEC.`61966`.`2`.`1`.SRGB?

            public var flags: ISO.`32000`.`2`.Outline.ItemOptions

            public init(
                expanded: Cardinal = 1,
                color: IEC.`61966`.`2`.`1`.SRGB? = nil,
                flags: ISO.`32000`.`2`.Outline.ItemOptions = []
            ) {
                self.expanded = expanded
                self.color = color
                self.flags = flags
            }
        }
    }

    extension PDF.HTML.Render.Configuration.Outline: Swift.Hashable {}
#endif
