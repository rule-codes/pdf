#if HTML
    import ISO_32000_9_Text
    import PDF_Render

    extension W3C.CSS.FontWeight: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .bold, .bolder:
                context.style.font = context.style.font.bold

            case .number(let weight) where weight >= 600:
                context.style.font = context.style.font.bold

            case .normal, .lighter:

                break

            case .number:

                break

            case .global:

                break
            }
        }
    }
#endif
