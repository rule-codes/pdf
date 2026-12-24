import ISO
#if HTML && (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import PDF_HTML_Render
    import Testing

    extension Allocations {
        @Test
        func `PDF.HTML.Render.Configuration.Script.init(scale:offset:)`() {
            Self.record("PDF.HTML.Render.Configuration.Script.init(scale:offset:)", expected: 0) {
                Benchmark.consume(PDF.HTML.Render.Configuration.Script(scale: 0.58, offset: 0.33))
            }
        }

        // CEILING: a page of laid-out text, its fonts, content stream and page objects.
        @Test
        func `PDF.HTML.Render.render(configuration:html:)`() {
            Self.record("PDF.HTML.Render.render(configuration:html:)", expected: 57) {
                do {
                    Benchmark.consume(
                        try PDF.HTML.Render.render {
                            WHATWG.HTML.Paragraph.Element { "Hello" }
                        }
                    )
                } catch {}
            }
        }

        // CEILING: as render, once for the content and once for each page's header and footer.
        @Test
        func `PDF.HTML.Render.pages(configuration:content:header:footer:)`() {
            Self.record("PDF.HTML.Render.pages(configuration:content:header:footer:)", expected: 71) {
                do {
                    Benchmark.consume(
                        try PDF.HTML.Render.pages {
                            WHATWG.HTML.Paragraph.Element { "Hello" }
                        }
                    )
                } catch {}
            }
        }

        // CEILING: as pages, and the document that holds them.
        @Test
        func `ISO.32000.Document.init(info:configuration:_:)`() {
            Self.record("ISO.`32000`.`2`.Document.init(info:configuration:_:)", expected: 73) {
                do {
                    Benchmark.consume(
                        try ISO.`32000`.`2`.Document {
                            WHATWG.HTML.Paragraph.Element { "Hello" }
                        }
                    )
                } catch {}
            }
        }
    }
#endif
