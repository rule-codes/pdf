#if HTML
    import Dictionary
    import Geometry
    import HTML
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import Layout
    import PDF_Render
    import Renderer

    extension PDF.HTML.Render.Context {

        struct Table {

            var bounds: ISO.`32000`.`2`.UserSpace.Rectangle

            var columnWidths: [ISO.`32000`.`2`.UserSpace.Width] {
                didSet {

                    _recomputeCumulativeColumnWidths()
                }
            }

            var rowHeights: [ISO.`32000`.`2`.UserSpace.Height]

            private var _cumulativeColumnWidths: [ISO.`32000`.`2`.UserSpace.Width] = [.zero]

            var spans: Grid = .init()

            var currentRow: Int = 0

            var currentColumn: Int = 0

            var cellPadding: ISO.`32000`.`2`.UserSpace.Size<1>

            var borderColor: ISO.`32000`.`2`.Color

            var borderWidth: ISO.`32000`.`2`.UserSpace.Size<1>

            var headerBackground: ISO.`32000`.`2`.Color?

            var alternatingRowColor: ISO.`32000`.`2`.Color?

            var totalRowsRendered: Int = 0

            var columnsInitialized: Bool = false

            var hasExplicitWidth: Bool = false

            var recording: Recording?

            var maxCellHeightInCurrentRow: ISO.`32000`.`2`.UserSpace.Height = ISO.`32000`.`2`.UserSpace.Height(0)

            var pendingCellBorders: [Frame] = []

            var deferredSpanningCells: [Deferred] = []

            var tableStartY: ISO.`32000`.`2`.UserSpace.Y = ISO.`32000`.`2`.UserSpace.Y(0)

            var tableEndY: ISO.`32000`.`2`.UserSpace.Y = ISO.`32000`.`2`.UserSpace.Y(0)

            var horizontalLineSkips: [Int: [(start: Int, end: Int)]] = [:]

            var verticalLineSkips: [Int: [(start: Int, end: Int)]] = [:]

            var currentRowMaxAscent: ISO.`32000`.`2`.UserSpace.Height = .quantized(0)

            var currentRowMaxDescent: ISO.`32000`.`2`.UserSpace.Height = .quantized(0)

            var currentFragmentStartY: ISO.`32000`.`2`.UserSpace.Y = ISO.`32000`.`2`.UserSpace.Y(0)

            var currentFragmentEndY: ISO.`32000`.`2`.UserSpace.Y = ISO.`32000`.`2`.UserSpace.Y(0)

            init(
                bounds: ISO.`32000`.`2`.UserSpace.Rectangle,
                columnWidths: [ISO.`32000`.`2`.UserSpace.Width],
                rowHeights: [ISO.`32000`.`2`.UserSpace.Height],
                cellPadding: ISO.`32000`.`2`.UserSpace.Size<1> = 4,
                borderColor: ISO.`32000`.`2`.Color = .gray(0.3),
                borderWidth: ISO.`32000`.`2`.UserSpace.Size<1> = 0.5,
                headerBackground: ISO.`32000`.`2`.Color? = .gray(0.9),
                alternatingRowColor: ISO.`32000`.`2`.Color? = nil
            ) {
                self.bounds = bounds
                self.columnWidths = columnWidths
                self.rowHeights = rowHeights
                self.cellPadding = cellPadding
                self.borderColor = borderColor
                self.borderWidth = borderWidth
                self.headerBackground = headerBackground
                self.alternatingRowColor = alternatingRowColor

                _recomputeCumulativeColumnWidths()
            }
        }
    }

    extension PDF.HTML.Render.Context.Table {

        private mutating func _recomputeCumulativeColumnWidths() {
            var cumulative: [ISO.`32000`.`2`.UserSpace.Width] = [.zero]
            cumulative.reserveCapacity(columnWidths.count + 1)
            var sum: ISO.`32000`.`2`.UserSpace.Width = .zero
            for width in columnWidths {
                sum += width
                cumulative.append(sum)
            }
            _cumulativeColumnWidths = cumulative
        }

        var columnCount: Int { columnWidths.count }

        func xForColumn(_ column: Int) -> ISO.`32000`.`2`.UserSpace.X {
            let offset = widthForColumns(0, count: column)
            return bounds.llx + offset
        }

        func widthForColumns(_ startColumn: Int, count: Int) -> ISO.`32000`.`2`.UserSpace.Width {
            let endColumn = min(startColumn + count, columnWidths.count)
            guard endColumn > startColumn else { return .zero }

            return _cumulativeColumnWidths[endColumn] - _cumulativeColumnWidths[startColumn]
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
