#if Render
    public import Geometry
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Text
    import Property

    extension PDF.Render {

        public enum Page {}

        public var page: Property<Page, Self> {
            get { Property(self) }
            _modify {
                var property = Property<Page, Self>(consume self)
                defer { self = property.base }
                yield &property
            }
        }
    }

    extension Property where Tag == PDF.Render.Page, Base == PDF.Render {

        public mutating func new() {
            if base.mode.measurement {
                base.mode.breaks += 1
                base.layout.box.lly = base.layout.initial.lly
                return
            }

            base.closeMarks()

            let currentStream = ISO.`32000`.`2`.Content.Stream(
                data: base.stream.data,
                fontsUsed: base.stream.fontsUsed,
                imagesUsed: base.stream.imagesUsed,
                glyphsUsed: base.stream.glyphsUsed
            )
            let page = ISO.`32000`.`2`.Page(
                mediaBox: base.paper,
                contentStream: currentStream,
                annotations: base.annotations
            )
            base.finished.append(page)

            base.stream = .init()
            base.annotations = []
            base.reopenMarks()

            base.layout.box.lly = base.layout.initial.lly
        }

        @discardableResult
        public mutating func ensure(height: ISO.`32000`.`2`.UserSpace.Height) -> Bool {
            if exceeds(adding: height) {
                new()
                return true
            }
            return false
        }

        public func exceeds(adding height: ISO.`32000`.`2`.UserSpace.Height) -> Bool {
            base.layout.box.lly + height > base.layout.maxY
        }

        public var isEmpty: Bool {
            base.stream.data.count == base.reopened
                && !base.text.blockOpen
                && base.inline.runs.isEmpty
        }
    }
#endif
