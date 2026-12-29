#if HTML
    import Geometry
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension PDF.HTML.Render.Context.Table {

        struct Recording {

            var commands: [PDF.HTML.Render.Context.Command] = []

            let savedY: ISO.`32000`.`2`.UserSpace.Y

            var elementDepth: Int = 0

            var pushedIsVoid: [Bool] = []

            init(savedY: ISO.`32000`.`2`.UserSpace.Y) {
                self.savedY = savedY
            }
        }
    }
#endif
