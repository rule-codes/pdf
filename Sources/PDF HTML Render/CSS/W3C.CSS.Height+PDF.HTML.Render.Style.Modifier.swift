#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension W3C.CSS.Height: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            switch self {
            case .lengthPercentage(let lp):
                let currentSize = context.style.size
                let size = ISO.`32000`.`2`.UserSpace.Size<1>(
                    lp,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                context.constraint.height = size.height

            case .auto:

                context.constraint.height = nil

            case .maxContent, .minContent, .fitContent, .fitContentLength, .stretch:

                context.constraint.height = nil

            case .global:

                break
            }
        }
    }
#endif
