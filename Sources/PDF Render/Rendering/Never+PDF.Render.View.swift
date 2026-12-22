#if Render
    extension Never: PDF.Render.View {
        public typealias Content = Never

        public var body: Never { Self.unrendered }
    }
#endif
