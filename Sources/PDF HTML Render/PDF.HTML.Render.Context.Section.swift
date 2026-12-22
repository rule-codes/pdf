#if HTML
    extension PDF.HTML.Render.Context {

        struct Section: Sendable {

            var currentTitle: String?

            var pageTitles: [Int: String] = [:]

            var headings: [PDF.HTML.Render.Heading] = []

            var activeHeading: Pending?

            init() {}
        }
    }

    extension PDF.HTML.Render.Context.Section {
    }
#endif
