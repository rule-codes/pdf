#if HTML
    import Product_Macro
    public import Calendar
    public import Calendar_Gregorian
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

        @Memberwise
        @frozen public struct Configuration {

            public var paper: ISO.`32000`.`2`.UserSpace.Rectangle = .a4

            public var margins: ISO.`32000`.`2`.UserSpace.Insets = .init(all: 36)

            public var header: Header = .init()

            public var footer: Footer = .init()

            public var title: String?

            public var date: Calendar.Gregorian.Date?

            public var text: Text = .init()

            public var typography: Typography = .init()

            public var indent: Indent = .init()

            public var gap: Scale::Scale<1, Double> = 0.5

            public var table: Table = .init()

            public var outline: Outline?

            public var viewer: ISO.`32000`.`2`.Viewer = .init()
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
