#if HTML
    import PDF_Render

    extension W3C.CSS.BreakInside: PDF.HTML.Render.Style.Context.Modifier {
        func apply(to context: inout PDF.HTML.Render.Context) {
            switch self {

            case .avoid, .avoidPage:
                context.avoidPageBreakInside = true

            case .avoidColumn, .avoidRegion:
                break

            case .auto, .global:
                break
            }
        }
    }
#endif
