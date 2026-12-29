#if HTML
    import PDF_Render

    extension PDF.HTML.Render.Context.Table {

        struct Span {

            let firstColumn: Int

            let isHeader: Bool

            private var rows: Rows

            init?(_ cell: PDF.HTML.Render.Context.Table.Cell) {
                let height = cell.height.height
                if height == 0 {
                    self.rows = .rest
                } else {
                    guard height > 1 else { return nil }
                    self.rows = .count(height - 1)
                }
                self.firstColumn = cell.columns.lowerBound
                self.isHeader = cell.isHeader
            }
        }
    }

    extension PDF.HTML.Render.Context.Table.Span {

        private enum Rows {
            case count(Int)
            case rest
        }

        var next: Self? {
            guard case .count(let count) = rows else { return self }
            guard count > 1 else { return nil }
            var next = self
            next.rows = .count(count - 1)
            return next
        }
    }
#endif
