#if HTML
    extension PDF.HTML.Render.Context.Table.Grid {

        struct Span: Sendable {

            let originRow: Int

            let originColumn: Int

            let rowSpan: Int

            let colSpan: Int
        }
    }
#endif
