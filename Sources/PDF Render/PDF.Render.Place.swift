#if Render
    import ASCII
    import Byte
    package import Geometry
    package import ISO
    package import ISO_32000_2
    import ISO_32000_2_Interactive_features
    package import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    import ISO_32000_2_Text

    extension PDF.Render {

        package struct Place {
            let page: Int
            let offset: [Byte].Index
        }

        package mutating func place() -> Place {
            flush.text()
            return Place(page: finished.count, offset: stream.data.endIndex)
        }

        package mutating func underlay(
            _ bands: [Band],
            at place: Place,
            top: ISO.`32000`.`2`.UserSpace.Y,
            bottom: ISO.`32000`.`2`.UserSpace.Y
        ) {
            guard !mode.measurement, !bands.isEmpty else { return }
            flush.text()
            for page in place.page...finished.count {
                let fills = fills(
                    bands,
                    top: page == place.page ? top : layout.initial.lly,
                    bottom: page == finished.count ? bottom : layout.maxY
                )
                if page == finished.count {
                    insert(fills, at: page == place.page ? place.offset : 0)
                } else {
                    finished[page].contents.insert(.init(data: fills), at: 0)
                }
            }
        }

        private func fills(
            _ bands: [Band],
            top: ISO.`32000`.`2`.UserSpace.Y,
            bottom: ISO.`32000`.`2`.UserSpace.Y
        ) -> [Byte] {
            var builder = ISO.`32000`.`2`.Content.Stream.Builder()
            builder.saveGraphicsState()
            let filled = max(height(bottom - top), .zero)
            let y = self.top - (top + filled - ISO.`32000`.`2`.UserSpace.Y.zero)
            for band in bands {
                switch band.color {
                case .gray(let gray):
                    builder.setFillColorGray(gray)

                case .rgb(let r, let g, let b):
                    builder.setFillColorRGB(r: r, g: g, b: b)

                case .cmyk(let c, let m, let y, let k):
                    builder.setFillColorCMYK(c: c, m: m, y: y, k: k)
                }
                builder.rectangle(x: band.x, y: y, width: band.width, height: filled)
                builder.fill()
            }
            builder.restoreGraphicsState()
            return builder.data
        }

        private mutating func insert(_ operators: [Byte], at offset: [Byte].Index) {
            var bytes = operators
            if offset > 0 {
                bytes.insert(.ascii.lf, at: 0)
            } else if let first = stream.data.first, first != .ascii.lf {
                bytes.append(.ascii.lf)
            }
            stream.data.insert(contentsOf: bytes, at: offset)
            for index in marks.indices where marks[index].start >= offset {
                marks[index].start += bytes.count
                marks[index].opened += bytes.count
            }
            if reopened >= offset {
                reopened += bytes.count
            }
        }
    }
#endif
