#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render
    import Space

    extension W3C.CSS.Width: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .lengthPercentage(.percentage(.literal(let percent))):

                context.constraint.width =
                    context.layout.box.width
                    * Scale::Scale(PDF.HTML.Render.CSS.supported(percent / 100.0))

            case .lengthPercentage(let lp):

                let currentSize = context.style.size
                let size = ISO.`32000`.`2`.UserSpace.Size<1>(
                    lp,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                context.constraint.width = size.width

            case .auto:

                context.constraint.width = nil

            case .maxContent, .minContent, .fitContent, .fitContentLength, .stretch:

                context.constraint.width = nil

            case .global:

                break
            }
        }
    }
#endif
