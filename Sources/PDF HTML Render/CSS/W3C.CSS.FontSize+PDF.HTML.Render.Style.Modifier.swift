#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension W3C.CSS.FontSize: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            let currentSize = context.style.size
            switch self {
            case .absoluteSize(let size):
                context.style.size = ISO.`32000`.`2`.UserSpace.Size<1>(
                    size,
                    baseFontSize: configuration.text.size
                )

            case .relativeSize(let size):
                context.style.size = ISO.`32000`.`2`.UserSpace.Size<1>(size, currentSize: currentSize)

            case .lengthPercentage(let lp):
                context.style.size = ISO.`32000`.`2`.UserSpace.Size<1>(
                    lp,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )

            case .math:

                break

            case .global:

                break
            }
        }
    }
#endif
