#if HTML
    public import Geometry
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions
    public import ISO_32000_8_Graphics
    import PDF_Render

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Table: Equatable {

            public var padding: ISO.`32000`.UserSpace.Size<1>

            public var border: PDF.HTML.Render.Configuration.Border

            public var header: ISO.`32000`.Color?

            public var stripe: ISO.`32000`.Color?

            public init(
                padding: ISO.`32000`.UserSpace.Size<1> = 4,
                border: PDF.HTML.Render.Configuration.Border = .init(),
                header: ISO.`32000`.Color? = .gray(0.9),
                stripe: ISO.`32000`.Color? = nil
            ) {
                self.padding = padding
                self.border = border
                self.header = header
                self.stripe = stripe
            }
        }
    }

    extension PDF.HTML.Render.Configuration.Table: Swift.Hashable {}
#endif
