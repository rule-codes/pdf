#if HTML
    import PDF_Render

    extension PDF.HTML.Render.CSS {

        struct Stylesheet: Sendable, Equatable {

            var rules: [Rule]

            init(rules: [Rule] = []) {
                self.rules = rules
            }
        }
    }
#endif
