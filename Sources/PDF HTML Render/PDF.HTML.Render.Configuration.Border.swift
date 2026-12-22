#if HTML
    import Geometry
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions
    public import ISO_32000_8_Graphics
    import PDF_Render

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Border: Equatable {

            public var color: ISO.`32000`.Color

            public var width: ISO.`32000`.UserSpace.Size<1>

            public init(
                color: ISO.`32000`.Color = .gray(0.3),
                width: ISO.`32000`.UserSpace.Size<1> = 0
            ) {
                self.color = color
                self.width = width
            }
        }
    }

    extension PDF.HTML.Render.Configuration.Border: Swift.Hashable {}
#endif
