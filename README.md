# pdf

Use this package for the PDF namespace that the PDF packages share.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/pdf", branch: "main")`
- `.product(name: "PDF", package: "pdf")`
- `.product(name: "PDF Render", package: "pdf")`, which needs `traits: ["Render"]` on the `.package` line
- `.product(name: "PDF HTML Render", package: "pdf")`, which needs `traits: ["Render"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `PDF` (library)
- `PDF Render` (library)
- `PDF HTML Render` (library)

## Traits

- `Render`
- `HTML`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### PDF

- `PDF` (enum)

### PDF_HTML_Render

- `PDF.HTML` (enum)
- `PDF.HTML.Render` (enum)
- `PDF.HTML.Render.Configuration` (struct)
- `PDF.HTML.Render.Configuration.Border` (struct)
- `PDF.HTML.Render.Configuration.Footer` (struct)
- `PDF.HTML.Render.Configuration.Header` (struct)
- `PDF.HTML.Render.Configuration.Indent` (struct)
- `PDF.HTML.Render.Configuration.Outline` (struct)
- `PDF.HTML.Render.Configuration.Script` (struct)
- `PDF.HTML.Render.Configuration.Table` (struct)
- `PDF.HTML.Render.Configuration.Text` (struct)
- `PDF.HTML.Render.Configuration.Typography` (struct)
- `PDF.HTML.Render.Destination` (struct)
- `PDF.HTML.Render.Heading` (struct)
- `PDF.HTML.Render.Page` (enum)
- `PDF.HTML.Render.Page.Info` (struct)
- `PDF.HTML.Render.Result` (struct)

### PDF_Render

- `Array.Content` (typealias)
- `Never.Content` (typealias)
- `Optional.Content` (typealias)
- `PDF.Fallback` (enum)
- `PDF.Render` (struct)
- `PDF.Render.Advance` (enum)
- `PDF.Render.Break` (enum)
- `PDF.Render.Configuration` (struct)
- `PDF.Render.Constraint` (struct)
- `PDF.Render.Divider` (struct)
- `PDF.Render.Divider.Content` (typealias)
- `PDF.Render.Element` (struct)
- `PDF.Render.Emit` (enum)
- `PDF.Render.Flush` (enum)
- `PDF.Render.Frame` (struct)
- `PDF.Render.Glyph` (struct)
- `PDF.Render.Inline` (struct)
- `PDF.Render.Line` (struct)
- `PDF.Render.Line.Multiplier` (struct)
- `PDF.Render.Link` (struct)
- `PDF.Render.List` (enum)
- `PDF.Render.List.State` (struct)
- `PDF.Render.Margin` (struct)
- `PDF.Render.Marker` (enum)
- `PDF.Render.Mode` (struct)
- `PDF.Render.Outline` (struct)
- `PDF.Render.Padding` (struct)
- `PDF.Render.Page` (enum)
- `PDF.Render.Rectangle` (struct)
- `PDF.Render.Reference` (struct)
- `PDF.Render.Row` (struct)
- `PDF.Render.Run` (struct)
- `PDF.Render.Scope` (struct)
- `PDF.Render.Spacer` (struct)
- `PDF.Render.Spacer.Content` (typealias)
- `PDF.Render.Spacing` (struct)
- `PDF.Render.Stroke` (struct)
- `PDF.Render.Style` (struct)
- `PDF.Render.Text` (enum)
- `PDF.Render.Text.Error` (enum)
- `PDF.Render.Text.State` (struct)
- `PDF.Render.View` (protocol)
- `Pair.Content` (typealias)
- `Renderer.Document.Conditional.Content` (typealias)
- `Renderer.Document.Empty.Content` (typealias)
