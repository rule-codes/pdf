#if HTML
    import HTML_CSS
    import ISO_32000_2
    import PDF_Render
    import W3C_CSS_Values

    extension HTML.Style.Raw: PDF.HTML.Render.Style.Context.Modifier
    where PropertyType: PDF.HTML.Render.CSS.Side {
        func apply(to context: inout PDF.HTML.Render.Context) {
            let parts = parseBorderShorthand(self.value)
            PropertyType.applyParsedShorthand(
                width: parts.width,
                style: parts.style,
                color: parts.color,
                to: &context
            )
        }
    }
#endif
