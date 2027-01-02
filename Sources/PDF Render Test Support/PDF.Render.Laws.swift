#if Render
    public import PDF_Render
    import ISO_32000_2
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text

    extension PDF.Render {
        public enum Laws {}
    }

    extension PDF.Render.Laws {
        public static func renders(_ view: some PDF.Render.View) -> Bool {
            let first = rendered(view)
            let second = rendered(view)
            return first.context.stream.data == second.context.stream.data
                && first.context.finished.count == second.context.finished.count
                && first.failure == second.failure
        }

        private static func rendered(_ view: some PDF.Render.View) -> (context: PDF.Render, failure: PDF.Render.Text.Error?) {
            var context = PDF.Render(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                paper: .letter
            )
            var failure: PDF.Render.Text.Error?
            do throws(PDF.Render.Text.Error) {
                try view.render(context: &context)
            } catch {
                failure = error
            }
            return (context, failure)
        }
    }
#endif
