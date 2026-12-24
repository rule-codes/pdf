#if Render
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions

    extension PDF.Render {

        public struct Row: Sendable, Equatable {

            internal var lastX: ISO.`32000`.`2`.UserSpace.X?

            internal var startY: ISO.`32000`.`2`.UserSpace.Y?

            internal var maxY: ISO.`32000`.`2`.UserSpace.Y?
            public init() {}
        }
    }

    extension PDF.Render.Row: Swift.Hashable {}
#endif
