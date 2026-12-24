#if Render
    import IETF_RFC_3986
    import ISO_32000_2

    extension PDF.Render {

        public struct Link: Sendable, Equatable {

            public var pending: [PDF.Render.Reference] = []

            internal var url: IETF.RFC.`3986`.URI?
            public init() {}
        }
    }

    extension PDF.Render.Link: Swift.Hashable {}
#endif
