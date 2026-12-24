#if Render
    import Cardinal
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions
    public import ISO_32000_9_Text
    public import ISO_32000_Annex_D
    public import PDF

    extension PDF.Render {

        public struct Glyph: Sendable {
            let scalar: UnicodeScalar
            let metrics: ISO.`32000`.Font.Metrics
        }
    }

    extension PDF.Render.Glyph {

        public var width: ISO.`32000`.FontDesign.Width {
            get throws(ISO.`32000`.Unencodable) { try metrics.glyphWidth(for: scalar) }
        }

        public func width(
            atSize fontSize: ISO.`32000`.UserSpace.Size<1>
        ) throws(ISO.`32000`.Unencodable) -> ISO.`32000`.UserSpace.Width {
            try width.scaled(by: fontSize, unitsPerEm: Cardinal(UInt(clamping: metrics.unitsPerEm)))
        }
    }
#endif
