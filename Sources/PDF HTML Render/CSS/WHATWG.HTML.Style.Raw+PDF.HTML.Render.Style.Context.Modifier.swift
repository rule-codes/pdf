#if HTML
    import CSS_HTML_Render
    import ISO_32000
    import PDF_Render
    import W3C_CSS_Values

    extension WHATWG.HTML.Style.Raw: PDF.HTML.Render.Style.Context.Modifier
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
