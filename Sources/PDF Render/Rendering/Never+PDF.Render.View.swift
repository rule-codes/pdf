#if Render
    extension Never: PDF.Render.View {
        public typealias Content = Never
    }
#endif
