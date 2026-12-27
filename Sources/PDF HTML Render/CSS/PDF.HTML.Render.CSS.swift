#if HTML
    import PDF_Render
    import W3C_CSS_Values

    extension PDF.HTML.Render {

        enum CSS {}
    }

    extension PDF.HTML.Render.CSS {

        private static let limit = 1_000_000_000.0

        static func supported(_ value: Double) -> Double {
            value.isNaN ? 0 : min(max(value, -limit), limit)
        }

        static func number(_ text: some StringProtocol) -> Double? {
            guard text.allSatisfy({ !$0.isLetter || $0 == "e" || $0 == "E" }) else { return nil }
            return Double(text)
        }

        static func length(_ text: some StringProtocol) -> W3C.CSS.Length? {
            let digits = text.prefix { !$0.isLetter }
            guard let value = number(digits),
                let unit = W3C.CSS.Length.Unit(rawValue: text.dropFirst(digits.count).lowercased())
            else { return nil }
            return .length(value, unit)
        }
    }
#endif
