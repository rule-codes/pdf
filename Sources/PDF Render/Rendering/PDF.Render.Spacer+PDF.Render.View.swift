#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions

    extension PDF.Render {

        public struct Spacer: PDF.Render.View, Sendable {

            public var height: ISO.`32000`.`2`.UserSpace.Height

            public init(_ height: ISO.`32000`.`2`.UserSpace.Height) {
                self.height = height
            }
        }
    }

    extension PDF.Render.Spacer {
        public typealias Content = Never

        public var body: Never { Self.unrendered }

        public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
            context.advance(view.height)

        }
    }

    extension PDF.Render.Spacer: Swift.Equatable {}
    extension PDF.Render.Spacer: Swift.Hashable {}
#endif
