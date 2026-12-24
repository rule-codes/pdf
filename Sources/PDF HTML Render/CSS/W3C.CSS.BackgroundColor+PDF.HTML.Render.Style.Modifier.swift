#if HTML
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Graphics
    import PDF_Render

    extension W3C.CSS.BackgroundColor: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .color(let color):

                if let pdfColor = ISO.`32000`.`2`.Color(color) {
                    let annotationColor: ISO.`32000`.`2`.Annotation.Color =
                        switch pdfColor {
                        case .gray(let g): .gray(g)
                        case .rgb(let r, let g, let b): .rgb(red: r, green: g, blue: b)

                        case .cmyk(let c, let m, let y, let k):
                            .cmyk(cyan: c, magenta: m, yellow: y, black: k)
                        }
                    context.style.markup = .highlight(annotationColor)
                }

            case .global:

                break
            }
        }
    }
#endif
