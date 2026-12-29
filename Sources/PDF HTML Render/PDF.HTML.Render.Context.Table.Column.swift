#if HTML
    import Geometry
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension PDF.HTML.Render.Context.Table {

        struct Column {

            let start: ISO.`32000`.`2`.UserSpace.Width

            let end: ISO.`32000`.`2`.UserSpace.Width

            var span: Span?

            var measure: Measure = .init()
        }
    }
#endif
