#if HTML
    import PDF_Render

    extension PDF.HTML.Render.Style {

        protocol Modifier {

            func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration)
        }
    }
#endif
