#if HTML
    import Geometry
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render
    import WHATWG_HTML

    extension PDF.HTML.Render.Context.Table {

        struct Recording {

            var commands: [PDF.HTML.Render.Context.Command] = []

            let savedY: ISO.`32000`.`2`.UserSpace.Y

            var elementDepth: Int = 0

            var pushedIsVoid: [Bool] = []

            var columns: [Column] = []

            private var openColumns: Range<Int> = 0..<0

            var isFirstRow: Bool = true

            var pendingColspan: WHATWG.HTML.ColSpan.Attribute = 1

            var currentCellColumn: Int?

            var currentCell: Column = .init()

            var currentCellPadding: Double = 0

            var currentLineWidth: ISO.`32000`.`2`.UserSpace.Width = .quantized(0)

            init(savedY: ISO.`32000`.`2`.UserSpace.Y) {
                self.savedY = savedY
            }
        }
    }

    extension PDF.HTML.Render.Context.Table.Recording {

        mutating func startRow() {
            openColumns = columns.indices
        }

        mutating func pushCell() {
            let width = max(pendingColspan.width, 1)
            pendingColspan = 1
            if isFirstRow {
                columns.append(contentsOf: Array(repeating: Column(), count: width))
                openColumns = columns.indices.suffix(width)
            }
            currentCellColumn = openColumns.prefix(width).first
            openColumns = openColumns.dropFirst(width)
        }

        mutating func popCell() {
            endLine()
            if let column = currentCellColumn.take(), (0..<columns.count).contains(column) {
                let padding = ISO.`32000`.`2`.UserSpace.Width.quantized(currentCellPadding)
                if let percent = currentCell.percent {
                    columns[column].percent = percent
                }
                columns[column].minimum = max(columns[column].minimum, currentCell.minimum + padding)
                columns[column].maximum = max(columns[column].maximum, currentCell.maximum + padding)
            }
            currentCell = .init()
            currentCellPadding = 0
        }

        mutating func append(word width: ISO.`32000`.`2`.UserSpace.Width) {
            currentCell.minimum = max(currentCell.minimum, width)
            currentLineWidth += width
        }

        mutating func endLine() {
            currentCell.maximum = max(currentCell.maximum, currentLineWidth)
            currentLineWidth = .quantized(0)
        }
    }
#endif
