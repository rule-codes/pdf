#if Render
    extension PDF.Render {

        public struct Mode: Sendable, Equatable {

            public var preformatted: Bool = false

            public var nowrap: Bool = false

            public var collapsesLineBreaks: Bool = false

            public var measurement: Bool = false

            package var extent: Extent?

            public internal(set) var breaks: Int = 0
            public init() {}
        }
    }

    extension PDF.Render.Mode: Swift.Hashable {}
#endif
