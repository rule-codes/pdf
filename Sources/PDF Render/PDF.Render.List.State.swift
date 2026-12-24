#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions

    extension PDF.Render.List {

        public struct State: Sendable {

            public var stack: [(type: PDF.Render.List, currentIndex: Int)] = []

            public var marker: (marker: PDF.Render.Marker, x: ISO.`32000`.`2`.UserSpace.X)?
            public init() {}
        }
    }

    extension PDF.Render.List.State {

        public var depth: Int { stack.count }
    }
#endif
