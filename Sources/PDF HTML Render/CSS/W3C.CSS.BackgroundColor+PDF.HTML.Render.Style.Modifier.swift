#if HTML
    import IEC
    import IEC_61966_2_1
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Graphics
    import PDF_Render

    extension W3C.CSS.BackgroundColor: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .color(let color):
                if let srgb = ISO.`32000`.`2`.Color.sRGB(color) {
                    context.style.markup = .highlight(.rgb(red: srgb.r, green: srgb.g, blue: srgb.b))
                }

            case .global:

                break
            }
        }
    }
#endif
