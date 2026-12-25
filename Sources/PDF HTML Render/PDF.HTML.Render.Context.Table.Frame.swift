#if HTML
    import Product_Macro
    import Direction
    import Layout

    extension PDF.HTML.Render.Context.Table {

        @Memberwise
        struct Frame {
            let column: Int
            let colspan: Int
            let rowspan: Int
            let isHeader: Bool
            let textAlignment: Direction::Direction.Horizontal.Alignment

            @Default(nil) let pendingBorderTop: PDF.HTML.Render.Context.Element.Scope.Side?
            @Default(nil) let pendingBorderRight: PDF.HTML.Render.Context.Element.Scope.Side?
            @Default(nil) let pendingBorderBottom: PDF.HTML.Render.Context.Element.Scope.Side?
            @Default(nil) let pendingBorderLeft: PDF.HTML.Render.Context.Element.Scope.Side?
        }
    }
#endif
