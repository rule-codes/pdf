#if HTML
    import ISO_32000_2
    import PDF_Render
    import Standard_Library_Extensions

    extension W3C.CSS.BorderBottom: PDF.HTML.Render.CSS.Side {
        static func applyParsedShorthand(
            width: W3C.CSS.BorderWidth?,
            style: W3C.CSS.LineStyle?,
            color: W3C.CSS.Color?,
            to context: inout PDF.HTML.Render.Context
        ) {
            W3C.CSS.BorderBottom(width: width, style: style, color: color)
                .apply(to: &context)
        }
    }
#endif
