#if HTML
    import ISO_32000_2
    import PDF_Render

    extension W3C.CSS.BorderCollapse: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {

        }
    }
#endif
