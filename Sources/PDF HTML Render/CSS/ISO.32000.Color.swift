#if HTML
    import ISO
    import ISO_32000
    import ISO_32000_8_Graphics

    extension ISO.`32000`.Color {

        init?(_ color: W3C.CSS.Color) {

            guard let srgb = sRGB(color) else { return nil }
            self.init(srgb)
        }
    }
#endif
