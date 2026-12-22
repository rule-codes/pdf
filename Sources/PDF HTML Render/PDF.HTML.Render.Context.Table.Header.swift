#if HTML
    import Geometry
    import ISO
    import ISO_32000_3_Terms_and_definitions
    import PDF_Render

    extension PDF.HTML.Render.Context.Table {

        struct Header: Sendable {

            var cells: [Cell]?

            var isCapturing: Bool = false

            var pendingCells: [Cell] = []

            var rowHeight: ISO.`32000`.UserSpace.Height = .zero
        }
    }

    extension PDF.HTML.Render.Context.Table.Header {

        var hasHeader: Bool { cells != nil && !(cells?.isEmpty ?? true) }

        mutating func finalizeCapture() {
            if !pendingCells.isEmpty {
                cells = pendingCells
                pendingCells = []
            }
            isCapturing = false
        }

        mutating func startCapturing() {
            isCapturing = true
            pendingCells = []
        }

        mutating func addCell(_ cell: Cell) {
            if isCapturing {
                pendingCells.append(cell)
            }
        }
    }
#endif
