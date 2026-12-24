#if HTML
    public import Geometry
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Interactive_features
    public import ISO_32000_2_Terms_and_definitions
    public import ISO_32000_2_Graphics
    import ISO_32000_2_Text
    import Layout
    import PDF_Render
    import Space

    extension PDF.HTML.Render {

        @frozen public struct Configuration {

            public var paper: ISO.`32000`.`2`.UserSpace.Rectangle

            public var margins: ISO.`32000`.`2`.UserSpace.Insets

            public var header: Header

            public var footer: Footer

            public var title: String?

            // swift-linter:disable:next raw concept
            // REASON: the document date as display text for a page header or footer, in the author's own wording; looked at ISO_8601.CalendarDate and Gregorian.Date, which would refuse or reformat it.
            public var date: String?

            public var text: Text

            public var typography: Typography

            public var indent: Indent

            public var gap: Scale::Scale<1, Double>

            public var table: Table

            public var outline: Outline?

            public var viewer: ISO.`32000`.`2`.Viewer

            public init(
                paper: ISO.`32000`.`2`.UserSpace.Rectangle = .a4,
                margins: ISO.`32000`.`2`.UserSpace.Insets = .init(all: 36),
                header: Header = .init(),
                footer: Footer = .init(),
                title: String? = nil,
                // swift-linter:disable:next raw concept
                // REASON: the document date as display text for a page header or footer, in the author's own wording; looked at ISO_8601.CalendarDate and Gregorian.Date, which would refuse or reformat it.
                date: String? = nil,
                text: Text = .init(),
                typography: Typography = .init(),
                indent: Indent = .init(),
                gap: Scale::Scale<1, Double> = 0.5,
                table: Table = .init(),
                outline: Outline? = nil,
                viewer: ISO.`32000`.`2`.Viewer = .init()
            ) {
                self.paper = paper
                self.margins = margins
                self.header = header
                self.footer = footer
                self.title = title
                self.date = date
                self.text = text
                self.typography = typography
                self.indent = indent
                self.gap = gap
                self.table = table
                self.outline = outline
                self.viewer = viewer
            }
        }
    }

    extension PDF.HTML.Render.Configuration {

        public var content: ISO.`32000`.`2`.UserSpace.Rectangle {
            ISO.`32000`.`2`.UserSpace.Rectangle(
                x: .zero + ISO.`32000`.`2`.UserSpace.Width(_unchecked: margins.leading),
                y: .zero + ISO.`32000`.`2`.UserSpace.Height(_unchecked: margins.top),
                width: paper.width - ISO.`32000`.`2`.UserSpace.Width(_unchecked: margins.horizontal),
                height: paper.height - ISO.`32000`.`2`.UserSpace.Height(_unchecked: margins.vertical)
            )
        }

        func resolveLineHeight(for font: ISO.`32000`.`2`.Font, fontSize: ISO.`32000`.`2`.UserSpace.Size<1>) -> Double {
            switch text.leading {
            case .normal:

                let normalHeight = font.metrics.line.normal.value
                if font.metrics.leading == .zero {
                    let metricsLineHeight = font.metrics.line.height.value
                    let impliedLineGap = 1.2 - metricsLineHeight
                    return metricsLineHeight + max(0, impliedLineGap)
                }
                return normalHeight

            case .multiple(let factor):
                return factor

            case .lengthPercentage(let lp):

                switch lp {
                case .length(let length):

                    let points = ISO.`32000`.`2`.UserSpace.Size<1>(
                        length,
                        currentSize: fontSize,
                        baseFontSize: text.size
                    )
                    return (points.length / fontSize.length).value

                case .percentage(.literal(let percent)):
                    return percent / 100.0

                case .percentage(.calculation), .calculation:

                    return font.metrics.line.normal.value
                }

            case .global:

                return font.metrics.line.normal.value
            }
        }

        func headingSize(level: Int) -> ISO.`32000`.`2`.UserSpace.Size<1> {
            switch level {
            case 1: return text.size * 2.0
            case 2: return text.size * 1.5
            case 3: return text.size * 1.17
            case 4: return text.size * 1.0
            case 5: return text.size * 0.83
            case 6: return text.size * 0.67
            default: return text.size
            }
        }

        func headingMarginEm(for tag: String) -> Scale::Scale<1, Double> {
            switch tag {
            case "h1": return 0.67
            case "h2": return 0.83
            case "h3": return 1.0
            case "h4": return 1.33
            case "h5": return 1.67
            case "h6": return 2.33
            default: return 1.0
            }
        }
    }

    extension PDF.HTML.Render.Configuration: Swift.Equatable {}
    extension PDF.HTML.Render.Configuration: Swift.Hashable {}
#endif
