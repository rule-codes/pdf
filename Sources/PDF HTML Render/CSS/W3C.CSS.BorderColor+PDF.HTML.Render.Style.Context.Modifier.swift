#if HTML
    import ISO
    import ISO_32000_2
    import PDF_Render

    extension W3C.CSS.BorderColor: PDF.HTML.Render.Style.Context.Modifier {
        func apply(to context: inout PDF.HTML.Render.Context) {
            guard let topColor,
                let pdfColor = ISO.`32000`.`2`.Color(topColor)
            else { return }

            if context.table != nil {
                context.table?.borderColor = pdfColor
            } else {
                context.pendingTableBorderColor = pdfColor
            }
        }

        private var topColor: W3C.CSS.Color? {
            switch self {
            case .all(let color),
                .verticalHorizontal(let color, _),
                .topHorizontalBottom(let color, _, _),
                .topRightBottomLeft(let color, _, _, _):
                return color

            case .global:
                return nil
            }
        }
    }
#endif
