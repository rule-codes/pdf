#if HTML
    public import Calendar
    public import Calendar_Gregorian

    extension PDF.HTML.Render.Page {

        @frozen public struct Info {

            public let number: Int

            public let count: Int

            public let section: String?

            public let title: String?

            public let date: Calendar.Gregorian.Date?

            init(
                number: Int,
                count: Int,
                section: String? = nil,
                title: String? = nil,
                date: Calendar.Gregorian.Date? = nil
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
