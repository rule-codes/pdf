#if Render
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text

    extension PDF.Render.Text {

        public struct State: Sendable, Equatable {

            internal var blockOpen: Bool = false

            internal var font: ISO.`32000`.`2`.Font? = nil

            internal var size: ISO.`32000`.`2`.UserSpace.Size<1>? = nil

            internal var color: ISO.`32000`.`2`.Color? = nil

            internal var position: ISO.`32000`.`2`.UserSpace.Coordinate? = nil
            public init() {}
        }
    }

    extension PDF.Render.Text.State: Swift.Hashable {}
#endif
