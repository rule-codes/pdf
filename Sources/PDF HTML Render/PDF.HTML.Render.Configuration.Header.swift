#if HTML
    import Geometry
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Header: Equatable {

            public var height: ISO.`32000`.UserSpace.Height

            public init(
                height: ISO.`32000`.UserSpace.Height = .quantized(0)
            ) {
                self.height = height
            }
        }
    }

    extension PDF.HTML.Render.Configuration.Header: Swift.Hashable {}
#endif
