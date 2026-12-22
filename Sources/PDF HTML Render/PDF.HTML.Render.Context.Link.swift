#if HTML
    import IETF_RFC_3986
    extension PDF.HTML.Render.Context {

        struct Link: Sendable {

            var currentURL: IETF.RFC.`3986`.URI?

            var currentInternalId: String?

            var destinations: [String: PDF.HTML.Render.Destination] = [:]

            var pending: [Pending] = []

            init() {}
        }
    }
#endif
