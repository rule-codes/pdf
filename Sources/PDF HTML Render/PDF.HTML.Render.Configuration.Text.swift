#if HTML
    public import Geometry
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Graphics
    public import ISO_32000_2_Text
    import PDF_Render
    import W3C_CSS_Text

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Text {

            public var font: ISO.`32000`.`2`.Font

            public var size: ISO.`32000`.`2`.UserSpace.Size<1>

            public var color: ISO.`32000`.`2`.Color

            public var leading: W3C.CSS.LineHeight

            public init(
                font: ISO.`32000`.`2`.Font = .times,
                size: ISO.`32000`.`2`.UserSpace.Size<1> = 12,
                color: ISO.`32000`.`2`.Color = .black,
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
