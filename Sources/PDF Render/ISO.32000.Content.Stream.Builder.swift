#if Render
    public import ISO
    public import ISO_32000
    public import ISO_32000_3_Terms_and_definitions
    import ISO_32000_8_Graphics
    public import ISO_32000_9_Text

    extension ISO.`32000`.Content.Stream.Builder {

        public mutating func circle(_ circle: ISO.`32000`.UserSpace.Circle) {
            let start = circle.point(at: .zero)
            moveTo(x: start.x, y: start.y)

            for segment in circle.bezierCurves {
                curveTo(
                    x1: segment.controlPoints[1].x,
                    y1: segment.controlPoints[1].y,
                    x2: segment.controlPoints[2].x,
                    y2: segment.controlPoints[2].y,
                    x3: segment.end.x,
                    y3: segment.end.y
                )
            }

            closePath()
        }
    }
#endif
