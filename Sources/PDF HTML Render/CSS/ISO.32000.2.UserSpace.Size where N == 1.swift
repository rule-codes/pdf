#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render
    import Space

    extension ISO.`32000`.`2`.UserSpace.Size where N == 1 {

        init(supported value: Double) {
            self.init(PDF.HTML.Render.CSS.supported(value))
        }

        func scaled(by factor: Double) -> Self {
            Self(supported: (self * Scale::Scale(PDF.HTML.Render.CSS.supported(factor))).length.underlying)
        }
    }

    extension ISO.`32000`.`2`.UserSpace.Size where N == 1 {

        init(
            _ absoluteSize: W3C.CSS.AbsoluteSize,
            baseFontSize: Self
        ) {
            switch absoluteSize {
            case .xxSmall:
                self = baseFontSize * 0.6

            case .xSmall:
                self = baseFontSize * 0.75

            case .small:
                self = baseFontSize * 0.89

            case .medium:
                self = baseFontSize

            case .large:
                self = baseFontSize * 1.2

            case .xLarge:
                self = baseFontSize * 1.5

            case .xxLarge:
                self = baseFontSize * 2.0

            case .xxxLarge:
                self = baseFontSize * 3.0
            }
        }
    }

    extension ISO.`32000`.`2`.UserSpace.Size where N == 1 {

        init(
            _ relativeSize: W3C.CSS.RelativeSize,
            currentSize: Self
        ) {
            switch relativeSize {
            case .smaller:
                self = currentSize / 1.2

            case .larger:
                self = currentSize.scaled(by: 1.2)
            }
        }
    }

    extension ISO.`32000`.`2`.UserSpace.Size where N == 1 {

        init(
            _ lengthPercentage: W3C.CSS.LengthPercentage,
            currentSize: Self,
            baseFontSize: Self
        ) {
            switch lengthPercentage {
            case .length(let length):
                self = Self(length, currentSize: currentSize, baseFontSize: baseFontSize)

            case .percentage(.literal(let percent)):

                self = currentSize.scaled(by: percent / 100.0)

            case .percentage(.calculation), .calculation:

                self = currentSize
            }
        }
    }

    extension ISO.`32000`.`2`.UserSpace.Size where N == 1 {

        init(
            _ length: W3C.CSS.Length,
            currentSize: Self,
            baseFontSize: Self
        ) {
            switch length {
            case .length(let value, let unit):
                switch unit {
                case .pt:
                    self = Self(supported: value)

                case .px:

                    self = Self(supported: value * 0.75)

                case .em:
                    self = currentSize.scaled(by: value)

                case .rem:
                    self = baseFontSize.scaled(by: value)

                case .in:
                    self = Self(supported: value * 72.0)

                case .cm:
                    self = Self(supported: value * 28.3465)

                case .mm:
                    self = Self(supported: value * 2.83465)

                case .pc:

                    self = Self(supported: value * 12.0)

                case .ex:

                    self = currentSize.scaled(by: value * 0.5)

                case .ch:

                    self = currentSize.scaled(by: value * 0.5)

                case .lh:

                    self = currentSize.scaled(by: value * 1.2)

                case .vw, .vh, .vmin, .vmax, .dvw, .dvh, .svw, .svh, .lvw, .lvh:

                    self = currentSize

                case .q:

                    self = Self(supported: value * 0.70866)

                case .cap:

                    self = currentSize.scaled(by: value * 0.7)

                case .ic:

                    self = currentSize.scaled(by: value)

                case .rlh:

                    self = baseFontSize.scaled(by: value * 1.2)
                }

            case .keyword:

                self = currentSize

            case .calculation:

                self = currentSize

            case .global:
                self = currentSize
            }
        }
    }
#endif
