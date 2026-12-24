#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import PDF_Render

    extension W3C.CSS.Border: PDF.HTML.Render.Style.Context.Modifier {
        func apply(to context: inout PDF.HTML.Render.Context) {
            switch self {
            case .properties(let width, let style, let color):
                let baseFontSize = context.configuration.text.size
                let currentSize = context.pdf.style.size

                let pdfColor: ISO.`32000`.`2`.Color? = color.flatMap { ISO.`32000`.`2`.Color($0) }
                let declaredWidth: ISO.`32000`.`2`.UserSpace.Size<1>? = width.flatMap {
                    pdfBorderWidth(
                        from: $0,
                        currentSize: currentSize,
                        baseFontSize: baseFontSize
                    )
                }
                let effectiveWidth: ISO.`32000`.`2`.UserSpace.Size<1>?
                effectiveWidth =
                    if let style, style == .none || style == .hidden {
                        .init(0)
                    } else {
                        declaredWidth
                    }

                if context.table != nil {
                    if let w = effectiveWidth { context.table?.borderWidth = w }
                    if let c = pdfColor { context.table?.borderColor = c }
                } else {
                    if let w = effectiveWidth { context.pendingTableBorderWidth = w }
                    if let c = pdfColor { context.pendingTableBorderColor = c }
                }

            case .global:
                break
            }
        }
    }
#endif
