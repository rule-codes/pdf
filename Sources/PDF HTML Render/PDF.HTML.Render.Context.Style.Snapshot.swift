#if HTML
    import Geometry
    import ISO
    import ISO_32000_2_Terms_and_definitions

    extension PDF.HTML.Render.Context.Style {

        struct Snapshot {
            let style: PDF.Render.Style
            let margin: PDF.Render.Margin
            let padding: PDF.Render.Padding
            let constraint: PDF.Render.Constraint
            let layoutBoxLLX: ISO.`32000`.`2`.UserSpace.X
            let layoutBoxURX: ISO.`32000`.`2`.UserSpace.X
            let forcePageBreakAfter: Bool
            let avoidPageBreakAfter: Bool
            let avoidPageBreakInside: Bool
            let marginOverridden: Bool
            let preformatted: Bool
            let nowrap: Bool
            let collapsesLineBreaks: Bool

            init(from context: PDF.HTML.Render.Context) {
                self.style = context.pdf.style
                self.margin = context.pdf.margin
                self.padding = context.pdf.padding
                self.constraint = context.pdf.constraint
                self.layoutBoxLLX = context.pdf.layout.box.llx
                self.layoutBoxURX = context.pdf.layout.box.urx
                self.forcePageBreakAfter = context.forcePageBreakAfter
                self.avoidPageBreakAfter = context.avoidPageBreakAfter
                self.avoidPageBreakInside = context.avoidPageBreakInside
                self.marginOverridden = context.marginOverridden
                self.preformatted = context.pdf.mode.preformatted
                self.nowrap = context.pdf.mode.nowrap
                self.collapsesLineBreaks = context.pdf.mode.collapsesLineBreaks
            }
        }
    }

    extension PDF.HTML.Render.Context.Style.Snapshot {
        func restore(to context: inout PDF.HTML.Render.Context) {
            context.pdf.style = style
            context.pdf.margin = margin
            context.pdf.padding = padding
            context.pdf.constraint = constraint
            context.pdf.mode.preformatted = preformatted
            context.pdf.mode.nowrap = nowrap
            context.pdf.mode.collapsesLineBreaks = collapsesLineBreaks

            context.pdf.layout.box.llx = layoutBoxLLX
            context.pdf.layout.box.urx = layoutBoxURX
        }
    }
#endif
