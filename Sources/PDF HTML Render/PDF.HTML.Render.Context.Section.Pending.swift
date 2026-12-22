#if HTML
    import Geometry
    import ISO
    import ISO_32000_3_Terms_and_definitions

    extension PDF.HTML.Render.Context.Section {
        struct Pending: Sendable {
            let level: Int
            let pageNumber: Int
            let yPosition: ISO.`32000`.UserSpace.Y
            var text: String = ""
        }
    }
#endif
