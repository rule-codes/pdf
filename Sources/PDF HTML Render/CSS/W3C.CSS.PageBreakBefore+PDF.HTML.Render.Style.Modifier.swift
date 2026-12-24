#if HTML
    import ISO_32000_2
    import PDF_Render

    extension W3C.CSS.PageBreakBefore: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .always:

                guard !context.page.isEmpty else { break }
                context.page.new()

            case .auto, .avoid:
                break

            case .left, .right:
                guard !context.page.isEmpty else { break }
                context.page.new()

            case .global:
                break
            }
        }
    }
#endif
