# EZ GAME B4 modern UI – acceptance checks

## Implemented
- Address List: play icon (inactive), snowflake (frozen), directional arrow
  in the original secondary click area, square for active scripts/groups.
  The original activation and directional freeze handlers are unchanged.
- Dark alternate row backgrounds, blue selection, hover on the activation
  icon only. Existing memory record colors are retained for unselected text.
- Shared betterControls palette, rounded dark buttons and speed buttons,
  softer header borders and input colors; native dark title bar and rounded
  window corners on Windows 11 where supported.
- Five line icons in the existing main-window image list (clear, copy results,
  open, save, select process); original icon indices/actions retained.
- Browse from either scan results or saved address list automatically enables
  the corresponding viewer type. Numeric types map directly, strings map
  to UTF-8/UTF-16 LE, raw/custom/grouped/codepage types fall back to Hex.
  All-scan results use the per-result type where available. Other types remain
  manually selectable.

## GUI regression (not yet run)
Use only a self-owned offline test target.
1. Check inactive, active, directional and async script symbols, hover leave,
   keyboard activation, multiple selection, group expansion, and unchanged
   activation behavior. Verify Lua-created records and saved tables.
2. Check main toolbar icons/actions, disabled/default/focused buttons,
   accelerators, dialogs, DPI scaling, resizing and close/reopen behavior.
3. Browse a Byte, Word, DWORD, QWORD, Float and Double entry; only its own
   type should be checked. Repeat from scan results and an all-types scan.
4. Browse ASCII/UTF-8 and Unicode records. Verify documented raw fallback
   for unsupported encodings and custom types.
5. Opening the viewer without an address does not change the current type
   selections. Existing hover and five-second jump highlight still work.
6. Verify native light-mode fallback if enabled by the existing CE settings.
   The dark palette is applied through the existing dark-mode detection,
   not through a global Windows setting change.

This is a first native redesign pass, not an exact clone of newer releases.
Opcode rendering, a full dialog/layout audit, additional icons and rebranding
remain separate work. The core scanner, kernel and memory record freeze logic
were not changed. Build results do not prove interactive behavior.
