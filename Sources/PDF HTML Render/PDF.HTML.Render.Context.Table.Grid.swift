#if HTML
    extension PDF.HTML.Render.Context.Table {

        struct Grid: Sendable {

            private var grid: [[Span?]] = []
        }
    }

    extension PDF.HTML.Render.Context.Table.Grid {

        mutating func preallocate(rows: Int, columns: Int) {
            guard rows > 0 && columns > 0 else { return }
            grid = Array(repeating: Array(repeating: nil, count: columns), count: rows)
        }

        func isOccupied(row: Int, column: Int) -> Bool {
            guard row < grid.count, column < grid[row].count else { return false }
            return grid[row][column] != nil
        }

        func span(atRow row: Int, column: Int) -> Span? {
            guard row < grid.count, column < grid[row].count else { return nil }
            return grid[row][column]
        }

        mutating func mark(
            fromRow originRow: Int,
            column originColumn: Int,
            rowspan: Int,
            colspan: Int,
            columnCount: Int
        ) {
            let span = Span(
                originRow: originRow,
                originColumn: originColumn,
                rowSpan: rowspan,
                colSpan: colspan
            )

            let requiredRows = originRow + rowspan

            if grid.count < requiredRows {
                grid.reserveCapacity(requiredRows)
                let missingRows = requiredRows - grid.count
                for _ in 0..<missingRows {
                    grid.append(Array(repeating: nil, count: columnCount))
                }
            }

            for r in grid[originRow..<requiredRows].indices {

                if grid[r].count < columnCount {
                    grid[r].append(
                        contentsOf: Array(repeating: nil, count: columnCount - grid[r].count)
                    )
                }

                let spanned = originColumn..<(originColumn + colspan)
                for c in grid[r].indices where spanned.contains(c) && !(r == originRow && c == originColumn) {
                    grid[r][c] = span
                }
            }
        }
    }
#endif
