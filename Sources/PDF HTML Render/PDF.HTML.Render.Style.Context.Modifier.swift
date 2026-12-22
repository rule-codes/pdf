#if HTML
    import PDF_Render

    extension PDF.HTML.Render.Style.Context {

        protocol Modifier {

            func apply(to context: inout PDF.HTML.Render.Context)
        }
    }
#endif
