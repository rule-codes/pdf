#if HTML
    import Geometry
    import HTML_CSS
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render
    import W3C_CSS_Values

    extension W3C.CSS.BorderBottom: PDF.HTML.Render.Style.Context.Modifier {
        func apply(to context: inout PDF.HTML.Render.Context) {
            guard case .properties(let properties) = self else { return }

            let style = properties.style ?? .none
            guard style != .none, style != .hidden else { return }

            let baseFontSize = context.configuration.text.size
            let currentSize = context.pdf.style.size

            guard
                let width = properties.width.flatMap({
                    pdfBorderWidth(
                        from: $0,
                        currentSize: currentSize,
                        baseFontSize: baseFontSize
                    )
                }), width != ISO.`32000`.`2`.UserSpace.Size<1>(0)
            else { return }

            guard let cssColor = properties.color,
                let pdfColor = ISO.`32000`.`2`.Color(cssColor)
            else { return }

            context.pendingSideBorderBottom = .init(
                width: width,
                style: style,
                color: pdfColor
            )
        }
    }
#endif
