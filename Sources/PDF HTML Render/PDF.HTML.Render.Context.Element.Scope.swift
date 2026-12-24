#if HTML
    import Geometry
    import IETF_RFC_3986
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render
    import W3C_CSS_Values

    extension PDF.HTML.Render.Context.Element {

        struct Scope {
            let tagName: String
            let isBlock: Bool
            let style: PDF.Render.Style
            let llx: ISO.`32000`.`2`.UserSpace.X
            let urx: ISO.`32000`.`2`.UserSpace.X
            let preserveWhitespace: Bool
            let noWrap: Bool
            let linkURL: IETF.RFC.`3986`.URI?
            let internalLinkId: String?

            let savedTable: PDF.HTML.Render.Context.Table?

            let savedPendingMargin: ISO.`32000`.`2`.UserSpace.Height

            let isVoid: Bool

            var pendingBorderTop: Side? = nil
            var pendingBorderRight: Side? = nil
            var pendingBorderBottom: Side? = nil
            var pendingBorderLeft: Side? = nil
        }
    }

    extension PDF.HTML.Render.Context.Element.Scope {
    }
#endif
