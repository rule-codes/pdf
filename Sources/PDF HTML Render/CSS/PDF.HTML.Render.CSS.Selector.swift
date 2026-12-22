#if HTML
    import PDF_Render

    extension PDF.HTML.Render.CSS {

        enum Selector: Sendable, Equatable {

            case type(String)

            case universal

            case unsupported(String)
        }
    }
#endif
