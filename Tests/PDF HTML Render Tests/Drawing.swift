#if HTML
    import HTML
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Text
    import PDF_HTML_Render
    import PDF_Render
    import Renderer
    import Renderer_Document
    import Testing

    struct Drawing {
        var texts: [String: Point] = [:]
        var lines: [Line] = []
        var operators: [String] = []

        init(_ page: ISO.`32000`.`2`.Page) {
            var place = Point(x: 0, y: 0)
            var from = place
            for line in String(decoding: page.contents.flatMap { $0.data }, as: UTF8.self).split(separator: "\n") {
                let words = line.split(separator: " ")
                let numbers = words.compactMap { Double($0) }
                operators.append(String(line))
                switch words.last {
                case "BT": place = Point(x: 0, y: 0)

                case "Td": place = Point(x: place.x + numbers[0], y: place.y + numbers[1])

                case "Tj": texts[String(line.dropFirst().dropLast(4))] = place

                case "m": from = Point(x: numbers[0], y: numbers[1])

                case "l": lines.append(Line(from: from, to: Point(x: numbers[0], y: numbers[1])))

                default: break
                }
            }
        }

        static func step(_ content: String) -> Double? {
            var y = 0.0
            var baselines: [Double] = []
            for line in content.split(separator: "\n") {
                let words = line.split(separator: " ")
                switch words.last {
                case "BT": y = 0

                case "Td": y += words.dropFirst().first.flatMap { Double($0) } ?? 0

                case "Tj": baselines.append(y)

                default: break
                }
            }
            guard baselines.count > 1 else { return nil }
            let last = baselines.suffix(2)
            return ((last[last.endIndex - 1] - last[last.startIndex]) * 100).rounded() / 100
        }

        static func pages(
            configuration: PDF.HTML.Render.Configuration = .init(),
            _ actions: [Renderer.Document.Action]
        ) throws -> [Drawing] {
            try PDF.HTML.Render.pages(configuration: configuration) { Content(actions: actions) }.map(Drawing.init)
        }

        func isAbove(_ upper: String, _ lower: String) -> Bool {
            guard let upper = texts[upper], let lower = texts[lower] else { return false }
            return abs(upper.x - lower.x) < 0.1 && upper.y > lower.y
        }
    }

    extension Drawing {

        struct Point: Hashable {
            var x: Double
            var y: Double
        }

        struct Line: Hashable {
            var from: Point
            var to: Point

            var isVertical: Bool { from.x == to.x }
        }

        struct Content: Renderer.Document.View {
            let actions: [Renderer.Document.Action]

            var body: Never { fatalError("rendering is performed by _render") }

            static func _render(_ view: borrowing Self, context: inout Renderer.Document.Context) {
                context.interpret(view.actions)
            }
        }

        static func element(
            _ tag: String,
            attributes: [(String, String)] = [],
            isBlock: Bool = true,
            isVoid: Bool = false,
            _ content: [Renderer.Document.Action] = []
        ) -> [Renderer.Document.Action] {
            [.push(.attributes)]
                + attributes.map { .attribute(set: $0.0, value: $0.1) }
                + [.push(.element(tagName: tag, isBlock: isBlock, isVoid: isVoid, isPreElement: false))]
                + content
                + [.pop(.element(isBlock: isBlock)), .pop(.attributes)]
        }
    }
#endif
