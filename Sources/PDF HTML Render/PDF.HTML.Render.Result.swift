#if HTML
    public import ISO
    public import ISO_32000
    public import ISO_32000_12_Interactive_features
    import PDF_Render

    extension PDF.HTML.Render {

        @frozen public struct Result {

            public let pages: [ISO.`32000`.Page]

            public let headings: [PDF.HTML.Render.Heading]

            public let destinations: [String: PDF.HTML.Render.Destination]
        }
    }

    extension PDF.HTML.Render.Result: Swift.Equatable {}
    extension PDF.HTML.Render.Result: Swift.Hashable {}
#endif
