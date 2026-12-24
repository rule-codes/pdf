#if HTML
    import Geometry
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import PDF_Render

    internal func pdfBorderWidth(
        from borderWidth: W3C.CSS.BorderWidth,
        currentSize: ISO.`32000`.`2`.UserSpace.Size<1>,
        baseFontSize: ISO.`32000`.`2`.UserSpace.Size<1>
    ) -> ISO.`32000`.`2`.UserSpace.Size<1>? {
        switch borderWidth {
        case .values(let values):
            return pdfBorderWidth(
                fromKeyword: values.top,
                currentSize: currentSize,
                baseFontSize: baseFontSize
            )

        case .global:
            return nil
        }
    }

    internal func pdfBorderWidth(
        fromKeyword keyword: W3C.CSS.BorderWidth.Width,
        currentSize: ISO.`32000`.`2`.UserSpace.Size<1>,
        baseFontSize: ISO.`32000`.`2`.UserSpace.Size<1>
    ) -> ISO.`32000`.`2`.UserSpace.Size<1>? {
        switch keyword {
        case .thin: return .init(0.75)
        case .medium: return .init(2.25)
        case .thick: return .init(3.75)

        case .length(let length):
            return ISO.`32000`.`2`.UserSpace.Size<1>(
                length,
                currentSize: currentSize,
                baseFontSize: baseFontSize
            )
        }
    }
#endif
