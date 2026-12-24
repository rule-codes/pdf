#if Render
    public import PDF

    extension PDF.Render.Line {

        public struct Multiplier: Sendable {
            public let value: Double

            public init(_ value: Double) {
                self.value = value
            }
        }
    }

    extension PDF.Render.Line.Multiplier: Swift.Equatable {}
    extension PDF.Render.Line.Multiplier: Swift.Hashable {}
#endif
