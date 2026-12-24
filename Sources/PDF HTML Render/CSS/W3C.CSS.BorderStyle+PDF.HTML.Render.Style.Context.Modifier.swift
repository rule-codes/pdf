#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension W3C.CSS.BorderStyle: PDF.HTML.Render.Style.Context.Modifier {
        func apply(to context: inout PDF.HTML.Render.Context) {
            guard let topStyle else { return }

            guard topStyle == .none || topStyle == .hidden else { return }

            let zero = ISO.`32000`.`2`.UserSpace.Size<1>(0)
            if context.table != nil {
                context.table?.borderWidth = zero
            } else {
                context.pendingTableBorderWidth = zero
            }
        }

        private var topStyle: W3C.CSS.LineStyle? {
            switch self {
            case .all(let style),
                .verticalHorizontal(let style, _),
                .topHorizontalBottom(let style, _, _),
                .topRightBottomLeft(let style, _, _, _):
                return style

            case .global:
                return nil
            }
        }
    }
#endif
