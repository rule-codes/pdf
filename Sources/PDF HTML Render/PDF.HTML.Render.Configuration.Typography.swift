#if HTML
    import Space

    extension PDF.HTML.Render.Configuration {

        @frozen public struct Typography: Equatable {

            public var sub: PDF.HTML.Render.Configuration.Script

            public var sup: PDF.HTML.Render.Configuration.Script

            public var small: Scale::Scale<1, Double>

            public init(
                sub: PDF.HTML.Render.Configuration.Script = .init(scale: 0.83, offset: 0.2),
                sup: PDF.HTML.Render.Configuration.Script = .init(scale: 0.83, offset: 0.4),
                small: Scale::Scale<1, Double> = 0.83
            ) {
                self.sub = sub
                self.sup = sup
                self.small = small
            }
        }
    }

    extension PDF.HTML.Render.Configuration.Typography: Swift.Hashable {}
#endif
