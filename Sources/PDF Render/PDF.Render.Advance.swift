#if Render
    public import Geometry
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions
    import Layout
    import Property

    extension PDF.Render {

        public enum Advance {}

        public var advance: Property<Advance, Self> {
            get { Property(self) }
            _modify {
                var property = Property<Advance, Self>(consume self)
                defer { self = property.base }
                yield &property
            }
        }
    }

    extension Property where Tag == PDF.Render.Advance, Base == PDF.Render {

        public mutating func callAsFunction(_ amount: ISO.`32000`.UserSpace.Height) {
            base.layout.box.lly += amount
        }

        public mutating func line() {
            base.layout.box.lly += base.style.line.height
        }

        public mutating func x(_ amount: ISO.`32000`.UserSpace.Width) {
            base.layout.box.llx += amount
        }
    }
#endif
