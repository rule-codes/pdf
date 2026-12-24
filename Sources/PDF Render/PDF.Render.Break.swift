#if Render
    import ISO
    import ISO_32000_2
    import ISO_32000_2_Graphics
    public import Property

    extension PDF.Render {

        public enum Break {}

        public var `break`: Property<Break, Self> {
            get { Property(self) }
            _modify {
                var property = Property<Break, Self>(consume self)
                defer { self = property.base }
                yield &property
            }
        }
    }

    extension Property where Tag == PDF.Render.Break, Base == PDF.Render {

        public mutating func line() {
            base.flush.inline()
            base.advance.line()
        }

        public mutating func thematic() {
            base.flush.inline()
            base.advance(ISO.`32000`.`2`.UserSpace.Height(6))
            let from = ISO.`32000`.`2`.UserSpace.Coordinate(x: base.layout.box.llx, y: base.layout.box.lly)
            let to = ISO.`32000`.`2`.UserSpace.Coordinate(
                x: base.layout.box.llx + base.layout.box.width,
                y: base.layout.box.lly
            )
            base.emit.line(from: from, to: to, color: .gray(0.7), width: ISO.`32000`.`2`.UserSpace.Width(0.5))
            base.advance(ISO.`32000`.`2`.UserSpace.Height(6))
        }

        public mutating func page() {
            base.flush.inline()
            base.flush.text()
            base.page.new()
        }
    }
#endif
