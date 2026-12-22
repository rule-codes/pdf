#if HTML
    import PDF_Render

    extension W3C.CSS.BreakAfter: PDF.HTML.Render.Style.Context.Modifier {
        func apply(to context: inout PDF.HTML.Render.Context) {
            switch self {

            case .avoid, .avoidPage:
                context.avoidPageBreakAfter = true

            case .always, .all, .page, .left, .right, .recto, .verso:
                context.forcePageBreakAfter = true

            case .avoidColumn, .column, .avoidRegion, .region:
                break

            case .auto, .global:
                break
            }
        }
    }
#endif
