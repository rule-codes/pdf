#if HTML
    public import Geometry
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions

    extension PDF.HTML.Render {

        @frozen public struct Destination {

            public let page: Int

            public let y: ISO.`32000`.UserSpace.Y
        }
    }

    extension PDF.HTML.Render.Destination: Swift.Equatable {}
    extension PDF.HTML.Render.Destination: Swift.Hashable {}
#endif
