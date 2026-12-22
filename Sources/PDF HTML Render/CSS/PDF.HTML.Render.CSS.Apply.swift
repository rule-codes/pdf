#if HTML
    import PDF_Render
    import Space
    import Standard_Library_Extensions
    import W3C_CSS_Fonts
    import W3C_CSS_Text
    import W3C_CSS_Values

    extension PDF.HTML.Render.CSS {

        enum Apply {}
    }

    extension PDF.HTML.Render.CSS.Apply {

        static func apply(
            declaration: PDF.HTML.Render.CSS.Declaration,
            to context: inout PDF.HTML.Render.Context
        ) {
            switch declaration.property {
            case "line-height":
                applyLineHeight(declaration.value, to: &context)

            case "font-size":
                applyFontSize(declaration.value, to: &context)

            case "font-weight":
                applyFontWeight(declaration.value, to: &context)

            default:

                break
            }
        }

        private static func applyLineHeight(
            _ value: String,
            to context: inout PDF.HTML.Render.Context
        ) {
            let configuration = context.configuration
            let trimmed = String(value.trimming(where: \.isWhitespace))
            if trimmed == "normal" {
                W3C.CSS.LineHeight.normal.apply(
                    to: &context.pdf,
                    configuration: configuration
                )
                return
            }
            if trimmed.hasSuffix("%") {
                let raw = String(trimmed.dropLast())
                if let v = Double(raw) {
                    let pct = W3C.CSS.Percentage(v)
                    let modifier = W3C.CSS.LineHeight.lengthPercentage(.percentage(pct))
                    modifier.apply(to: &context.pdf, configuration: configuration)
                }
                return
            }
            if let v = Double(trimmed) {
                W3C.CSS.LineHeight.multiple(v).apply(
                    to: &context.pdf,
                    configuration: configuration
                )
                return
            }

        }

        private static func applyFontSize(
            _ value: String,
            to context: inout PDF.HTML.Render.Context
        ) {
            let configuration = context.configuration
            guard let modifier = parseFontSize(value) else { return }
            modifier.apply(to: &context.pdf, configuration: configuration)
        }

        internal static func parseFontSize(_ value: String) -> W3C.CSS.FontSize? {
            let trimmed = String(value.trimming(where: \.isWhitespace))

            switch trimmed {
            case "xx-small": return .xxSmall
            case "x-small": return .xSmall
            case "small": return .small
            case "medium": return .medium
            case "large": return .large
            case "x-large": return .xLarge
            case "xx-large": return .xxLarge
            case "xxx-large": return .xxxLarge
            case "smaller": return .smaller
            case "larger": return .larger

            default:
                break
            }

            if trimmed.hasSuffix("%") {
                let raw = String(trimmed.dropLast())
                if let v = Double(raw) {
                    return .lengthPercentage(.percentage(W3C.CSS.Percentage(v)))
                }
                return nil
            }

            return parseLengthAsFontSize(trimmed)
        }

        private static func parseLengthAsFontSize(_ s: String) -> W3C.CSS.FontSize? {

            var idx = s.startIndex
            if idx < s.endIndex, s[idx] == "+" || s[idx] == "-" {
                idx = s.index(after: idx)
            }
            while idx < s.endIndex, s[idx].isNumber { idx = s.index(after: idx) }
            if idx < s.endIndex, s[idx] == "." {
                idx = s.index(after: idx)
                while idx < s.endIndex, s[idx].isNumber { idx = s.index(after: idx) }
            }
            let numStr = String(s[s.startIndex..<idx])
            let unitStr = String(s[idx..<s.endIndex]).lowercased()
            guard let num = Double(numStr) else { return nil }
            guard let unit = W3C.CSS.Length.Unit(rawValue: unitStr) else { return nil }
            return .lengthPercentage(.length(.length(num, unit)))
        }

        private static func applyFontWeight(
            _ value: String,
            to context: inout PDF.HTML.Render.Context
        ) {
            let configuration = context.configuration
            let trimmed = String(value.trimming(where: \.isWhitespace))
            let modifier: W3C.CSS.FontWeight?
            switch trimmed {
            case "normal": modifier = .normal
            case "bold": modifier = .bold
            case "bolder": modifier = .bolder
            case "lighter": modifier = .lighter

            default:
                modifier =
                    if let n = Int(trimmed) {
                        .number(n)
                    } else {
                        nil
                    }
            }
            modifier?.apply(to: &context.pdf, configuration: configuration)
        }
    }
#endif
