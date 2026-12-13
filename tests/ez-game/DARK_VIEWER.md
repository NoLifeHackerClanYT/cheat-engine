# EZ GAME dark combined-value viewer – B1 acceptance checks

The inline list replaces the old grid. This is a read-only viewer change, not
a new memory-access backend.

## Layout and interaction
- Checkbox, address, combined value text; enabled types are color-coded.
- The list uses one painted viewport and one vertical scrollbar. The toolbar
  and headers stay fixed. The mouse wheel and arrow/page keys move whole
  address rows, never individual columns. Previous/Next navigate one page.
- The visible row count is calculated from available height and value wrapping.
  Scrolling is not limited to 32 addresses. The scrollbar represents a moving
  local address window, not a linear mapping of the entire 64-bit address space;
  Go accepts an absolute address.
- No row is selected at construction. Hover is separate from selection,
  appears only after pointer movement inside the list, and clears on leave.
- Clicking anywhere on a row toggles only that address; Shift selects a contiguous range relative
  to the anchor. Selection persists during scrolling and normal refresh.
  Explicit Go, process switch, or stride change resets it. Shift range is
  limited to 100000 addresses for bounded selection storage (not a viewing limit).
- Value text wraps between types; extremely narrow windows may clip very long
  tokens. No horizontal scrolling of individual types.
- The dark viewport paints its complete background to a bitmap before display.
  Resize the Memory Browser and scroll rapidly to verify no stale pixels,
  duplicate controls or disassembler fragments remain.

## Regression checklist
Use only the authorized offline MemoryFixture, not a game. Validate x86 and x64.
1. Open at fixture base. Verify zero selected and no startup highlight.
2. Hover different parts of a row and leave the list. Only hover disappears.
3. Select rows, move wheel over address and value text, verify the same scroll
   direction and that checkbox/address/values move together.
4. Scroll more than 32 addresses in both directions. Check stride and limits.
5. Scroll away and return; selection is retained. Go/stride/process changes
   clear selection. Refresh must not create selection.
6. Toggle several types, resize narrow/wide and maximize/restore; verify
   colored wrapping, stable toolbar and no graphics artifacts.
7. Test scrollbar arrows, page click, drag, end-of-window recenter and
   address-space boundaries. Check no position jump on release.
8. Verify original disassembly remains usable and Lua autorun does not show
   the previous nil-popup error.

## Navigation highlight and text preview
- Browse the selected address from the found list and address list. The exact
  address should be highlighted gold for five seconds, independently of hover
  and selection. Repeat navigation to the same address to restart the timer.
- Click the address, numeric value or text value on a row twice: selected,
  then deselected. Clicking another row must not discard existing selections.
- Enable ASCII, UTF-8, UTF-16 LE or UTF-16 BE independently. Each preview reads
  at most 32 bytes, stops at a null terminator, escapes control characters,
  replaces invalid Unicode, and marks truncated or partly unreadable text.
- Text types are off initially; the type controls wrap at smaller widths.
- Decoder regression: the isolated FPC harness passed 15 cases per architecture
  (ASCII, multibyte UTF-8, surrogate pairs, both UTF-16 byte orders, invalid
  sequences, escapes, empty strings, and unreadable/truncated input).
  These checks do not replace interactive GUI verification.
The legacy hex context menu and single-value editing are not restored by this
change. Build success is not a GUI acceptance result.
