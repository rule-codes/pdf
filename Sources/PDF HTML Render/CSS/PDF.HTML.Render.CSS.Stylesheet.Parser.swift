#if HTML
    import PDF_Render
    import Standard_Library_Extensions

    extension PDF.HTML.Render.CSS.Stylesheet {

        struct Parser {

            private var rest: Substring.UTF8View

            private init(source: String) {
                self.rest = source[...].utf8
            }
        }
    }

    extension PDF.HTML.Render.CSS.Stylesheet.Parser {

        static func parse(_ source: String) -> PDF.HTML.Render.CSS.Stylesheet {
            var parser = Self(source: source)
            return parser.parseStylesheet()
        }

        private mutating func parseStylesheet() -> PDF.HTML.Render.CSS.Stylesheet {
            var rules: [PDF.HTML.Render.CSS.Rule] = []
            rules.reserveCapacity(rest.count { $0 == UInt8(ascii: "}") })
            skipNoise()
            while let next = rest.first {
                if next == UInt8(ascii: "@") {
                    parseAtRule(into: &rules)
                } else if let rule = parseRuleSet(mediaContext: .unconditional) {
                    rules.append(rule)
                } else {
                    advance()
                }
                skipNoise()
            }
            return PDF.HTML.Render.CSS.Stylesheet(rules: rules)
        }

        private mutating func parseAtRule(into rules: inout [PDF.HTML.Render.CSS.Rule]) {
            advance()
            guard take(while: Self.isName).lowercased() == "media" else {
                skipAtRuleBody()
                return
            }

            let media = Self.classifyMediaQuery(take { $0 != UInt8(ascii: "{") })
            advance()
            skipNoise()
            while let next = rest.first, next != UInt8(ascii: "}") {
                if next == UInt8(ascii: "@") {
                    parseAtRule(into: &rules)
                } else if let rule = parseRuleSet(mediaContext: media) {
                    rules.append(rule)
                } else if rest.first == UInt8(ascii: ";") {
                    advance()
                }
                skipNoise()
            }
            advance()
        }

        private mutating func skipAtRuleBody() {
            _ = take { $0 != UInt8(ascii: ";") && $0 != UInt8(ascii: "{") }
            guard rest.popFirst() == UInt8(ascii: "{") else { return }
            var open = [UInt8(ascii: "{")]
            while !open.isEmpty, let next = rest.popFirst() {
                if next == UInt8(ascii: "{") {
                    open.append(next)
                } else if next == UInt8(ascii: "}") {
                    _ = open.popLast()
                }
            }
        }

        private mutating func parseRuleSet(
            mediaContext: PDF.HTML.Render.CSS.Media
        ) -> PDF.HTML.Render.CSS.Rule? {
            let selectors = take { $0 != UInt8(ascii: "{") && $0 != UInt8(ascii: "}") && $0 != UInt8(ascii: ";") }
            guard rest.first == UInt8(ascii: "{") else { return nil }
            advance()
            let declarations = parseDeclarations()
            advance()

            return PDF.HTML.Render.CSS.Rule(
                selectors: parseSelectorList(selectors),
                declarations: declarations,
                mediaContext: mediaContext
            )
        }

        private func parseSelectorList(_ raw: String) -> [PDF.HTML.Render.CSS.Selector] {
            raw.split(separator: ",", omittingEmptySubsequences: false)
                .map { classifySelector(String($0.trimming(where: \.isWhitespace))) }
        }

        private func classifySelector(_ raw: String) -> PDF.HTML.Render.CSS.Selector {
            if raw == "*" { return .universal }
            guard raw.first?.isLetter == true,
                !raw.contains(where: { ".#[]:>+~&*".contains($0) || $0.isWhitespace })
            else { return .unsupported(raw) }
            return .type(raw.lowercased())
        }

        private mutating func parseDeclarations() -> [PDF.HTML.Render.CSS.Declaration] {
            var declarations: [PDF.HTML.Render.CSS.Declaration] = []
            declarations.reserveCapacity(rest.prefix { $0 != UInt8(ascii: "}") }.count { $0 == UInt8(ascii: ":") })
            skipNoise()
            while let next = rest.first, next != UInt8(ascii: "}") {
                if let declaration = parseDeclaration() {
                    declarations.append(declaration)
                } else {
                    _ = take { $0 != UInt8(ascii: ";") && $0 != UInt8(ascii: "}") }
                }
                if rest.first == UInt8(ascii: ";") { advance() }
                skipNoise()
            }
            return declarations
        }

        private mutating func parseDeclaration() -> PDF.HTML.Render.CSS.Declaration? {
            let property = take(while: Self.isName).lowercased()
            guard !property.isEmpty else { return nil }

            _ = take { $0 == UInt8(ascii: " ") || $0 == UInt8(ascii: "\t") }
            guard rest.first == UInt8(ascii: ":") else { return nil }
            advance()

            return PDF.HTML.Render.CSS.Declaration(
                property: property,
                value: String(readDeclarationValue().trimming(where: \.isWhitespace))
            )
        }

        private mutating func readDeclarationValue() -> String {
            var open: [UInt8] = []
            var quote: UInt8?
            return take { character in
                if let mark = quote {
                    if character == mark { quote = nil }
                } else if character == UInt8(ascii: "\"") || character == UInt8(ascii: "'") {
                    quote = character
                } else if character == UInt8(ascii: "(") {
                    open.append(character)
                } else if character == UInt8(ascii: ")") {
                    _ = open.popLast()
                } else if open.isEmpty {
                    return character != UInt8(ascii: ";") && character != UInt8(ascii: "}")
                }
                return true
            }
        }

        internal static func classifyMediaQuery(_ query: String) -> PDF.HTML.Render.CSS.Media {
            let parts = query.lowercased().split(separator: ",")
            var hasScreen = false
            var hasOther = false

            for part in parts {
                let words = part.split(whereSeparator: \.isWhitespace)
                let negated = words.first == "not"
                let type = negated || words.first == "only" ? words.dropFirst().first : words.first
                guard let type, !type.hasPrefix("(") else { continue }

                if (type == "print" || type == "all") != negated { return .printIncludes }
                if type == "screen" {
                    hasScreen = true
                } else {
                    hasOther = true
                }
            }

            if hasOther { return .other }
            return hasScreen ? .screenOnly : .bareFeature
        }

        private static func isWhitespace(_ byte: UInt8) -> Bool {
            byte == UInt8(ascii: " ") || (0x09...0x0D).contains(byte)
        }

        private static func isName(_ byte: UInt8) -> Bool {
            switch byte {
            case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"),
                UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "-"), 0x80...:
                true

            default:
                false
            }
        }

        private mutating func advance() {
            rest = rest.dropFirst()
        }

        private mutating func take(while predicate: (UInt8) -> Bool) -> String {
            let taken = rest.prefix(while: predicate)
            rest = rest.dropFirst(taken.count)
            return String(Substring(taken))
        }

        private mutating func skipNoise() {
            while let next = rest.first {
                if Self.isWhitespace(next) {
                    advance()
                } else if next == UInt8(ascii: "/"), rest.dropFirst().first == UInt8(ascii: "*") {
                    rest = rest.dropFirst(2)
                    skipComment()
                } else {
                    return
                }
            }
        }

        private mutating func skipComment() {
            while let next = rest.popFirst() {
                if next == UInt8(ascii: "*"), rest.first == UInt8(ascii: "/") {
                    advance()
                    return
                }
            }
        }
    }
#endif
