---
name: design
description: Read or change a design that is open in Flowboard (the Mac design app) through its tools. Use when the user asks to look at, restyle, lay out, add to or tidy screens, layers, colours, variables or styles in Flowboard, or says "in Flowboard", "my design", "this screen" or "the selected layer".
---

# Working on a Flowboard document

Flowboard is a design app. Its tools act on the documents open on this Mac, live: the user
sees each change happen, and each change is one step in Flowboard's undo.

## Before anything else

1. Call `list_documents`. It names the open documents, their pages and screens, and what the
   user has selected. "This", "it" and "the selected layer" mean that selection.
2. If the call fails to connect, Flowboard isn't running or agents aren't turned on. Tell the
   user to open Flowboard and turn on **Settings ▸ Agents ▸ Let AI agents work on open
   documents**, and stop. Don't retry in a loop.
3. If no document is open, say so. There is no tool that opens or creates a document.

## Reading

- `get_layer_tree` gives an outline (ids, kinds, names, frames, text, fill colours). Start
  there, on the screen in question, not the whole page.
- `get_layers` gives every property of particular layers. Read a layer before patching
  anything non-trivial on it, so the patch fits what is there.
- `find_layers` finds by name, kind, text, colour, variable or shared style. Use it instead
  of walking the tree by hand.
- `get_variables` and `get_styles` say what design tokens and shared styles exist.

## Changing

- `update_layers` applies JSON Merge Patches. Style properties go inside `style`
  (`{"style": {"cornerRadius": 12}}`), position and size inside `position` and `size`.
  A list (fills, borders, shadows) is replaced whole, so send the full list.
- `create_layers` makes new layers, with nested `children`. Put them inside the right frame,
  and give them clear names: the name is what the user sees in the layer list.
- `delete_layers` removes layers and everything in them. Only delete what the user asked to
  have removed.
- `make_3d_object` builds a 3D object (a mug, a trophy, a lamp) from parts: flat shapes
  extruded into solids or revolved into round ones, each with a colour, material and lift,
  in a 3D scene frame. Render it after, and fix parts with `update_layers`. A slightly
  negative overall tilt shows the top. To make it move in prototypes (bobbing, a turntable,
  blades spinning, a lid opening on tap), give the object or a part `motion`; a part moves
  inside its scene. Change motion later with `update_layers` on `prototype.motion`.
  `surfaceLayers` on a part lay a gradient, noise or stripes over its colour (a sunset sheen,
  weathered stone, a striped awning); change them with `update_layers` on `object3D`.
  `cutouts` cut shapes through a part (holes, slots, windows), `ring` spins a revolved part
  round a hole (a donut, a tyre), and `lowPoly` draws in flat facets.
  A 3D object turns with a number variable through `{"bindings": {"object3D.turn": "<variable>"}}`
  (also `object3D.tilt`, `.spin`, `.lift`); taps with `changeNumber` then turn it, as a dial.
  `lights` on the object place up to four point or spot lights round it (colour, strength,
  `x`/`y`/`lift` and reach), say a warm light on one side and a cool one behind; painted
  keeps its own light. `zoom` (0.5 to 3) brings the camera closer or further.
- Particles: `update_layers` with `{"prototype": {"particles": {"preset": "confetti"}}}` makes
  a layer give off sparkles, confetti, snow, bubbles, smoke or flames while the prototype plays,
  adding only what differs from the preset (`"burst": 80`, `"colors": ["#FFD84D"]`). For
  confetti on a tap, set `"autoplay": false` and give the button a tap with `playMotion` on it.
- Motion tied to scrolling, for landing pages (layers directly on a tall page, or in a frame that scrolls):
  `{"prototype": {"scrollEffect": {"start": 600, "distance": 300, "moveY": 40, "opacity": 0, "arrives": true}}}`
  fades a layer in and up as the page reaches it (`arrives` plays the effect towards the design, not away).
  `"pin": {"start": 1200, "distance": 900}` inside a scroll effect holds the layer in place for that stretch;
  give a panel and the layers on it the same pin and stagger their `start`s inside it for a section that sticks.
  In `motion`, `"playsInView": true` waits until the layer is scrolled into view, and on text
  `"split": "words"` (or `"letters"`, `"lines"`) with `"stagger": 0.05` plays it piece by piece.
  `{"prototype": {"marquee": {"direction": "left", "speed": 60, "gap": 40}}}` makes a frame of logos or a line of
  words run for ever; `{"prototype": {"liquid": {"amount": 12, "scale": 140}}}` bends a layer like water; on the
  page itself `{"prototype": {"smoothScroll": true}}` eases scroll effects.
- Screen changes: an interaction's `"transition": {"kind": "liquid"}` (ripples), `"blur"`, `"flip"` (turns over like
  a card; `"direction"` sets which way) or `"reveal"` (a circle opening out) crosses to the next screen through an effect, beside `dissolve`, `push`, `slideIn`, `zoom`, `sheet`
  and `smartAnimate`; give them a longer `"motion": {"duration": 0.7}`.
