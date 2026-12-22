#if HTML
    extension PDF.HTML.Render.Context.Table.Header {

        struct Cell: Sendable {
            let text: String
            let colspan: Int

            init(text: String, colspan: Int = 1) {
                self.text = text
                self.colspan = colspan
            }
        }
    }
#endif
