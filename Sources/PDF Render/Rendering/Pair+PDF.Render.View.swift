#if Render
    public import Direction
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Text
    public import Layout
    public import Pair

    extension Pair: PDF.Render.View where First: PDF.Render.View, Second: PDF.Render.View {
        public typealias Content = Never

        public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {

            if First.self == PDF.Render.Rectangle.self, let rectangle = view.first as? PDF.Render.Rectangle {
                try _renderRectangleContent(
                    rectangle,
                    content: view.second,
                    context: &context
                )
            } else {
                try _renderOverlay(view, context: &context)
            }
        }

        private static func _renderOverlay(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
            let startX = context.layout.box.llx
            let startY = context.layout.box.lly

            try First._render(view.first, context: &context)
            let bgEndX = context.layout.box.llx
            let bgEndY = context.layout.box.lly

            context.layout.box.llx = startX
            context.layout.box.lly = startY

            try Second._render(view.second, context: &context)
            let fgEndX = context.layout.box.llx
            let fgEndY = context.layout.box.lly

            if context.spacing.isHorizontal {
                context.layout.box.llx = .max(bgEndX, fgEndX)
                context.layout.box.lly = .max(bgEndY, fgEndY)
            } else {
                context.layout.box.llx = startX
                context.layout.box.lly = .max(bgEndY, fgEndY)
            }
        }

        fileprivate static func _renderRectangleContent(
            _ rect: PDF.Render.Rectangle,
            content: Second,
            padding: ISO.`32000`.`2`.UserSpace.Size<1> = 4,
            verticalAlignment: Direction::Direction.Vertical.Alignment = .center,
            context: inout PDF.Render
        ) throws(PDF.Render.Text.Error) {
            let startX = context.layout.box.llx
            let startY = context.layout.box.lly

            let rectWidth = rect.rect.width
            let rectHeight = rect.rect.height

            try PDF.Render.Rectangle._render(rect, context: &context)

            let font = context.style.font
            let size = context.style.size
            let ascender = font.metrics.ascender(atSize: size)
            let capHeight = font.metrics.capHeight(atSize: size)

            let contentY: ISO.`32000`.`2`.UserSpace.Y
            switch verticalAlignment {
            case .top:
                contentY = startY + padding.height + capHeight - ascender

            case .center:
                let baselineFromTop = (rectHeight + capHeight) / 2
                contentY = startY + baselineFromTop - ascender

            case .bottom, .baseline:
                contentY = startY + rectHeight - padding.height - ascender
            }

            context.layout.box.llx = startX + padding.width
            context.layout.box.lly = contentY

            try Second._render(content, context: &context)

            if context.spacing.isHorizontal {
                context.layout.box.llx = startX + rectWidth
                context.layout.box.lly = startY + rectHeight
            } else {
                context.layout.box.llx = startX
                context.layout.box.lly = startY + rectHeight
            }
        }
    }

    extension Pair where First == PDF.Render.Rectangle, Second: PDF.Render.View {

        public func render(
            padding: ISO.`32000`.`2`.UserSpace.Size<1> = 4,
            verticalAlignment: Direction::Direction.Vertical.Alignment = .center,
            context: inout PDF.Render
        ) throws(PDF.Render.Text.Error) {
            try Self._renderRectangleContent(
                first,
                content: second,
                padding: padding,
                verticalAlignment: verticalAlignment,
                context: &context
            )
        }
    }
#endif
