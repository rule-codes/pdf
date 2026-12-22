#if HTML
    import Direction
    import Layout
    import PDF_Render
    import Renderer

    extension PDF.HTML.Render.Context.Table {

        struct Deferred {
            let origin: Origin
            let column: Int
            let span: Span
            let isHeader: Bool
            let cell: Cell
            let content: Content
            let savedStyle: PDF.Render.Style
            let text: String
            let textAlignment: Direction::Direction.Horizontal.Alignment
        }
    }
#endif
