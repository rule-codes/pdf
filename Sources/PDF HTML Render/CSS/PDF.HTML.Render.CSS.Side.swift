#if HTML
    import ISO_32000_2
    import PDF_Render
    import Standard_Library_Extensions

    extension PDF.HTML.Render.CSS {

        protocol Side: W3C.CSS.Property {

            static func applyParsedShorthand(
                width: W3C.CSS.BorderWidth?,
                style: W3C.CSS.LineStyle?,
                color: W3C.CSS.Color?,
                to context: inout PDF.HTML.Render.Context
            )
        }
    }

    internal func parseBorderShorthand(
        _ value: String
    ) -> (
        width: W3C.CSS.BorderWidth?,
        style: W3C.CSS.LineStyle?,
        color: W3C.CSS.Color?
    ) {
        let tokens = tokenizeBorderShorthand(value)
        var width: W3C.CSS.BorderWidth?
        var style: W3C.CSS.LineStyle?
        var color: W3C.CSS.Color?

        for token in tokens {
            if style == nil, let s = W3C.CSS.LineStyle(rawValue: token) {
                style = s
                continue
            }
            if width == nil, let w = parseBorderWidthToken(token) {
                width = w
                continue
            }
            if color == nil, let c = parseColorToken(token) {
                color = c
                continue
            }
        }

        return (width: width, style: style, color: color)
    }

    private func tokenizeBorderShorthand(_ value: String) -> [String] {
        var result: [String] = []
        result.reserveCapacity(value.count { $0.isWhitespace } + 1)
        var current = ""
        var depth = 0
        for ch in value {
            if ch == "(" {
                depth += 1
                current.append(ch)
                continue
            }
            if ch == ")" {
                depth -= 1
                current.append(ch)
                continue
            }
            if depth == 0, ch.isWhitespace {
                if !current.isEmpty {
                    result.append(current)
                    current = ""
                }
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { result.append(current) }
        return result
    }

    private func parseBorderWidthToken(_ s: String) -> W3C.CSS.BorderWidth? {
        switch s {
        case "thin", "medium", "thick":
            return parseBorderWidthKeyword(s).map { W3C.CSS.BorderWidth($0) }

        default:
            if let length = parseLengthToken(s) {
                return W3C.CSS.BorderWidth(.length(length))
            }
            return nil
        }
    }

    private func parseBorderWidthKeyword(_ s: String) -> W3C.CSS.BorderWidth.Width? {
        switch s {
        case "thin": return .thin
        case "medium": return .medium
        case "thick": return .thick
        default: return nil
        }
    }

    private func parseLengthToken(_ s: String) -> W3C.CSS.Length? {
        let units: [(suffix: String, unit: W3C.CSS.Length.Unit)] = [
            ("px", .px),
            ("rem", .rem),
            ("em", .em),
            ("pt", .pt),
            ("in", .in),
            ("cm", .cm),
            ("mm", .mm),
        ]
        for (suffix, unit) in units {
            if s.hasSuffix(suffix) {
                let numStr = String(s.dropLast(suffix.count))
                if let num = Double(numStr) {
                    return .length(num, unit)
                }
            }
        }
        return nil
    }

    private func parseColorToken(_ s: String) -> W3C.CSS.Color? {
        if s.hasPrefix("#") {
            return .hex(W3C.CSS.HexColor(String(s.dropFirst())))
        }
        if s.hasPrefix("rgb(") || s.hasPrefix("rgba(") {
            let inside = s.drop(while: { $0 != "(" }).dropFirst().dropLast()
            let parts = inside.split(separator: ",").map {
                $0.trimming(where: { $0.isWhitespace && !$0.isNewline })
            }
            if parts.count == 3,
                let r = Int(parts[0]),
                let g = Int(parts[1]),
                let b = Int(parts[2])
            {
                return .rgb(r, g, b)
            }
            if parts.count == 4,
                let r = Int(parts[0]),
                let g = Int(parts[1]),
                let b = Int(parts[2]),
                let a = Double(parts[3])
            {
                return .rgba(r, g, b, a)
            }
            return nil
        }
        if let named = W3C.CSS.NamedColor(rawValue: s) {
            return .named(named)
        }
        return nil
    }
#endif
