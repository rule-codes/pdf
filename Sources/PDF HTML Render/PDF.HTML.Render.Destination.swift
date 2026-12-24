#if HTML
    public import Geometry
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions

    extension PDF.HTML.Render {

        @frozen public struct Destination {

            public let page: Int

            public let y: ISO.`32000`.`2`.UserSpace.Y
        }
    }

    extension PDF.HTML.Render.Destination: Swift.Equatable {}
    extension PDF.HTML.Render.Destination: Swift.Hashable {}
#endif
