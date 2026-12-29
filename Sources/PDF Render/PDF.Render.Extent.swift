#if Render
    package import Geometry
    package import ISO
    package import ISO_32000_2
    package import ISO_32000_2_Terms_and_definitions

    extension PDF.Render {

        package struct Extent: Sendable, Hashable {
            package let origin: ISO.`32000`.`2`.UserSpace.X
            package let end: ISO.`32000`.`2`.UserSpace.X

            package private(set) var line: Double = 0

            package private(set) var word: Double = 0

            package init(origin: ISO.`32000`.`2`.UserSpace.X, end: ISO.`32000`.`2`.UserSpace.X) {
                self.origin = origin
                self.end = end
            }
        }
    }

    extension PDF.Render.Extent {

        package mutating func include(
            line: Double,
            word: Double,
            from llx: ISO.`32000`.`2`.UserSpace.X,
            to urx: ISO.`32000`.`2`.UserSpace.X
        ) {
            let indent = (llx - origin).underlying + (end - urx).underlying
            self.line = max(self.line, line + indent)
            self.word = max(self.word, word + indent)
        }
    }
#endif
