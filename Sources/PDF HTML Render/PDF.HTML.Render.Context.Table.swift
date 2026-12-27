#if HTML
    import Geometry
    import HTML
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import Layout
    import PDF_Render
    import Renderer
    import WHATWG_HTML

    extension PDF.HTML.Render.Context {

        struct Table {

            var bounds: ISO.`32000`.`2`.UserSpace.Rectangle

            var columns: [Column] = []

            var filledColumns: Int = 0

            var cell: Cell?

            var cellPadding: ISO.`32000`.`2`.UserSpace.Size<1>

            var borderColor: ISO.`32000`.`2`.Color

            var borderWidth: ISO.`32000`.`2`.UserSpace.Size<1>

            var hasRows: Bool = false

            let hasExplicitWidth: Bool

            var recording: Recording?

            var maxCellHeightInCurrentRow: ISO.`32000`.`2`.UserSpace.Height = .quantized(0)

            var pendingCellBorders: [Frame] = []

            var currentFragmentStartY: ISO.`32000`.`2`.UserSpace.Y

            var currentFragmentEndY: ISO.`32000`.`2`.UserSpace.Y

            init(
                bounds: ISO.`32000`.`2`.UserSpace.Rectangle,
                cellPadding: ISO.`32000`.`2`.UserSpace.Size<1>,
                borderColor: ISO.`32000`.`2`.Color,
                borderWidth: ISO.`32000`.`2`.UserSpace.Size<1>,
                hasExplicitWidth: Bool
            ) {
                self.bounds = bounds
                self.cellPadding = cellPadding
                self.borderColor = borderColor
                self.borderWidth = borderWidth
                self.hasExplicitWidth = hasExplicitWidth
                self.recording = Recording(savedY: bounds.lly)
                self.currentFragmentStartY = bounds.lly
                self.currentFragmentEndY = bounds.lly
            }
        }
    }

    extension PDF.HTML.Render.Context.Table {

        mutating func setColumns(widths: [ISO.`32000`.`2`.UserSpace.Width]) {
            var end: ISO.`32000`.`2`.UserSpace.Width = .zero
            columns = widths.map { width in
                let start = end
                end += width
                return Column(start: start, end: end)
            }
        }

        mutating func startRow() {
            filledColumns = 0
            maxCellHeightInCurrentRow = .quantized(0)
            pendingCellBorders = []
        }

        mutating func startCell(
            colspan: WHATWG.HTML.ColSpan.Attribute,
            rowspan: WHATWG.HTML.RowSpan.Attribute
        ) {
            let asked = columns.dropFirst(filledColumns).drop { $0.span != nil }.prefix(max(colspan.width, 1))
            filledColumns = asked.endIndex
            let covered = asked.prefix { $0.span == nil }
            guard let first = covered.first, let last = covered.last else {
                cell = nil
                return
            }
            cell = Cell(columns: covered.indices, start: first.start, end: last.end, height: rowspan)
        }

        mutating func endRow() {
            for index in columns.indices {
                columns[index].span = columns[index].span?.next
            }
            for frame in pendingCellBorders {
                guard let span = Span(frame.cell) else { continue }
                for index in columns.indices where frame.cell.columns.contains(index) {
                    columns[index].span = span
                }
            }
            hasRows = true
            pendingCellBorders = []
        }

        mutating func endRowGroup() {
            for index in columns.indices {
                columns[index].span = nil
            }
        }
    }
#endif
