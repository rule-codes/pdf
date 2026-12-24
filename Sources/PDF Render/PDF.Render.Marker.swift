#if Render
    public import Byte
    public import Geometry
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Text

    extension PDF.Render {

        public enum Marker: Sendable {

            case text(bytes: [Byte], font: ISO.`32000`.`2`.Font)

            case strokedCircle(
                ISO.`32000`.`2`.UserSpace.Circle,
                strokeWidth: ISO.`32000`.`2`.UserSpace.Width
            )

            case filledCircle(ISO.`32000`.`2`.UserSpace.Circle)

            case filledSquare(ISO.`32000`.`2`.UserSpace.Rectangle)
        }
    }

    extension PDF.Render.Marker: Swift.Equatable {}
    extension PDF.Render.Marker: Swift.Hashable {}
#endif
