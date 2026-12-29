#if HTML
    import Cardinal
    import Geometry
    import HTML
    import ISO
    import ISO_32000_2_Terms_and_definitions
    import Layout
    import Ownership
    import PDF_Render
    import Renderer
    import Renderer_Document

    extension Renderer.Document.Context {

        static func pdfHTML(state: Ownership.Mutable<PDF.HTML.Render.Context>) -> Self {

            func record(_ command: PDF.HTML.Render.Context.Command) {
                state.value.speculativeActions?.append(command)
            }

            func speculate() {
                guard state.value.speculativeSnapshot == nil else { return }
                state.value.speculativeSnapshot = state.value
                state.value.speculativeActions = []
            }

            func openElements() -> Cardinal {
                Cardinal(UInt(state.value.elementStack.count))
            }

            func resolveSpeculative(minimumRequired: ISO.`32000`.`2`.UserSpace.Height) {
                guard state.value.keptDepth == nil,
                    let snapshot = state.value.speculativeSnapshot,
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

                PDF.HTML.Render.Context.replay(actions, context: &state.value)
            }

            func resolveKept(isHeading: Bool) {
                state.value.keptDepth = nil
                guard let snapshot = state.value.speculativeSnapshot,
                    let actions = state.value.speculativeActions
                else { return }

                if state.value.pdf.finished.count > snapshot.pdf.finished.count && !snapshot.pdf.page.isEmpty {
                    var moved = snapshot
                    moved.pdf.flush.inline()
                    moved.pdf.page.new()
                    let pageCount = moved.pdf.finished.count
                    PDF.HTML.Render.Context.replay(actions, context: &moved)

                    if moved.pdf.finished.count == pageCount {
                        state.value = moved
                        return
                    }
                }

                if !isHeading && !state.value.avoidsPageBreakAfter {
                    state.value.speculativeSnapshot = nil
                    state.value.speculativeActions = nil
                }
            }

            state.value.pdf.mode.collapsesLineBreaks = true

            return .init(
                text: {
                    record(.text($0))
                    state.value.text($0)
                },
                break: Renderer.Document.Break(
                    line: {
                        record(.lineBreak)
                        state.value.lineBreak()
                    },
                    thematic: {
                        record(.thematicBreak)
                        state.value.thematicBreak()
                    },
                    page: {
                        record(.pageBreak)
                        state.value.pageBreak()
                    }
                ),
                image: {
                    record(.image(source: $0, alt: $1))
                    state.value.image(source: $0, alt: $1)
                },
                push: Renderer.Document.Push(
                    block: {
                        record(.pushBlock(role: $0, style: $1))
                        PDF.HTML.Render.Context._pushBlock(&state.value, role: $0, style: $1)
                    },
                    inline: {
                        record(.pushInline(role: $0, style: $1))
                        PDF.HTML.Render.Context._pushInline(&state.value, role: $0, style: $1)
                    },
                    list: {
                        record(.pushList(kind: $0, start: $1))
                        PDF.HTML.Render.Context._pushList(&state.value, kind: $0, start: $1)
                    },
                    item: {
                        record(.pushItem)
                        PDF.HTML.Render.Context._pushItem(&state.value)
                    },
                    link: {
                        record(.pushLink(destination: $0))
                        PDF.HTML.Render.Context._pushLink(&state.value, destination: $0)
                    },
                    attributes: {
                        record(.pushAttributes)
                        PDF.HTML.Render.Context._pushAttributes(&state.value)
                    },
                    element: { tagName, isBlock, isVoid, isPreElement in
                        if isBlock {
                            let isHeading = HTML.Tag.Element<Never>.headingLevel(for: tagName) != nil

                            if state.value.keptDepth == nil && state.value.table == nil
                                && state.value.avoidsPageBreakInside
                            {
                                state.value.pdf.flush.inline()
                                speculate()
                                state.value.keptDepth = openElements()
                            } else if isHeading {
                                speculate()
                            } else if state.value.speculativeSnapshot != nil && !state.value.avoidsPageBreakAfter {
                                let lineHeight = state.value.pdf.style.line.height
                                let marginTop = ISO.`32000`.`2`.UserSpace.Size<1>(
                                    HTML.Tag.Element<Never>.blockMargins(
                                        for: tagName,
                                        configuration: state.value.configuration
                                    )?.top ?? .length(.em(0)),
                                    currentSize: state.value.pdf.style.size,
                                    baseFontSize: state.value.configuration.text.size
                                ).height

                                let minimumFollowingContent = marginTop + lineHeight * 3
                                resolveSpeculative(minimumRequired: minimumFollowingContent)
                            }
                        }

                        record(
                            .pushElement(
                                tagName: tagName,
                                isBlock: isBlock,
                                isVoid: isVoid,
                                isPreElement: isPreElement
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
                        record(.pushStyle)
                        PDF.HTML.Render.Context._pushStyle(&state.value)
                    }
                ),
                pop: Renderer.Document.Pop(
                    block: {
                        record(.popBlock)
                        PDF.HTML.Render.Context._popBlock(&state.value)
                    },
                    inline: {
                        record(.popInline)
                        PDF.HTML.Render.Context._popInline(&state.value)
                    },
                    list: {
                        record(.popList)
                        PDF.HTML.Render.Context._popList(&state.value)
                    },
                    item: {
                        record(.popItem)
                        PDF.HTML.Render.Context._popItem(&state.value)
                    },
                    link: {
                        record(.popLink)
                        PDF.HTML.Render.Context._popLink(&state.value)
                    },
                    attributes: {
                        record(.popAttributes)
                        PDF.HTML.Render.Context._popAttributes(&state.value)
                    },
                    element: {
                        record(.popElement(isBlock: $0))
                        let tagName = state.value.elementStack.last?.tagName
                        PDF.HTML.Render.Context._popElement(&state.value, isBlock: $0)
                        if $0, state.value.keptDepth == openElements() {
                            resolveKept(
                                isHeading: tagName.flatMap { HTML.Tag.Element<Never>.headingLevel(for: $0) } != nil
                            )
                        }
                    },
                    style: {
                        record(.popStyle)
                        PDF.HTML.Render.Context._popStyle(&state.value)
                    }
                ),
                setAttribute: {
                    record(.setAttribute(name: $0, value: $1))
                    state.value.set(attribute: $0, $1)
                },
                applyInlineStyle: {
                    record(.inlineStyle($0))
                    let handled = state.value.apply(inlineStyle: $0)

                    if state.value.avoidPageBreakAfter {
                        speculate()
                    }
                    return handled
                },
                speculative: Renderer.Document.Speculative(
                    begin: {
                        speculate()
                    },
                    check: { minimumRequired in
                        resolveSpeculative(
                            minimumRequired: ISO.`32000`.`2`.UserSpace.Height.quantized(Double(minimumRequired))
                        )
                    }
                )
            )
        }
    }
#endif
