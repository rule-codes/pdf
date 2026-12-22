#if HTML
    import PDF_Render

    extension PDF.HTML.Render.CSS {

        struct Declaration: Sendable, Equatable {

            var property: String

            var value: String
        }
    }
#endif
