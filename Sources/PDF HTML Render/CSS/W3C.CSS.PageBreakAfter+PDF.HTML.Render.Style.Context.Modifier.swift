#if HTML
    import ISO_32000_2
    import PDF_Render

    extension W3C.CSS.PageBreakAfter: PDF.HTML.Render.Style.Context.Modifier {
        func apply(to context: inout PDF.HTML.Render.Context) {
            switch self {
            case .avoid:

                context.avoidPageBreakAfter = true

            case .always, .left, .right:

                context.forcePageBreakAfter = true

            case .auto, .global:
                break
            }
        }
    }
#endif
