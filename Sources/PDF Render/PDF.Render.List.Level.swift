#if Render
    extension PDF.Render.List {

        public struct Level: Sendable {

            public let type: PDF.Render.List

            internal var items: Int = 0

            public init(type: PDF.Render.List) {
                self.type = type
            }
        }
    }

    extension PDF.Render.List.Level {

        mutating func next(from start: Int) -> Int128 {
            let number = Int128(start) + Int128(items)
            items += 1
            return number
        }
    }

    extension PDF.Render.List.Level: Swift.Equatable {}
    extension PDF.Render.List.Level: Swift.Hashable {}
#endif
