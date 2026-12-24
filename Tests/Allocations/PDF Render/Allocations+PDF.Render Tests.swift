import ISO
#if Render && (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import ISO_32000_2
    import ISO_32000_2_Interactive_features
    import ISO_32000_2_Document_interchange
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text
    import Layout
    import PDF
    import PDF_Render
    import Pair
    import Renderer
    import Renderer_Document
    import Testing

    extension Allocations {
        @Test
        func `refusing a short png`() {
            Self.record("ISO.`32000`.`2`.Image.init(png:compressionLevel:)", expected: 2) {
                do { Benchmark.consume(try ISO.`32000`.`2`.Image(png: [Byte(bitPattern: 1)])) } catch {}
            }
        }

        @Test
        func `PDF Render init makes its state and its graphics stack`() {
            let configuration = PDF.Render.Configuration()
            Self.record("PDF.Render.init(_:)", expected: 2) {
                Benchmark.consume(PDF.Render(configuration))
            }
        }

        @Test
        func `PDF Render marker of no list makes no allocation`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.marker()", expected: 0) {
                Benchmark.consume(render.marker())
            }
        }

        @Test
        func `PDF Render push list grows the list stack`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.push(list:)", expected: 1) {
                Benchmark.consume(render.push(list: .unordered))
            }
        }

        @Test
        func `PDF Render measure copies the state it restores`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.measure(_:)", expected: 1) {
                do {
                    Benchmark.consume(try render.measure({ _ in }))
                } catch {
                }
            }
        }

        @Test
        func `PDF Render text builds a run and keeps it`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.text(_:)", expected: 2) {
                do {
                    Benchmark.consume(try render.text("a"))
                } catch {
                }
            }
        }

        @Test
        func `PDF Render image writes its alternative text into the page`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.image(source:alt:)", expected: 17) {
                do {
                    Benchmark.consume(try render.image(source: "a", alt: "a"))
                } catch {
                }
            }
        }

        @Test
        func `PDF Render View render writes a divider into the content stream`() {
            var render = PDF.Render(PDF.Render.Configuration())
            let divider = PDF.Render.Divider()
            Self.record("PDF.Render.View.render(context:)", expected: 1) {
                do {
                    Benchmark.consume(try divider.render(context: &render))
                } catch {
                }
            }
        }

        @Test
        func `ISO 32000 Document init renders a divider into a document`() {
            let divider = PDF.Render.Divider()
            Self.record("ISO.`32000`.`2`.Document.init(configuration:_:)", expected: 7) {
                do {
                    Benchmark.consume(try ISO.`32000`.`2`.Document({ divider }))
                } catch {
                }
            }
        }

        @Test
        func `ISO 32000 Page init keeps its content stream in a list`() {
            let stream = ISO.`32000`.`2`.Content.Stream()
            Self.record("ISO.`32000`.`2`.Page.init(mediaBox:contentStream:annotations:)", expected: 1) {
                Benchmark.consume(ISO.`32000`.`2`.Page(mediaBox: .a4, contentStream: stream))
            }
        }

        @Test
        func `ISO 32000 TR keeps a cell for each element`() {
            let row = ISO.`32000`.`2`.TR()
            let cell = ISO.`32000`.`2`.Text("a")
            let data = [1, 2, 3]
            Self.record("ISO.`32000`.`2`.TR.callAsFunction(_:content:)", expected: 1) {
                Benchmark.consume(row(data) { _ in cell })
            }
        }

        @Test
        func `PDF Render init with a layout box makes its state and its graphics stack`() {
            Self.record("PDF.Render.init(layoutBox:paper:style:graphicsStack:)", expected: 2) {
                Benchmark.consume(PDF.Render(layoutBox: .a4, paper: .a4))
            }
        }

        @Test
        func `PDF Render init with an available size makes its state and its graphics stack`() {
            Self.record("PDF.Render.init(x:y:availableWidth:availableHeight:paper:font:size:color:leading:)", expected: 2) {
                Benchmark.consume(PDF.Render(availableWidth: .inch, availableHeight: .inch, paper: .a4))
            }
        }

        @Test
        func `PDF Render annotate keeps the annotation`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.annotate(rect:destination:)", expected: 1) {
                Benchmark.consume(render.annotate(rect: .a4, destination: .fit(page: 1)))
            }
        }

        @Test
        func `PDF Render annotate keeps the pending link`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.annotate(rect:anchor:)", expected: 1) {
                Benchmark.consume(render.annotate(rect: .a4, anchor: "a"))
            }
        }

        @Test
        func `PDF Render page new keeps the finished page`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("Property.new()", expected: 2) {
                Benchmark.consume(render.page.new())
            }
        }

        @Test
        func `PDF Render break page keeps the finished page`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("Property.page()", expected: 2) {
                Benchmark.consume(render.`break`.page())
            }
        }

        @Test
        func `PDF Render break thematic writes its line into the content stream`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("Property.thematic()", expected: 1) {
                Benchmark.consume(render.`break`.thematic())
            }
        }

        @Test
        func `PDF Render emit rectangle writes it into the content stream`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("Property.rectangle(_:fill:stroke:)", expected: 1) {
                Benchmark.consume(render.emit.rectangle(.a4, fill: .black, stroke: PDF.Render.Stroke(.black)))
            }
        }

        @Test
        func `PDF Render emit image writes it into the content stream`() {
            var render = PDF.Render(PDF.Render.Configuration())
            let image = ISO.`32000`.`2`.Image(
                pixelWidth: 1,
                pixelHeight: 1,
                colorSpace: .deviceGray,
                bitsPerComponent: 8,
                filter: .dctDecode,
                data: [Byte(bitPattern: 1)]
            )
            Self.record("Property.image(_:in:)", expected: 1) {
                Benchmark.consume(render.emit.image(image, in: .a4))
            }
        }

        @Test
        func `Pair render writes a rectangle and its text into the content stream`() {
            var render = PDF.Render(PDF.Render.Configuration())
            let box = PDF.Render.Rectangle(width: .inch, height: .inch, fill: .black)
            let pair = Pair(box, ISO.`32000`.`2`.Text("a"))
            Self.record("Pair.render(padding:verticalAlignment:context:)", expected: 2) {
                do {
                    Benchmark.consume(try pair.render(context: &render))
                } catch {
                }
            }
        }
    }
#endif
