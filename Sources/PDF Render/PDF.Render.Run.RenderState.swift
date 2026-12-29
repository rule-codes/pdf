#if Render
    import ASCII
    import Byte
    import IETF_RFC_3986
    import ISO
    public import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Syntax
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text
    import ISO_32000_2_Character_sets_and_encodings
    import Layout
    import Typesetting

    extension PDF.Render.Run {

        internal static func renderRuns(
            _ runs: [PDF.Render.Run],
            context: inout PDF.Render
        ) {
            let actualText = context.mode.extent == nil ? buildActualText(from: runs) : ""
            if !actualText.isEmpty {
                context.beginMarked(.span, properties: [.actualText: .string(actualText)])
            }
            defer {
                if !actualText.isEmpty {
                    context.endMarked()
                }
            }

            var written = Position(run: 0, offset: 0)
            var cut = written

            let measure: Double? = context.mode.nowrap ? nil : context.layout.box.width.underlying
            let preformatted = context.mode.preformatted

            var state = RenderState()
            state.lineBytes.reserveCapacity(512)
            state.words.reserveCapacity(32)

            var lastWasWhitespace = !preformatted
            var isFirstLine = true
            var currentRunIndex = 0

            func flush(_ state: inout RenderState, _ context: inout PDF.Render) {
                emitLines(
                    state,
                    runs: runs,
                    measure: measure,
                    isFirstLine: &isFirstLine,
                    written: &written,
                    cut: &cut,
                    context: &context
                )
                state.clearLine()
            }

            var cachedSpaceWidth: ISO.`32000`.`2`.UserSpace.Width = .quantized(0)
            var cachedSpaceFont: ISO.`32000`.`2`.Font?
            var cachedSpaceFontSize: ISO.`32000`.`2`.UserSpace.Size<1>?

            for run in runs {

                if cachedSpaceFont != run.font || cachedSpaceFontSize != run.size {
                    cachedSpaceWidth = run.font.winAnsi.width(
                        of: CollectionOfOne(Byte(UInt8.ascii.space)),
                        atSize: run.size
                    )
                    cachedSpaceFont = run.font
                    cachedSpaceFontSize = run.size
                }

                func endWord() {
                    guard state.hasWord else { return }
                    state.endWord(
                        width: run.width(of: state.word),
                        end: Position(run: currentRunIndex, offset: consumed)
                    )
                }

                let composite = run.font.isEmbedded
                let unitLength = composite ? 2 : 1
                var scalars = run.scalars.makeIterator()
                var rest = run.bytes[...]
                var consumed: Int { run.bytes.count - rest.count }
                while rest.count >= unitLength, let byte = rest.first {

                    let unit = rest.prefix(unitLength)
                    let code: UInt32 = composite ? (scalars.next()?.value ?? 0) : UInt32(byte.underlying)
                    rest = rest.dropFirst(unitLength)

                    switch code {
                    case UInt32(UInt8.ascii.newline) where preformatted || !context.mode.collapsesLineBreaks:
                        endWord()
                        flush(&state, &context)
                        lastWasWhitespace = !preformatted

                    case UInt32(UInt8.ascii.space), UInt32(UInt8.ascii.newline):
                        if state.hasWord {
                            endWord()
                            lastWasWhitespace = false
                        }
                        if preformatted || (!lastWasWhitespace && !state.words.isEmpty) {
                            state.addGap(cachedSpaceWidth)
                        }
                        lastWasWhitespace = true

                    case UInt32(UInt8.ascii.htab):
                        endWord()
                        state.addGap(cachedSpaceWidth * 4)
                        lastWasWhitespace = true

                    default:
                        state.lineBytes.append(contentsOf: unit)
                    }
                }

                if state.hasWord {
                    endWord()
                    lastWasWhitespace = false
                }

                currentRunIndex += 1
            }

            flush(&state, &context)
        }

        fileprivate struct RenderState {

            var lineBytes: [Byte] = []

            var words: [WordDescriptor] = []

            private var wordStart = 0

            init() {}
        }

        fileprivate struct WordDescriptor {
            let byteLength: Int
            let width: ISO.`32000`.`2`.UserSpace.Width
            var gapAfter: ISO.`32000`.`2`.UserSpace.Width
            let end: Position

            init(_ bytes: ArraySlice<Byte>, width: ISO.`32000`.`2`.UserSpace.Width, end: Position) {
                self.byteLength = bytes.count
                self.width = width
                self.gapAfter = .quantized(0)
                self.end = end
            }
        }

        fileprivate struct Position {
            let run: Int
            let offset: [Byte].Index
        }

        private static func actualText(
            of runs: [PDF.Render.Run],
            from start: Position,
            to end: Position? = nil
        ) -> String {
            let last = end?.run ?? runs.index(before: runs.endIndex)
            return buildActualText(
                from: (start.run...last).map { index in
                    let run = runs[index]
                    let lower = index == start.run ? start.offset : 0
                    let upper = index == end?.run ? end?.offset ?? run.bytes.count : run.bytes.count
                    let unit = run.font.isEmbedded ? 2 : 1
                    return PDF.Render.Run(
                        bytes: Array(run.bytes[lower..<upper]),
                        scalars: run.scalars.isEmpty ? [] : Array(run.scalars[lower / unit..<upper / unit]),
                        font: run.font,
                        size: run.size,
                        color: run.color
                    )
                }
            )
        }

        private static func emitLines(
            _ state: borrowing RenderState,
            runs: [PDF.Render.Run],
            measure: Double?,
            isFirstLine: inout Bool,
            written: inout Position,
            cut: inout Position,
            context: inout PDF.Render
        ) {
            let lines = Typesetting.lines(
                of: state.words.map { Typesetting.Word(width: $0.width.underlying, gap: $0.gapAfter.underlying) },
                within: measure.map { $0 + rounding }
            )
            if context.mode.extent != nil {
                include(state.words, lines: lines, nowrap: measure == nil, context: &context)
                return
            }
            var bytes = state.lineBytes[...]
            var words = state.words[...]
            for line in lines {
                if !context.mode.measurement,
                    context.page.exceeds(adding: context.style.line.height),
                    context.splitActualText(
                        before: actualText(of: runs, from: cut, to: written),
                        after: actualText(of: runs, from: written)
                    )
                {
                    cut = written
                }
                emitLine(words.prefix(line.count), bytes: &bytes, runs: runs, context: &context, isFirstLine: isFirstLine)
                if let word = words.prefix(line.count).last {
                    written = word.end
                }
                words = words.dropFirst(line.count)
                isFirstLine = false
            }
        }

        private static var rounding: Double { 0.000_001 }

        private static func include(
            _ words: [WordDescriptor],
            lines: [Range<Int>],
            nowrap: Bool,
            context: inout PDF.Render
        ) {
            let llx = context.layout.box.llx
            let urx = context.layout.box.urx
            for line in lines {
                var width = 0.0
                for word in words[line].dropLast() {
                    width += word.width.underlying + word.gapAfter.underlying
                }
                var widest = 0.0
                for word in words[line] {
                    widest = max(widest, word.width.underlying)
                }
                if let last = words[line].last {
                    width += last.width.underlying
                }
                context.mode.extent?.include(line: width, word: nowrap ? width : widest, from: llx, to: urx)
            }
        }

        private static func emitLine(
            _ words: ArraySlice<WordDescriptor>,
            bytes: inout ArraySlice<Byte>,
            runs: [PDF.Render.Run],
            context: inout PDF.Render,
            isFirstLine: Bool
        ) {
            let leading = context.style.line.height
            context.page.ensure(height: leading)

            if isFirstLine, let pending = context.list.marker {
                emitListMarker(pending.marker, at: pending.x, context: &context)
                context.list.marker = nil
            }

            let baselineY = context.layout.box.lly + context.style.line.ascent

            var totalWidth: ISO.`32000`.`2`.UserSpace.Width = .quantized(0)
            for word in words.dropLast() {
                totalWidth += word.width
                totalWidth += word.gapAfter
            }
            if let last = words.last { totalWidth += last.width }

            let availableWidth = context.layout.box.width
            let alignmentOffset: ISO.`32000`.`2`.UserSpace.Width
            switch context.style.alignment {
            case .leading:
                alignmentOffset = .quantized(0)

            case .center:
                alignmentOffset = .max(.zero, (availableWidth - totalWidth) / 2)

            case .trailing:
                alignmentOffset = .max(.zero, availableWidth - totalWidth)
            }

            var currentX = context.layout.box.llx + alignmentOffset

            var segmentBytes: [Byte] = []
            segmentBytes.reserveCapacity(256)
            var segmentStartX = currentX
            var segmentWidth: ISO.`32000`.`2`.UserSpace.Width = .quantized(0)
            var current: (index: Int, run: PDF.Render.Run)?

            for word in words {
                if let ended = current, ended.index != word.end.run {

                    if !segmentBytes.isEmpty {
                        emitSegment(
                            bytes: segmentBytes,
                            at: segmentStartX,
                            width: segmentWidth,
                            baselineY: baselineY,
                            run: ended.run,
                            context: &context
                        )
                        segmentBytes.removeAll(keepingCapacity: true)
                    }
                    segmentStartX = currentX
                    segmentWidth = .quantized(0)
                }

                segmentBytes.append(contentsOf: bytes.prefix(word.byteLength))
                bytes = bytes.dropFirst(word.byteLength)
                segmentWidth += word.width
                if current?.index != word.end.run {
                    current = (index: word.end.run, run: runs[word.end.run])
                }

                currentX += word.width

                if word.gapAfter > .quantized(0) {

                    if !segmentBytes.isEmpty, let current {
                        emitSegment(
                            bytes: segmentBytes,
                            at: segmentStartX,
                            width: segmentWidth,
                            baselineY: baselineY,
                            run: current.run,
                            context: &context
                        )
                        segmentBytes.removeAll(keepingCapacity: true)
                    }
                    currentX += word.gapAfter
                    segmentStartX = currentX
                    segmentWidth = .quantized(0)
                }
            }

            if !segmentBytes.isEmpty, let current {
                emitSegment(
                    bytes: segmentBytes,
                    at: segmentStartX,
                    width: segmentWidth,
                    baselineY: baselineY,
                    run: current.run,
                    context: &context
                )
            }

            context.layout.box.lly += leading
        }

        private static func emitSegment(
            bytes: [Byte],
            at x: ISO.`32000`.`2`.UserSpace.X,
            width: ISO.`32000`.`2`.UserSpace.Width,
            baselineY: ISO.`32000`.`2`.UserSpace.Y,
            run: PDF.Render.Run,
            context: inout PDF.Render
        ) {
            let textY = baselineY - run.rise

            if case .highlight(let annotationColor) = run.markup {
                let fillColor: ISO.`32000`.`2`.Color =
                    switch annotationColor {
                    case .transparent: .gray(1)
                    case .gray(let g): .gray(g)
                    case .rgb(let r, let g, let b): .rgb(r: r, g: g, b: b)
                    case .cmyk(let c, let m, let y, let k): .cmyk(c: c, m: m, y: y, k: k)
                    }
                let bgRect = ISO.`32000`.`2`.UserSpace.Rectangle(
                    x: x,
                    y: textY - (run.size * 0.85).height,
                    width: width,
                    height: (run.size * 1.15).height
                )
                context.emit.rectangle(bgRect, fill: fillColor, stroke: nil)
            }

            context.emit.text(
                bytes,
                at: ISO.`32000`.`2`.UserSpace.Coordinate(x: x, y: textY),
                font: run.font,
                size: run.size,
                color: run.color
            )

            if let decoration = run.markup {
                switch decoration {
                case .underline:
                    let underlineY = textY + (run.size * 0.15).height
                    let lineWidth = max((run.size * 0.05).width, ISO.`32000`.`2`.UserSpace.Width(0.5))
                    context.emit.line(
                        from: ISO.`32000`.`2`.UserSpace.Coordinate(x: x, y: underlineY),
                        to: ISO.`32000`.`2`.UserSpace.Coordinate(x: x + width, y: underlineY),
                        color: run.color,
                        width: lineWidth
                    )

                case .strikeOut:
                    let xHeight = run.font.metrics.xHeight(atSize: run.size)
                    let strikeY = textY - xHeight / 2
                    let lineWidth = max((run.size * 0.05).width, ISO.`32000`.`2`.UserSpace.Width(0.5))
                    context.emit.line(
                        from: ISO.`32000`.`2`.UserSpace.Coordinate(x: x, y: strikeY),
                        to: ISO.`32000`.`2`.UserSpace.Coordinate(x: x + width, y: strikeY),
                        color: run.color,
                        width: lineWidth
                    )

                case .highlight, .squiggly:
                    break
                }
            }

            let linkRect = ISO.`32000`.`2`.UserSpace.Rectangle(
                x: x,
                y: textY - run.size.height * 0.85,
                width: width,
                height: run.size.height * 1.15
            )
            if let internalId = run.anchor {
                context.annotate(rect: linkRect, anchor: internalId)
            } else if let url = run.uri {
                context.annotate(rect: linkRect, uri: url)
            }
        }

        private static func emitListMarker(
            _ marker: PDF.Render.Marker,
            at markerX: ISO.`32000`.`2`.UserSpace.X,
            context: inout PDF.Render
        ) {
            let markerBaselineY = context.layout.box.lly + context.style.line.ascent
            let baseFont = context.style.font
            let baseFontSize = context.style.size

            switch marker {
            case .text(let bytes, let font):
                context.emit.text(
                    bytes,
                    at: ISO.`32000`.`2`.UserSpace.Coordinate(x: markerX, y: markerBaselineY),
                    font: font,
                    size: context.style.size,
                    color: context.style.color
                )

            case .strokedCircle(let circle, let strokeWidth):
                let xHeight = baseFont.metrics.xHeight(atSize: baseFontSize)
                let centerY = markerBaselineY - xHeight * 0.6
                let centerX = markerX + circle.measure
                context.emit.circle(
                    center: ISO.`32000`.`2`.UserSpace.Coordinate(x: centerX, y: centerY),
                    radius: circle.measure,
                    fill: nil,
                    stroke: context.style.color,
                    strokeWidth: strokeWidth
                )

            case .filledCircle(let circle):
                let xHeight = baseFont.metrics.xHeight(atSize: baseFontSize)
                let centerY = markerBaselineY - xHeight / 2
                let centerX = markerX + circle.measure
                context.emit.circle(
                    center: ISO.`32000`.`2`.UserSpace.Coordinate(x: centerX, y: centerY),
                    radius: circle.measure,
                    fill: context.style.color,
                    stroke: nil
                )

            case .filledSquare(let square):
                let xHeight = baseFont.metrics.xHeight(atSize: baseFontSize)
                let halfXHeight = xHeight / 2
                let halfSquareHeight = square.height / 2
                let squareY = markerBaselineY - halfXHeight - halfSquareHeight
                let rect = ISO.`32000`.`2`.UserSpace.Rectangle(
                    x: markerX,
                    y: squareY,
                    width: square.width,
                    height: square.height
                )
                context.emit.rectangle(rect, fill: context.style.color, stroke: nil)
            }
        }

        internal static func buildActualText(from runs: [PDF.Render.Run]) -> String {

            let totalBytes = runs.reduce(0) { $0 &+ $1.bytes.count }
            var utf8Buffer: [Byte] = []
            utf8Buffer.reserveCapacity(totalBytes)

            var lastWasSpace = true

            for run in runs {
                guard !run.bytes.isEmpty else { continue }

                if !run.scalars.isEmpty {
                    for scalar in run.scalars {
                        if scalar.value < 0x80, ASCII.Classification.isWhitespace(UInt8(scalar.value)) {
                            if !lastWasSpace {
                                utf8Buffer.append(.ascii.space)
                                lastWasSpace = true
                            }
                        } else {
                            for unit in scalar.utf8 {
                                utf8Buffer.append(Byte(bitPattern: unit))
                            }
                            lastWasSpace = false
                        }
                    }
                    continue
                }

                for byte in run.bytes {
                    if ASCII.Classification.isWhitespace(byte.underlying) {

                        if !lastWasSpace {
                            utf8Buffer.append(.ascii.space)
                            lastWasSpace = true
                        }
                    } else if byte.underlying < 0x80 {

                        utf8Buffer.append(byte)
                        lastWasSpace = false
                    } else if let scalar = ISO.`32000`.`2`.WinAnsiEncoding.decode(byte) {

                        for unit in scalar.utf8 {
                            utf8Buffer.append(Byte(bitPattern: unit))
                        }
                        lastWasSpace = false
                    } else {

                        utf8Buffer.append(.ascii.questionMark)
                        lastWasSpace = false
                    }
                }
            }

            return String(decoding: utf8Buffer, as: UTF8.self)
        }
    }

    extension PDF.Render.Run.RenderState {

        var hasWord: Bool { wordStart < lineBytes.count }

        var word: ArraySlice<Byte> { lineBytes.dropFirst(wordStart) }

        mutating func endWord(width: ISO.`32000`.`2`.UserSpace.Width, end: PDF.Render.Run.Position) {
            words.append(PDF.Render.Run.WordDescriptor(word, width: width, end: end))
            wordStart = lineBytes.count
        }

        mutating func addGap(_ width: ISO.`32000`.`2`.UserSpace.Width) {
            if var last = words.popLast() {
                last.gapAfter += width
                words.append(last)
            }
        }

        mutating func clearLine() {
            lineBytes.removeAll(keepingCapacity: true)
            words.removeAll(keepingCapacity: true)
            wordStart = 0
        }
    }
#endif
