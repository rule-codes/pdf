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
                    let width = pdfBorderWidth(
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
#endif
