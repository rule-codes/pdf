#if Render
    public import ISO
    public import ISO_32000
    public import ISO_32000_12_Interactive_features
    public import ISO_32000_3_Terms_and_definitions
    import ISO_32000_7_Syntax
    import ISO_32000_8_Graphics
    public import ISO_32000_9_Text

    extension ISO.`32000`.Page {

        public init(
            mediaBox: ISO.`32000`.UserSpace.Rectangle,
            contentStream: ISO.`32000`.Content.Stream,
            annotations: [ISO.`32000`.Annotation] = []
        ) {
            var fontResources: [ISO.`32000`.COS.Name: ISO.`32000`.Font] = [:]
            for font in contentStream.fontsUsed {
                fontResources[font.resourceName] = font
            }

            var imageResources: [ISO.`32000`.COS.Name: ISO.`32000`.Image] = [:]
            for image in contentStream.imagesUsed {
                imageResources[image.resourceName] = image
            }

            self.init(
                mediaBox: mediaBox,
                content: contentStream,
                resources: ISO.`32000`.Resources(fonts: fontResources, xObjects: imageResources),
                annotations: annotations
            )
        }
    }
#endif
