#if HTML
    import Geometry
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension PDF.HTML.Render.Context.Table.Deferred {

        struct Cell {
            let x: ISO.`32000`.`2`.UserSpace.X
            let y: ISO.`32000`.`2`.UserSpace.Y
            let width: ISO.`32000`.`2`.UserSpace.Width
        }
    }
#endif