- Buttons that do more: on a screen, `{"trigger": "afterDelay", "delay": 1, "repeats": true, "action": "changeNumber",
  "variable": "<id>", "value": 1}` counts a variable every second, and text `"00:{Seconds:02}"` shows it padded like a
  clock. `{"trigger": "longPress", "hold": 1.2, …}` sets how long a press is held; pair it with
  `{"trigger": "whilePressed", "action": "playMotion", "destination": "<bar id>"}` for a bar that fills while held.
  `"transition": {"kind": "reveal"}` opens the next screen in a circle from the tapped layer.
  `{"prototype": {"states": {"stretch": 1, "motion": {"curve": "spring", "response": 0.45, "dampingFraction": 0.55}}}}`
  makes a layer stretch towards a press and settle back, for soft glass. For a button that
  morphs (a round button growing into a wide one), put a layer of the same name on both screens and link them with
  `"kind": "smartAnimate"` and a spring `motion`.
- Sliders: make a thumb with `{"prototype": {"drag": {"axis": "horizontal", "release": "stay", "staysInParent": true,
  "value": {"variable": "<number variable id>", "from": 0, "to": 100, "step": 1}}}}` inside a track frame; dragging it
  sets the number. Any layer follows a number with `{"prototype": {"valueEffect": {"variable": "<id>", "low": 0,
  "high": 100, "growX": 0, "arrives": true}}}` (a bar that fills; also `moveX`, `moveY`, `scale`, `opacity`,
  `rotation`). Draw followers as they look at the high end and start the variable there. Show it in text as `{Name}`.
- Switches and pickers: a tap with `"action": "toggleVariable"` flips an on-off variable, and layers follow it with
  `valueEffect` using `"low": 0, "high": 1` plus `"motion": {"curve": "spring", "response": 0.35, "dampingFraction": 0.7}`
  to spring: a knob with `"moveX": -26, "arrives": true` drawn at its on position, a colour layer with
  `"opacity": 0, "arrives": true`. Keep the switch's own frame free of hover and pressed looks so its parts can move.
  For a picker, taps `setVariable` a number to 0, 1, 2 and a highlight follows it with `moveX`.
- Checkboxes and counts: a layer may have several `tap` interactions; all that set, toggle or change a variable or
  play motion run in order (conditions are checked before any runs), then the first that navigates. For a box that
  counts: `changeNumber` +1 with `"condition": {"variable": "<flag>", "value": true, "isNegated": true}`,
  `changeNumber` -1 with `"condition": {"variable": "<flag>", "value": true}`, then `toggleVariable`. Draw the ticked
  look, and lay the empty look over it with `valueEffect` `{"low": 0, "high": 1, "scale": 0.2, "opacity": 0}`.
- Grain: `{"style": {"noise": {"amount": 0.2, "size": 1}}}` lays film grain over a layer's
  fills, under what's inside it; add `"color"` for specks of one colour. Subtle (0.1 to 0.25)
  reads as texture on a gradient hero or a card.
- Vector networks: a `path` layer with `"isNetwork": true` lets lines meet and branch at any
  shared point, and fills every area they close in (a leaf with veins, a cube from its edges).
  Points are 0 to 1 across and down the layer's box and need only `"point"`; lines sharing a
  point join there. `"unfilled": [{"x", "y"}]` leaves the areas containing those points empty.
  `get_layers` gives a path layer's shape as `"path"` and its place as `"location"`.
- A layer's id, kind and place in the tree can't be patched.

Building several screens: make the empty screen frames first, side by side at their final
size. If you can run helpers in parallel, give each one a single frame to build inside, with
the shared look (colours, type, spacing, variables and styles) written into every brief; then
render the screens together and even out what doesn't match.

Batch related changes into one call where you can: one call is one undo step, so "make all
the cards rounder" should be one `update_layers`, not ten.

## Use the design system that is there

Before inventing a colour or a text style, look. If the document has variables or shared
styles, bind to them by name (`{"bindings": {"fill.0.color": "surface"}}`,
`{"textStyle": "Heading"}`) rather than writing raw values. Match the spacing, radii and type
sizes already used on neighbouring screens.

Frames with a stack (`stack`) arrange their children themselves. To move something in a
stack, change the stack's spacing, padding or alignment, or the child's `stackItem`; setting
the child's `position` will be overridden.

## Check your work

After a visible change, call `render` on the screen and look at it. Layers can end up
overlapping, clipped or off the frame in ways the numbers don't show. Fix what looks wrong
before reporting.

## Errors

Tool errors are written to be acted on: they say which property or value was wrong and what
to send instead. Nothing changes when a call fails. Correct the call; don't work around it.

## Reporting

Say what changed in the user's terms (which screen, which layers, what is different), and
that each change can be undone in Flowboard. Mention anything you chose on their behalf, such
as a colour or a size.
