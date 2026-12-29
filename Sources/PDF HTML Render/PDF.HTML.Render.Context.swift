#if HTML
    import Buffer
    import Buffer_Linear
    import Buffer_Ring
    import Buffer_Sharing
    import Byte
    import Cardinal
    import Copy_on_Write
    import Dictionary
    import Dictionary_Ordered
    import Geometry
    import Hash_Table_Indexed
    import HTML
    import IETF_RFC_3986
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text
    import Layout
    import Memory
    import PDF_Render
    import Renderer
    import Renderer_Document
    import Storage
    import Store
    import WHATWG_HTML

    extension PDF.HTML.Render {

        @CoW
        struct Context {

            var pdf: PDF.Render

            private(set) var configuration: PDF.HTML.Render.Configuration

            var table: Context.Table?

            var pendingTableBorderColor: ISO.`32000`.`2`.Color?

            var pendingTableBorderWidth: ISO.`32000`.`2`.UserSpace.Size<1>?

            var pendingSideBorderTop: Element.Scope.Side?
            var pendingSideBorderRight: Element.Scope.Side?
            var pendingSideBorderBottom: Element.Scope.Side?
            var pendingSideBorderLeft: Element.Scope.Side?

            var pendingExplicitWidth: Bool = false

            var attributes: HTML.Context.Attributes = .init()

            var link: Link = .init()

            var pendingBottomMargin: ISO.`32000`.`2`.UserSpace.Height = .quantized(0)

            var avoidPageBreakAfter: Bool = false
            var forcePageBreakAfter: Bool = false
            var avoidPageBreakInside: Bool = false

            var speculativeSnapshot: PDF.HTML.Render.Context?

            var unencodable: [Unicode.Scalar] = []

            var speculativeActions: [Command]?

            var keptDepth: Cardinal?

            var marginOverridden: Bool = false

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
            top topMargin: ISO.`32000`.`2`.UserSpace.Height,
            bottom bottomMargin: ISO.`32000`.`2`.UserSpace.Height
        ) {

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

        var avoidsPageBreakInside: Bool {
            avoidPageBreakInside || styleScopeStack.contains { $0.avoidPageBreakInside }
        }

        var avoidsPageBreakAfter: Bool {
            avoidPageBreakAfter || styleScopeStack.contains { $0.avoidPageBreakAfter }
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

            if table?.recording != nil {
                table?.recording?.commands.append(.text(copy))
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
            if table?.recording != nil {
                table?.recording?.commands.append(.lineBreak)
                return
            }
            if pdf.inline.hasRuns {
                pdf.flush.inline()
            } else {
                pdf.advance.line()
            }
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
                from: ISO.`32000`.`2`.UserSpace.Coordinate(x: layoutBox.llx, y: layoutBox.lly),
                to: ISO.`32000`.`2`.UserSpace.Coordinate(x: layoutBox.urx, y: layoutBox.lly),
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
            pdf.page.new()
        }

        mutating func set(attribute name: String, _ value: String?) {
            if table?.recording != nil {
                table?.recording?.commands.append(.setAttribute(name: name, value: value))
                return
            }
            if let value {
                attributes[name] = value
            } else {
                attributes[name] = nil
            }
        }

        mutating func apply(inlineStyle property: Any) -> Bool {
            if table?.recording != nil {
                table?.recording?.commands.append(.inlineStyle(property))
                return true
            }

            if pdf.mode.extent != nil, elementStack.last?.tagName == "tr", var hint = table?.hint {
                Self.captureCellWidthHint(from: property, into: &hint)
                Self.captureCellPaddingHint(from: property, into: &hint)
                table?.hint = hint
            }

            var handled = false
            let margin = pdf.margin
            let padding = pdf.padding

            if property is W3C.CSS.Width {

                pendingExplicitWidth = true
            }

            if let modifier = property as? any PDF.HTML.Render.Style.Modifier {

                pdf.flush.inline()
                modifier.apply(to: &pdf, configuration: configuration)
                handled = true
            }

            if let htmlModifier = property as? any PDF.HTML.Render.Style.Context.Modifier {
                htmlModifier.apply(to: &self)
                handled = true
            }

            if handled {
                applyBoxModel(replacing: margin, padding)
            }

            return handled
        }

        @inline(always)
        private static func record(
            _ command: Command,
            context: inout Self
        ) -> Bool {
            guard context.table?.recording != nil else { return false }
            context.table?.recording?.commands.append(command)
            return true
        }

        private static func captureCellWidthHint(
            from property: Any,
            into hint: inout PDF.HTML.Render.Context.Table.Column.Measure
        ) {
            guard let width = property as? W3C.CSS.Width else { return }
            if case .lengthPercentage(.percentage(.literal(let percent))) = width, percent >= 0 {
                hint.percent = PDF.HTML.Render.CSS.supported(percent)
            }
        }

        private static func captureCellPaddingHint(
            from property: Any,
            into hint: inout PDF.HTML.Render.Context.Table.Column.Measure
        ) {
            if case .lengthPercentage(.length(.length(let padding, .px)))? = property as? W3C.CSS.PaddingRight {
                hint.padding += max(0, PDF.HTML.Render.CSS.supported(padding))
            } else if case .lengthPercentage(.length(.length(let padding, .px)))? = property as? W3C.CSS.PaddingLeft {
                hint.padding += max(0, PDF.HTML.Render.CSS.supported(padding))
            }
        }

        static func _pushBlock(
            _ context: inout Self,
            role: Renderer::Renderer.Document.Semantic.Block?,
            style: Renderer::Renderer.Document.Style
        ) {
            if record(.pushBlock(role: role, style: style), context: &context) { return }
            PDF.Render._pushBlock(&context.pdf, role: role, style: style)
        }

        static func _popBlock(_ context: inout Self) {
            if record(.popBlock, context: &context) { return }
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
                    collapsesLineBreaks: context.pdf.mode.collapsesLineBreaks,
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
                    collapsesLineBreaks: context.pdf.mode.collapsesLineBreaks,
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
                collapsesLineBreaks: context.pdf.mode.collapsesLineBreaks,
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

            HTML.Tag.Element<Never>.applyTagStyle(tagName, context: &context)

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
                context.pdf.flush.inline()

                let isNestedList = (tagName == "ul" || tagName == "ol") && context.pdf.list.depth > 0
                let userOverrodeMargin =
                    context.marginOverridden
                    || context.pdf.margin.top != nil
                    || context.pdf.margin.bottom != nil
                if !isNestedList,
                    !userOverrodeMargin,
                    let margins = HTML.Tag.Element<Never>.blockMargins(
                        for: tagName,
                        configuration: context.configuration
                    )
                {
                    let currentSize = context.pdf.style.size
                    let marginTop = ISO.`32000`.`2`.UserSpace.Size<1>(
                        margins.top,
                        currentSize: currentSize,
                        baseFontSize: context.configuration.text.size
                    ).height
                    let marginBottom = ISO.`32000`.`2`.UserSpace.Size<1>(
                        margins.bottom,
                        currentSize: currentSize,
                        baseFontSize: context.configuration.text.size
                    ).height

                    if marginTop > .quantized(0) || marginBottom > .quantized(0) {
                        context.applyCollapsedMargin(top: marginTop, bottom: marginBottom)
                    }
                }

                if let headingLevel = HTML.Tag.Element<Never>.headingLevel(for: tagName) {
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
                    recording.commands.append(.popElement(isBlock: isBlock))
                    context.table?.recording = recording
                    return
                }

                finalize(recording, context: &context)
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

                context.pdf.flush.inline()
            } else {
                popInlineElement(scope.tagName, context: &context)
            }

            context.pdf.style = scope.style
            context.pdf.layout.box.llx = scope.llx
            context.pdf.layout.box.urx = scope.urx
            context.pdf.mode.preformatted = scope.preserveWhitespace
            context.pdf.mode.nowrap = scope.noWrap
            context.pdf.mode.collapsesLineBreaks = scope.collapsesLineBreaks
            context.link.currentURL = scope.linkURL
            context.link.currentInternalId = scope.internalLinkId
        }

        static func _pushStyle(_ context: inout Self) {
            if record(.pushStyle, context: &context) { return }
            context.styleScopeStack.append(Style.Snapshot(from: context))

            context.marginOverridden =
                context.marginOverridden || context.pdf.margin.top != nil || context.pdf.margin.bottom != nil
            context.pdf.margin = .init()
            context.pdf.padding = .init()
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
                context.marginOverridden = snapshot.marginOverridden
            }
        }
    }

    extension PDF.HTML.Render.Context {

        mutating func applyBoxModel(replacing margin: PDF.Render.Margin, _ padding: PDF.Render.Padding) {
            advance(from: margin.top, to: pdf.margin.top)
            pdf.layout.box.llx += (pdf.margin.left ?? .zero) - (margin.left ?? .zero)
            pdf.layout.box.urx -= (pdf.margin.right ?? .zero) - (margin.right ?? .zero)
            advance(from: padding.top, to: pdf.padding.top)
            pdf.layout.box.llx += (pdf.padding.left ?? .zero) - (padding.left ?? .zero)
            pdf.layout.box.urx -= (pdf.padding.right ?? .zero) - (padding.right ?? .zero)
            if let explicitWidth = pdf.constraint.width {
                if pdf.mode.extent == nil {
                    pdf.layout.box.urx = pdf.layout.box.llx + explicitWidth
                }

                pdf.constraint.width = nil
            }
        }

        private mutating func advance(
            from old: ISO.`32000`.`2`.UserSpace.Height?,
            to new: ISO.`32000`.`2`.UserSpace.Height?
        ) {
            let old = max(old ?? .zero, .zero)
            let new = max(new ?? .zero, .zero)
            if old != new {
                pdf.advance(new - old)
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
                context.lineBreak()

            case "hr":
                context.thematicBreak()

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
                let tableBounds = ISO.`32000`.`2`.UserSpace.Rectangle(
                    x: tableX,
                    y: tableStartY,
                    width: availableWidth,
                    height: defaultRowHeight
                )
                context.table = Self.Table(
                    bounds: tableBounds,
                    cellPadding: cellPadding,
                    borderColor: context.pendingTableBorderColor.take() ?? context.configuration.table.border.color,
                    borderWidth: context.pendingTableBorderWidth.take() ?? context.configuration.table.border.width,
                    hasExplicitWidth: context.pendingExplicitWidth
                )
                context.resetMarginCollapsing()

            case "thead", "tbody", "tfoot":
                context.table?.endRowGroup()

            case "tr":
                if var tableCtx = context.table {
                    let rowHeight = context.pdf.style.line.height + tableCtx.cellPadding.height * 2

                    if context.pdf.page.exceeds(adding: rowHeight) {

                        if tableCtx.rows > 0 {
                            HTML.Tag.Element<Never>.drawFragmentRightAndBottomBorders(
                                tableCtx: tableCtx,
                                fragmentStartY: tableCtx.currentFragmentStartY,
                                fragmentEndY: tableCtx.currentFragmentEndY,
                                context: &context
                            )
                        }

                        context.pdf.page.new()

                        let newY = context.pdf.layout.box.lly
                        tableCtx.currentFragmentStartY = newY
                        tableCtx.currentFragmentEndY = newY
                    }

                    tableCtx.startRow()
                    tableCtx.bounds = ISO.`32000`.`2`.UserSpace.Rectangle(
                        x: tableCtx.bounds.llx,
                        y: context.pdf.layout.box.lly,
                        width: tableCtx.bounds.width,
                        height: rowHeight
                    )

                    let table = context.configuration.table
                    let mayFill = (table.header != nil && tableCtx.hasHeaderCells) || table.stripe != nil
                    tableCtx.rowPlace = mayFill && context.pdf.mode.extent == nil ? context.pdf.place() : nil

                    context.table = tableCtx
                }

            case "td", "th":
                if var tableCtx = context.table {
                    tableCtx.startCell(
                        colspan: context.attributes["colspan"].map { .init(value: $0) } ?? 1,
                        rowspan: context.attributes["rowspan"].map { .init(value: $0) } ?? 1,
                        isHeader: tagName == "th",
                        addingColumns: context.pdf.mode.extent != nil
                    )
                    context.table = tableCtx

                    if let cell = tableCtx.cell {
                        let isMeasuring = context.pdf.mode.extent != nil
                        let cellX = tableCtx.bounds.llx + cell.start
                        let cellWidth = isMeasuring ? Self.unbounded : cell.end - cell.start
                        let cellPadding = tableCtx.cellPadding
                        let contentX = cellX + cellPadding.width
                        let contentWidth = cellWidth - cellPadding.width * 2
                        let contentY = tableCtx.bounds.lly + cellPadding.height
                        let contentHeight = tableCtx.bounds.height - cellPadding.height * 2

                        context.pdf.layout.box = ISO.`32000`.`2`.UserSpace.Rectangle(
                            x: contentX,
                            y: contentY,
                            width: contentWidth,
                            height: contentHeight
                        )
                        if isMeasuring {
                            context.pdf.mode.extent = .init(
                                origin: context.pdf.layout.box.llx,
                                end: context.pdf.layout.box.urx
                            )
                        }
                        if tagName == "th" {
                            context.pdf.style.font = context.pdf.style.font.bold
                        }
                    }
                }

            case "ol", "ul":
                if let listType = HTML.Tag.Element<Never>.listType(for: tagName) {
                    context.pdf.push(list: listType)
                    let indent = context.configuration.indent.list
                    context.pdf.layout.box.llx += indent
                    if var scope = context.elementStack.popLast() {
                        scope.savedPendingMargin = context.pendingBottomMargin
                        context.elementStack.append(scope)
                    }
                    context.pendingBottomMargin = .quantized(0)
                }

            case "li":
                let marker = context.pdf.marker()
                let markerWidth: ISO.`32000`.`2`.UserSpace.Width
                switch marker {
                case .text(let bytes, let font):
                    markerWidth = font.winAnsi.width(of: bytes, atSize: context.pdf.style.size)

                case .strokedCircle(let circle, _), .filledCircle(let circle):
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
                    HTML.Tag.Element<Never>.drawTableRightAndBottomBorders(
                        tableCtx: tc,
                        context: &context
                    )
                }

                context.table = scope.savedTable

            case "thead", "tbody", "tfoot":
                context.table?.endRowGroup()

            case "tr":
                popTableRow(scope: scope, context: &context)

            case "td", "th":
                popTableCell(scope: scope, context: &context)

            case "ol", "ul":
                _ = context.pdf.list.stack.popLast()

                context.pendingBottomMargin = scope.savedPendingMargin

            case "li":

                context.pdf.flush.inline()
                context.pdf.list.marker = nil

            default:

                if let heading = context.section.activeHeading,
                    HTML.Tag.Element<Never>.headingLevel(for: scope.tagName) != nil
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

        private static var unbounded: ISO.`32000`.`2`.UserSpace.Width { .quantized(1_000_000) }

        private static func measure(
            _ recording: Table.Recording,
            context: PDF.HTML.Render.Context
        ) -> Table? {
            var trial = context
            trial.pdf.mode.measurement = true
            trial.pdf.mode.extent = .init(origin: context.pdf.layout.box.llx, end: context.pdf.layout.box.urx)
            trial.pdf.stream = .init()
            trial.pdf.finished = []
            trial.pdf.annotations = []
            trial.pdf.layout.box.lly = recording.savedY
            replay(recording.commands, context: &trial)
            return trial.table
        }

        private static func finalize(
            _ recording: Table.Recording,
            context: inout PDF.HTML.Render.Context
        ) {
            guard var tableCtx = context.table,
                let measured = measure(recording, context: context),
                !measured.columns.isEmpty
            else { return }

            let columns = measured.columns.map(\.measure)

            if context.pdf.mode.extent != nil {
                context.pdf.mode.extent?.include(
                    line: columns.reduce(0) { $0 + max($1.maximum, $1.minimum).underlying },
                    word: columns.reduce(0) { $0 + $1.minimum.underlying },
                    from: tableCtx.bounds.llx,
                    to: tableCtx.bounds.llx + tableCtx.bounds.width
                )
                return
            }

            let totalWidth = tableCtx.bounds.width
            let uniformPercentHint = 100.0 / Double(columns.count)

            let measuredWidths = columns.map(\.maximum.underlying).filter { $0 > 0 }
            let isMeasured = !measuredWidths.isEmpty
            let avgMeasured = isMeasured ? measuredWidths.reduce(0, +) / Double(measuredWidths.count) : 0.0

            let useShrinkToFit =
                !tableCtx.hasExplicitWidth
                && columns.allSatisfy { $0.percent == nil }
                && isMeasured
            let rawWidths = columns.map { column in
                let measured = column.maximum.underlying
                let content = measured > 0 ? measured : avgMeasured
                return useShrinkToFit ? content : (column.percent ?? uniformPercentHint) + content
            }
            let rawSum = rawWidths.reduce(0, +)
            let fitsAsMeasured = useShrinkToFit && rawSum <= totalWidth.underlying
            tableCtx.setColumns(
                widths: zip(columns, rawWidths).map { column, raw in
                    let width: ISO.`32000`.`2`.UserSpace.Width =
                        fitsAsMeasured ? .quantized(raw) : totalWidth * Scale::Scale(raw / max(rawSum, .ulpOfOne))
                    return max(width, column.minimum)
                }
            )
            tableCtx.hasHeaderCells = measured.hasHeaderCells
            context.table = tableCtx

            context.pdf.layout.box.lly = recording.savedY

            replay(recording.commands, context: &context)
        }

        static func replay(
            _ commands: [Command],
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

            let minRowHeight = context.pdf.style.line.height + tableCtx.cellPadding.height * 2
            let actualRowHeight = max(tableCtx.maxCellHeightInCurrentRow, minRowHeight)

            let rowStartY = tableCtx.bounds.lly
            let rowEndY = rowStartY + actualRowHeight
            for pending in tableCtx.pendingCellBorders {
                let cellBounds = ISO.`32000`.`2`.UserSpace.Rectangle(
                    x: tableCtx.bounds.llx + pending.cell.start,
                    y: rowStartY,
                    width: pending.cell.end - pending.cell.start,
                    height: actualRowHeight
                )
                HTML.Tag.Element<Never>.drawCellBorder(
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

            let rowBounds = ISO.`32000`.`2`.UserSpace.Rectangle(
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

            let borderColor = tableCtx.borderColor
            let borderWidth = tableCtx.borderWidth.width
            for (index, column) in tableCtx.columns.enumerated() where column.span?.firstColumn == index {
                let cellX = tableCtx.bounds.llx + column.start
                context.pdf.emit.line(
                    from: ISO.`32000`.`2`.UserSpace.Coordinate(x: cellX, y: rowStartY),
                    to: ISO.`32000`.`2`.UserSpace.Coordinate(x: cellX, y: rowEndY),
                    color: borderColor,
                    width: borderWidth
                )
            }

            let pageBrokeInRow = context.pdf.layout.box.lly < rowStartY
            let effectiveRowEndY = pageBrokeInRow ? context.pdf.layout.box.lly : rowEndY
            if let place = tableCtx.rowPlace.take() {
                context.pdf.underlay(
                    tableCtx.bands(
                        header: context.configuration.table.header,
                        stripe: context.configuration.table.stripe
                    ),
                    at: place,
                    top: rowStartY,
                    bottom: effectiveRowEndY
                )
            }
            context.pdf.layout.box.lly = effectiveRowEndY
            tableCtx.currentFragmentEndY = effectiveRowEndY
            tableCtx.endRow()
            context.table = tableCtx
        }

        private static func popTableCell(
            scope: Element.Scope,
            context: inout PDF.HTML.Render.Context
        ) {
            context.pdf.flush.inline()

            guard var tableCtx = context.table, let cell = tableCtx.cell.take() else { return }

            if let extent = context.pdf.mode.extent {
                tableCtx.measure(cell, extent: extent)
            }

            let contentHeight =
                (context.pdf.layout.box.lly - tableCtx.bounds.lly)
                .retag(Space::Space.Extent.Y<ISO.`32000`.`2`.Space>.self) + tableCtx.cellPadding.height
            if cell.height.height == 1 {
                tableCtx.maxCellHeightInCurrentRow = max(tableCtx.maxCellHeightInCurrentRow, contentHeight)
            }
            tableCtx.pendingCellBorders.append(
                .init(
                    cell: cell,
                    pendingBorderTop: scope.pendingBorderTop,
                    pendingBorderRight: scope.pendingBorderRight,
                    pendingBorderBottom: scope.pendingBorderBottom,
                    pendingBorderLeft: scope.pendingBorderLeft
                )
            )
            context.table = tableCtx
        }

        private static func drawScopeSideBorders(
            top: Element.Scope.Side?,
            right: Element.Scope.Side?,
            bottom: Element.Scope.Side?,
            left: Element.Scope.Side?,
            bounds: ISO.`32000`.`2`.UserSpace.Rectangle,
            context: inout PDF.HTML.Render.Context
        ) {
            if let top {
                HTML.Tag.Element<Never>.drawHorizontalBorder(
                    from: ISO.`32000`.`2`.UserSpace.Coordinate(x: bounds.llx, y: bounds.lly),
                    to: ISO.`32000`.`2`.UserSpace.Coordinate(x: bounds.urx, y: bounds.lly),
                    color: top.color,
                    width: top.width.width,
                    style: top.style,
                    context: &context
                )
            }
            if let bottom {
                HTML.Tag.Element<Never>.drawHorizontalBorder(
                    from: ISO.`32000`.`2`.UserSpace.Coordinate(x: bounds.llx, y: bounds.ury),
                    to: ISO.`32000`.`2`.UserSpace.Coordinate(x: bounds.urx, y: bounds.ury),
                    color: bottom.color,
                    width: bottom.width.width,
                    style: bottom.style,
                    context: &context
                )
            }
            if let left {
                HTML.Tag.Element<Never>.drawVerticalBorder(
                    from: ISO.`32000`.`2`.UserSpace.Coordinate(x: bounds.llx, y: bounds.lly),
                    to: ISO.`32000`.`2`.UserSpace.Coordinate(x: bounds.llx, y: bounds.ury),
                    color: left.color,
                    width: left.width.width,
                    style: left.style,
                    context: &context
                )
            }
            if let right {
                HTML.Tag.Element<Never>.drawVerticalBorder(
                    from: ISO.`32000`.`2`.UserSpace.Coordinate(x: bounds.urx, y: bounds.lly),
                    to: ISO.`32000`.`2`.UserSpace.Coordinate(x: bounds.urx, y: bounds.ury),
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
