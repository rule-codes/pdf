#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension W3C.CSS.BorderWidth: PDF.HTML.Render.Style.Context.Modifier {
        func apply(to context: inout PDF.HTML.Render.Context) {
            switch self {
            case .values(let values):
                let baseFontSize = context.configuration.text.size
                let currentSize = context.pdf.style.size
                guard
                    let width = pdfWidth(
                        fromKeyword: values.top,
                        currentSize: currentSize,
                        baseFontSize: baseFontSize
                    )
                else { return }

                if context.table != nil {
                    context.table?.borderWidth = width
                } else {
                    context.pendingTableBorderWidth = width
                }

            case .global:
                break
            }
        }
    }

    private func pdfWidth(
        fromKeyword keyword: W3C.CSS.BorderWidth.Width,
        currentSize: ISO.`32000`.`2`.UserSpace.Size<1>,
        baseFontSize: ISO.`32000`.`2`.UserSpace.Size<1>
    ) -> ISO.`32000`.`2`.UserSpace.Size<1>? {
        switch keyword {
        case .thin: return .init(0.75)
        case .medium: return .init(2.25)
        case .thick: return .init(3.75)

        case .length(let length):
            return ISO.`32000`.`2`.UserSpace.Size<1>(
                length,
                currentSize: currentSize,
                baseFontSize: baseFontSize
            )
        }
    }
#endif
