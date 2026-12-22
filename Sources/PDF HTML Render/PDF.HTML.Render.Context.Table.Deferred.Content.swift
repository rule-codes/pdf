#if HTML
    import Geometry
    import ISO
    import ISO_32000_3_Terms_and_definitions
    import PDF_Render

    extension PDF.HTML.Render.Context.Table.Deferred {

        struct Content {
            let x: ISO.`32000`.UserSpace.X
            let width: ISO.`32000`.UserSpace.Width
        }
    }
#endif
