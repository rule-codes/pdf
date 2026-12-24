#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Interactive_features
    public import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Syntax
    public import ISO_32000_2_Graphics
    public import ISO_32000_2_Text

    extension PDF.Render {

        public struct Configuration: Sendable {

            public var paper: ISO.`32000`.`2`.UserSpace.Rectangle

            public var margins: ISO.`32000`.`2`.UserSpace.Insets

            public var text: PDF.Render.Style

            public var version: ISO.`32000`.`2`.Version

            public var info: ISO.`32000`.`2`.Document.Info?

            public var viewer: ISO.`32000`.`2`.Viewer

            public var outline: Outline

            public init(
                paper: ISO.`32000`.`2`.UserSpace.Rectangle = .a4,
                margins: ISO.`32000`.`2`.UserSpace.Insets = .init(all: 72),
                text: PDF.Render.Style = .init(font: .times, size: 12, color: .black, leading: 1.2),
                version: ISO.`32000`.`2`.Version = .v1_7,
                info: ISO.`32000`.`2`.Document.Info? = nil,
                viewer: ISO.`32000`.`2`.Viewer = .init(),
                outline: Outline = .init()
            ) {
                self.paper = paper
                self.margins = margins
                self.text = text
                self.version = version
                self.info = info
                self.viewer = viewer
                self.outline = outline
            }
        }
    }

    extension PDF.Render.Configuration {

        public var content: ISO.`32000`.`2`.UserSpace.Size<2> {
            .init(
                width: paper.width - ISO.`32000`.`2`.UserSpace.Width(_unchecked: margins.horizontal),
                height: paper.height - ISO.`32000`.`2`.UserSpace.Height(_unchecked: margins.vertical)
            )
        }
    }

    extension PDF.Render.Configuration: Swift.Equatable {}
    extension PDF.Render.Configuration: Swift.Hashable {}
#endif
