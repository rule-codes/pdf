#if HTML
    import PDF_Render

    extension W3C.CSS.PageBreakInside: PDF.HTML.Render.Style.Context.Modifier {
        func apply(to context: inout PDF.HTML.Render.Context) {
            switch self {
            case .avoid:

                context.avoidPageBreakInside = true

            case .auto, .global:

                break
            }
        }
    }
#endif
