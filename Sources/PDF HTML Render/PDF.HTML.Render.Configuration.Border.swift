#if HTML
    import Geometry
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Graphics
    import PDF_Render

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Border: Equatable {

            public var color: ISO.`32000`.`2`.Color

            public var width: ISO.`32000`.`2`.UserSpace.Size<1>

            public init(
                color: ISO.`32000`.`2`.Color = .gray(0.3),
                width: ISO.`32000`.`2`.UserSpace.Size<1> = 0
            ) {
                self.color = color
                self.width = width
            }
        }
    }

    extension PDF.HTML.Render.Configuration.Border: Swift.Hashable {}
#endif
