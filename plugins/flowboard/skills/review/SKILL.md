---
name: review
description: Review a design open in Flowboard for problems such as poor contrast, small tap targets, values off the design tokens, broken references and missing dark-mode values, and fix them if asked. Use when the user asks to check, review, audit or clean up a Flowboard design, or asks whether it is accessible or consistent.
---

# Reviewing a Flowboard design

1. Call `list_documents` to see what is open and selected. If it fails to connect, tell the
   user to open Flowboard and turn on **Settings ▸ Agents ▸ Let AI agents work on open
   documents**, and stop.
2. Call `check_design`. It reports errors, warnings and suggestions: contrast, tap targets
   under 44 points, values that are close to but not on a variable or shared style, missing
   mode values, and references to things that no longer exist.
3. `render` the screens with issues and look at them. The check finds what can be measured;
   also note what it can't: text that is cut off, layers that overlap, inconsistent spacing
   between screens that should match, a button that doesn't look like one.

## Report first

Group what you found by screen, most serious first. For each: what is wrong, where (the
layer's name), and what would fix it. Keep measured findings and your own observations
apart, and say which is which.

## Fix only when asked

If the user asked for a review, stop at the report and offer to fix. If they asked you to
fix or clean up:

- Prefer the fix that uses the design's own tokens: bind to the nearest variable or shared
  style rather than nudging a raw value.
- Make each kind of fix one `update_layers` call, so it is one undo step.
- Don't change what wasn't flagged, and don't restyle to taste.
- Afterwards, run `check_design` again and `render` the changed screens. Report what was
  fixed, what remains and why.
