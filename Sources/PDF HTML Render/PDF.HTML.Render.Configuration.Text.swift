#if HTML
    public import Geometry
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions
    public import ISO_32000_8_Graphics
    public import ISO_32000_9_Text
    import PDF_Render
    import W3C_CSS_Text

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Text {

            public var font: ISO.`32000`.Font

            public var size: ISO.`32000`.UserSpace.Size<1>

            public var color: ISO.`32000`.Color

            public var leading: W3C.CSS.LineHeight

            public init(
                font: ISO.`32000`.Font = .times,
                size: ISO.`32000`.UserSpace.Size<1> = 12,
                color: ISO.`32000`.Color = .black,
                leading: W3C.CSS.LineHeight = .normal
            ) {
                self.font = font
                self.size = size
                self.color = color
                self.leading = leading
            }
        }
    }

    extension PDF.HTML.Render.Configuration.Text: Swift.Equatable {}
    extension PDF.HTML.Render.Configuration.Text: Swift.Hashable {}
#endif
