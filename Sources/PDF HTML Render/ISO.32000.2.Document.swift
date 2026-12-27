#if HTML
    import HTML
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Interactive_features
    import PDF_Render

    extension ISO.`32000`.`2`.Document {

        public init<H: HTML::HTML.View>(
            info: ISO.`32000`.`2`.Document.Info? = nil,
            configuration: PDF.HTML.Render.Configuration = .init(),
            @HTML::HTML.Builder _ html: () -> H
        ) throws(PDF.Render.Text.Error) {
            let viewer: ISO.`32000`.`2`.Viewer? = configuration.viewer == .init() ? nil : configuration.viewer

            guard let outline = configuration.outline else {
                self.init(
                    info: info,
                    pages: try PDF.HTML.Render.pages(configuration: configuration, content: html),
                    viewer: viewer
                )
                return
            }

            let result = try PDF.HTML.Render.render(configuration: configuration, html: html)
            let items = ISO.`32000`.`2`.Outline.build(
                from: result.headings.map { heading in
                    (
                        level: heading.level,
                        title: heading.text,
                        pageIndex: max(heading.page, 1) - 1,
                        yPosition: configuration.paper.ury - (heading.y - .zero)
                    )
                },
                openToLevel: outline.expanded,
                color: outline.color,
                flags: outline.flags
            )
            self.init(
                info: info,
                pages: result.pages,
                outline: items.isEmpty ? nil : items,
                viewer: viewer
            )
        }
    }
#endif
