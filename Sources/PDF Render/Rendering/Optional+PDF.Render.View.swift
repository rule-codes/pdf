#if Render
    extension Optional: PDF.Render.View where Wrapped: PDF.Render.View {
        public typealias Content = Never

        public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
            if let wrapped = view {
                try Wrapped._render(wrapped, context: &context)
            }
        }
    }
#endif
