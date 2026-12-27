#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Graphics
    public import ISO_32000_2_Text

    extension ISO.`32000`.`2`.Content.Stream.Builder {

        public mutating func circle(_ circle: ISO.`32000`.`2`.UserSpace.Circle) {
            let start = circle.point(at: .zero)
            moveTo(x: start.x, y: start.y)

            for segment in circle.bezierCurves {
                var points = segment.controlPoints.dropFirst().makeIterator()
                if let first = points.next(), let second = points.next(), let end = points.next() {
                    curveTo(x1: first.x, y1: first.y, x2: second.x, y2: second.y, x3: end.x, y3: end.y)
                }
            }

            closePath()
        }
    }
#endif
