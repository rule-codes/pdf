#if HTML
    import ISO_32000_2
    import PDF_Render

    extension W3C.CSS.WhiteSpace: PDF.HTML.Render.Style.Modifier {
        func apply(to context: inout PDF.Render, configuration: PDF.HTML.Render.Configuration) {

            switch self {
            case .normal:
                context.mode.preformatted = false
                context.mode.nowrap = false

            case .nowrap:
                context.mode.preformatted = false
                context.mode.nowrap = true

            case .pre:
                context.mode.preformatted = true
                context.mode.nowrap = true

            case .preWrap, .breakSpaces:
                context.mode.preformatted = true
                context.mode.nowrap = false

            case .preLine:
                context.mode.preformatted = false
                context.mode.nowrap = false

            case .global:
                break
            }
        }
    }
#endif
