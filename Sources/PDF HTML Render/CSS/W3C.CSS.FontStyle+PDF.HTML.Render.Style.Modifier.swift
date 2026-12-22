#if HTML
    import ISO_32000_9_Text
    import PDF_Render

    extension W3C.CSS.FontStyle: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .italic, .oblique, .obliqueAngle:
                context.style.font = context.style.font.italic

            case .normal:

                break

            case .global:

                break
            }
        }
    }
#endif
