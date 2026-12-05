---
name: swiftui
description: Turn a screen designed in Flowboard into SwiftUI code in the current project. Use when the user asks to build, implement, code up or export a Flowboard screen or frame as SwiftUI, or to update a view to match the design.
---

# From a Flowboard screen to SwiftUI

## 1. Find the screen

Call `list_documents`. Use the frame the user named, or the selected frame, or the screen
the selection is on. If it is unclear which screen is meant and there are several, ask.

If the call fails to connect, tell the user to open Flowboard and turn on **Settings ▸
Agents ▸ Let AI agents work on open documents**, and stop.

## 2. Look before generating

- `render` the frame, so you know what the result should look like.
- `get_layer_tree` on it, to see how it is built: which frames are stacks, which layers are
  component instances, which text is content and which is a label.

## 3. Generate

Call `export_swiftui` for the frame. It returns a complete view: stacks become `HStack` and
`VStack`, components become their own view structs with text as parameters, colour variables
become named colours.

Treat that code as a faithful first draft, not the final file.

If the user wants the prototype as an app of its own rather than a view in their project, call
`export_xcode_project` instead: it returns a whole Xcode project (every linked screen, the flow
between them and an app) to write into a new folder and open in Xcode.

## 4. Fit it to the project

Read how the project is laid out before writing anything.

- Put the view where the project keeps its views, named the way its views are named.
- If a view for this screen already exists, update it in place and keep its logic: state,
  bindings, navigation, actions. Do not replace a working view with a static one.
- Reuse what the project has. If it already has a button style, a card view or a colour
  that matches a generated piece, use the project's and drop the generated copy.
- Replace literal sample text with the project's data where the view is clearly a template
  (a list row, a profile header). Leave real labels as they are.
- The export refers to colours and images by name. Check each name exists in the project's
  asset catalogue. If one doesn't, say which, and add it only if the user wants; Flowboard's
  **Export SwiftUI…** command writes the asset catalogue entries.
- Liquid Glass layers export as `.glassEffect`, which needs iOS 26 or macOS 26. If the
  project supports earlier systems, add an availability check with a fallback.

## 5. Check it

Build the project. Fix what the build reports. If the project has previews or a way to run,
compare the result with the `render` from step 2 and correct clear differences in layout,
spacing and colour.

## 6. Report

Say which file was written or changed, what you adapted from the generated code and why,
and anything the design uses that the project lacks (a font, a colour, an image).
