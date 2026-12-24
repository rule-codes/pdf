#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension W3C.CSS.Margin: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            let currentSize = context.style.size

            switch self {
            case .auto:

                context.margin.top = nil
                context.margin.right = nil
                context.margin.bottom = nil
                context.margin.left = nil

            case .all(let lp):
                let size = ISO.`32000`.`2`.UserSpace.Size<1>(
                    lp,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                context.margin.top = size.height
                context.margin.right = size.width
                context.margin.bottom = size.height
                context.margin.left = size.width

            case .verticalHorizontal(let vertical, let horizontal):
                let vSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    vertical,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                let hSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    horizontal,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                context.margin.top = vSize.height
                context.margin.right = hSize.width
                context.margin.bottom = vSize.height
                context.margin.left = hSize.width

            case .topHorizontalBottom(let top, let horizontal, let bottom):
                top.apply(to: &context, configuration: configuration)
                let hSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    horizontal,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                context.margin.right = hSize.width
                context.margin.left = hSize.width
                bottom.apply(to: &context, configuration: configuration)

            case .sides(let top, let right, let bottom, let left):
                top.apply(to: &context, configuration: configuration)
                right.apply(to: &context, configuration: configuration)
                bottom.apply(to: &context, configuration: configuration)
                left.apply(to: &context, configuration: configuration)

            case .global:

                break
            }
        }
    }
#endif
