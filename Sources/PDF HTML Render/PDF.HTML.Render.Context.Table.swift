#if HTML
    import Dictionary
    import Geometry
    import WHATWG_HTML_Render
    import ISO
    import ISO_32000_3_Terms_and_definitions
    import ISO_32000_8_Graphics
    import Layout
    import PDF_Render
    import Renderer

    extension PDF.HTML.Render.Context {

        struct Table {

            var bounds: ISO.`32000`.UserSpace.Rectangle

            var columnWidths: [ISO.`32000`.UserSpace.Width] {
                didSet {

                    _recomputeCumulativeColumnWidths()
                }
            }

            var rowHeights: [ISO.`32000`.UserSpace.Height] {
                didSet {

                    _recomputeCumulativeRowHeights()
                }
            }

            private var _cumulativeColumnWidths: [ISO.`32000`.UserSpace.Width] = [.zero]

            private var _cumulativeRowHeights: [ISO.`32000`.UserSpace.Height] = [.zero]

            var spans: Grid = .init()

            var currentRow: Int = 0

            var currentColumn: Int = 0

            internal var _cellPadding: ISO.`32000`.UserSpace.Size<1>

            var borderColor: ISO.`32000`.Color

            var borderWidth: ISO.`32000`.UserSpace.Size<1>

            var headerBackground: ISO.`32000`.Color?

            var alternatingRowColor: ISO.`32000`.Color?

            var totalRowsRendered: Int = 0

            var columnsInitialized: Bool = false

            var hasExplicitWidth: Bool = false

            var recording: Recording?

            var maxCellHeightInCurrentRow: ISO.`32000`.UserSpace.Height = ISO.`32000`.UserSpace.Height(0)

            var pendingCellBorders: [Frame] = []

            var deferredSpanningCells: [Deferred] = []

            var header: Header = .init()

            var tableStartY: ISO.`32000`.UserSpace.Y = ISO.`32000`.UserSpace.Y(0)

            var tableEndY: ISO.`32000`.UserSpace.Y = ISO.`32000`.UserSpace.Y(0)

            var horizontalLineSkips: [Int: [(start: Int, end: Int)]] = [:]

            var verticalLineSkips: [Int: [(start: Int, end: Int)]] = [:]

            var currentRowMaxAscent: ISO.`32000`.UserSpace.Height = .quantized(0)

            var currentRowMaxDescent: ISO.`32000`.UserSpace.Height = .quantized(0)

            var currentFragmentStartY: ISO.`32000`.UserSpace.Y = ISO.`32000`.UserSpace.Y(0)

            var currentFragmentEndY: ISO.`32000`.UserSpace.Y = ISO.`32000`.UserSpace.Y(0)

            init(
                bounds: ISO.`32000`.UserSpace.Rectangle,
                columnWidths: [ISO.`32000`.UserSpace.Width],
                rowHeights: [ISO.`32000`.UserSpace.Height],
                cellPadding: ISO.`32000`.UserSpace.Size<1> = 4,
                borderColor: ISO.`32000`.Color = .gray(0.3),
                borderWidth: ISO.`32000`.UserSpace.Size<1> = 0.5,
                headerBackground: ISO.`32000`.Color? = .gray(0.9),
                alternatingRowColor: ISO.`32000`.Color? = nil
            ) {
                self.bounds = bounds
                self.columnWidths = columnWidths
                self.rowHeights = rowHeights
                self._cellPadding = cellPadding
                self.borderColor = borderColor
                self.borderWidth = borderWidth
                self.headerBackground = headerBackground
                self.alternatingRowColor = alternatingRowColor

                _recomputeCumulativeColumnWidths()
                _recomputeCumulativeRowHeights()
            }
        }
    }

    extension PDF.HTML.Render.Context.Table {

        private mutating func _recomputeCumulativeColumnWidths() {
            var cumulative: [ISO.`32000`.UserSpace.Width] = [.zero]
            cumulative.reserveCapacity(columnWidths.count + 1)
            var sum: ISO.`32000`.UserSpace.Width = .zero
            for width in columnWidths {
                sum += width
                cumulative.append(sum)
            }
            _cumulativeColumnWidths = cumulative
        }

        private mutating func _recomputeCumulativeRowHeights() {
            var cumulative: [ISO.`32000`.UserSpace.Height] = [.zero]
            cumulative.reserveCapacity(rowHeights.count + 1)
            var sum: ISO.`32000`.UserSpace.Height = .zero
            for height in rowHeights {
                sum += height
                cumulative.append(sum)
            }
            _cumulativeRowHeights = cumulative
        }

        var columnCount: Int { columnWidths.count }

        var rowCount: Int { rowHeights.count }

        func xForColumn(_ column: Int) -> ISO.`32000`.UserSpace.X {
            let offset = widthForColumns(0, count: column)
            return bounds.llx + offset
        }

        func yForRow(_ row: Int) -> ISO.`32000`.UserSpace.Y {
            let offset = heightForRows(0, count: row)
            return bounds.lly + offset
        }

        func widthForColumns(_ startColumn: Int, count: Int) -> ISO.`32000`.UserSpace.Width {
            let endColumn = min(startColumn + count, columnWidths.count)
            guard endColumn > startColumn else { return .zero }

            return _cumulativeColumnWidths[endColumn] - _cumulativeColumnWidths[startColumn]
        }

        func heightForRows(_ startRow: Int, count: Int) -> ISO.`32000`.UserSpace.Height {
            let endRow = min(startRow + count, rowHeights.count)
            guard endRow > startRow else { return .zero }

            return _cumulativeRowHeights[endRow] - _cumulativeRowHeights[startRow]
        }

        var cell: Cell {
            Cell(table: self, row: nil, column: nil, colspan: 1, rowspan: 1)
        }

        mutating func advanceToNextAvailableColumn() {
            while currentColumn < columnCount
                && spans.isOccupied(row: totalRowsRendered, column: currentColumn)
            {
                currentColumn += 1
            }
        }
    }
#endif
