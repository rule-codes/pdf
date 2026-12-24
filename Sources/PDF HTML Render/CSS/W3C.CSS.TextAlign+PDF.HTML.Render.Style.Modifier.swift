#if HTML
    import ISO_32000_2
    import Layout
    import PDF_Render

    extension W3C.CSS.TextAlign: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .left, .start:
                context.style.alignment = .leading

            case .center:
                context.style.alignment = .center

            case .right, .end:
                context.style.alignment = .trailing

            case .justify:

                context.style.alignment = .leading

            default:
                break
            }
        }
    }
#endif
