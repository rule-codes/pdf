#if HTML
    import ISO_32000_2
    import PDF_Render
    import Space

    extension W3C.CSS.LineHeight: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .normal:

                context.style.leading = 1.2

            case .multiple(let value):

                context.style.leading = Scale::Scale(PDF.HTML.Render.CSS.supported(value))

            case .lengthPercentage(let lp):
                switch lp {
                case .percentage(.literal(let percent)):
                    context.style.leading = Scale::Scale(PDF.HTML.Render.CSS.supported(percent / 100.0))

                case .percentage(.calculation):

                    break

                case .length:

                    break

                case .calculation:

                    break
                }

            case .global:
                break
            }
        }
    }
#endif
