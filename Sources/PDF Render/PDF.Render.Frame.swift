#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions

    extension PDF.Render {

        public struct Frame: Sendable, Equatable {

            public var box: ISO.`32000`.`2`.UserSpace.Rectangle

            internal var initial: ISO.`32000`.`2`.UserSpace.Rectangle

            internal var maxY: ISO.`32000`.`2`.UserSpace.Y
        }
    }

    extension PDF.Render.Frame: Swift.Hashable {}
#endif
