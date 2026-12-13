# EZ GAME: Offline memory fixture

This standalone test program uses only its own 256-byte data buffer. It neither
opens other processes nor loads drivers. It is not part of the production package.

Build with the same FPC 3.2.2 toolchain for Win32 and Win64. Run only after
explicit runtime-test authorization and after confirming no protected games
are active. Use the fixture as the selected target, never a game.

## Expected tests

- Nearby exact DWORD 500 search inside the displayed 40-byte range: two hits,
  at offsets +8 and +24. The match at +96 must not appear.
- After entering n in the fixture, a Next Scan for unchanged DWORD 500 must
  keep only +8. Enter r resets the data.
- Batch edits use offsets +128/+132/+136 (100, 200, 300). The four planned modes
  can be checked against the specification when implemented.
- Type rendering: +160 Byte 250, +162 Word 60000, +164 signed DWORD -123456,
  +168 signed QWORD -123456789012345, +176 Float 1.5, +184 Double -2.25.
- Selection: Ctrl-click separate rows, Shift-select contiguous rows, check
  selected-address count, navigate or change stride and verify the previous
  selection is reset. Ordinary value refresh must not reset selection.
- Boundary: a 32-bit target must reject addresses above 0xFFFFFFFF, even in a
  64-bit viewer. Rows beyond the representable address must show -- / ??.

The fixture provides expected values; it does not claim GUI acceptance.
