# pdf

Use this package for the `PDF` namespace that the PDF packages share. It declares `PDF` and nothing else. To lay out and render pages, use swift-pdf-render (`PDF.Render`); to render HTML and Markdown to PDF, use swift-pdf-html-render. The file format itself is ISO 32000, in swift-iso-32000.

## Laws

- `PDF` is an uninhabited namespace. A package named `pdf-x` declares `PDF.X` beneath it and depends on this package.
