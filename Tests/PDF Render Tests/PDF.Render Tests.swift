#if Render
    import Byte
    import IETF_RFC_3986
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Document_interchange
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Syntax
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text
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
    }
#endif
