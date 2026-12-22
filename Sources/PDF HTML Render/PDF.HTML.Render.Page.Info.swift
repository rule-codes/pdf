#if HTML
    extension PDF.HTML.Render.Page {

        @frozen public struct Info {

            public let number: Int

            public let count: Int

            public let section: String?

            public let title: String?

            // swift-linter:disable:next raw concept
            // REASON: the document date as display text for a page header or footer, passed through from PDF.HTML.Render.Configuration.date; the author's own wording, so ISO_8601.CalendarDate and Gregorian.Date would refuse or reformat it.
            public let date: String?

            init(
                number: Int,
                count: Int,
                section: String? = nil,
                title: String? = nil,
                // swift-linter:disable:next raw concept
                // REASON: the document date as display text for a page header or footer, passed through from PDF.HTML.Render.Configuration.date; the author's own wording, so ISO_8601.CalendarDate and Gregorian.Date would refuse or reformat it.
                date: String? = nil
            ) {
                self.number = number
                self.count = count
                self.section = section
                self.title = title
                self.date = date
            }
        }
    }

    extension PDF.HTML.Render.Page.Info: Swift.Equatable {}
    extension PDF.HTML.Render.Page.Info: Swift.Hashable {}
#endif
