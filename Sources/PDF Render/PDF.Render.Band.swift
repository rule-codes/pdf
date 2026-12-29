#if Render
    package import Geometry
    package import ISO
    package import ISO_32000_2
    package import ISO_32000_2_Terms_and_definitions
    package import ISO_32000_2_Graphics

    extension PDF.Render {

        package struct Band {
            let x: ISO.`32000`.`2`.UserSpace.X
            let width: ISO.`32000`.`2`.UserSpace.Width
            let color: ISO.`32000`.`2`.Color

            package init(
                x: ISO.`32000`.`2`.UserSpace.X,
                width: ISO.`32000`.`2`.UserSpace.Width,
                color: ISO.`32000`.`2`.Color
            ) {
                self.x = x
                self.width = width
                self.color = color
            }
        }
    }
#endif
