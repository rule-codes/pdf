#if HTML
    import Geometry
    import WHATWG_HTML_Render
    import ISO
    import ISO_32000_3_Terms_and_definitions
    import Layout
    import Ownership
    import PDF_Render
    import Renderer
    import Renderer_Document

    extension Renderer.Document.Context {

        static func pdfHTML(state: Ownership.Mutable<PDF.HTML.Render.Context>) -> Self {

            func record(_ action: Renderer.Document.Action) {
                state.value.speculativeActions?.append(action)
            }

            func resolveSpeculative(minimumRequired: ISO.`32000`.UserSpace.Height) {
                guard let snapshot = state.value.speculativeSnapshot,
                    let actions = state.value.speculativeActions
                else { return }

                state.value.speculativeSnapshot = nil
                state.value.speculativeActions = nil

                if !state.value.pdf.page.exceeds(adding: minimumRequired) {
                    state.value.avoidPageBreakAfter = false
                    return
                }

                state.value = snapshot
                state.value.speculativeSnapshot = nil
                state.value.speculativeActions = nil
                state.value.avoidPageBreakAfter = false

                state.value.pdf.flush.inline()
                state.value.pdf.page.new()

                for action in actions {
                    state.value.interpret(action)
                }
            }

            return .init(
                text: {
                    record(.text($0))
                    state.value.text($0)
                },
                break: Renderer.Document.Break(
                    line: {
                        record(.break(.line))
                        state.value.lineBreak()
                    },
                    thematic: {
                        record(.break(.thematic))
                        state.value.thematicBreak()
                    },
                    page: {
                        record(.break(.page))
                        state.value.pageBreak()
                    }
                ),
                image: {
                    record(.image(source: $0, alt: $1))
                    state.value.image(source: $0, alt: $1)
                },
                push: Renderer.Document.Push(
                    block: {
                        record(.push(.block(role: $0, style: $1)))
                        PDF.HTML.Render.Context._pushBlock(&state.value, role: $0, style: $1)
                    },
                    inline: {
                        record(.push(.inline(role: $0, style: $1)))
                        PDF.HTML.Render.Context._pushInline(&state.value, role: $0, style: $1)
                    },
                    list: {
                        record(.push(.list(kind: $0, start: $1)))
                        PDF.HTML.Render.Context._pushList(&state.value, kind: $0, start: $1)
                    },
                    item: {
                        record(.push(.item))
                        PDF.HTML.Render.Context._pushItem(&state.value)
                    },
                    link: {
                        record(.push(.link(destination: $0)))
                        PDF.HTML.Render.Context._pushLink(&state.value, destination: $0)
                    },
                    attributes: {
                        record(.push(.attributes))
                        PDF.HTML.Render.Context._pushAttributes(&state.value)
                    },
                    element: { tagName, isBlock, isVoid, isPreElement in
                        if isBlock {
                            let isHeading = WHATWG.HTML.Tag.Element<Never>.headingLevel(for: tagName) != nil

                            if !isHeading && state.value.speculativeSnapshot != nil {
                                let lineHeight = state.value.pdf.style.line.height
                                let marginTop = ISO.`32000`.UserSpace.Size<1>(
                                    WHATWG.HTML.Tag.Element<Never>.blockMargins(
                                        for: tagName,
                                        configuration: state.value.configuration
                                    )?.top ?? .length(.em(0)),
                                    currentSize: state.value.pdf.style.size,
                                    baseFontSize: state.value.configuration.text.size
                                ).height

                                let minimumFollowingContent = marginTop + lineHeight * 3
                                resolveSpeculative(minimumRequired: minimumFollowingContent)
                            }

                            if isHeading && state.value.speculativeSnapshot == nil {
                                state.value.speculativeSnapshot = state.value
                                state.value.speculativeActions = []
                            }
                        }

                        record(
                            .push(
                                .element(
                                    tagName: tagName,
                                    isBlock: isBlock,
                                    isVoid: isVoid,
                                    isPreElement: isPreElement
                                )
                            )
                        )
                        PDF.HTML.Render.Context._pushElement(
                            &state.value,
                            tagName: tagName,
                            isBlock: isBlock,
                            isVoid: isVoid,
                            isPreElement: isPreElement
                        )
                    },
                    style: {
                        record(.push(.style))
                        PDF.HTML.Render.Context._pushStyle(&state.value)
                    }
                ),
                pop: Renderer.Document.Pop(
                    block: {
                        record(.pop(.block))
                        PDF.HTML.Render.Context._popBlock(&state.value)
                    },
                    inline: {
                        record(.pop(.inline))
                        PDF.HTML.Render.Context._popInline(&state.value)
                    },
                    list: {
                        record(.pop(.list))
                        PDF.HTML.Render.Context._popList(&state.value)
                    },
                    item: {
                        record(.pop(.item))
                        PDF.HTML.Render.Context._popItem(&state.value)
                    },
                    link: {
                        record(.pop(.link))
                        PDF.HTML.Render.Context._popLink(&state.value)
                    },
                    attributes: {
                        record(.pop(.attributes))
                        PDF.HTML.Render.Context._popAttributes(&state.value)
                    },
                    element: {
                        record(.pop(.element(isBlock: $0)))
                        PDF.HTML.Render.Context._popElement(&state.value, isBlock: $0)
                    },
                    style: {
                        record(.pop(.style))
                        PDF.HTML.Render.Context._popStyle(&state.value)
                    }
                ),
                setAttribute: {
                    record(.attribute(set: $0, value: $1))
                    state.value.set(attribute: $0, $1)
                },
                addClass: {
                    record(.class(add: $0))
                    state.value.add(class: $0)
                },
                writeRaw: {
                    record(.raw($0))
                    state.value.write(raw: $0)
                },
                registerStyle: {
                    record(.style(register: $0, atRule: $1, selector: $2, pseudo: $3))
                    return state.value.register(style: $0, atRule: $1, selector: $2, pseudo: $3)
                },
                applyInlineStyle: {
                    let handled = state.value.apply(inlineStyle: $0)

                    if state.value.avoidPageBreakAfter && state.value.speculativeSnapshot == nil {
                        state.value.speculativeSnapshot = state.value
                        state.value.speculativeActions = []
                    }
                    return handled
                },
                speculative: Renderer.Document.Speculative(
                    begin: {
                        guard state.value.speculativeSnapshot == nil else { return }
                        state.value.speculativeSnapshot = state.value
                        state.value.speculativeActions = []
                    },
                    check: { minimumRequired in
                        resolveSpeculative(
                            minimumRequired: ISO.`32000`.UserSpace.Height.quantized(Double(minimumRequired))
                        )
                    }
                )
            )
        }
    }
#endif
