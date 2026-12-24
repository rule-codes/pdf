#if Render
    import Cardinal
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Text
    public import PDF

    extension PDF.Render {

        public struct Line: Sendable {
            let metrics: ISO.`32000`.`2`.Font.Metrics
        }
    }

    extension PDF.Render.Line {

        public var height: Multiplier {
            multiplier(of: extent)
        }

        public var normal: Multiplier {
            multiplier(of: extent + metrics.leading)
        }

        public func height(
            atSize fontSize: ISO.`32000`.`2`.UserSpace.Size<1>
        ) -> ISO.`32000`.`2`.UserSpace.Height {
            scaled(extent, to: fontSize)
        }

        public func normal(
            atSize fontSize: ISO.`32000`.`2`.UserSpace.Size<1>
        ) -> ISO.`32000`.`2`.UserSpace.Height {
            scaled(extent + metrics.leading, to: fontSize)
        }

        private var extent: ISO.`32000`.`2`.FontDesign.Height {
            metrics.ascender - metrics.descender
        }

        private func multiplier(of height: ISO.`32000`.`2`.FontDesign.Height) -> Multiplier {
            Multiplier(Double(height.underlying) / Double(metrics.unitsPerEm))
        }

        private func scaled(
            _ height: ISO.`32000`.`2`.FontDesign.Height,
            to fontSize: ISO.`32000`.`2`.UserSpace.Size<1>
        ) -> ISO.`32000`.`2`.UserSpace.Height {
            height.scaled(by: fontSize, unitsPerEm: Cardinal(UInt(clamping: metrics.unitsPerEm)))
        }
    }
#endif
