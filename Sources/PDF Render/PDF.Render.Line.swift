#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Text
    public import PDF

    extension PDF.Render {

        public struct Line: Sendable {
            let metrics: ISO.`32000`.`2`.Font.Metrics
        }
    }

    extension PDF.Render.Line {

        public var height: Multiplier {
            let h = metrics.ascender.underlying - metrics.descender.underlying
            return Multiplier(Double(h) / Double(metrics.unitsPerEm))
        }

        public var normal: Multiplier {
            let h =
                metrics.ascender.underlying - metrics.descender.underlying
                + metrics.leading.underlying
            return Multiplier(Double(h) / Double(metrics.unitsPerEm))
        }
    }
#endif
