#if HTML
    import Geometry
    import ISO
    import ISO_32000_2_Terms_and_definitions

    extension PDF.HTML.Render.Context.Link {

        struct Pending: Sendable {
            let targetId: String
            let pageNumber: Int
            let bounds: ISO.`32000`.`2`.UserSpace.Rectangle
        }
    }
#endif
