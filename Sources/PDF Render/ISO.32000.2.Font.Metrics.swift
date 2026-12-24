#if Render
    import Cardinal
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Text
    public import PDF

    extension ISO.`32000`.`2`.Font.Metrics {

        public var lineHeight: ISO.`32000`.`2`.FontDesign.Height {
            ascender - descender
        }

        public var normalLineHeight: ISO.`32000`.`2`.FontDesign.Height {
            ascender - descender + leading
        }

        public func lineHeight(
            atSize fontSize: ISO.`32000`.`2`.UserSpace.Size<1>
        ) -> ISO.`32000`.`2`.UserSpace.Height {
            lineHeight.scaled(by: fontSize, unitsPerEm: Cardinal(UInt(clamping: unitsPerEm)))
        }

        public func normalLineHeight(
            atSize fontSize: ISO.`32000`.`2`.UserSpace.Size<1>
        ) -> ISO.`32000`.`2`.UserSpace.Height {
            normalLineHeight.scaled(by: fontSize, unitsPerEm: Cardinal(UInt(clamping: unitsPerEm)))
        }

        public var line: PDF.Render.Line { PDF.Render.Line(metrics: self) }

        public var bullet: PDF.Render.Glyph {
            PDF.Render.Glyph(scalar: "\u{2022}", metrics: self)
        }
    }
#endif
