#if HTML
    import Geometry
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Indent: Equatable {

            public var list: ISO.`32000`.`2`.UserSpace.Width

            public var blockquote: ISO.`32000`.`2`.UserSpace.Width

            public var figure: ISO.`32000`.`2`.UserSpace.Width

            public init(
                list: ISO.`32000`.`2`.UserSpace.Width = .quantized(30),
                blockquote: ISO.`32000`.`2`.UserSpace.Width = .quantized(30),
                figure: ISO.`32000`.`2`.UserSpace.Width = .quantized(40)
            ) {
                self.list = list
                self.blockquote = blockquote
                self.figure = figure
            }
        }
    }

    extension PDF.HTML.Render.Configuration.Indent: Swift.Hashable {}
#endif
