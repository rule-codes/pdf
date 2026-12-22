#if Render
    public import ISO
    public import ISO_32000
    public import ISO_32000_14_Document_interchange
    public import ISO_32000_3_Terms_and_definitions
    public import ISO_32000_8_Graphics
    import Layout

    extension ISO.`32000`.TD {

        public func callAsFunction<Content: PDF.Render.View>(
            width: ISO.`32000`.UserSpace.Width,
            height: ISO.`32000`.UserSpace.Height,
            fill: ISO.`32000`.Color? = nil,
            stroke: PDF.Render.Stroke? = nil,
            @Renderer.Document.Builder _ content: () -> Content
        ) -> some PDF.Render.View {
            PDF.Render.Element(tag: self) {
                Pair(
                    PDF.Render.Rectangle(width: width, height: height, fill: fill, stroke: stroke),
                    content()
                )
            }
        }
    }
#endif
