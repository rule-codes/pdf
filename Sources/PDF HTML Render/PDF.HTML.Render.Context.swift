#if HTML
    import Buffer
    import Buffer_Linear
    import Buffer_Ring
    import Buffer_Sharing
    import Byte
    import Copy_on_Write
    import Dictionary
    import Dictionary_Ordered
    import Geometry
    import WHATWG_HTML_Render
    import Hash_Table_Indexed
    import IETF_RFC_3986
    import ISO
    import ISO_32000_3_Terms_and_definitions
    import ISO_32000_8_Graphics
    import ISO_32000_9_Text
    import Layout
    import Memory
    import PDF_Render
    import Renderer
    import Renderer_Document
    import Storage
    import Store

    extension PDF.HTML.Render {

        @CoW
        struct Context {

            var pdf: PDF.Render

            private(set) var configuration: PDF.HTML.Render.Configuration

            var table: Context.Table?

            var pendingTableBorderColor: ISO.`32000`.Color?

            var pendingTableBorderWidth: ISO.`32000`.UserSpace.Size<1>?

            var pendingSideBorderTop: Element.Scope.Side?
            var pendingSideBorderRight: Element.Scope.Side?
            var pendingSideBorderBottom: Element.Scope.Side?
            var pendingSideBorderLeft: Element.Scope.Side?

            var pendingExplicitWidth: Bool = false

            var attributes: WHATWG.HTML.Context.Attributes = .init()

            var link: Link = .init()

            var pendingBottomMargin: ISO.`32000`.UserSpace.Height = .quantized(0)

            var avoidPageBreakAfter: Bool = false
            var forcePageBreakAfter: Bool = false
            var avoidPageBreakInside: Bool = false

            var speculativeSnapshot: PDF.HTML.Render.Context?

            var unencodable: [Unicode.Scalar] = []

            var speculativeActions: [Renderer::Renderer.Document.Action]?

            var section: Section = .init()

            var elementStack: [Element.Scope] = []

            var styleScopeStack: [Style.Snapshot] = []

            var insideStyleBlock: Bool = false

            var currentStyleBlockBuffer: String = ""

            var collectedStyleBlocks: [String] = []

            var insideTitleBlock: Bool = false

            var parsedStylesheet: PDF.HTML.Render.CSS.Stylesheet = PDF.HTML.Render.CSS.Stylesheet()
        }
    }

    extension PDF.HTML.Render.Context {

        mutating func applyCollapsedMargin(
            top topMargin: ISO.`32000`.UserSpace.Height,
            bottom bottomMargin: ISO.`32000`.UserSpace.Height
        ) {

            if pdf.inline.hasRuns {
                pdf.flush.inline()
            }

            let collapsedMargin = max(pendingBottomMargin, topMargin)

            if collapsedMargin > .quantized(0) {
                pdf.advance(collapsedMargin)
            }

            pendingBottomMargin = bottomMargin
        }

        mutating func resetMarginCollapsing() {
            pendingBottomMargin = .quantized(0)
        }
    }

    extension PDF.HTML.Render.Context {

        mutating func withSavedStyleState(
            _ body: (inout PDF.HTML.Render.Context) -> Void
        ) {
            let snapshot = Style.Snapshot(from: self)
            body(&self)
            snapshot.restore(to: &self)
        }
    }

    extension PDF.HTML.Render.Context {

        mutating func measureContentHeight(
            _ render: (inout PDF.HTML.Render.Context) -> Void
        ) -> ISO.`32000`.UserSpace.Height {
            let snapshot = Snapshot(from: pdf)
            let configuration = configuration
            let pendingBottomMargin = pendingBottomMargin

            return pdf.measure { measureContext in
                var tempContext = PDF.HTML.Render.Context(pdf: measureContext, configuration: configuration)
                tempContext.pendingBottomMargin = pendingBottomMargin
                snapshot.restore(to: &tempContext.pdf)
                render(&tempContext)
                tempContext.pdf.flush.inline()
                measureContext.layout.box.lly = tempContext.pdf.layout.box.lly
            }
        }
    }

    extension PDF.HTML.Render.Context {
        mutating func with<T>(
            _ keyPath: WritableKeyPath<PDF.HTML.Render.Context, T>,
            _ body: (inout T) -> Void
        ) {
            var value = self[keyPath: keyPath]
            body(&value)
            self[keyPath: keyPath] = value
        }
    }

    extension PDF.HTML.Render.Context {
        mutating func with<T>(
            _ keyPath: WritableKeyPath<PDF.HTML.Render.Context, T?>,
            _ body: (inout T) -> Void
        ) {
            guard var value = self[keyPath: keyPath] else { return }
            body(&value)
            self[keyPath: keyPath] = value
        }
    }

    extension PDF.HTML.Render.Context {

        mutating func applyParsedCSSRules(forTagName tagName: String) {
            for rule in parsedStylesheet.rules {

                switch rule.mediaContext {
                case .unconditional, .printIncludes:
                    break

                case .screenOnly, .bareFeature, .other:
                    continue
                }

                let matches = rule.selectors.contains { selector in
                    switch selector {
                    case .universal:
                        return true

                    case .type(let s):
                        return s == tagName

                    case .unsupported:
                        return false
                    }
                }
                guard matches else { continue }

                for decl in rule.declarations {
                    PDF.HTML.Render.CSS.Apply.apply(
                        declaration: decl,
                        to: &self
                    )
                }
            }
        }
    }

    extension PDF.HTML.Render.Context {

        mutating func interpret(_ action: Renderer::Renderer.Document.Action) {
            switch action {
            case .text(let content): text(content)

            case .break(let kind):
                switch kind {
                case .line: lineBreak()
                case .thematic: thematicBreak()
                case .page: pageBreak()
                }

            case .image(let source, let alt): image(source: source, alt: alt)
            case .attribute(let name, let value): set(attribute: name, value)
            case .class(let name): add(class: name)
            case .raw(let bytes): write(raw: bytes)

            case .style(let declaration, let atRule, let selector, let pseudo):
                _ = register(style: declaration, atRule: atRule, selector: selector, pseudo: pseudo)

            case .push(let push):
                switch push {
                case .block(let role, let style):
                    Self._pushBlock(&self, role: role, style: style)

                case .inline(let role, let style):
                    Self._pushInline(&self, role: role, style: style)

                case .list(let kind, let start):
                    Self._pushList(&self, kind: kind, start: start)

                case .item:
                    Self._pushItem(&self)

                case .link(let destination):
                    Self._pushLink(&self, destination: destination)

                case .attributes:
                    Self._pushAttributes(&self)

                case .element(let tagName, let isBlock, let isVoid, let isPreElement):
                    Self._pushElement(
                        &self,
                        tagName: tagName,
                        isBlock: isBlock,
                        isVoid: isVoid,
                        isPreElement: isPreElement
                    )

                case .style:
                    Self._pushStyle(&self)

                case .identity:
                    break
                }

            case .pop(let pop):
                switch pop {
                case .block: Self._popBlock(&self)
                case .inline: Self._popInline(&self)
                case .list: Self._popList(&self)
                case .item: Self._popItem(&self)
                case .link: Self._popLink(&self)
                case .attributes: Self._popAttributes(&self)
                case .element(let isBlock): Self._popElement(&self, isBlock: isBlock)
                case .style: Self._popStyle(&self)
                case .identity: break
                }
            }
        }
    }

    extension PDF.HTML.Render.Context {

        mutating func text(_ content: borrowing String) {

            if insideStyleBlock {
                currentStyleBlockBuffer += copy content
                return
            }
            if insideTitleBlock {
                return
            }

            let copy = copy content

            if var recording = table?.recording.take() {
                recording.commands.append(.text(copy))

                if recording.currentCellColumn != nil {
                    let runs: [PDF.Render.Run]
                    do throws(PDF.Render.Text.Error) {
                        runs = try PDF.Render.Run.runs(
                            encoding: copy,
                            font: pdf.style.font,
                            size: pdf.style.size,
                            color: pdf.style.color
                        )
                    } catch {
                        refuse(error)
                        runs = []
                    }
                    let spaceWidth = pdf.style.font.winAnsi.width(
                        of: [Byte(UInt8.ascii.space)],
                        atSize: pdf.style.size
                    )
                    var maxToken: ISO.`32000`.UserSpace.Width = .quantized(0)
                    var lineWidth: ISO.`32000`.UserSpace.Width = .quantized(0)
                    for run in runs {
                        var tokenStart = 0
                        for (i, byte) in run.bytes.enumerated() {
                            if ASCII.Classification.isWhitespace(byte.underlying) {
                                if i > tokenStart {
                                    let tokenBytes = Array(run.bytes[tokenStart..<i])
                                    let w = run.font.winAnsi.width(of: tokenBytes, atSize: run.size)
                                    if w > maxToken { maxToken = w }
                                    lineWidth += w
                                }
                                lineWidth += spaceWidth
                                tokenStart = i + 1
                            }
                        }
                        if tokenStart < run.bytes.count {
                            let tokenBytes = Array(run.bytes[tokenStart...])
                            let w = run.font.winAnsi.width(of: tokenBytes, atSize: run.size)
                            if w > maxToken { maxToken = w }
                            lineWidth += w
                        }
                    }
                    if maxToken > recording.currentCellMinWidth {
                        recording.currentCellMinWidth = maxToken
                    }

                    recording.currentLineWidth += lineWidth
                }
                table?.recording = recording
                return
            }

            if section.activeHeading?.text.isEmpty == false {
                section.activeHeading?.text += " "
            }
            section.activeHeading?.text += copy

            let runs: [PDF.Render.Run]
            do throws(PDF.Render.Text.Error) {
                runs = try PDF.Render.Run.runs(
                    encoding: copy,
                    font: pdf.style.font,
                    size: pdf.style.size,
                    color: pdf.style.color,
                    markup: pdf.style.markup,
                    rise: pdf.style.rise,
                    uri: link.currentURL,
                    anchor: link.currentInternalId
                )
            } catch {
                refuse(error)
                return
            }
            for run in runs {
                pdf.append(inline: run)
            }
        }

        mutating func lineBreak() {
            if var recording = table?.recording.take() {
                recording.commands.append(.lineBreak)

                if recording.currentCellColumn != nil {
                    let lw = recording.currentLineWidth
                    if lw > recording.currentCellMaxWidth {
                        recording.currentCellMaxWidth = lw
                    }
                    recording.currentLineWidth = .quantized(0)
                }
                table?.recording = recording
                return
            }
            pdf.flush.inline()
            pdf.advance.line()
        }

        mutating func thematicBreak() {
            if table?.recording != nil {
                table?.recording?.commands.append(.thematicBreak)
                return
            }
            pdf.flush.inline()
            let spacing = (configuration.text.size * configuration.gap).height
            pdf.advance(spacing)
            let layoutBox = pdf.layout.box
            pdf.emit.line(
                from: ISO.`32000`.UserSpace.Coordinate(x: layoutBox.llx, y: layoutBox.lly),
                to: ISO.`32000`.UserSpace.Coordinate(x: layoutBox.urx, y: layoutBox.lly),
                color: .gray(0.5),
                width: .quantized(1)
            )
            pdf.advance(spacing)
        }

        mutating func image(source: String, alt: String) {
            if table?.recording != nil {
                table?.recording?.commands.append(.image(source: source, alt: alt))
                return
            }
            pdf.flush.inline()
            do throws(PDF.Render.Text.Error) {
                let run = try PDF.Render.Run(
                    encoding: alt.isEmpty ? "[image]" : "[\(alt)]",
                    font: pdf.style.font.italic,
                    size: pdf.style.size,
                    color: .gray(0.5)
                )
                pdf.append(inline: run)
            } catch {
                refuse(error)
            }
            pdf.flush.inline()
        }

        mutating func pageBreak() {
            if table?.recording != nil {
                table?.recording?.commands.append(.pageBreak)
                return
            }
            pdf.flush.inline()
            pdf.flush.text()
            pdf.page.new()
        }

        mutating func set(attribute name: String, _ value: String?) {
            if table?.recording != nil {
                table?.recording?.commands.append(.setAttribute(name: name, value: value))
                if name == "colspan" {
                    table?.recording?.pendingColspan = Int(value ?? "1") ?? 1
                }
                return
            }
            if let value {
                attributes[name] = value
            } else {
                attributes[name] = nil
            }
        }

        mutating func add(class name: String) {
            if table?.recording != nil {
                table?.recording?.commands.append(.addClass(name))
                return
            }

        }

        mutating func write(raw bytes: [Byte]) {
            if table?.recording != nil {
                table?.recording?.commands.append(.writeRaw(bytes))
                return
            }

        }

        mutating func register(
            style declaration: String,
            atRule: String?,
            selector: String?,
            pseudo: String?
        ) -> String? {

            nil
        }

        mutating func apply(inlineStyle property: Any) -> Bool {
            if var recording = table?.recording.take() {
                recording.commands.append(.inlineStyle(property))

                if recording.elementDepth == 1 {
                    Self.captureCellWidthHint(from: property, into: &recording)
                    Self.captureCellPaddingHint(from: property, into: &recording)
                }
                table?.recording = recording
                return true
            }

            let unwrapped: Any
            let mirror = Mirror(reflecting: property)
            if mirror.displayStyle == .optional {
                guard let first = mirror.children.first else { return false }
                unwrapped = first.value
            } else {
                unwrapped = property
            }

            var handled = false

            if unwrapped is W3C.CSS.Width {

                pendingExplicitWidth = true
            }

            if let modifier = unwrapped as? any PDF.HTML.Render.Style.Modifier {

                if pdf.inline.hasRuns {
                    pdf.flush.inline()
                }
                modifier.apply(to: &pdf, configuration: configuration)
                handled = true
            }

            if let htmlModifier = unwrapped as? any PDF.HTML.Render.Style.Context.Modifier {
                htmlModifier.apply(to: &self)
                handled = true
            }

            if handled {
                applyBoxModel()
            }

            return handled
        }

        @inline(always)
        private static func record(
            _ command: Table.Recording.Command,
            context: inout Self
        ) -> Bool {
            guard context.table?.recording != nil else { return false }
            context.table?.recording?.commands.append(command)
            return true
        }

        private static func captureCellWidthHint(
            from property: Any,
            into recording: inout PDF.HTML.Render.Context.Table.Recording
        ) {
            let unwrapped: Any
            let mirror = Mirror(reflecting: property)
            if mirror.displayStyle == .optional {
                guard let first = mirror.children.first else { return }
                unwrapped = first.value
            } else {
                unwrapped = property
            }
            guard let width = unwrapped as? W3C.CSS.Width else { return }
            if case .lengthPercentage(.percentage(.literal(let percent))) = width {
                recording.pendingCellWidthPercent = percent
            }
        }

        private static func captureCellPaddingHint(
            from property: Any,
            into recording: inout PDF.HTML.Render.Context.Table.Recording
        ) {
            let unwrapped: Any
            let mirror = Mirror(reflecting: property)
            if mirror.displayStyle == .optional {
                guard let first = mirror.children.first else { return }
                unwrapped = first.value
            } else {
                unwrapped = property
            }
            if let r = unwrapped as? W3C.CSS.PaddingRight {
                recording.pendingCellHorizontalPadding += pxValue(of: r)
            } else if let l = unwrapped as? W3C.CSS.PaddingLeft {
                recording.pendingCellHorizontalPadding += pxValue(of: l)
            }
        }

        private static func pxValue(of right: W3C.CSS.PaddingRight) -> Double {
            guard case .lengthPercentage(let lp) = right else { return 0 }
            return pxValue(of: lp)
        }
        private static func pxValue(of left: W3C.CSS.PaddingLeft) -> Double {
            guard case .lengthPercentage(let lp) = left else { return 0 }
            return pxValue(of: lp)
        }
        private static func pxValue(of lp: W3C.CSS.LengthPercentage) -> Double {
            guard case .length(let length) = lp else { return 0 }
            if case .length(let v, .px) = length { return v }
            return 0
        }

        static func _pushBlock(
            _ context: inout Self,
            role: Renderer::Renderer.Document.Semantic.Block?,
            style: Renderer::Renderer.Document.Style
        ) {
            if record(.pushBlock(role: role, style: style), context: &context) { return }
            if context.pdf.inline.hasRuns {
                context.pdf.flush.inline()
            }
            PDF.Render._pushBlock(&context.pdf, role: role, style: style)
        }

        static func _popBlock(_ context: inout Self) {
            if record(.popBlock, context: &context) { return }
            if context.pdf.inline.hasRuns {
                context.pdf.flush.inline()
            }
            PDF.Render._popBlock(&context.pdf)
        }

        static func _pushInline(
            _ context: inout Self,
            role: Renderer::Renderer.Document.Semantic.Inline?,
            style: Renderer::Renderer.Document.Style
        ) {
            if record(.pushInline(role: role, style: style), context: &context) { return }
            PDF.Render._pushInline(&context.pdf, role: role, style: style)
        }

        static func _popInline(_ context: inout Self) {
            if record(.popInline, context: &context) { return }
            PDF.Render._popInline(&context.pdf)
        }

        static func _pushList(
            _ context: inout Self,
            kind: Renderer::Renderer.Document.Semantic.List,
            start: Int?
        ) {
            if record(.pushList(kind: kind, start: start), context: &context) { return }
            PDF.Render._pushList(
                &context.pdf,
                kind == .ordered ? .ordered(startNumber: start ?? 1) : .unordered
            )
        }

        static func _popList(_ context: inout Self) {
            if record(.popList, context: &context) { return }
            PDF.Render._popList(&context.pdf)
        }

        static func _pushItem(_ context: inout Self) {
            if record(.pushItem, context: &context) { return }
            PDF.Render._pushItem(&context.pdf)
        }

        static func _popItem(_ context: inout Self) {
            if record(.popItem, context: &context) { return }
            PDF.Render._popItem(&context.pdf)
        }

        static func _pushLink(
            _ context: inout Self,
            destination: borrowing String
        ) {
            if context.table?.recording != nil {
                context.table?.recording?.commands.append(.pushLink(destination: copy destination))
                return
            }
            PDF.Render._pushLink(&context.pdf, destination: destination)
        }

        static func _popLink(_ context: inout Self) {
            if record(.popLink, context: &context) { return }
            PDF.Render._popLink(&context.pdf)
        }

        static func _pushAttributes(_ context: inout Self) {
            if record(.pushAttributes, context: &context) { return }
            context.elementStack.append(
                Element.Scope(
                    tagName: "_attributes",
                    isBlock: false,
                    style: context.pdf.style,
                    llx: context.pdf.layout.box.llx,
                    urx: context.pdf.layout.box.urx,
                    preserveWhitespace: context.pdf.mode.preformatted,
                    noWrap: context.pdf.mode.nowrap,
                    linkURL: context.link.currentURL,
                    internalLinkId: context.link.currentInternalId,
                    savedTable: nil,
                    savedPendingMargin: context.pendingBottomMargin,
                    isVoid: false
                )
            )
        }

        static func _popAttributes(_ context: inout Self) {
            if record(.popAttributes, context: &context) { return }
            if let scope = context.elementStack.popLast(), scope.tagName == "_attributes" {
                context.attributes = .init()
            }
        }

        static func _pushElement(
            _ context: inout Self,
            tagName: String,
            isBlock: Bool,
            isVoid: Bool,
            isPreElement: Bool
        ) {

            if var recording = context.table?.recording.take() {
                recording.commands.append(
                    .pushElement(
                        tagName: tagName,
                        isBlock: isBlock,
                        isVoid: isVoid,
                        isPreElement: isPreElement
                    )
                )

                let isTransparent =
                    isVoid
                    || tagName == "thead"
                    || tagName == "tbody"
                    || tagName == "tfoot"

                recording.pushedIsVoid.append(isTransparent)
                if !isTransparent {

                    if recording.elementDepth == 0 && tagName == "tr" {
                        recording.cellsPushedInCurrentRow = 0
                    }

                    if recording.elementDepth == 1
                        && (tagName == "td" || tagName == "th")
                    {
                        let columnIdx = recording.cellsPushedInCurrentRow
                        if let weight = recording.pendingCellWidthPercent {
                            recording.columnWidthWeights[columnIdx] = weight
                            recording.pendingCellWidthPercent = nil
                        }
                        let colspan = recording.pendingColspan
                        recording.pendingColspan = 1
                        recording.cellsPushedInCurrentRow += colspan

                        if recording.topLevelRowIndex == 0 {
                            recording.columnCount = max(
                                recording.columnCount,
                                recording.cellsPushedInCurrentRow
                            )
                        }
                        recording.currentCellColumn = columnIdx
                        recording.currentCellMinWidth = .quantized(0)
                        recording.currentCellMaxWidth = .quantized(0)
                        recording.currentLineWidth = .quantized(0)
                        recording.currentCellPadding =
                            recording.pendingCellHorizontalPadding
                        recording.pendingCellHorizontalPadding = 0
                    }

                    if recording.elementDepth > 1
                        && tagName == "tr"
                        && recording.currentCellColumn != nil
                    {
                        let lw = recording.currentLineWidth
                        if lw > recording.currentCellMaxWidth {
                            recording.currentCellMaxWidth = lw
                        }
                        recording.currentLineWidth = .quantized(0)
                    }
                    recording.elementDepth += 1
                }
                context.table?.recording = recording
                return
            }

            if isVoid {
                let voidScope = Element.Scope(
                    tagName: tagName,
                    isBlock: isBlock,
                    style: context.pdf.style,
                    llx: context.pdf.layout.box.llx,
                    urx: context.pdf.layout.box.urx,
                    preserveWhitespace: context.pdf.mode.preformatted,
                    noWrap: context.pdf.mode.nowrap,
                    linkURL: context.link.currentURL,
                    internalLinkId: context.link.currentInternalId,
                    savedTable: nil,
                    savedPendingMargin: context.pendingBottomMargin,
                    isVoid: true
                )
                context.elementStack.append(voidScope)
                handleVoidElement(tagName, context: &context)

                context.pendingExplicitWidth = false
                return
            }

            let pendingBorderTop = context.pendingSideBorderTop
            let pendingBorderRight = context.pendingSideBorderRight
            let pendingBorderBottom = context.pendingSideBorderBottom
            let pendingBorderLeft = context.pendingSideBorderLeft
            context.pendingSideBorderTop = nil
            context.pendingSideBorderRight = nil
            context.pendingSideBorderBottom = nil
            context.pendingSideBorderLeft = nil
            var scope = Element.Scope(
                tagName: tagName,
                isBlock: isBlock,
                style: context.pdf.style,
                llx: context.pdf.layout.box.llx,
                urx: context.pdf.layout.box.urx,
                preserveWhitespace: context.pdf.mode.preformatted,
                noWrap: context.pdf.mode.nowrap,
                linkURL: context.link.currentURL,
                internalLinkId: context.link.currentInternalId,
                savedTable: tagName == "table" ? context.table : nil,
                savedPendingMargin: context.pendingBottomMargin,
                isVoid: false
            )
            scope.pendingBorderTop = pendingBorderTop
            scope.pendingBorderRight = pendingBorderRight
            scope.pendingBorderBottom = pendingBorderBottom
            scope.pendingBorderLeft = pendingBorderLeft
            context.elementStack.append(scope)

            let loweredTag = tagName.lowercased()
            switch loweredTag {
            case "style":
                context.insideStyleBlock = true
                context.currentStyleBlockBuffer = ""

            case "title":
                context.insideTitleBlock = true

            default:
                break
            }

            WHATWG.HTML.Tag.Element<Never>.applyTagStyle(tagName, context: &context)

            context.applyParsedCSSRules(forTagName: loweredTag)

            if tagName == "a" {
                if let href = context.attributes["href"] {
                    if href.hasPrefix("#") {
                        context.link.currentInternalId = String(href.dropFirst())
                        context.link.currentURL = nil
                    } else {
                        context.link.currentURL = IETF.RFC.`3986`.URI(unchecked: href)
                        context.link.currentInternalId = nil
                    }
                }
            }

            if let elementId = context.attributes["id"], !elementId.isEmpty {
                let pageNumber = context.pdf.finished.count + 1
                let yPosition = context.pdf.layout.box.lly
                context.link.destinations[elementId] = PDF.HTML.Render.Destination(
                    page: pageNumber,
                    y: yPosition
                )
            }

            if isBlock {
                if context.pdf.inline.hasRuns {
                    context.pdf.flush.inline()
                }

                let isNestedList = (tagName == "ul" || tagName == "ol") && context.pdf.list.depth > 0
                let userOverrodeMargin =
                    context.pdf.margin.top != nil
                    || context.pdf.margin.bottom != nil
                if !isNestedList,
                    !userOverrodeMargin,
                    let margins = WHATWG.HTML.Tag.Element<Never>.blockMargins(
                        for: tagName,
                        configuration: context.configuration
                    )
                {
                    let currentSize = context.pdf.style.size
                    let marginTop = ISO.`32000`.UserSpace.Size<1>(
                        margins.top,
                        currentSize: currentSize,
                        baseFontSize: context.configuration.text.size
                    ).height
                    let marginBottom = ISO.`32000`.UserSpace.Size<1>(
                        margins.bottom,
                        currentSize: currentSize,
                        baseFontSize: context.configuration.text.size
                    ).height

                    if marginTop > .quantized(0) || marginBottom > .quantized(0) {
                        context.applyCollapsedMargin(top: marginTop, bottom: marginBottom)
                    }
                }

                if let headingLevel = WHATWG.HTML.Tag.Element<Never>.headingLevel(for: tagName) {
                    pushHeading(level: headingLevel, tagName: tagName, context: &context)
                }

                pushBlockElement(tagName, context: &context)
            } else {

                pushInlineElement(tagName, context: &context)
            }

            context.pendingExplicitWidth = false
        }

        static func _popElement(_ context: inout Self, isBlock: Bool) {

            if var recording = context.table?.recording.take() {
                let wasVoid = recording.pushedIsVoid.popLast() ?? false
                if wasVoid {
                    recording.commands.append(.popElement(isBlock: isBlock))
                    context.table?.recording = recording
                    return
                }
                recording.elementDepth -= 1
                guard recording.elementDepth < 0 else {

                    if recording.elementDepth == 1,
                        let col = recording.currentCellColumn
                    {

                        let lw = recording.currentLineWidth
                        if lw > recording.currentCellMaxWidth {
                            recording.currentCellMaxWidth = lw
                        }
                        recording.currentLineWidth = .quantized(0)

                        let pad = recording.currentCellPadding
                        if pad > 0 {
                            recording.currentCellMaxWidth +=
                                ISO.`32000`.UserSpace.Width.quantized(pad)
                            recording.currentCellMinWidth +=
                                ISO.`32000`.UserSpace.Width.quantized(pad)
                        }
                        let prevMin = recording.columnMinContentWidths[col] ?? .quantized(0)
                        let prevMax = recording.columnMaxContentWidths[col] ?? .quantized(0)
                        if recording.currentCellMinWidth > prevMin {
                            recording.columnMinContentWidths[col] =
                                recording.currentCellMinWidth
                        }
                        if recording.currentCellMaxWidth > prevMax {
                            recording.columnMaxContentWidths[col] =
                                recording.currentCellMaxWidth
                        }
                        recording.currentCellColumn = nil
                    }

                    if recording.elementDepth == 0 {

                        recording.topLevelRowIndex += 1
                    }
                    recording.commands.append(.popElement(isBlock: isBlock))
                    context.table?.recording = recording
                    return
                }

                finalizeFirstRow(recording, context: &context)
            }

            guard let scope = context.elementStack.popLast() else { return }

            switch scope.tagName.lowercased() {
            case "style":
                if context.insideStyleBlock {
                    let buffer = context.currentStyleBlockBuffer
                    context.collectedStyleBlocks.append(buffer)
                    let parsed = PDF.HTML.Render.CSS.Stylesheet.Parser.parse(buffer)
                    context.parsedStylesheet.rules.append(contentsOf: parsed.rules)
                    context.currentStyleBlockBuffer = ""
                    context.insideStyleBlock = false
                }

            case "title":
                context.insideTitleBlock = false

            default:
                break
            }

            if scope.isVoid { return }

            if isBlock {
                popBlockElement(scope, context: &context)

                if context.pdf.inline.hasRuns {
                    context.pdf.flush.inline()
                }
            } else {
                popInlineElement(scope.tagName, context: &context)
            }

            context.pdf.style = scope.style
            context.pdf.layout.box.llx = scope.llx
            context.pdf.layout.box.urx = scope.urx
            context.pdf.mode.preformatted = scope.preserveWhitespace
            context.pdf.mode.nowrap = scope.noWrap
            context.link.currentURL = scope.linkURL
            context.link.currentInternalId = scope.internalLinkId
        }

        static func _pushStyle(_ context: inout Self) {
            if record(.pushStyle, context: &context) { return }
            context.styleScopeStack.append(Style.Snapshot(from: context))

            context.forcePageBreakAfter = false
            context.avoidPageBreakAfter = false
            context.avoidPageBreakInside = false
        }

        static func _popStyle(_ context: inout Self) {
            if record(.popStyle, context: &context) { return }

            if let paddingBottom = context.pdf.padding.bottom, paddingBottom > .zero {
                context.pdf.advance(paddingBottom)
            }
            if let marginBottom = context.pdf.margin.bottom, marginBottom > .zero {
                context.pdf.advance(marginBottom)
            }

            if context.forcePageBreakAfter {
                context.pdf.flush.inline()
                context.pdf.page.new()
                context.forcePageBreakAfter = false
            }

            if let snapshot = context.styleScopeStack.popLast() {
                snapshot.restore(to: &context)
                context.forcePageBreakAfter = snapshot.forcePageBreakAfter
                context.avoidPageBreakAfter = snapshot.avoidPageBreakAfter
                context.avoidPageBreakInside = snapshot.avoidPageBreakInside
            }
        }
    }

    extension PDF.HTML.Render.Context {

        mutating func applyBoxModel() {
            if let marginTop = pdf.margin.top, marginTop > .zero {
                pdf.advance(marginTop)
            }
            if let marginLeft = pdf.margin.left {
                pdf.layout.box.llx += marginLeft
            }
            if let marginRight = pdf.margin.right {
                pdf.layout.box.urx -= marginRight
            }
            if let paddingTop = pdf.padding.top, paddingTop > .zero {
                pdf.advance(paddingTop)
            }
            if let paddingLeft = pdf.padding.left {
                pdf.layout.box.llx += paddingLeft
            }
            if let paddingRight = pdf.padding.right {
                pdf.layout.box.urx -= paddingRight
            }
            if let explicitWidth = pdf.constraint.width {
                pdf.layout.box.urx = pdf.layout.box.llx + explicitWidth

                pdf.constraint.width = nil
            }
            if pdf.constraint.height != nil {

                pdf.constraint.height = nil
            }
        }
    }

    extension PDF.HTML.Render.Context {
        private static func handleVoidElement(
            _ tagName: String,
            context: inout PDF.HTML.Render.Context
        ) {
            switch tagName {
            case "br":

                if context.pdf.inline.runs.isEmpty {
                    context.pdf.advance.line()
                } else {
                    context.pdf.flush.inline()
                }

            case "hr":
                if context.pdf.inline.hasRuns {
                    context.pdf.flush.inline()
                }
                let spacing =
                    (context.configuration.text.size * context.configuration.gap)
                    .height
                context.pdf.advance(spacing)
                let layoutBox = context.pdf.layout.box
                context.pdf.emit.line(
                    from: ISO.`32000`.UserSpace.Coordinate(x: layoutBox.llx, y: layoutBox.lly),
                    to: ISO.`32000`.UserSpace.Coordinate(x: layoutBox.urx, y: layoutBox.lly),
                    color: .gray(0.5),
                    width: .quantized(1)
                )
                context.pdf.advance(spacing)

            default:
                break
            }
        }
    }

    extension PDF.HTML.Render.Context {

        private static func pushBlockElement(
            _ tagName: String,
            context: inout PDF.HTML.Render.Context
        ) {
            switch tagName {

            case "table":
                let tableStartY = context.pdf.layout.box.lly
                let availableWidth = context.pdf.layout.box.width
                let cellPadding = context.configuration.table.padding
                let defaultRowHeight = context.pdf.style.line.height + cellPadding.height * 2
                let tableX = context.pdf.layout.box.llx
                let tableBounds = ISO.`32000`.UserSpace.Rectangle(
                    x: tableX,
                    y: tableStartY,
                    width: availableWidth,
                    height: defaultRowHeight
                )
                context.table = Self.Table(
                    bounds: tableBounds,
                    columnWidths: [],
                    rowHeights: [],
                    cellPadding: cellPadding,
                    borderColor: context.configuration.table.border.color,
                    borderWidth: context.configuration.table.border.width,
                    headerBackground: context.configuration.table.header,
                    alternatingRowColor: context.configuration.table.stripe
                )
                let explicit = context.pendingExplicitWidth
                context.table?.totalRowsRendered = 0
                context.table?.tableStartY = tableStartY
                context.table?.currentFragmentStartY = tableStartY
                context.table?.currentFragmentEndY = tableStartY
                context.table?.hasExplicitWidth = explicit

                if context.table?.columnsInitialized == false {
                    context.table?.recording = .init(savedY: tableStartY)
                }
                context.resetMarginCollapsing()

                if let pendingColor = context.pendingTableBorderColor {
                    context.table?.borderColor = pendingColor
                    context.pendingTableBorderColor = nil
                }
                if let pendingWidth = context.pendingTableBorderWidth {
                    context.table?.borderWidth = pendingWidth
                    context.pendingTableBorderWidth = nil
                }

            case "thead":
                context.with(\.table) { tc in
                    tc.header.startCapturing()
                }

            case "tbody", "tfoot":
                break

            case "tr":
                if var tableCtx = context.table {
                    let rowHeight = context.pdf.style.line.height + tableCtx.cell.padding.height * 2

                    if context.pdf.page.exceeds(adding: rowHeight) {

                        if tableCtx.totalRowsRendered > 0 {
                            WHATWG.HTML.Tag.Element<Never>.drawFragmentRightAndBottomBorders(
                                tableCtx: tableCtx,
                                fragmentStartY: tableCtx.currentFragmentStartY,
                                fragmentEndY: tableCtx.currentFragmentEndY,
                                context: &context
                            )
                        }

                        context.pdf.flush.text()
                        context.pdf.page.new()

                        let newY = context.pdf.layout.box.lly
                        tableCtx.currentFragmentStartY = newY
                        tableCtx.currentFragmentEndY = newY
                    }

                    tableCtx.currentColumn = 0
                    tableCtx.maxCellHeightInCurrentRow = ISO.`32000`.UserSpace.Height(0)
                    tableCtx.pendingCellBorders = []
                    tableCtx.bounds = ISO.`32000`.UserSpace.Rectangle(
                        x: tableCtx.bounds.llx,
                        y: context.pdf.layout.box.lly,
                        width: tableCtx.bounds.width,
                        height: rowHeight
                    )

                    context.table = tableCtx
                }

            case "td", "th":
                if var tableCtx = context.table, tableCtx.columnsInitialized {

                    tableCtx.advanceToNextAvailableColumn()

                    let column = tableCtx.currentColumn
                    let colspan = context.attributes["colspan"].flatMap { Int($0) } ?? 1
                    let rowspan = context.attributes["rowspan"].flatMap { Int($0) } ?? 1

                    if rowspan > 1 {
                        tableCtx.spans.mark(
                            fromRow: tableCtx.totalRowsRendered,
                            column: column,
                            rowspan: rowspan,
                            colspan: colspan,
                            columnCount: tableCtx.columnCount
                        )
                    }

                    context.table = tableCtx

                    if column < tableCtx.columnCount {
                        let cellX = tableCtx.xForColumn(column)
                        let cellWidth = tableCtx.widthForColumns(column, count: colspan)
                        let cellPadding = tableCtx.cell.padding
                        let contentX = cellX + cellPadding.width
                        let contentWidth = cellWidth - cellPadding.width * 2
                        let contentY = tableCtx.bounds.lly + cellPadding.height
                        let contentHeight = tableCtx.bounds.height - cellPadding.height * 2

                        context.pdf.layout.box = ISO.`32000`.UserSpace.Rectangle(
                            x: contentX,
                            y: contentY,
                            width: contentWidth,
                            height: contentHeight
                        )
                        if tagName == "th" {
                            context.pdf.style.font = context.pdf.style.font.bold
                        }
                    }
                }

            case "ol", "ul":
                if let listType = WHATWG.HTML.Tag.Element<Never>.listType(for: tagName) {
                    context.pdf.push(list: listType)
                    let indent = context.configuration.indent.list
                    context.pdf.layout.box.llx += indent
                    let savedPendingMargin = context.pendingBottomMargin
                    context.pendingBottomMargin = .quantized(0)

                    if let last = context.elementStack.popLast() {
                        context.elementStack.append(
                            Element.Scope(
                                tagName: last.tagName,
                                isBlock: last.isBlock,
                                style: last.style,
                                llx: last.llx,
                                urx: last.urx,
                                preserveWhitespace: last.preserveWhitespace,
                                noWrap: last.noWrap,
                                linkURL: last.linkURL,
                                internalLinkId: last.internalLinkId,
                                savedTable: last.savedTable,
                                savedPendingMargin: savedPendingMargin,
                                isVoid: last.isVoid
                            )
                        )
                    }
                }

            case "li":
                let marker = context.pdf.marker()
                let markerWidth: ISO.`32000`.UserSpace.Width
                switch marker {
                case .text(let bytes, let font):
                    markerWidth = font.winAnsi.width(of: bytes, atSize: context.pdf.style.size)

                case .strokedCircle(let circle, _):
                    markerWidth = circle.diameter.width

                case .filledCircle(let circle):
                    markerWidth = circle.diameter.width

                case .filledSquare(let rect):
                    markerWidth = rect.width
                }
                let markerGap = (context.pdf.style.size * context.configuration.gap)
                    .width
                let markerX = context.pdf.layout.box.llx - markerWidth - markerGap
                context.pdf.list.marker = (marker: marker, x: markerX)

            default:
                break
            }
        }

        private static func popBlockElement(
            _ scope: Element.Scope,
            context: inout PDF.HTML.Render.Context
        ) {
            switch scope.tagName {
            case "table":

                if let tc = context.table {
                    WHATWG.HTML.Tag.Element<Never>.drawTableRightAndBottomBorders(
                        tableCtx: tc,
                        context: &context
                    )
                }

                context.table = scope.savedTable

            case "thead":
                context.with(\.table) { tc in
                    tc.header.finalizeCapture()
                    if !tc.rowHeights.isEmpty {
                        tc.header.rowHeight = tc.rowHeights[0]
                    }
                }

            case "tbody", "tfoot":
                break

            case "tr":
                popTableRow(scope: scope, context: &context)

            case "td", "th":
                popTableCell(scope: scope, isHeader: scope.tagName == "th", context: &context)

            case "ol", "ul":
                if context.pdf.inline.hasRuns {
                    context.pdf.flush.inline()
                }
                _ = context.pdf.list.stack.popLast()

                context.pendingBottomMargin = scope.savedPendingMargin

            case "li":

                if context.pdf.inline.hasRuns {
                    context.pdf.flush.inline()
                }
                context.pdf.list.marker = nil

            default:

                if let heading = context.section.activeHeading,
                    WHATWG.HTML.Tag.Element<Never>.headingLevel(for: scope.tagName) != nil
                {
                    let text = String(
                        heading.text.drop(while: { $0 == " " }).reversed().drop(while: { $0 == " " })
                            .reversed()
                    )
                    if !text.isEmpty {
                        context.section.headings.append(
                            .init(
                                level: heading.level,
                                text: text,
                                page: heading.pageNumber,
                                y: heading.yPosition
                            )
                        )
                        if heading.level <= 3 {
                            context.section.currentTitle = text
                            context.section.pageTitles[heading.pageNumber] = text
                        }
                    }
                    context.section.activeHeading = nil
                }
            }
        }
    }

    extension PDF.HTML.Render.Context {
        private static func pushInlineElement(
            _ tagName: String,
            context: inout PDF.HTML.Render.Context
        ) {
            if tagName == "q" {

                let openQuote = PDF.Render.Run(
                    bytes: [Byte(bitPattern: 0x93)],
                    font: context.pdf.style.font,
                    size: context.pdf.style.size,
                    color: context.pdf.style.color,
                    markup: context.pdf.style.markup,
                    rise: context.pdf.style.rise
                )
                context.pdf.append(inline: openQuote)
            }
        }

        private static func popInlineElement(
            _ tagName: String,
            context: inout PDF.HTML.Render.Context
        ) {
            if tagName == "q" {

                let closeQuote = PDF.Render.Run(
                    bytes: [Byte(bitPattern: 0x94)],
                    font: context.pdf.style.font,
                    size: context.pdf.style.size,
                    color: context.pdf.style.color,
                    markup: context.pdf.style.markup,
                    rise: context.pdf.style.rise
                )
                context.pdf.append(inline: closeQuote)
            }
        }
    }

    extension PDF.HTML.Render.Context {
        private static func pushHeading(
            level: Int,
            tagName: String,
            context: inout PDF.HTML.Render.Context
        ) {
            let headingFontSize = context.configuration.headingSize(level: level)
            let headingLineHeight = (headingFontSize * context.pdf.style.leading).height
            context.pdf.page.ensure(height: headingLineHeight)

            let pageNumber = context.pdf.finished.count + 1
            let yPosition = context.pdf.layout.box.lly

            context.section.activeHeading = .init(
                level: level,
                pageNumber: pageNumber,
                yPosition: yPosition
            )
        }
    }

    extension PDF.HTML.Render.Context {

        private static func finalizeFirstRow(
            _ recording: Table.Recording,
            context: inout PDF.HTML.Render.Context
        ) {
            guard var tableCtx = context.table, recording.columnCount > 0 else { return }

            let n = recording.columnCount
            let totalWidth = tableCtx.bounds.width
            let uniformPercentHint = 100.0 / Double(n)

            let columns = 0..<n
            let measuredWidths = columns.compactMap { column in
                recording.columnMaxContentWidths[column]?.underlying
            }.filter { $0 > 0 }
            let measuredCount = measuredWidths.count
            let avgMeasured =
                measuredCount > 0 ? measuredWidths.reduce(0, +) / Double(measuredCount) : 0.0

            let hasPercentHints = !recording.columnWidthWeights.isEmpty
            let useShrinkToFit =
                !tableCtx.hasExplicitWidth
                && !hasPercentHints
                && measuredCount > 0
            let rawWidths: [Double] =
                if useShrinkToFit {
                    columns.map { column in
                        recording.columnMaxContentWidths[column]?.underlying ?? avgMeasured
                    }
                } else {
                    columns.map { column in
                        let pct = recording.columnWidthWeights[column] ?? uniformPercentHint
                        let measured = recording.columnMaxContentWidths[column]?.underlying ?? 0
                        let content = measured > 0 ? measured : avgMeasured
                        return pct + content
                    }
                }
            let rawSum = rawWidths.reduce(0, +)
            let fitsAsMeasured = useShrinkToFit && rawSum > 0 && rawSum <= totalWidth.underlying
            var columnWidths: [ISO.`32000`.UserSpace.Width] =
                fitsAsMeasured
                ? rawWidths.map { .quantized($0) }
                : rawWidths.map { raw in totalWidth * Scale::Scale(raw / max(rawSum, .ulpOfOne)) }

            for column in columnWidths.indices {
                if let minC = recording.columnMinContentWidths[column], columnWidths[column] < minC {
                    columnWidths[column] = minC
                }
            }
            tableCtx.columnWidths = columnWidths
            tableCtx.columnsInitialized = true
            tableCtx.spans.preallocate(rows: 64, columns: recording.columnCount)

            tableCtx.currentColumn = 0
            tableCtx.maxCellHeightInCurrentRow = .quantized(0)
            tableCtx.pendingCellBorders = []
            context.table = tableCtx

            context.pdf.layout.box.lly = recording.savedY

            replay(recording.commands, context: &context)
        }

        private static func replay(
            _ commands: [Table.Recording.Command],
            context: inout PDF.HTML.Render.Context
        ) {
            for command in commands {
                switch command {
                case .text(let content):
                    context.text(content)

                case .lineBreak:
                    context.lineBreak()

                case .thematicBreak:
                    context.thematicBreak()

                case .image(let source, let alt):
                    context.image(source: source, alt: alt)

                case .pageBreak:
                    context.pageBreak()

                case .setAttribute(let name, let value):
                    context.set(attribute: name, value)

                case .addClass(let name):
                    context.add(class: name)

                case .writeRaw(let bytes):
                    context.write(raw: bytes)

                case .inlineStyle(let property):
                    _ = context.apply(inlineStyle: property)

                case .pushBlock(let role, let style):
                    _pushBlock(&context, role: role, style: style)

                case .popBlock:
                    _popBlock(&context)

                case .pushInline(let role, let style):
                    _pushInline(&context, role: role, style: style)

                case .popInline:
                    _popInline(&context)

                case .pushList(let kind, let start):
                    _pushList(&context, kind: kind, start: start)

                case .popList:
                    _popList(&context)

                case .pushItem:
                    _pushItem(&context)

                case .popItem:
                    _popItem(&context)

                case .pushLink(let destination):
                    _pushLink(&context, destination: destination)

                case .popLink:
                    _popLink(&context)

                case .pushAttributes:
                    _pushAttributes(&context)

                case .popAttributes:
                    _popAttributes(&context)

                case .pushElement(let tagName, let isBlock, let isVoid, let isPreElement):
                    _pushElement(
                        &context,
                        tagName: tagName,
                        isBlock: isBlock,
                        isVoid: isVoid,
                        isPreElement: isPreElement
                    )

                case .popElement(let isBlock):
                    _popElement(&context, isBlock: isBlock)

                case .pushStyle:
                    _pushStyle(&context)

                case .popStyle:
                    _popStyle(&context)
                }
            }
        }
    }

    extension PDF.HTML.Render.Context {

        private static func popTableRow(
            scope: Element.Scope,
            context: inout PDF.HTML.Render.Context
        ) {
            guard var tableCtx = context.table else { return }

            if context.pdf.inline.hasRuns {
                context.pdf.flush.inline()
            }

            let minRowHeight = context.pdf.style.line.height + tableCtx.cell.padding.height * 2
            let actualRowHeight =
                tableCtx.maxCellHeightInCurrentRow > minRowHeight
                ? tableCtx.maxCellHeightInCurrentRow
                : minRowHeight

            let rowStartY = tableCtx.bounds.lly
            let rowEndY = rowStartY + actualRowHeight
            for pending in tableCtx.pendingCellBorders {
                let cellX = tableCtx.xForColumn(pending.column)
                let cellWidth = tableCtx.widthForColumns(pending.column, count: pending.colspan)
                let cellBounds = ISO.`32000`.UserSpace.Rectangle(
                    x: cellX,
                    y: rowStartY,
                    width: cellWidth,
                    height: actualRowHeight
                )
                WHATWG.HTML.Tag.Element<Never>.drawCellBorder(
                    bounds: cellBounds,
                    tableCtx: tableCtx,
                    context: &context
                )

                drawScopeSideBorders(
                    top: pending.pendingBorderTop,
                    right: pending.pendingBorderRight,
                    bottom: pending.pendingBorderBottom,
                    left: pending.pendingBorderLeft,
                    bounds: cellBounds,
                    context: &context
                )
            }

            let rowBounds = ISO.`32000`.UserSpace.Rectangle(
                x: tableCtx.bounds.llx,
                y: rowStartY,
                width: tableCtx.bounds.width,
                height: actualRowHeight
            )
            drawScopeSideBorders(
                top: scope.pendingBorderTop,
                right: scope.pendingBorderRight,
                bottom: scope.pendingBorderBottom,
                left: scope.pendingBorderLeft,
                bounds: rowBounds,
                context: &context
            )

            let currentRow = tableCtx.totalRowsRendered
            let borderColor = tableCtx.borderColor
            let borderWidth = tableCtx.borderWidth.width
            for col in tableCtx.columnWidths.indices {
                if let span = tableCtx.spans.span(atRow: currentRow, column: col),
                    col == span.originColumn
                {

                    let cellX = tableCtx.xForColumn(col)
                    context.pdf.emit.line(
                        from: ISO.`32000`.UserSpace.Coordinate(x: cellX, y: rowStartY),
                        to: ISO.`32000`.UserSpace.Coordinate(x: cellX, y: rowEndY),
                        color: borderColor,
                        width: borderWidth
                    )
                }
            }

            tableCtx.rowHeights.append(actualRowHeight)

            let pageBrokeInRow = context.pdf.layout.box.lly < rowStartY
            let effectiveRowEndY = pageBrokeInRow ? context.pdf.layout.box.lly : rowEndY
            context.pdf.layout.box.lly = effectiveRowEndY
            tableCtx.tableEndY = effectiveRowEndY
            tableCtx.currentFragmentEndY = effectiveRowEndY
            tableCtx.totalRowsRendered += 1
            tableCtx.currentColumn = 0
            tableCtx.pendingCellBorders = []
            context.table = tableCtx
        }

        private static func popTableCell(
            scope: Element.Scope,
            isHeader: Bool,
            context: inout PDF.HTML.Render.Context
        ) {
            if context.pdf.inline.hasRuns {
                context.pdf.flush.inline()
            }

            let colspan = context.attributes["colspan"].flatMap { Int($0) } ?? 1
            let rowspan = context.attributes["rowspan"].flatMap { Int($0) } ?? 1
            let textAlignment = context.pdf.style.alignment

            let cellContentHeight: ISO.`32000`.UserSpace.Height
            if let tableCtx = context.table {
                cellContentHeight =
                    (context.pdf.layout.box.lly - tableCtx.bounds.lly)
                    .retag(Space::Space.Extent.Y<ISO.`32000`.Space>.self) + tableCtx.cell.padding.height
            } else {
                cellContentHeight = .quantized(0)
            }

            context.with(\.table) { tc in

                if rowspan == 1 && cellContentHeight > tc.maxCellHeightInCurrentRow {
                    tc.maxCellHeightInCurrentRow = cellContentHeight
                }

                tc.pendingCellBorders.append(
                    .init(
                        column: tc.currentColumn,
                        colspan: colspan,
                        rowspan: rowspan,
                        isHeader: isHeader,
                        textAlignment: textAlignment,
                        pendingBorderTop: scope.pendingBorderTop,
                        pendingBorderRight: scope.pendingBorderRight,
                        pendingBorderBottom: scope.pendingBorderBottom,
                        pendingBorderLeft: scope.pendingBorderLeft
                    )
                )
                tc.currentColumn += colspan
            }
        }

        private static func drawScopeSideBorders(
            top: Element.Scope.Side?,
            right: Element.Scope.Side?,
            bottom: Element.Scope.Side?,
            left: Element.Scope.Side?,
            bounds: ISO.`32000`.UserSpace.Rectangle,
            context: inout PDF.HTML.Render.Context
        ) {
            if let top {
                WHATWG.HTML.Tag.Element<Never>.drawHorizontalBorder(
                    from: ISO.`32000`.UserSpace.Coordinate(x: bounds.llx, y: bounds.lly),
                    to: ISO.`32000`.UserSpace.Coordinate(x: bounds.urx, y: bounds.lly),
                    color: top.color,
                    width: top.width.width,
                    style: top.style,
                    context: &context
                )
            }
            if let bottom {
                WHATWG.HTML.Tag.Element<Never>.drawHorizontalBorder(
                    from: ISO.`32000`.UserSpace.Coordinate(x: bounds.llx, y: bounds.ury),
                    to: ISO.`32000`.UserSpace.Coordinate(x: bounds.urx, y: bounds.ury),
                    color: bottom.color,
                    width: bottom.width.width,
                    style: bottom.style,
                    context: &context
                )
            }
            if let left {
                WHATWG.HTML.Tag.Element<Never>.drawVerticalBorder(
                    from: ISO.`32000`.UserSpace.Coordinate(x: bounds.llx, y: bounds.lly),
                    to: ISO.`32000`.UserSpace.Coordinate(x: bounds.llx, y: bounds.ury),
                    color: left.color,
                    width: left.width.width,
                    style: left.style,
                    context: &context
                )
            }
            if let right {
                WHATWG.HTML.Tag.Element<Never>.drawVerticalBorder(
                    from: ISO.`32000`.UserSpace.Coordinate(x: bounds.urx, y: bounds.lly),
                    to: ISO.`32000`.UserSpace.Coordinate(x: bounds.urx, y: bounds.ury),
                    color: right.color,
                    width: right.width.width,
                    style: right.style,
                    context: &context
                )
            }
        }
    }

    extension PDF.HTML.Render.Context {

        mutating func refuse(_ error: PDF.Render.Text.Error) {
            switch error {
            case .unencodable(let scalars):
                for scalar in scalars where !unencodable.contains(scalar) {
                    unencodable.append(scalar)
                }
            }
        }

        func check() throws(PDF.Render.Text.Error) {
            guard unencodable.isEmpty else { throw .unencodable(unencodable) }
        }
    }
#endif
