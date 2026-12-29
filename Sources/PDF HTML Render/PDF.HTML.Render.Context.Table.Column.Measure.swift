#if HTML
    import Geometry
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension PDF.HTML.Render.Context.Table.Column {

        struct Measure {

            var percent: Double?

            var minimum: ISO.`32000`.`2`.UserSpace.Width = .quantized(0)

            var maximum: ISO.`32000`.`2`.UserSpace.Width = .quantized(0)

            var padding: Double = 0
        }
    }
#endif
