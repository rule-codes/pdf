#if Render
    extension PDF.Render {

        public enum List: Sendable {
            case unordered
            case ordered(startNumber: Int)
        }
    }

    extension PDF.Render.List: Swift.Equatable {}
    extension PDF.Render.List: Swift.Hashable {}
#endif
