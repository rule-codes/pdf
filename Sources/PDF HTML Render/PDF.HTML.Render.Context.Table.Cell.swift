#if HTML
    import Geometry
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render
    import WHATWG_HTML

    extension PDF.HTML.Render.Context.Table {

        struct Cell {

            let columns: Range<Int>

            let start: ISO.`32000`.`2`.UserSpace.Width

            let end: ISO.`32000`.`2`.UserSpace.Width

            let height: WHATWG.HTML.RowSpan.Attribute

            let isHeader: Bool
        }
    }
#endif
