#if Render
    public import ISO
    public import ISO_32000_2
    public import ISO_32000_2_Interactive_features
    public import ISO_32000_2_Terms_and_definitions
    import ISO_32000_2_Syntax
    import ISO_32000_2_Graphics
    public import ISO_32000_2_Text

    extension ISO.`32000`.`2`.Page {

        public init(
            mediaBox: ISO.`32000`.`2`.UserSpace.Rectangle,
            contentStream: ISO.`32000`.`2`.Content.Stream,
            annotations: [ISO.`32000`.`2`.Annotation] = []
        ) {
            var fontResources: [ISO.`32000`.`2`.COS.Name: ISO.`32000`.`2`.Font] = [:]
            for font in contentStream.fontsUsed {
                fontResources[font.resourceName] = font
            }

            var imageResources: [ISO.`32000`.`2`.COS.Name: ISO.`32000`.`2`.Image] = [:]
            for image in contentStream.imagesUsed {
                imageResources[image.resourceName] = image
            }

            self.init(
                mediaBox: mediaBox,
                content: contentStream,
                resources: ISO.`32000`.`2`.Resources(fonts: fontResources, xObjects: imageResources),
                annotations: annotations
            )
        }
    }
#endif
