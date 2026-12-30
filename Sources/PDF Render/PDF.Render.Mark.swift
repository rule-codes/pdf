#if Render
    import ASCII
    import Byte
    public import ISO
    public import ISO_32000_2
    import ISO_32000_2_Syntax
    import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Text

    extension PDF.Render {

        public struct Mark: Sendable {
            let tag: ISO.`32000`.`2`.COS.Name
            var properties: ISO.`32000`.`2`.COS.Dictionary?
            var start: [Byte].Index
            var opened: [Byte].Index
            var continued = false
        }

        internal mutating func beginMarked(
            _ tag: ISO.`32000`.`2`.COS.Name,
            properties: ISO.`32000`.`2`.COS.Dictionary? = nil
        ) {
            flush.text()
            let start = stream.data.endIndex
            open(tag, properties: properties)
            marks.append(Mark(tag: tag, properties: properties, start: start, opened: stream.data.endIndex))
        }

        internal mutating func endMarked() {
            flush.text()
            guard let mark = marks.popLast() else { return }

            if mark.continued, stream.data.endIndex == mark.opened {
                stream.data.removeSubrange(mark.start...)
                reopened = min(reopened, stream.data.endIndex)
            } else {
                stream.endMarkedContent()
            }
        }

        internal mutating func splitActualText(
            before: @autoclosure () -> String,
            after: @autoclosure () -> String
        ) -> Bool {
            flush.text()
            guard let index = marks.indices.last, stream.data.endIndex > marks[index].opened else { return false }

            var replacement = ISO.`32000`.`2`.Content.Stream.Builder()
            replacement.beginActualTextSpan(before())
            var bytes = replacement.data
            if marks[index].start > 0 {
                bytes.insert(.ascii.lf, at: 0)
            }
            stream.data.replaceSubrange(marks[index].start..<marks[index].opened, with: bytes)
            marks[index].properties = [.actualText: .string(after())]
            return true
        }

        internal mutating func closeMarks() {
            flush.text()
            for index in marks.indices.reversed() {
                if stream.data.endIndex == marks[index].opened {
                    stream.data.removeSubrange(marks[index].start...)
                } else {
                    stream.endMarkedContent()
                    marks[index].continued = true
                }
            }
        }

        internal mutating func reopenMarks() {
            for index in marks.indices {
                marks[index].start = stream.data.endIndex
                open(marks[index].tag, properties: marks[index].properties)
                marks[index].opened = stream.data.endIndex
            }
            reopened = stream.data.endIndex
        }

        private mutating func open(
            _ tag: ISO.`32000`.`2`.COS.Name,
            properties: ISO.`32000`.`2`.COS.Dictionary?
        ) {
            if let properties, !properties.isEmpty {
                stream.beginMarkedContent(tag: tag, properties: properties)
            } else {
                stream.beginMarkedContent(tag: tag)
            }
        }
    }

    extension PDF.Render.Mark: Equatable {}

    extension PDF.Render.Mark: Hashable {}
#endif
