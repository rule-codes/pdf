#if Render
    extension PDF.Render.Text {

        public enum Error: Swift.Error, Equatable {

            case unencodable([Unicode.Scalar])
        }
    }

    extension PDF.Render.Text.Error: Swift.Hashable {}
#endif
