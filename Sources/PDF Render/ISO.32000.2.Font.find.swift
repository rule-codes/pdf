#if Render
    public import ISO
    public import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Text

    extension ISO.`32000`.`2`.Font {

        public static func find(
            family: Family,
            weight: Weight = .regular,
            style: Style = .normal
        ) -> ISO.`32000`.`2`.Font? {
            standard14.first { font in
                font.family == family && font.weight == weight && font.style == style
            }
        }

        public var bold: ISO.`32000`.`2`.Font {
            if weight == .bold { return self }
            return Self.find(family: family, weight: .bold, style: style) ?? self
        }

        public var italic: ISO.`32000`.`2`.Font {
            if style == .italic || style == .oblique { return self }
            let targetStyle: Style = (family == .times) ? .italic : .oblique
            return Self.find(family: family, weight: weight, style: targetStyle) ?? self
        }

        public var regular: ISO.`32000`.`2`.Font {
            Self.find(family: family, weight: .regular, style: .normal) ?? self
        }
    }
#endif
