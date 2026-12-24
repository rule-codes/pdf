#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Document_interchange
    public import ISO_32000_2_Terms_and_definitions
    public import Layout

    extension ISO.`32000`.`2`.TR {

        public func callAsFunction<Content: PDF.Render.View>(
            @Renderer.Document.Builder _ content: () -> Content
        ) -> PDF.Render.Element<Self, Layout<Double, ISO.`32000`.`2`.Space>.Stack<Content>> {
            PDF.Render.Element(tag: self) {
                Layout<Double, ISO.`32000`.`2`.Space>.Stack(.horizontal, content)
            }
        }

        @inlinable
        public func callAsFunction<Data: RandomAccessCollection, Content: PDF.Render.View>(
            _ data: Data,
            @Renderer.Document.Builder content: (Data.Element) -> Content
        ) -> PDF.Render.Element<Self, Layout<Double, ISO.`32000`.`2`.Space>.Stack<[Content]>> {
            PDF.Render.Element(tag: self) {
                Layout<Double, ISO.`32000`.`2`.Space>.Stack(.horizontal) {
                    data.map(content)
                }
            }
        }
    }
#endif
