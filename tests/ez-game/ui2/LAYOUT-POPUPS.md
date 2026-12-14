# UI2 - layout, icon raster and popup integration

## Changes
- EZLayout provides DPI-scaled inset, centered square and row measurement.
- Address-list activation glyphs use centered 24 px surfaces and 22 px glyph
  boxes at 96 DPI. The original activation/selection callbacks remain intact.
- EZIcons uses an area-filtered alpha mask, premultiplied BGRA, and a cached
  top-down DIB per icon/size/color for AlphaBlend. Legacy drawing is the
  fallback when allocation or blending fails.
- Menus use consistent row metrics, padding and whitespace separators;
  zero shortcuts are blank, and top-level measurement includes label padding.
- Tab controls use native padding plus owner-drawn selection and inset labels.
- EZPopupSkin paints standard noneditable combo popup rows over the existing
  ComboLBox native window; selection, input, and native scroll behavior are
  retained. Existing custom owner-drawn and editable dropdowns are not
  replaced. The subclass removes itself on WM_NCDESTROY.
- Disassembler default dark colors and surface panels are integrated with
  EZTheme; breakpoint and trace states remain distinguishable. User color
  settings and disassembly logic are not changed.

## Acceptance checklist
- Check play/freeze alignment in short and wrapped rows, directional indicators,
  inactive/active and hover states, and 100/125/150/200 percent DPI.
- Verify popup opening/closing, scrolling, keyboard selection, Unicode text,
  empty lists, long labels, and custom/owner-drawn fallback.
- Verify submenu navigation, separators, shortcut display and tab labels.
- Verify disassembler selection and existing user-defined colors.
- Exercise the isolated catalog to check alpha compositing and GDI resources.
- Remaining work: editable/custom popup variants, internal scrollbars,
  special dialogs, wider icon coverage, and full visual acceptance.
No application startup is included in the build. GUI acceptance remains pending.
