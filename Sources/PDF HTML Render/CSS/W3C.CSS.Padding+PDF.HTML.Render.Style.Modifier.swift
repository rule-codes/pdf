#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    extension W3C.CSS.Padding: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {
            let currentSize = context.style.size

            switch self {
            case .all(let lp):
                let size = ISO.`32000`.`2`.UserSpace.Size<1>(
                    lp,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                context.padding.top = size.height
                context.padding.right = size.width
                context.padding.bottom = size.height
                context.padding.left = size.width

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
                context.padding.top = vSize.height
                context.padding.right = hSize.width
                context.padding.bottom = vSize.height
                context.padding.left = hSize.width

            case .topHorizontalBottom(let top, let horizontal, let bottom):
                let topSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    top,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                let hSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    horizontal,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                let bottomSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    bottom,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                context.padding.top = topSize.height
                context.padding.right = hSize.width
                context.padding.bottom = bottomSize.height
                context.padding.left = hSize.width

            case .sides(let top, let right, let bottom, let left):
                let topSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    top,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                let rightSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    right,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                let bottomSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    bottom,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                let leftSize = ISO.`32000`.`2`.UserSpace.Size<1>(
                    left,
                    currentSize: currentSize,
                    baseFontSize: configuration.text.size
                )
                context.padding.top = topSize.height
                context.padding.right = rightSize.width
                context.padding.bottom = bottomSize.height
                context.padding.left = leftSize.width

            case .named(let namedSides):
                if let top = namedSides.top {
                    let size = ISO.`32000`.`2`.UserSpace.Size<1>(
                        top,
                        currentSize: currentSize,
                        baseFontSize: configuration.text.size
                    )
                    context.padding.top = size.height
                }
                if let right = namedSides.right {
                    let size = ISO.`32000`.`2`.UserSpace.Size<1>(
                        right,
                        currentSize: currentSize,
                        baseFontSize: configuration.text.size
                    )
                    context.padding.right = size.width
                }
                if let bottom = namedSides.bottom {
                    let size = ISO.`32000`.`2`.UserSpace.Size<1>(
                        bottom,
                        currentSize: currentSize,
                        baseFontSize: configuration.text.size
                    )
                    context.padding.bottom = size.height
                }
                if let left = namedSides.left {
                    let size = ISO.`32000`.`2`.UserSpace.Size<1>(
                        left,
                        currentSize: currentSize,
                        baseFontSize: configuration.text.size
                    )
                    context.padding.left = size.width
                }

            case .global:

                break
            }
        }
    }
#endif
