#if Render
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text
    import Layout
    import Space
    import Testing

    import PDF_Render_Test_Support
    @testable import PDF_Render

    @Suite
    struct `PDF.View Tests` {

        @Test
        func `Custom view delegates to body`() throws {
            struct TwoLines: PDF.Render.View {
                var body: some PDF.Render.View {
                    Layout<Double, ISO.`32000`.`2`.Space>.Stack {
                        ISO.`32000`.`2`.Text("Line 1")
                        ISO.`32000`.`2`.Text("Line 2")
                    }
                }
            }

            var context = PDF.Render(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                paper: .letter
            )

            let view = TwoLines()
            try TwoLines._render(view, context: &context)

            #expect(!context.stream.data.isEmpty)
        }

        @Test
        func `a text keeps the law of a view`() {
            #expect(PDF.Render.Laws.renders(ISO.`32000`.`2`.Text("Hello, World!")))
        }

        @Test
        func `Views emit to context content stream`() throws {
            var context = PDF.Render(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                paper: .letter
            )

            let view = ISO.`32000`.`2`.Text("Hello, World!")
            try ISO.`32000`.`2`.Text._render(view, context: &context)

            #expect(!context.stream.data.isEmpty)
        }
    }

    @Suite
    struct `PDF.Builder Tests` {

        @Test
        func `Builds single view`() throws {
            var context = PDF.Render(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                paper: .letter
            )

            let stack = Layout<Double, ISO.`32000`.`2`.Space>.Stack {
                ISO.`32000`.`2`.Text("Single")
            }

            try Layout<Double, ISO.`32000`.`2`.Space>.Stack._render(stack, context: &context)

            #expect(!context.stream.data.isEmpty)
        }

        @Test
        func `Builds multiple views`() throws {
            var context = PDF.Render(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                paper: .letter
            )

            let stack = Layout<Double, ISO.`32000`.`2`.Space>.Stack {
                ISO.`32000`.`2`.Text("One")
                ISO.`32000`.`2`.Text("Two")
                ISO.`32000`.`2`.Text("Three")
            }

            try Layout<Double, ISO.`32000`.`2`.Space>.Stack._render(stack, context: &context)

            #expect(context.layout.box.lly > 72)
            #expect(!context.stream.data.isEmpty)
        }

        @Test
        func `Handles optional views`() throws {
            var context = PDF.Render(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                paper: .letter
            )

            let includeOptional = true

            let stack = Layout<Double, ISO.`32000`.`2`.Space>.Stack {
                ISO.`32000`.`2`.Text("Always")
                if includeOptional {
                    ISO.`32000`.`2`.Text("Sometimes")
                }
            }

            try Layout<Double, ISO.`32000`.`2`.Space>.Stack._render(stack, context: &context)

            #expect(!context.stream.data.isEmpty)
        }

        @Test
        func `Handles missing optional views`() throws {
            var context = PDF.Render(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                paper: .letter
            )

            let includeOptional = false

            let stack = Layout<Double, ISO.`32000`.`2`.Space>.Stack {
                ISO.`32000`.`2`.Text("Always")
                if includeOptional {
                    ISO.`32000`.`2`.Text("Sometimes")
                }
            }

            try Layout<Double, ISO.`32000`.`2`.Space>.Stack._render(stack, context: &context)

            #expect(!context.stream.data.isEmpty)
        }

        @Test
        func `Handles if-else`() throws {
            var context = PDF.Render(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                paper: .letter
            )

            let useFirst = true

            let stack1 = Layout<Double, ISO.`32000`.`2`.Space>.Stack {
                if useFirst {
                    ISO.`32000`.`2`.Text("First")
                } else {
                    ISO.`32000`.`2`.Text("Second")
                }
            }

            try Layout<Double, ISO.`32000`.`2`.Space>.Stack._render(stack1, context: &context)

            #expect(!context.stream.data.isEmpty)
        }

        @Test
        func `Handles for loops`() throws {
            var context = PDF.Render(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                paper: .letter
            )

            let items = ["A", "B", "C", "D", "E"]

            let stack = Layout<Double, ISO.`32000`.`2`.Space>.Stack {
                for item in items {
                    ISO.`32000`.`2`.Text(item)
                }
            }

            try Layout<Double, ISO.`32000`.`2`.Space>.Stack._render(stack, context: &context)

            #expect(!context.stream.data.isEmpty)
        }
    }
#endif
