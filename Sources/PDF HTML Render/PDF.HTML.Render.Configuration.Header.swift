#if HTML
    import Geometry
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Header: Equatable {

            public var height: ISO.`32000`.`2`.UserSpace.Height

            public init(
                height: ISO.`32000`.`2`.UserSpace.Height = .quantized(0)
            ) {
                self.height = height
            }
        }
    }

    extension PDF.HTML.Render.Configuration.Header: Swift.Hashable {}
#endif
