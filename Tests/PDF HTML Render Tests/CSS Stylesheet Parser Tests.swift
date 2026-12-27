#if HTML
    import Binary
    import Testing

    @testable import PDF_HTML_Render

    enum `CSSStylesheetParser Tests` {}

    extension `CSSStylesheetParser Tests` {
        @Suite
        struct `CSSStylesheet Parser Tests` {

            @Test
            func `comments are stripped before parsing rules`() {
                let css = """
                    /* leading comment */
                    html { line-height: 1.5; /* inline comment */ }
                    /* trailing comment */
                    """
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)
                #expect(sheet.rules.count == 1)
                #expect(sheet.rules.first?.selectors == [.type("html")])
                #expect(sheet.rules.first?.declarations.first?.property == "line-height")
                #expect(sheet.rules.first?.declarations.first?.value == "1.5")
            }

            @Test
            func `unterminated comment doesn't crash`() {
                let css = "html { color: red; } /* unterminated"
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)

                #expect(sheet.rules.count == 1)
                #expect(sheet.rules.first?.selectors == [.type("html")])
            }

            @Test
            func `type selectors lowercase`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse("H1 { color: red }")
                #expect(sheet.rules.first?.selectors == [.type("h1")])
            }

            @Test
            func `universal selector classified as universal`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse("* { box-sizing: border-box }")
                #expect(sheet.rules.first?.selectors == [.universal])
            }

            @Test
            func `comma-separated list parses each element`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(
                    "code, pre, tt, kbd, samp { font-family: monospace }"
                )
                let sels = sheet.rules.first?.selectors ?? []
                #expect(
                    sels == [
                        .type("code"), .type("pre"), .type("tt"),
                        .type("kbd"), .type("samp"),
                    ]
                )
            }

            @Test
            func `class selector marked unsupported`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(".foo { color: red }")
                if case .unsupported(let raw) = sheet.rules.first?.selectors.first ?? .unsupported("") {
                    #expect(raw == ".foo")
                } else {
                    Issue.record("Expected .unsupported for class selector")
                }
            }

            @Test
            func `id and attribute and pseudo all unsupported`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(
                    "#bar { color: red } [type=button] { color: green } a:hover { color: blue }"
                )
                #expect(sheet.rules.count == 3)
                for rule in sheet.rules {
                    if case .unsupported = rule.selectors.first ?? .universal {

                    } else {
                        Issue.record("Expected .unsupported for \(rule.selectors)")
                    }
                }
            }

            @Test
            func `pseudo-element ::before unsupported`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse("p::before { content: 'x' }")
                if case .unsupported = sheet.rules.first?.selectors.first ?? .universal {

                } else {
                    Issue.record("Expected .unsupported for pseudo-element")
                }
            }

            @Test
            func `descendant combinator unsupported`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse("ul li { padding: 0 }")
                if case .unsupported = sheet.rules.first?.selectors.first ?? .universal {

                } else {
                    Issue.record("Expected .unsupported for descendant combinator")
                }
            }

            @Test
            func `single property declaration parses`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse("html { line-height: 1.5 }")
                let decls = sheet.rules.first?.declarations ?? []
                #expect(decls.count == 1)
                #expect(decls.first?.property == "line-height")
                #expect(decls.first?.value == "1.5")
            }

            @Test
            func `multi-property declaration block parses`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(
                    """
                    body {
                        font-family: sans-serif;
                        font-size: 14px;
                        color: #333;
                        line-height: 1.5;
                    }
                    """
                )
                let decls = sheet.rules.first?.declarations ?? []
                #expect(decls.count == 4)
                #expect(decls[0].property == "font-family")
                #expect(decls[0].value == "sans-serif")
                #expect(decls[1].property == "font-size")
                #expect(decls[1].value == "14px")
                #expect(decls[2].property == "color")
                #expect(decls[2].value == "#333")
                #expect(decls[3].property == "line-height")
                #expect(decls[3].value == "1.5")
            }

            @Test
            func `value with parens (e.g., rgb) preserves internal commas`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(
                    "html { color: rgb(255, 128, 0); background: url('a.png') }"
                )
                let decls = sheet.rules.first?.declarations ?? []
                #expect(decls.count == 2)
                #expect(decls[0].value == "rgb(255, 128, 0)")
                #expect(decls[1].value == "url('a.png')")
            }

            @Test
            func `property names are lowercased`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse("html { LINE-HEIGHT: 1.5 }")
                #expect(sheet.rules.first?.declarations.first?.property == "line-height")
            }

            @Test
            func `declaration without semicolon at end of block parses`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse("html { line-height: 1.5 }")
                #expect(sheet.rules.first?.declarations.count == 1)
            }

            @Test
            func `at-media print classifies as printIncludes`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery("print")
                #expect(m == .printIncludes)
            }

            @Test
            func `at-media screen classifies as screenOnly`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery("screen")
                #expect(m == .screenOnly)
            }

            @Test
            func `at-media only screen classifies as screenOnly`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery("only screen")
                #expect(m == .screenOnly)
            }

            @Test
            func `at-media only print classifies as printIncludes`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery("only print")
                #expect(m == .printIncludes)
            }

            @Test
            func `at-media min-width feature classifies as bareFeature`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery("(min-width: 832px)")
                #expect(m == .bareFeature)
            }

            @Test
            func `at-media screen and feature classifies as screenOnly`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery("screen and (min-width: 832px)")
                #expect(m == .screenOnly)
            }

            @Test
            func `at-media only screen and feature classifies as screenOnly`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery(
                    "only screen and (max-width: 831px)"
                )
                #expect(m == .screenOnly)
            }

            @Test
            func `at-media all classifies as printIncludes`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery("all")
                #expect(m == .printIncludes)
            }

            @Test
            func `at-media tv classifies as other`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery("tv")
                #expect(m == .other)
            }

            @Test
            func `at-media comma-list with print classifies as printIncludes`() {
                let m = PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery("screen, print")
                #expect(m == .printIncludes)
            }

            @Test
            func `at-media wraps inner rules with mediaContext`() {
                let css = """
                    html { line-height: 1.5 }
                    @media only screen and (max-width: 831px) {
                        html { font-size: 14px }
                    }
                    @media print {
                        body { color: black }
                    }
                    """
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)
                #expect(sheet.rules.count == 3)
                #expect(sheet.rules[0].mediaContext == .unconditional)
                #expect(sheet.rules[1].mediaContext == .screenOnly)
                #expect(sheet.rules[2].mediaContext == .printIncludes)
            }

            @Test
            func `at-import is silently skipped`() {
                let css = """
                    @import url('reset.css');
                    html { line-height: 1.5 }
                    """
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)
                #expect(sheet.rules.count == 1)
                #expect(sheet.rules.first?.selectors == [.type("html")])
            }

            @Test
            func `at-keyframes is silently skipped`() {
                let css = """
                    @keyframes fade {
                        from { opacity: 0 }
                        to { opacity: 1 }
                    }
                    body { color: red }
                    """
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)
                #expect(sheet.rules.count == 1)
                #expect(sheet.rules.first?.selectors == [.type("body")])
            }

            @Test
            func `unterminated rule doesn't crash`() {
                let css = "html { line-height: 1.5"
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)

                #expect(sheet.rules == [.init(selectors: [.type("html")], declarations: [.init(property: "line-height", value: "1.5")])])
            }

            @Test
            func `garbage input doesn't crash`() {
                let css = "}}}}{{{{;;;;@@@@"
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)

                #expect(sheet.rules == [.init(selectors: [.unsupported("")], declarations: [])])
            }

            @Test
            func `empty input produces empty stylesheet`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse("")
                #expect(sheet.rules.isEmpty)
            }

            @Test
            func `whitespace-only input produces empty stylesheet`() {
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse("   \n\t  \n  ")
                #expect(sheet.rules.isEmpty)
            }

            @Test
            func `rules emitted in source order`() {
                let css = """
                    html { line-height: 1.15 }
                    html { line-height: 1.5 }
                    body { margin: 0 }
                    """
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)
                #expect(sheet.rules.count == 3)
                #expect(sheet.rules[0].declarations.first?.value == "1.15")
                #expect(sheet.rules[1].declarations.first?.value == "1.5")
                #expect(sheet.rules[2].selectors == [.type("body")])
            }

            @Test
            func `normalize.css-style rules parse without loss`() {
                let css = """
                    html { line-height: 1.15; -webkit-text-size-adjust: 100% }
                    body { margin: 0 }
                    h1 { font-size: 2em; margin: .67em 0 }
                    hr { box-sizing: content-box; height: 0; overflow: visible }
                    b, strong { font-weight: bolder }
                    small { font-size: 80% }
                    """
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)
                #expect(sheet.rules.count == 6)
                #expect(sheet.rules[0].selectors == [.type("html")])
                #expect(sheet.rules[0].declarations.count == 2)
                #expect(sheet.rules[4].selectors == [.type("b"), .type("strong")])
                #expect(sheet.rules[4].declarations.first?.property == "font-weight")
                #expect(sheet.rules[4].declarations.first?.value == "bolder")
                #expect(sheet.rules[5].selectors == [.type("small")])
                #expect(sheet.rules[5].declarations.first?.value == "80%")
            }

            @Test
            func `DocumentStyles preamble + media-query classification`() {

                let css = """
                    html { line-height: 1.15 }
                    html { line-height: 1.5 }
                    @media only screen and (min-width: 832px) {
                        html { font-size: 16px }
                    }
                    @media only screen and (max-width: 831px) {
                        html { font-size: 14px }
                    }
                    """
                let sheet = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css)
                #expect(sheet.rules.count == 4)

                #expect(sheet.rules[0].mediaContext == .unconditional)
                #expect(sheet.rules[1].mediaContext == .unconditional)
                #expect(sheet.rules[0].declarations.first?.value == "1.15")
                #expect(sheet.rules[1].declarations.first?.value == "1.5")

                #expect(sheet.rules[2].mediaContext == .screenOnly)
                #expect(sheet.rules[3].mediaContext == .screenOnly)
            }

            private func rules(_ css: String) -> [String] {
                PDF.HTML.Render.CSS.Stylesheet.Parser.parse(css).rules.map { rule in
                    let names = rule.selectors.map { selector in
                        switch selector {
                        case .type(let name): name
                        case .universal: "any"
                        case .unsupported(let raw): "?\(raw)"
                        }
                    }
                    return "\(names.joined(separator: ",")) \(rule.declarations.map { "\($0.property)=\($0.value)" }) \(rule.mediaContext)"
                }
            }

            @Test
            func `an at-rule without a block ends at its semicolon and one with a block at its brace`() {
                #expect(rules("@charset; a{b:c}") == [#"a ["b=c"] unconditional"#])
                #expect(rules("@font-face { a{b:c} } d{e:f}") == [#"d ["e=f"] unconditional"#])
                #expect(rules("@font-face { a{b:c}") == [])
                #expect(rules("@charset") == [])
            }

            @Test
            func `a media rule holds what stands in its braces`() {
                #expect(rules("@media print") == [])
                #expect(rules("@media print{a{b:c}} d{e:f}") == [#"a ["b=c"] printIncludes"#, #"d ["e=f"] unconditional"#])
                #expect(rules("@media screen{ x } d{e:f}") == [#"d ["e=f"] unconditional"#])
                #expect(rules("@media screen{ x; a{b:c} } d{e:f}") == [#"a ["b=c"] screenOnly"#, #"d ["e=f"] unconditional"#])
                #expect(rules("@media screen{ @page{ x{y:z} } a{b:c} }") == [#"a ["b=c"] screenOnly"#])
                #expect(rules("@media screen{ a{b:c}") == [#"a ["b=c"] screenOnly"#])
                #expect(rules("@media screen{ @page{} a{b:c} @page{} d{e:f} }") == [#"a ["b=c"] screenOnly"#, #"d ["e=f"] screenOnly"#])
                #expect(rules("@media screen{ @media print{ a{b:c} } d{e:f} }") == [#"a ["b=c"] printIncludes"#, #"d ["e=f"] screenOnly"#])
            }

            @Test
            func `text that is no rule is left out up to its delimiter`() {
                #expect(rules("x; a{b:c}") == [#"a ["b=c"] unconditional"#])
                #expect(rules("x} a{b:c}") == [#"a ["b=c"] unconditional"#])
                #expect(rules("a") == [])
            }

            @Test
            func `a declaration that cannot be read is left out up to its semicolon`() {
                #expect(rules("\t\r\na{\n--é9Z:c\u{0B}}") == [#"a ["--é9z=c"] unconditional"#])
                #expect(rules("a{b c; d:e}") == [#"a ["d=e"] unconditional"#])
                #expect(rules("a{:c; d:e; }") == [#"a ["d=e"] unconditional"#])
                #expect(rules("a{;d:e;;f}") == [#"a ["d=e"] unconditional"#])
                #expect(rules("a{b c} d{e:f}") == ["a [] unconditional", #"d ["e=f"] unconditional"#])
            }

            @Test
            func `a value ends at a delimiter outside quotes and parentheses`() {
                #expect(rules("a{b \t:c}") == [#"a ["b=c"] unconditional"#])
                #expect(rules("a{h1:';}\"(';d:e}") == [#"a ["h1=\';}\"(\'", "d=e"] unconditional"#])
                #expect(rules("a{b:\";'}\";d:e}") == [#"a ["b=\";\'}\"", "d=e"] unconditional"#])
                #expect(rules("a{b:u((;);});d:e}") == [#"a ["b=u((;);})", "d=e"] unconditional"#])
                #expect(rules("a{b:);d:e}") == [#"a ["b=)", "d=e"] unconditional"#])
            }

            @Test
            func `a comment ends at its first closing mark`() {
                #expect(rules("/**/a{b:c}") == [#"a ["b=c"] unconditional"#])
                #expect(rules("/* * / */a{b:c}") == [#"a ["b=c"] unconditional"#])
                #expect(rules("/a{b:c}") == [#"?/a ["b=c"] unconditional"#])
                #expect(rules("/") == [])
            }

            @Test
            func `each selector of a list is read alone`() {
                #expect(rules("A , *,b c,,1d{}") == ["a,any,?b c,?,?1d [] unconditional"])
            }

            @Test
            func `a media query matches print by its type and its negation`() {
                typealias Media = PDF.HTML.Render.CSS.Media
                let cases: [(String, Media)] = [
                    ("", .bareFeature), ("PRINT", .printIncludes), ("not print", .other), ("not all", .other),
                    ("not screen", .printIncludes), ("screen\nand (color)", .screenOnly), ("(color), screen", .screenOnly),
                    ("screen, tv", .other), ("(color), tv", .other), ("not", .bareFeature), ("only", .bareFeature),
                ]
                for (query, media) in cases {
                    #expect(PDF.HTML.Render.CSS.Stylesheet.Parser.classifyMediaQuery(query) == media, "\(query)")
                }
            }
        }
    }
#endif
