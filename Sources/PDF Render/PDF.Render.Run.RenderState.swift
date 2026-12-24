#if Render
    import ASCII
    import Byte
    import IETF_RFC_3986
    import ISO
    public import ISO_32000_2
    import ISO_32000_2_Interactive_features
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
            guard !runs.isEmpty else { return }

            let actualText = buildActualText(from: runs)
            if !actualText.isEmpty {
                context.stream.beginActualTextSpan(actualText)
            }
            defer {
                if !actualText.isEmpty {
                    context.stream.endActualTextSpan()
                }
            }

            let measure: Double? = context.mode.nowrap ? nil : context.layout.box.width.underlying
            let preformatted = context.mode.preformatted

            var state = RenderState()
            state.lineBytes.reserveCapacity(512)
            state.words.reserveCapacity(32)

            var lastWasWhitespace = !preformatted
            var isFirstLine = true
            var currentRunIndex = 0

            func flush(_ state: inout RenderState, _ context: inout PDF.Render) {
                let lines = Typesetting.lines(
                    of: state.words.map { Typesetting.Word(width: $0.width.underlying, gap: $0.gapAfter.underlying) },
                    within: measure
                )
                for line in lines {
                    emitLine(&state, range: line, runs: runs, context: &context, isFirstLine: isFirstLine)
                    isFirstLine = false
                }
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
                    state.endWord(width: run.width(of: state.word), runIndex: currentRunIndex)
                }

                let composite = run.font.isEmbedded
                let unitLength = composite ? 2 : 1
                var offset = 0
                while offset + unitLength <= run.bytes.count {

                    let unit = run.bytes[offset..<(offset + unitLength)]
                    let code: UInt32 =
                        composite
                        ? (run.scalars.indices.contains(offset / 2) ? run.scalars[offset / 2].value : 0)
                        : UInt32(run.bytes[offset].underlying)
                    offset += unitLength

                    switch code {
                    case UInt32(UInt8.ascii.newline):
                        endWord()
                        flush(&state, &context)
                        lastWasWhitespace = !preformatted

                    case UInt32(UInt8.ascii.space):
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

            var wordStart = 0
        }

        fileprivate struct WordDescriptor {
            let byteStart: Int
            let byteLength: Int
            let width: ISO.`32000`.`2`.UserSpace.Width
            var gapAfter: ISO.`32000`.`2`.UserSpace.Width
            let runIndex: Int
        }

        private static func emitLine(
            _ state: inout RenderState,
            range: Range<Int>,
            runs: [PDF.Render.Run],
            context: inout PDF.Render,
            isFirstLine: Bool
        ) {
            guard !range.isEmpty else { return }

            let leading = context.style.line.height
            context.page.ensure(height: leading)

            if isFirstLine, let pending = context.list.marker {
                emitListMarker(pending.marker, at: pending.x, context: &context)
                context.list.marker = nil
            }

            let baselineY = context.layout.box.lly + context.style.line.ascent

            var totalWidth: ISO.`32000`.`2`.UserSpace.Width = .quantized(0)
            for i in range {
                totalWidth += state.words[i].width
                if i < range.upperBound - 1 {
                    totalWidth += state.words[i].gapAfter
                }
            }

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
            var currentStyle: StyleKey?

            for word in state.words[range] {
                let run = runs[word.runIndex]

                let wordStyle = StyleKey(run: run, index: word.runIndex)

                if let current = currentStyle, current != wordStyle {

                    if !segmentBytes.isEmpty {
                        emitSegment(
                            bytes: segmentBytes,
                            at: segmentStartX,
                            width: segmentWidth,
                            baselineY: baselineY,
                            run: runs[current.runIndex],
                            context: &context
                        )
                        segmentBytes.removeAll(keepingCapacity: true)
                    }
                    segmentStartX = currentX
                    segmentWidth = .quantized(0)
                }

                let wordBytes = state.lineBytes[word.byteStart..<(word.byteStart + word.byteLength)]
                segmentBytes.append(contentsOf: wordBytes)
                segmentWidth += word.width
                currentStyle = wordStyle

                currentX += word.width

                if word.gapAfter > .quantized(0) {

                    if !segmentBytes.isEmpty, let style = currentStyle {
                        emitSegment(
                            bytes: segmentBytes,
                            at: segmentStartX,
                            width: segmentWidth,
                            baselineY: baselineY,
                            run: runs[style.runIndex],
                            context: &context
                        )
                        segmentBytes.removeAll(keepingCapacity: true)
                    }
                    currentX += word.gapAfter
                    segmentStartX = currentX
                    segmentWidth = .quantized(0)
                }
            }

            if !segmentBytes.isEmpty, let style = currentStyle {
                emitSegment(
                    bytes: segmentBytes,
                    at: segmentStartX,
                    width: segmentWidth,
                    baselineY: baselineY,
                    run: runs[style.runIndex],
                    context: &context
                )
            }

            context.layout.box.lly += leading
        }

        private struct StyleKey: Equatable {
            let runIndex: Int
            let font: ISO.`32000`.`2`.Font
            let size: ISO.`32000`.`2`.UserSpace.Size<1>
            let color: ISO.`32000`.`2`.Color
            let markup: ISO.`32000`.`2`.Annotation.Text.Markup.Kind?
            let rise: ISO.`32000`.`2`.UserSpace.Height
            let uri: IETF.RFC.`3986`.URI?
            let anchor: String?

            init(run: PDF.Render.Run, index: Int) {
                self.runIndex = index
                self.font = run.font
                self.size = run.size
                self.color = run.color
                self.markup = run.markup
                self.rise = run.rise
                self.uri = run.uri
                self.anchor = run.anchor
            }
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

            let totalBytes = runs.reduce(0) { $0 + $1.bytes.count }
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

        var word: ArraySlice<Byte> { lineBytes[wordStart...] }

        mutating func endWord(width: ISO.`32000`.`2`.UserSpace.Width, runIndex: Int) {
            words.append(
                PDF.Render.Run.WordDescriptor(
                    byteStart: wordStart,
                    byteLength: lineBytes.count - wordStart,
                    width: width,
                    gapAfter: .quantized(0),
                    runIndex: runIndex
                )
            )
            wordStart = lineBytes.count
        }

        mutating func addGap(_ width: ISO.`32000`.`2`.UserSpace.Width) {
            if !words.isEmpty {
                words[words.index(before: words.endIndex)].gapAfter += width
            }
        }

        mutating func clearLine() {
            lineBytes.removeAll(keepingCapacity: true)
            words.removeAll(keepingCapacity: true)
            wordStart = 0
        }
    }
#endif
