# EZ GAME: shared UI modernisation, extended B4

## Design
- Dark shared theme; rounded custom buttons, speed buttons, checkbox outlines,
  radio buttons, group box frames, tabs and window corners.
- Standard native edits, memo, list box, checklist, list view, combo/color
  dropdowns, directory edits, toggles, progress bars, scrollbars and bordered
  trees use the shared palette and/or rounded native outer region. Native
  popup/dropdown interiors and internal scroll thumbs remain Windows-managed.
- Normal horizontal sliders use native thumb/channel geometry, cyan rounded
  paint and tick marks for up to 128 ticks. Vertical, reversed and explicit
  selection-range sliders retain native styling to preserve behavior.
- Determinate and marquee progress behavior remains native; the outer region
  and dark/cyan colors are changed where the widget supports them.
- Panels using default colors are flattened; explicit custom panel colors and
  script-defined controls are not globally overridden.
- Address List: Segoe UI 11 pt, values at least 13 pt bold, 32 px minimum row
  height, wider address/type columns, type filter checkboxes. Text encodings
  share a Text category; binary and byte arrays share Hex/Binary. Groups,
  scripts and parent records remain present. Filtering changes native node
  visibility, not memory record types, values, activation or save format.
- Ctrl+A skips filtered-out nodes. Filtered rows are deselected when hidden.
  Shift selection spans unfiltered rows, including those outside the viewport.
- Main toolbar line icons have an explicit monochrome transparency mask and
  neutral backup color instead of magenta.
- Dark-mode opt-out and existing application callbacks are retained.

## Verification (manual, not implied by build success)
1. Open a self-owned offline test target only, with permission. Check all
   three architectures, standard UI at 100%, 125%, 150% and 200% DPI.
2. Check keyboard navigation, disabled/focused/default buttons, check/radio
   state, editable and list dropdowns, long text, resizing and scrollbars.
3. Check native slider keyboard and drag behavior, ticks, progress and marquee.
4. Save/load a table with all supported types, filter each category, then
   restore all; verify records and activation unchanged. Ctrl+A should not
   select filtered-out entries. Verify group/script controls and delete/add.
5. Check values/row height, long values, icons/transparency, and existing
   Memory Viewer navigation, highlight and type inheritance.
6. Verify existing light-mode fallback and custom control colors.
7. Repeat after resize/reopen; ensure no clipping, paint artifacts or errors.

The scanner, freeze implementation and kernel are outside this patch.
Not an exact clone of official CE 7.7 and not a complete visual audit of every
custom Lua form or Windows-owned dialog. GUI acceptance remains pending.
