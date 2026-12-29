#if Render
    import Byte
    import Direction
    import IETF_RFC_3986
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Document_interchange
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Syntax
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text
    import ISO_32000_2_Character_sets_and_encodings
    import Layout
    import Space
    import Testing

    @testable import PDF_Render

    private func page() -> PDF.Render {
        PDF.Render(x: 10, y: 10, availableWidth: 200, availableHeight: 400, paper: .letter)
    }

    private func content(_ context: PDF.Render) -> String {
        String(decoding: context.stream.data.map(\.underlying), as: UTF8.self)
    }

    private func operators(_ context: PDF.Render) -> [String] {
        content(context).split(separator: "\n").compactMap { $0.split(separator: " ").last.map(String.init) }
    }

    private func lines(_ context: PDF.Render) -> [String] {
        String(decoding: context.stream.data.map(\.underlying), as: UTF8.self).split(separator: "\n").map(String.init)
    }

    private func lines(_ page: ISO.`32000`.`2`.Page) -> [String] {
        page.contents.flatMap { content in
            String(decoding: content.data.map(\.underlying), as: UTF8.self).split(separator: "\n").map(String.init)
        }
    }

    private func text(_ marker: PDF.Render.Marker) -> String? {
        guard case .text(let bytes, _) = marker else { return nil }
        return String(decoding: bytes.map(\.underlying), as: UTF8.self)
    }

    private struct Custom {}

    @Suite struct `PDF.Render Tests` {

        @Test func `a line break moves down by the line height`() {
            var context = page()
            let start = context.layout.box.lly
            context.break.line()
            #expect(abs((context.layout.box.lly - start).underlying - 14.4) < 0.001)
        }

        @Test func `a thematic break draws one line between two margins`() {
            var context = page()
            let start = context.layout.box.lly
            context.break.thematic()
            #expect(context.layout.box.lly == start + ISO.`32000`.`2`.UserSpace.Height(12))
            #expect(operators(context).contains("l"))
            #expect(operators(context).contains("S"))
        }

        @Test func `a page break finishes the page and returns to the top`() {
            var context = page()
            context.break.line()
            context.break.page()
            #expect(context.finished.count == 1)
            #expect(context.layout.box.lly == context.layout.initial.lly)
            #expect(context.page.isEmpty)
        }

        @Test func `text makes a page that is no longer empty`() throws {
            var context = page()
            #expect(context.page.isEmpty)
            try context.text("Hello")
            #expect(!context.page.isEmpty)
            #expect(context.inline.hasRuns)
        }

        @Test func `circles, images and lines of text write their operators`() throws {
            var context = page()
            context.emit.circle(
                center: .init(x: 20, y: 20),
                radius: 5,
                fill: .black,
                stroke: .black
            )
            #expect(operators(context).contains("B"))
            try context.emit.text("Hi", at: .init(x: 10, y: 10), font: .helvetica, size: 12, color: .black)
            #expect(operators(context).contains("Tj"))
        }

        @Test func `an unordered list gets a bullet, then a ring, then a square`() {
            var context = page()
            context.push(list: .unordered)
            guard case .text = context.marker() else { return #expect(Bool(false), "first depth is a bullet") }
            context.push(list: .unordered)
            guard case .strokedCircle = context.marker() else { return #expect(Bool(false), "second depth is a ring") }
            context.push(list: .unordered)
            guard case .filledSquare = context.marker() else { return #expect(Bool(false), "third depth is a square") }
            #expect(context.list.depth == 3)
        }

        @Test func `an ordered list counts from its start`() {
            var context = page()
            context.push(list: .ordered(startNumber: 4))
            _ = context.marker()
            guard case .text(let bytes, _) = context.marker() else { return #expect(Bool(false), "ordered markers are text") }
            #expect(bytes == "5.".utf8.map(Byte.init(bitPattern:)))
        }

        @Test func `list items draw their markers and leave the list behind`() throws {
            var context = page()
            for kind in [PDF.Render.List.unordered, .unordered, .unordered] {
                PDF.Render._pushList(&context, kind)
                PDF.Render._pushItem(&context)
                try context.text("item")
                PDF.Render._popItem(&context)
            }
            for _ in 0..<3 { PDF.Render._popList(&context) }
            #expect(context.list.depth == 0)
            #expect(context.layout.box.llx == 10)
            #expect(operators(context).contains("re"))
            #expect(operators(context).contains("c"))
        }

        @Test(arguments: [(1, 24.0), (2, 20.0), (3, 16.0), (4, 14.0), (5, 12.0), (6, 11.0)])
        func `a heading takes the size of its level until it is popped`(level: Int, size: Double) {
            var context = page()
            PDF.Render._pushBlock(&context, role: .heading(level: level), style: .init())
            #expect(context.style.size == ISO.`32000`.`2`.UserSpace.Size<1>(size))
            PDF.Render._popBlock(&context)
            #expect(context.style.size == 12)
        }

        @Test func `a quote and preformatted text restore what they changed`() {
            var context = page()
            PDF.Render._pushBlock(&context, role: .blockquote, style: .init())
            #expect(context.layout.box.llx == 30)
            PDF.Render._popBlock(&context)
            PDF.Render._pushBlock(&context, role: .pre, style: .init())
            #expect(context.mode.preformatted)
            #expect(context.style.font == .courier)
            PDF.Render._popBlock(&context)
            #expect(context.layout.box.llx == 10)
            #expect(!context.mode.preformatted)
        }

        @Test func `inline roles and links change the style for their span only`() {
            var context = page()
            PDF.Render._pushInline(&context, role: .strong, style: .init())
            #expect(context.style.font == ISO.`32000`.`2`.Font.helvetica.bold)
            PDF.Render._popInline(&context)
            PDF.Render._pushInline(&context, role: .emphasis, style: .init())
            #expect(context.style.font == ISO.`32000`.`2`.Font.helvetica.italic)
            PDF.Render._popInline(&context)
            PDF.Render._pushInline(&context, role: .code, style: .init())
            #expect(context.style.font == .courier)
            PDF.Render._popInline(&context)
            PDF.Render._pushLink(&context, destination: "https://example.com")
            #expect(context.link.url != nil)
            PDF.Render._popLink(&context)
            #expect(context.link.url == nil)
            #expect(context.style.font == .helvetica)
        }

        @Test func `a document color becomes a PDF color`() {
            #expect(ISO.`32000`.`2`.Color(.black) == .gray(0))
            #expect(ISO.`32000`.`2`.Color(.red) == .rgb(r: 0.8, g: 0, b: 0))
            #expect(ISO.`32000`.`2`.Color(.blue) == .rgb(r: 0, g: 0, b: 0.8))
            #expect(ISO.`32000`.`2`.Color(.gray) == .gray(0.5))
        }

        @Test func `an image without pixels is shown by its alternative text`() throws {
            var context = page()
            try context.image(source: "a.png", alt: "a chart")
            #expect(operators(context).contains("Tj"))
            #expect(!context.inline.hasRuns)
        }

        @Test func `annotations link to a URI, a destination and a pending anchor`() {
            var context = page()
            let bounds = ISO.`32000`.`2`.UserSpace.Rectangle(x: 1, y: 1, width: 10, height: 10)
            context.annotate(rect: bounds, uri: .init(unchecked: "https://example.com"))
            context.annotate(rect: bounds, destination: .fit(page: 0))
            context.annotate(rect: bounds, anchor: "end")
            #expect(context.annotations.count == 2)
            #expect(context.link.pending == [.init(anchor: "end", page: 0, bounds: bounds)])
        }

        @Test func `resolving adds a link only where the anchor has a destination`() {
            var context = page()
            let bounds = ISO.`32000`.`2`.UserSpace.Rectangle(x: 1, y: 1, width: 10, height: 10)
            context.annotate(rect: bounds, anchor: "known")
            context.annotate(rect: bounds, anchor: "unknown")
            context.break.line()
            context.break.page()
            context.break.page()
            let pages = PDF.Render.resolve(
                pages: context.pages,
                pending: context.link.pending,
                destinations: ["known": (pageNumber: 2, yPosition: 100)]
            )
            #expect(pages.map(\.annotations.count) == [1, 0])
        }

        @Test func `the open page is listed with its text block closed`() throws {
            var context = page()
            try context.emit.text("Hi", at: .init(x: 10, y: 10), font: .helvetica, size: 12, color: .black)
            #expect(context.pages.count == 1)
            #expect(context.remaining == 400)
        }

        @Test func `a header, a footer and a row set their cells side by side, a body stacks them`() throws {
            var context = page()
            let rows = [1, 2]
            try ISO.`32000`.`2`.THead()(rows) { _ in PDF.Render.Spacer(5) }.render(context: &context)
            try ISO.`32000`.`2`.TBody()(rows) { _ in PDF.Render.Spacer(5) }.render(context: &context)
            try ISO.`32000`.`2`.TFoot()(rows) { _ in PDF.Render.Spacer(5) }.render(context: &context)
            try ISO.`32000`.`2`.TR()(rows) { _ in PDF.Render.Spacer(5) }.render(context: &context)
            #expect(context.layout.box.lly == 10 + ISO.`32000`.`2`.UserSpace.Height(25))
            for tag in ["/THead", "/TBody", "/TFoot", "/TR"] { #expect(content(context).contains(tag)) }
        }

        @Test func `header, body and footer of one view stack, a row keeps its line`() throws {
            var context = page()
            try ISO.`32000`.`2`.THead { PDF.Render.Spacer(1) }.render(context: &context)
            try ISO.`32000`.`2`.TBody { PDF.Render.Spacer(1) }.render(context: &context)
            try ISO.`32000`.`2`.TFoot { PDF.Render.Spacer(1) }.render(context: &context)
            try ISO.`32000`.`2`.TR { PDF.Render.Spacer(1) }.render(context: &context)
            #expect(context.layout.box.lly == 13)
        }

        @Test func `text wraps at the width of its box`() throws {
            var context = PDF.Render(x: 10, y: 10, availableWidth: 40, availableHeight: 400, paper: .letter)
            let start = context.layout.box.lly
            try ISO.`32000`.`2`.Text("alpha beta gamma").render(context: &context)
            #expect(context.layout.box.lly > start + context.style.line.height)
        }

        @Test func `an empty view and an absent view draw nothing`() throws {
            var context = page()
            try Renderer.Document.Empty().render(context: &context)
            try PDF.Render.Spacer?.none.render(context: &context)
            #expect(context.layout.box.lly == 10)
            try PDF.Render.Spacer?.some(.init(3)).render(context: &context)
            #expect(context.layout.box.lly == 13)
        }

        @Test func `a conditional draws the branch it holds, an array every element`() throws {
            var context = page()
            try Renderer.Document.Conditional<PDF.Render.Spacer, PDF.Render.Spacer>.second(.init(4)).render(context: &context)
            #expect(context.layout.box.lly == 14)
            try [PDF.Render.Spacer(1), PDF.Render.Spacer(2)].render(context: &context)
            #expect(context.layout.box.lly == 17)
        }

        @Test func `a pair draws over the same place and keeps the lower end`() throws {
            var context = page()
            try Pair(PDF.Render.Spacer(8), PDF.Render.Spacer(3)).render(context: &context)
            #expect(context.layout.box.lly == 18)
        }

        @Test func `a rectangle holds its content inside it, at each alignment`() throws {
            let box = PDF.Render.Rectangle(width: 50, height: 30, fill: .gray(0.5))
            var top = page()
            try Pair(box, ISO.`32000`.`2`.Text("x")).render(verticalAlignment: .top, context: &top)
            #expect(top.layout.box.lly == 40)
            #expect(top.layout.box.llx == 10)
            #expect(operators(top).contains("re"))
            var center = page()
            try Pair(box, ISO.`32000`.`2`.Text("x")).render(verticalAlignment: .center, context: &center)
            #expect(center.layout.box.lly == 40)
            #expect(center.layout.box.llx == 10)
            #expect(operators(center).contains("re"))
            var bottom = page()
            try Pair(box, ISO.`32000`.`2`.Text("x")).render(verticalAlignment: .bottom, context: &bottom)
            #expect(bottom.layout.box.lly == 40)
            #expect(bottom.layout.box.llx == 10)
            #expect(operators(bottom).contains("re"))
        }

        @Test func `a horizontal stack sets its elements side by side`() throws {
            var context = page()
            try Layout<Double, ISO.`32000`.`2`.Space>.Stack(.horizontal, spacing: 4) {
                PDF.Render.Rectangle(width: 10, height: 5)
                PDF.Render.Rectangle(width: 10, height: 9)
            }.render(context: &context)
            #expect(context.layout.box.llx == 10)
            #expect(context.layout.box.lly == 19)
        }

        @Test func `reading a view of the render changes nothing`() {
            var context = page()
            context.break.line()
            let lly = context.layout.box.lly
            #expect(context.advance.base.layout.box.lly == lly)
            #expect(context.break.base.layout.box.lly == lly)
            #expect(context.emit.base.layout.box.lly == lly)
            #expect(context.flush.base.layout.box.lly == lly)
        }

        @Test func `the body of an element and of a stack draws the content alone`() throws {
            var context = page()
            let element = PDF.Render.Element(tag: ISO.`32000`.`2`.TR()) { PDF.Render.Spacer(3) }
            try element.body.render(context: &context)
            #expect(context.layout.box.lly == 13)
            #expect(!content(context).contains("/TR"))
            let stack = Layout<Double, ISO.`32000`.`2`.Space>.Stack(.vertical) { PDF.Render.Spacer(4) }
            try stack.body.render(context: &context)
            #expect(context.layout.box.lly == 17)
        }

        @Test func `a stack without content draws nothing`() throws {
            var context = page()
            try Layout<Double, ISO.`32000`.`2`.Space>.Stack(.vertical) {}.render(context: &context)
            #expect(context.layout.box.lly == 10)
        }

        @Test func `a cell names the headers it belongs to`() throws {
            var context = page()
            try PDF.Render.Element(tag: ISO.`32000`.`2`.TH(headers: ["top"])) { PDF.Render.Spacer(1) }.render(context: &context)
            try PDF.Render.Element(tag: ISO.`32000`.`2`.TD(headers: ["left"])) { PDF.Render.Spacer(1) }.render(context: &context)
            #expect(content(context).contains("(top)"))
            #expect(content(context).contains("(left)"))
        }

        @Test func `a row laid out without a stack starts where the render is`() throws {
            var context = page()
            context.spacing.horizontal = .quantized(2)
            try [PDF.Render.Rectangle(width: 10, height: 5), PDF.Render.Rectangle(width: 10, height: 7)].render(context: &context)
            #expect(context.row.startY == 10)
            #expect(context.row.maxY == 17)
        }

        @Test func `text in a registered font uses that font`() throws {
            var context = page()
            context.fonts["mono"] = .courier
            try ISO.`32000`.`2`.Text("x", state: .init(font: .init(name: "mono"))).render(context: &context)
            #expect(context.stream.fontsUsed.contains(.courier))
        }

        @Test func `an image is drawn where it is placed`() {
            var context = page()
            let image = ISO.`32000`.`2`.Image(
                pixelWidth: Cardinal.one,
                pixelHeight: Cardinal.one,
                colorSpace: .deviceGray,
                bitsPerComponent: Cardinal(8),
                filter: .flateDecode,
                data: [Byte(bitPattern: 0)]
            )
            context.emit.image(image, in: .init(x: 10, y: 10, width: 20, height: 20))
            #expect(operators(context).contains("Do"))
        }

        @Test func `a list that starts at the largest integer counts on`() {
            var context = page()
            context.push(list: .ordered(startNumber: .max))
            #expect(text(context.marker()) == "9223372036854775807.")
            #expect(text(context.marker()) == "9223372036854775808.")
        }

        @Test func `a list that starts at the smallest integer counts up`() {
            var context = page()
            context.push(list: .ordered(startNumber: .min))
            #expect(text(context.marker()) == "-9223372036854775808.")
            #expect(text(context.marker()) == "-9223372036854775807.")
        }

        @Test(arguments: [(Int.min, 0), (0, 0), (1, 1), (2, 1), (3, 0), (Int.max, 0)])
        func `an anchor resolves only to a page the document has`(number: Int, links: Int) {
            var context = page()
            context.annotate(rect: .init(x: 1, y: 1, width: 10, height: 10), anchor: "end")
            context.break.page()
            context.break.page()
            let pages = PDF.Render.resolve(
                pages: context.pages,
                pending: context.link.pending,
                destinations: ["end": (pageNumber: number, yPosition: 100)]
            )
            #expect(pages.map(\.annotations.count) == [links, 0])
        }

        @Test func `the body of a view without content stops the program`() async {
            await #expect(processExitsWith: .failure) {
                _ = PDF.Render.Spacer(1).body
            }
        }

        @Test(arguments: [(0, 30.0), (1, 430.0), (2, 830.0), (3, 1230.0)])
        func `measured work counts each page it breaks over in full`(breaks: Int, height: Double) {
            var context = page()
            let measured = context.measure { context in
                for _ in 0..<breaks { context.page.new() }
                context.advance(30)
            }
            #expect(measured == ISO.`32000`.`2`.UserSpace.Height(height))
            #expect(context.mode.breaks == 0)
            #expect(context.layout.box.lly == 10)
        }

        @Test func `a marker without a list is a bullet`() {
            var context = page()
            let bullet = [ISO.`32000`.`2`.WinAnsiEncoding.Code.bullet]
            #expect(context.marker() == .text(bytes: bullet, font: .helvetica))
        }

        @Test func `a ring that its text size cannot give a radius is a bullet`() {
            var context = page()
            context.push(list: .unordered)
            context.push(list: .unordered)
            context.style.size = -12
            let bullet = [ISO.`32000`.`2`.WinAnsiEncoding.Code.bullet]
            #expect(context.marker() == .text(bytes: bullet, font: .helvetica))
        }

        @Test func `measuring draws no line, rectangle, image, circle or text`() throws {
            var context = page()
            let image = ISO.`32000`.`2`.Image(
                pixelWidth: 1,
                pixelHeight: 1,
                colorSpace: .deviceGray,
                bitsPerComponent: 8,
                filter: .flateDecode,
                data: [Byte(bitPattern: 0)]
            )
            context.mode.measurement = true
            context.emit.line(from: .init(x: 1, y: 1), to: .init(x: 2, y: 2), color: .black, width: 1)
            context.emit.rectangle(.init(x: 1, y: 1, width: 1, height: 1), fill: .black, stroke: nil)
            context.emit.image(image, in: .init(x: 1, y: 1, width: 1, height: 1))
            context.emit.circle(center: .init(x: 1, y: 1), radius: 1, fill: .black, stroke: nil)
            try context.emit.text("a", at: .init(x: 1, y: 1), font: .helvetica, size: 12, color: .black)
            #expect(lines(context).isEmpty)
        }

        @Test func `a circle with a negative radius draws nothing`() {
            var context = page()
            context.emit.circle(center: .init(x: 20, y: 20), radius: -1, fill: .black, stroke: .black)
            #expect(lines(context).isEmpty)
        }

        @Test func `a circle is four curves that end where it starts`() {
            var context = page()
            context.emit.circle(center: .init(x: 100, y: 92), radius: 10, fill: .gray(0.5), stroke: nil)
            #expect(
                lines(context) == [
                    "0.5 g",
                    "110 700 m",
                    "110 694.48 105.52 690 100 690 c",
                    "94.48 690 90 694.48 90 700 c",
                    "90 705.52 94.48 710 100 710 c",
                    "105.52 710 110 705.52 110 700 c",
                    "h",
                    "f",
                ]
            )
        }

        @Test func `a filled disc marker is drawn at half the height of an x`() {
            var context = page()
            context.list.marker = (marker: .filledCircle(.init(center: .init(x: 0, y: 0), radius: 2)), x: 5)
            context.append(inline: .init(bytes: [Byte(bitPattern: 0x61)], font: .helvetica, size: 12, color: .black))
            context.flush.inline()
            #expect(lines(context).filter { $0.hasSuffix(" c") }.count == 4)
            #expect(lines(context).contains("f"))
            #expect(context.list.marker == nil)
        }

        @Test(
            arguments: [
                (ISO.`32000`.`2`.Annotation.Color.transparent, "1 g"),
                (ISO.`32000`.`2`.Annotation.Color.gray(0.25), "0.25 g"),
                (ISO.`32000`.`2`.Annotation.Color.rgb(1, 0, 0.5), "1 0 0.5 rg"),
                (ISO.`32000`.`2`.Annotation.Color.cmyk(cyan: 0, magenta: 1, yellow: 0.5, black: 0.25), "0 1 0.5 0.25 k"),
            ]
        )
        func `a highlight fills the color of its annotation behind the text`(
            color: ISO.`32000`.`2`.Annotation.Color,
            operation: String
        ) {
            var context = page()
            context.append(inline: .init(bytes: [Byte(bitPattern: 0x61)], font: .helvetica, size: 12, color: .black, markup: .highlight(color)))
            context.flush.inline()
            let written = lines(context)
            #expect(written.contains(operation))
            #expect(written.firstIndex(of: "f") ?? .max < written.firstIndex(of: "BT") ?? .min)
        }

        @Test func `a line drawn in process colors sets them for the stroke`() {
            var context = page()
            context.emit.line(
                from: .init(x: 10, y: 92),
                to: .init(x: 20, y: 92),
                color: .cmyk(c: 0, m: 1, y: 0.5, k: 0.25),
                width: 2
            )
            #expect(lines(context) == ["0 1 0.5 0.25 K", "2 w", "10 700 m", "20 700 l", "S"])
        }

        @Test func `runs without characters write nothing, and one among others adds nothing`() {
            let empty = PDF.Render.Run(bytes: [], font: .helvetica, size: 12, color: .black)
            let word = PDF.Render.Run(bytes: [Byte(bitPattern: 0x61)], font: .helvetica, size: 12, color: .black)
            var context = page()
            context.append(inline: empty)
            context.flush.inline()
            #expect(lines(context).isEmpty)
            #expect(context.layout.box.lly == 10)
            #expect(PDF.Render.Run.buildActualText(from: [word, empty, word]) == "aa")
        }

        @Test func `a line break after a space ends the line once`() throws {
            var context = page()
            context.append(inline: try .init(encoding: "a \nb", font: .helvetica, size: 12, color: .black))
            context.flush.inline()
            #expect(lines(context).filter { $0.hasSuffix("Tj") } == ["(a) Tj", "(b) Tj"])
            #expect(abs(context.layout.box.lly.underlying - 10 - 28.8) < 0.001)
        }

        @Test func `text wraps where a word no longer fits, each word from its own run`() throws {
            var context = PDF.Render(x: 10, y: 10, availableWidth: 40, availableHeight: 400, paper: .letter)
            context.append(inline: try .init(encoding: "one two ", font: .helvetica, size: 12, color: .black))
            context.append(inline: try .init(encoding: "three", font: .courier, size: 12, color: .gray(0.5)))
            context.flush.inline()
            #expect(lines(context).filter { $0.hasSuffix("Tj") } == ["(one) Tj", "(two) Tj", "(three) Tj"])
            #expect(abs(context.layout.box.lly.underlying - 10 - 43.2) < 0.001)
        }

        @Test(arguments: [(1, 12.0), (3, 8.0)])
        func `a heading below other content keeps half its size from it`(level: Int, space: Double) {
            var context = page()
            context.lastY = 10
            PDF.Render._pushBlock(&context, role: .heading(level: level), style: .init())
            #expect(context.layout.box.lly == 10 + ISO.`32000`.`2`.UserSpace.Height(space))
        }

        @Test func `a paragraph below other content keeps half a line from it`() {
            var context = page()
            PDF.Render._pushBlock(&context, role: .paragraph, style: .init())
            #expect(context.layout.box.lly == 10)
            context.lastY = 10
            PDF.Render._pushBlock(&context, role: .paragraph, style: .init())
            #expect(abs(context.layout.box.lly.underlying - 10 - 7.2) < 0.001)
        }

        @Test func `a document keeps a viewer that is not the default`() throws {
            var viewer = ISO.`32000`.`2`.Viewer()
            viewer.displayDocTitle = true
            let shown = try ISO.`32000`.`2`.Document(configuration: .init(viewer: viewer)) { PDF.Render.Spacer(1) }
            let plain = try ISO.`32000`.`2`.Document { PDF.Render.Spacer(1) }
            #expect(shown.viewer == viewer)
            #expect(plain.viewer == nil)
        }

        @Test func `a page lists the images its content draws`() {
            var context = page()
            let image = ISO.`32000`.`2`.Image(
                pixelWidth: 1,
                pixelHeight: 1,
                colorSpace: .deviceGray,
                bitsPerComponent: 8,
                filter: .flateDecode,
                data: [Byte(bitPattern: 0)]
            )
            context.emit.image(image, in: .init(x: 1, y: 1, width: 1, height: 1))
            #expect(context.pages.first?.resources.xObjects == [image.resourceName: image])
        }

        @Test func `encoding names what it cannot write`() {
            #expect(throws: ISO.`32000`.`2`.Unencodable(["中"])) {
                try ISO.`32000`.`2`.WinAnsiEncoding.encode(replacing: ["a", "中"])
            }
            var context = page()
            #expect(throws: PDF.Render.Text.Error.unencodable(["中"])) {
                try context.emit.text("a中", at: .init(x: 1, y: 1), font: .helvetica, size: 12, color: .black)
            }
        }

        @Test func `a character with a lookalike is written as that lookalike`() throws {
            let run = try PDF.Render.Run(encoding: "a→b", font: .helvetica, size: 12, color: .black)
            #expect(run.bytes == "a->b".utf8.map(Byte.init(bitPattern:)))
        }

        @Test func `a header cell writes its spans, its scope and its short form`() throws {
            var context = page()
            let cell = ISO.`32000`.`2`.TH(row: .init(span: 2), col: .init(span: 3), scope: .column, short: "Q1")
            try PDF.Render.Element(tag: cell) { PDF.Render.Spacer(1) }.render(context: &context)
            let written = lines(context).joined(separator: " ")
            #expect(written.contains("/TH"))
            #expect(written.contains("/RowSpan 2"))
            #expect(written.contains("/ColSpan 3"))
            #expect(written.contains("/Scope /Column"))
            #expect(written.contains("/Short (Q1)"))
        }

        @Test func `a cell writes its spans, and a plain cell no properties`() throws {
            var context = page()
            let cell = ISO.`32000`.`2`.TD(row: .init(span: 2), col: .init(span: 3))
            try PDF.Render.Element(tag: cell) { PDF.Render.Spacer(1) }.render(context: &context)
            let written = lines(context).joined(separator: " ")
            #expect(written.contains("/RowSpan 2"))
            #expect(written.contains("/ColSpan 3"))
            var plain = page()
            try PDF.Render.Element(tag: ISO.`32000`.`2`.TH()) { PDF.Render.Spacer(1) }.render(context: &plain)
            #expect(lines(plain) == ["/TH BMC", "EMC"])
        }

        @Test func `a tag of another type marks the content with the name of that type, or as a span`() throws {
            var context = page()
            try PDF.Render.Element(tag: Custom()) { PDF.Render.Spacer(1) }.render(context: &context)
            #expect(lines(context) == ["/Custom BMC", "EMC"])
            var spaced = page()
            try PDF.Render.Element(tag: [1: 2]) { PDF.Render.Spacer(1) }.render(context: &spaced)
            #expect(lines(spaced) == ["/Span BMC", "EMC"])
        }

        @Test func `each shape closes the text before it and paints with its own colors`() throws {
            var context = page()
            let image = ISO.`32000`.`2`.Image(
                pixelWidth: 1,
                pixelHeight: 1,
                colorSpace: .deviceGray,
                bitsPerComponent: 8,
                filter: .flateDecode,
                data: [Byte(bitPattern: 0)]
            )
            func letter(_ context: inout PDF.Render) throws(PDF.Render.Text.Error) {
                try context.emit.text("a", at: .init(x: 10, y: 92), font: .helvetica, size: 12, color: .black)
            }
            try letter(&context)
            context.emit.line(from: .init(x: 10, y: 92), to: .init(x: 20, y: 92), color: .gray(0.1), width: 2)
            try letter(&context)
            context.emit.rectangle(.init(x: 10, y: 92, width: 5, height: 6), fill: .gray(0.2), stroke: .init(.gray(0.3), width: 3))
            try letter(&context)
            context.emit.image(image, in: .init(x: 10, y: 92, width: 5, height: 6))
            try letter(&context)
            context.emit.circle(center: .init(x: 10, y: 92), radius: 1, fill: .gray(0.4), stroke: .gray(0.5), strokeWidth: 4)
            let written = lines(context).filter { !$0.hasSuffix(" c") }.map { $0.hasSuffix(" Do") ? "Do" : $0 }
            #expect(
                written == [
                    "BT",
                    "0 g",
                    "/F1 12 Tf",
                    "10 700 Td",
                    "(a) Tj",
                    "ET",
                    "0.1 G",
                    "2 w",
                    "10 700 m",
                    "20 700 l",
                    "S",
                    "BT",
                    "0 g",
                    "/F1 12 Tf",
                    "10 700 Td",
                    "(a) Tj",
                    "ET",
                    "0.2 g",
                    "0.3 G",
                    "3 w",
                    "10 694 5 6 re",
                    "B",
                    "BT",
                    "0 g",
                    "/F1 12 Tf",
                    "10 700 Td",
                    "(a) Tj",
                    "ET",
                    "q",
                    "5 0 0 6 10 694 cm",
                    "Do",
                    "Q",
                    "BT",
                    "0 g",
                    "/F1 12 Tf",
                    "10 700 Td",
                    "(a) Tj",
                    "ET",
                    "0.4 g",
                    "0.5 G",
                    "4 w",
                    "11 700 m",
                    "h",
                    "B",
                ]
            )
        }

        @Test func `a rectangle and a circle paint only what they are given`() {
            let bounds = ISO.`32000`.`2`.UserSpace.Rectangle(x: 10, y: 92, width: 5, height: 6)
            var context = page()
            context.emit.rectangle(bounds, fill: .gray(0.2), stroke: nil)
            context.emit.rectangle(bounds, fill: nil, stroke: .init(.gray(0.3), width: 3))
            context.emit.rectangle(bounds, fill: nil, stroke: nil)
            context.emit.circle(center: .init(x: 10, y: 92), radius: 1, fill: nil, stroke: .gray(0.5), strokeWidth: 4)
            context.emit.circle(center: .init(x: 10, y: 92), radius: 1, fill: nil, stroke: nil)
            let written = lines(context).filter { !$0.hasSuffix(" c") }
            #expect(
                written == [
                    "0.2 g",
                    "10 694 5 6 re",
                    "f",
                    "0.3 G",
                    "3 w",
                    "10 694 5 6 re",
                    "S",
                    "10 694 5 6 re",
                    "0.5 G",
                    "4 w",
                    "11 700 m",
                    "h",
                    "S",
                    "11 700 m",
                    "h",
                ]
            )
        }

        @Test func `text after text moves from the last place and names a font only when it changes`() throws {
            var context = page()
            try context.emit.text("a", at: .init(x: 10, y: 92), font: .helvetica, size: 12, color: .black)
            try context.emit.text("b", at: .init(x: 15, y: 102), font: .helvetica, size: 12, color: .black)
            try context.emit.text("c", at: .init(x: 15, y: 102), font: .courier, size: 12, color: .black)
            try context.emit.text("d", at: .init(x: 15, y: 102), font: .courier, size: 9, color: .gray(0.5))
            #expect(
                lines(context) == [
                    "BT",
                    "0 g",
                    "/F1 12 Tf",
                    "10 700 Td",
                    "(a) Tj",
                    "5 -10 Td",
                    "(b) Tj",
                    "/F9 12 Tf",
                    "0 0 Td",
                    "(c) Tj",
                    "0.5 g",
                    "/F9 9 Tf",
                    "0 0 Td",
                    "(d) Tj",
                ]
            )
        }

        @Test func `a break writes the text that waits before it`() throws {
            var line = page()
            try line.text("a")
            line.break.line()
            #expect(lines(line) == ["/Span << /ActualText (a)>> BDC", "BT", "0 g", "/F1 12 Tf", "10 771.73 Td", "(a) Tj", "ET", "EMC"])
            var rule = page()
            try rule.text("a")
            rule.break.thematic()
            #expect(
                lines(rule) == [
                    "/Span << /ActualText (a)>> BDC",
                    "BT",
                    "0 g",
                    "/F1 12 Tf",
                    "10 771.73 Td",
                    "(a) Tj",
                    "ET",
                    "EMC",
                    "0.7 G",
                    "0.5 w",
                    "10 761.6 m",
                    "210 761.6 l",
                    "S",
                ]
            )
            var sheet = page()
            try sheet.text("a")
            sheet.break.page()
            #expect(
                lines(sheet.finished[0]) == [
                    "/Span << /ActualText (a)>> BDC",
                    "BT",
                    "0 g",
                    "/F1 12 Tf",
                    "10 771.73 Td",
                    "(a) Tj",
                    "ET",
                    "EMC",
                ]
            )
            #expect(sheet.page.isEmpty)
        }

        @Test func `a word stands in a text block inside its span`() throws {
            var context = page()
            try context.text("a")
            context.flush.inline()
            #expect(lines(context) == ["/Span << /ActualText (a)>> BDC", "BT", "0 g", "/F1 12 Tf", "10 771.73 Td", "(a) Tj", "ET", "EMC"])
        }

        @Test func `a table cell opens and closes outside every text block`() throws {
            var context = page()
            try ISO.`32000`.`2`.Text("a").render(context: &context)
            try PDF.Render.Element(tag: ISO.`32000`.`2`.TD()) { ISO.`32000`.`2`.Text("b") }.render(context: &context)
            #expect(
                lines(context) == [
                    "BT", "0 g", "/F1 12 Tf", "10 773.38 Td", "(a) Tj", "ET",
                    "/TD BMC",
                    "BT", "0 g", "/F1 12 Tf", "10 758.98 Td", "(b) Tj", "ET",
                    "EMC",
                ]
            )
        }

        @Test func `a paragraph over two pages has one span on each, with the text of that page`() throws {
            var context = PDF.Render(x: 10, y: 10, availableWidth: 40, availableHeight: 20, paper: .letter)
            try context.text("alpha beta")
            context.flush.inline()
            #expect(
                context.pages.map(lines) == [
                    ["/Span << /ActualText (alpha )>> BDC", "BT", "0 g", "/F1 12 Tf", "10 771.73 Td", "(alpha) Tj", "ET", "EMC"],
                    ["/Span << /ActualText (beta)>> BDC", "BT", "0 g", "/F1 12 Tf", "10 771.73 Td", "(beta) Tj", "ET", "EMC"],
                ]
            )
        }

        @Test func `a cell that runs over a page is tagged on both pages`() throws {
            var context = PDF.Render(x: 10, y: 10, availableWidth: 40, availableHeight: 20, paper: .letter)
            try PDF.Render.Element(tag: ISO.`32000`.`2`.TD()) {
                ISO.`32000`.`2`.Text("alpha beta")
            }.render(context: &context)
            #expect(
                context.pages.map(lines) == [
                    ["/TD BMC", "BT", "0 g", "/F1 12 Tf", "10 773.38 Td", "(alpha ) Tj", "ET", "EMC"],
                    ["/TD BMC", "BT", "0 g", "/F1 12 Tf", "10 773.38 Td", "(beta) Tj", "ET", "EMC"],
                ]
            )
        }

        @Test func `a tag whose content starts on the next page moves there whole`() throws {
            var context = PDF.Render(x: 10, y: 10, availableWidth: 200, availableHeight: 20, paper: .letter)
            try ISO.`32000`.`2`.Text("a").render(context: &context)
            try PDF.Render.Element(tag: ISO.`32000`.`2`.TD()) { ISO.`32000`.`2`.Text("b") }.render(context: &context)
            #expect(
                context.pages.map(lines) == [
                    ["BT", "0 g", "/F1 12 Tf", "10 773.38 Td", "(a) Tj", "ET"],
                    ["/TD BMC", "BT", "0 g", "/F1 12 Tf", "10 773.38 Td", "(b) Tj", "ET", "EMC"],
                ]
            )
        }

        @Test func `a tag that ends right after a page break leaves nothing on the new page`() throws {
            var context = page()
            context.beginMarked(.td)
            try ISO.`32000`.`2`.Text("a").render(context: &context)
            context.break.page()
            context.endMarked()
            #expect(context.page.isEmpty)
            #expect(context.pages.map(lines) == [["/TD BMC", "BT", "0 g", "/F1 12 Tf", "10 773.38 Td", "(a) Tj", "ET", "EMC"]])
        }

        @Test func `a new page closes the text of the page before it`() throws {
            var context = page()
            try context.emit.text("a", at: .init(x: 10, y: 92), font: .helvetica, size: 12, color: .black)
            context.page.new()
            #expect(context.finished[0].contents[0].data.suffix(3) == "\nET".utf8.map(Byte.init(bitPattern:))[...])
            #expect(context.page.isEmpty)
        }

        @Test func `the page that is still open is given with its text closed, and stays open`() throws {
            var context = page()
            try context.emit.text("a", at: .init(x: 10, y: 92), font: .helvetica, size: 12, color: .black)
            #expect(context.pages[0].contents[0].data == context.stream.data + "\nET".utf8.map(Byte.init(bitPattern:)))
            context.flush.text()
            #expect(context.pages[0].contents[0].data == context.stream.data)
        }

        @Test func `only what does not fit starts a new page`() {
            var context = page()
            let fits = context.page.ensure(height: 400)
            #expect(!fits)
            #expect(context.finished.isEmpty)
            let exceeds = context.page.ensure(height: 401)
            #expect(exceeds)
            #expect(context.finished.count == 1)
        }

        @Test func `what does not fit under the last line moves to the next page`() throws {
            func pages(_ draw: (inout PDF.Render) throws -> Void) rethrows -> Int {
                var context = page()
                context.layout.box.lly = 405
                try draw(&context)
                return context.finished.count
            }
            let column = try pages { try ISO.`32000`.`2`.Text("a").render(context: &$0) }
            let row = try pages { context in
                context.spacing.horizontal = 1
                try ISO.`32000`.`2`.Text("a").render(context: &context)
            }
            let inline = try pages { context in
                try context.text("a")
                context.flush.inline()
            }
            let divider = try pages { try PDF.Render.Divider().render(context: &$0) }
            let rectangle = try pages { try PDF.Render.Rectangle(width: 10, height: 6).render(context: &$0) }
            #expect([column, row, inline, divider, rectangle] == [1, 1, 1, 1, 1])
        }

        @Test func `a row that does not fit moves to the next page as a whole`() throws {
            var context = page()
            context.layout.box.lly = 405
            try Layout<Double, ISO.`32000`.`2`.Space>.Stack(.horizontal, spacing: 4) {
                [PDF.Render.Spacer(3), PDF.Render.Spacer(9)]
            }.render(context: &context)
            #expect(context.finished.count == 1)
            #expect(context.layout.box.lly == 19)
        }

        @Test func `a measured row starts no page`() throws {
            var context = page()
            context.layout.box.lly = 405
            _ = try context.measure { context throws(PDF.Render.Text.Error) in
                try Layout<Double, ISO.`32000`.`2`.Space>.Stack(.horizontal, spacing: 4) {
                    [PDF.Render.Spacer(3), PDF.Render.Spacer(9)]
                }.render(context: &context)
            }
            #expect(context.finished.isEmpty)
            #expect(context.layout.box.lly == 405)
        }

        @Test func `cells in a row stand apart by the spacing`() throws {
            var context = page()
            try Layout<Double, ISO.`32000`.`2`.Space>.Stack(.horizontal, spacing: 4) {
                [
                    PDF.Render.Rectangle(width: 10, height: 5, fill: .black),
                    PDF.Render.Rectangle(width: 10, height: 9, fill: .black),
                    PDF.Render.Rectangle(width: 10, height: 7, fill: .black),
                ]
            }.render(context: &context)
            #expect(lines(context).filter { $0.hasSuffix("re") } == ["10 777 10 5 re", "24 773 10 9 re", "38 775 10 7 re"])
            #expect(context.layout.box.lly == 19)
        }

        @Test func `words in a row follow each other by their width`() throws {
            var context = page()
            try Layout<Double, ISO.`32000`.`2`.Space>.Stack(.horizontal, spacing: 4) {
                [ISO.`32000`.`2`.Text("ab"), ISO.`32000`.`2`.Text("c")]
            }.render(context: &context)
            #expect(lines(context) == ["BT", "0 g", "/F1 12 Tf", "10 773.38 Td", "(ab) Tj", "17.34 0 Td", "(c) Tj"])
        }

        @Test func `elements in a column stand apart by the spacing, and none stands before the first`() throws {
            var context = page()
            try Layout<Double, ISO.`32000`.`2`.Space>.Stack(.vertical, spacing: 4) {
                [PDF.Render.Spacer(3), PDF.Render.Spacer(0), PDF.Render.Spacer(5)]
            }.render(context: &context)
            #expect(context.layout.box.lly == 26)
        }

        @Test func `a pair in a row ends where the wider and the taller of the two end`() throws {
            var context = page()
            context.spacing.horizontal = 1
            try Pair(
                Pair(PDF.Render.Spacer(8), PDF.Render.Rectangle(width: 20, height: 3)),
                PDF.Render.Rectangle(width: 30, height: 5, fill: .black)
            ).render(context: &context)
            #expect(context.layout.box.llx == 40)
            #expect(context.layout.box.lly == 18)
            #expect(lines(context).contains("f"))
        }

        @Test func `a rectangle with content draws both and moves on past itself`() throws {
            let box = PDF.Render.Rectangle(width: 50, height: 30, fill: .gray(0.5))
            func draw(_ view: some PDF.Render.View, in context: inout PDF.Render) throws {
                try view.render(context: &context)
            }
            var column = page()
            try draw(Pair(box, ISO.`32000`.`2`.Text("x")), in: &column)
            #expect(lines(column) == ["0.5 g", "10 752 50 30 re", "f", "BT", "0 g", "/F1 12 Tf", "14 762.69 Td", "(x) Tj"])
            #expect(column.layout.box.llx == 10)
            #expect(column.layout.box.lly == 40)

            var aligned = page()
            try Pair(box, ISO.`32000`.`2`.Text("x")).render(verticalAlignment: .center, context: &aligned)
            #expect(lines(aligned) == lines(column))

            var row = page()
            row.spacing.horizontal = 1
            try draw(Pair(box, ISO.`32000`.`2`.Text("x")), in: &row)
            #expect(row.layout.box.llx == 60)
            #expect(row.layout.box.lly == 40)
            var alignedRow = page()
            alignedRow.spacing.horizontal = 1
            try Pair(box, ISO.`32000`.`2`.Text("x")).render(verticalAlignment: .center, context: &alignedRow)
            #expect(alignedRow.layout.box.llx == 60)
            #expect(alignedRow.layout.box.lly == 40)
        }

        @Test func `decorated words are written with their lines and boxes, each run in its style`() throws {
            var context = page()
            func add(_ text: String, _ markup: ISO.`32000`.`2`.Annotation.Text.Markup.Kind?, _ color: ISO.`32000`.`2`.Color) throws {
                context.append(inline: try .init(encoding: text, font: .helvetica, size: 10, color: color, markup: markup))
            }
            try add("a b", nil, .black)
            try add("c", nil, .gray(0.5))
            try add(" u", .underline, .black)
            try add(" s", .strikeOut, .black)
            try add(" h", .highlight(.gray(0.9)), .black)
            context.flush.inline()
            #expect(
                lines(context) == [
                    "/Span << /ActualText (a bc u s h)>> BDC",
                    "BT",
                    "0 g",
                    "/F1 10 Tf",
                    "10 771.73 Td",
                    "(a) Tj",
                    "8.34 0 Td",
                    "(b) Tj",
                    "0.5 g",
                    "5.56 0 Td",
                    "(c) Tj",
                    "0 g",
                    "7.78 0 Td",
                    "(u) Tj",
                    "ET",
                    "0 G",
                    "0.5 w",
                    "31.68 770.23 m",
                    "37.24 770.23 l",
                    "S",
                    "BT",
                    "0 g",
                    "/F1 10 Tf",
                    "40.02 771.73 Td",
                    "(s) Tj",
                    "ET",
                    "0 G",
                    "0.5 w",
                    "40.02 774.35 m",
                    "45.02 774.35 l",
                    "S",
                    "0.9 g",
                    "47.8 768.73 5.56 11.5 re",
                    "f",
                    "BT",
                    "0 g",
                    "/F1 10 Tf",
                    "47.8 771.73 Td",
                    "(h) Tj",
                    "ET",
                    "EMC",
                ]
            )
        }

        @Test func `the text a reader copies keeps one space between words and names what it cannot read`() {
            func run(_ bytes: [UInt8]) -> PDF.Render.Run {
                PDF.Render.Run(bytes: bytes.map(Byte.init(bitPattern:)), font: .helvetica, size: 12, color: .black)
            }
            #expect(PDF.Render.Run.buildActualText(from: [run([0x20, 0x61, 0x20, 0x0A]), run([0x20, 0xE9, 0x81])]) == "a é?")
            let scalars = PDF.Render.Run(
                bytes: [Byte(bitPattern: 0)],
                scalars: ["\n", "п", " ", "\t", "и"],
                font: .helvetica,
                size: 12,
                color: .black
            )
            #expect(PDF.Render.Run.buildActualText(from: [scalars]) == "п и")
        }

        @Test func `a control character and a lookalike join the text around them`() throws {
            let runs = try PDF.Render.Run.runs(encoding: "a\n≠✓b", font: .helvetica, size: 12, color: .black)
            #expect(runs.map { $0.bytes.map(\.underlying) } == [[0x61, 0x0A, 0x21, 0x3D], [0x33], [0x62]])
        }

        @Test func `each scope writes the text that waits before it changes the style`() throws {
            let steps: [(inout PDF.Render) -> Void] = [
                { PDF.Render._pushBlock(&$0, role: nil, style: .init()) },
                { PDF.Render._pushList(&$0, .unordered) },
                { PDF.Render._pushItem(&$0) },
                { PDF.Render._popItem(&$0) },
                { PDF.Render._popList(&$0) },
                { PDF.Render._popBlock(&$0) },
            ]
            var context = page()
            for step in steps {
                try context.text("a")
                step(&context)
                #expect(!context.inline.hasRuns)
            }
            try context.text("a")
            PDF.Render._pushInline(&context, role: nil, style: .init())
            #expect(context.inline.hasRuns)
        }

        @Test func `a style sets its size, weight and color for its scope`() {
            var context = page()
            let bold = Renderer.Document.Style(font: .init(size: 9, weight: .bold), color: .gray)
            PDF.Render._pushBlock(&context, role: .section, style: bold)
            #expect(context.style.size == 9)
            #expect(context.style.font == ISO.`32000`.`2`.Font.helvetica.bold)
            #expect(context.style.color == .gray(0.5))
            PDF.Render._pushInline(&context, role: nil, style: .init(font: .init(weight: .normal), color: .red))
            #expect(context.style.font == .helvetica)
            #expect(context.style.color == .rgb(r: 0.8, g: 0, b: 0))
            PDF.Render._popInline(&context)
            PDF.Render._popBlock(&context)
            #expect(context.style == page().style)
        }

        @Test func `an image is shown by its text on lines of its own`() throws {
            var context = page()
            try context.text("a")
            try context.image(source: "a.png", alt: "b")
            try context.image(source: "a.png", alt: "")
            #expect(lines(context).filter { $0.hasSuffix("Tj") } == ["(a) Tj", "([b]) Tj", "([image]) Tj"])
            #expect(abs(context.layout.box.lly.underlying - 53.2) < 0.001)
        }

        @Test func `a color in process inks is written for text`() throws {
            var context = page()
            try context.emit.text(
                "a",
                at: .init(x: 10, y: 92),
                font: .helvetica,
                size: 12,
                color: .cmyk(c: 0, m: 1, y: 0.5, k: 0.25)
            )
            #expect(lines(context).contains("0 1 0.5 0.25 k"))
        }

        @Test func `a table names each of its parts`() throws {
            func tag<T>(_ tag: T) throws -> String? {
                var context = page()
                try PDF.Render.Element(tag: tag) { PDF.Render.Spacer(1) }.render(context: &context)
                #expect(lines(context).last == "EMC")
                return lines(context).first
            }
            #expect(try tag(ISO.`32000`.`2`.Table()) == "/Table BMC")
            #expect(try tag(ISO.`32000`.`2`.Table(summary: "Sales")) == "/Table << /Summary (Sales)>> BDC")
            #expect(try tag(ISO.`32000`.`2`.TR()) == "/TR BMC")
            #expect(try tag(ISO.`32000`.`2`.TD()) == "/TD BMC")
            #expect(try tag(ISO.`32000`.`2`.THead()) == "/THead BMC")
            #expect(try tag(ISO.`32000`.`2`.TBody()) == "/TBody BMC")
            #expect(try tag(ISO.`32000`.`2`.TFoot()) == "/TFoot BMC")
        }

        @Test(arguments: [(Direction.Horizontal.Alignment.leading, 10.0), (.center, 101.66), (.trailing, 193.32)])
        func `a line is set by its words and the spaces between them, not the space after it`(
            alignment: Direction.Horizontal.Alignment,
            start: Double
        ) throws {
            var context = page()
            context.style.alignment = alignment
            context.append(inline: try .init(encoding: "a b ", font: .helvetica, size: 12, color: .black))
            context.flush.inline()
            #expect(lines(context).first { $0.hasSuffix("Td") }?.split(separator: " ").first.flatMap { Double($0) } == start)
        }

        @Test func `a space is as wide as in the font of its own run`() throws {
            var context = page()
            context.append(inline: try .init(encoding: "a b", font: .helvetica, size: 10, color: .black))
            context.append(inline: try .init(encoding: " c d", font: .courier, size: 10, color: .black))
            context.flush.inline()
            #expect(lines(context).filter { $0.hasSuffix("Td") } == ["10 771.73 Td", "8.34 0 Td", "11.56 0 Td", "12 0 Td"])
        }
    }
#endif
