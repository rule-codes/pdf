#if HTML
    import PDF_Render

    extension W3C.CSS.BreakBefore: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {

            case .always, .all, .page:
                guard !context.page.isEmpty else { break }
                context.page.new()

            case .left, .right, .recto, .verso:
                guard !context.page.isEmpty else { break }
                context.page.new()

            case .avoid, .avoidPage:
                break

            case .avoidColumn, .column, .avoidRegion, .region:
                break

            case .auto, .global:
                break
            }
        }
    }
#endif
