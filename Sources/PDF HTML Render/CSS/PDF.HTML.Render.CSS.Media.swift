#if HTML
    import PDF_Render

    extension PDF.HTML.Render.CSS {

        enum Media: Sendable, Equatable {
            case unconditional
            case printIncludes
            case screenOnly
            case bareFeature
            case other
        }
    }
#endif
