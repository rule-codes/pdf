#if HTML
    import ISO
    import PDF_Render

    extension W3C.CSS.Color.Property: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .color(let color):
                context.style.color = ISO.`32000`.`2`.Color(color) ?? context.style.color

            case .global:

                break
            }
        }
    }
#endif
