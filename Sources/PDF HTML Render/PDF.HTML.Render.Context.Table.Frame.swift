#if HTML
    import PDF_Render

    extension PDF.HTML.Render.Context.Table {

        struct Frame {
            let cell: Cell

            let pendingBorderTop: PDF.HTML.Render.Context.Element.Scope.Side?
            let pendingBorderRight: PDF.HTML.Render.Context.Element.Scope.Side?
            let pendingBorderBottom: PDF.HTML.Render.Context.Element.Scope.Side?
            let pendingBorderLeft: PDF.HTML.Render.Context.Element.Scope.Side?
        }
    }
#endif
