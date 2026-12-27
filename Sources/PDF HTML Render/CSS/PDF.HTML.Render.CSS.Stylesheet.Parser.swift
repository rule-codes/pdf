#if HTML
    import PDF_Render
    import Standard_Library_Extensions

    extension PDF.HTML.Render.CSS.Stylesheet {

        struct Parser {

            private var rest: ArraySlice<Character>

            private init(source: String) {
                self.rest = ArraySlice(source)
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
            rules.reserveCapacity(rest.count { $0 == "}" })
            skipNoise()
            while let next = rest.first {
                if next == "@" {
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
            guard take(while: { $0.isLetter || $0 == "-" }).lowercased() == "media" else {
                skipAtRuleBody()
                return
            }

            let media = Self.classifyMediaQuery(take { $0 != "{" })
            advance()
            skipNoise()
            while let next = rest.first, next != "}" {
                if next == "@" {
                    parseAtRule(into: &rules)
                } else if let rule = parseRuleSet(mediaContext: media) {
                    rules.append(rule)
                } else if rest.first == ";" {
                    advance()
                }
                skipNoise()
            }
            advance()
        }

        private mutating func skipAtRuleBody() {
            _ = take { $0 != ";" && $0 != "{" }
            guard rest.popFirst() == "{" else { return }
            var open: [Character] = ["{"]
            while !open.isEmpty, let next = rest.popFirst() {
                if next == "{" {
                    open.append(next)
                } else if next == "}" {
                    _ = open.popLast()
                }
            }
        }

        private mutating func parseRuleSet(
            mediaContext: PDF.HTML.Render.CSS.Media
        ) -> PDF.HTML.Render.CSS.Rule? {
            let selectors = take { $0 != "{" && $0 != "}" && $0 != ";" }
            guard rest.first == "{" else { return nil }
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
            declarations.reserveCapacity(rest.prefix { $0 != "}" }.count { $0 == ":" })
            skipNoise()
            while let next = rest.first, next != "}" {
                if let declaration = parseDeclaration() {
                    declarations.append(declaration)
                } else {
                    _ = take { $0 != ";" && $0 != "}" }
                }
                if rest.first == ";" { advance() }
                skipNoise()
            }
            return declarations
        }

        private mutating func parseDeclaration() -> PDF.HTML.Render.CSS.Declaration? {
            let property = take { $0.isLetter || $0.isNumber || $0 == "-" }.lowercased()
            guard !property.isEmpty else { return nil }

            _ = take { $0 == " " || $0 == "\t" }
            guard rest.first == ":" else { return nil }
            advance()

            return PDF.HTML.Render.CSS.Declaration(
                property: property,
                value: String(readDeclarationValue().trimming(where: \.isWhitespace))
            )
        }

        private mutating func readDeclarationValue() -> String {
            var open: [Character] = []
            var quote: Character?
            return take { character in
                if let mark = quote {
                    if character == mark { quote = nil }
                } else if character == "\"" || character == "'" {
                    quote = character
                } else if character == "(" {
                    open.append(character)
                } else if character == ")" {
                    _ = open.popLast()
                } else if open.isEmpty {
                    return character != ";" && character != "}"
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

        private mutating func advance() {
            rest = rest.dropFirst()
        }

        private mutating func take(while predicate: (Character) -> Bool) -> String {
            let taken = rest.prefix(while: predicate)
            rest = rest.dropFirst(taken.count)
            return String(taken)
        }

        private mutating func skipNoise() {
            while let next = rest.first {
                if next.isWhitespace {
                    advance()
                } else if next == "/", rest.dropFirst().first == "*" {
                    rest = rest.dropFirst(2)
                    skipComment()
                } else {
                    return
                }
            }
        }

        private mutating func skipComment() {
            while let next = rest.popFirst() {
                if next == "*", rest.first == "/" {
                    advance()
                    return
                }
            }
        }
    }
#endif
