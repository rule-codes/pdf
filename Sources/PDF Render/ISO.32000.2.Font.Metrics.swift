#if Render
    public import ISO
    public import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Text
    public import PDF

    extension ISO.`32000`.`2`.Font.Metrics {

        public var line: PDF.Render.Line { PDF.Render.Line(metrics: self) }

        public var bullet: PDF.Render.Glyph {
            PDF.Render.Glyph(scalar: "\u{2022}", metrics: self)
        }
    }
#endif
