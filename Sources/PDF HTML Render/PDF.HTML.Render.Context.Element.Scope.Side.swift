#if HTML
    import Geometry
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import PDF_Render
    import W3C_CSS_Values

    extension PDF.HTML.Render.Context.Element.Scope {
        struct Side: Sendable {
            let width: ISO.`32000`.`2`.UserSpace.Size<1>
            let style: W3C.CSS.LineStyle
            let color: ISO.`32000`.`2`.Color
        }
    }
#endif
