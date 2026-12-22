#if HTML
    import ISO_32000
    import PDF_Render

    extension W3C.CSS.ListStylePosition: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {

        }
    }
#endif
