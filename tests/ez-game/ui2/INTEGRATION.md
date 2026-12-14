# EZ UI 2.0 — integrated Windows build
Development branch: feature/ez-ui-engine-v2 (base 226ed830).

## Integration scope
- Memory Viewer: semantic GG-inspired colors; text variants share white, and
  row backgrounds, selection, hover, borders and address color use EZTheme.
  The existing selection, navigation, scroll and memory-reading logic remains.
- Address List: matching semantic colors for type/value and type filters;
  original Freeze/Play and script activation handlers retained; embedded
  sprite glyphs with legacy drawing fallback, directional hit areas unchanged.
- Scan Results: semantic colors on ordinary typed results in dark mode;
  changed-value highlighting retains priority. All/grouped results retain the
  previous generic treatment where a per-result type is not available in paint.
- Shared palette applied to the existing betterControls adapters.
  Shared lazy GDI+ renderer with GDI fallback used by rounded buttons,
  speed buttons, checkbox outlines, group boxes, tabs and slider tracks.
  Native control callbacks/keyboard semantics retained. Button visual state
  resolves through EZControlState.
- Closed, noneditable drop-down lists, ordinary horizontal progress bars
  (no text), and standalone scrollbars have custom paint paths. Other
  styles, editable fields, native popup list windows, internal scrollbars,
  marquee/vertical/text progress bars and complex sliders retain native
  painting with the shared theme wherever supported.
- Process list: taller alternating rows, matching selection and centered text
  and process icons; original process identity/selection behavior retained.
- Menu items: owner-drawn dark rows with shortcut, separator, check/radio,
  submenu arrow and existing image support; only fully adapted menus opt in.
  Existing custom draw handlers are respected. Windows still owns the popup
  window, and unadapted/dynamic/plugin menus may use native paint.
- Native title bar gets dark mode and supported Windows 11 corner/caption
  attributes when the actual handle exists and on show.
- Five main toolbar image indices source the embedded sprite atlas instead
  of the prior hand-painted masked icons. The 56 icon slots are available
  for further mapping, not all are wired to production actions.
- Project paths include EZUI for CE and its tutorial project. No scanner,
  kernel, driver, Lua runtime or freeze implementation changes.

## Decisions and limitations
The user's final-only acceptance request defers GUI and functional tests until
the full candidate is available. This is a hybrid first integration pass,
not a replacement of all 222 inventoried classes with fully independent
widgets. GDI+ and atlas display are compile-verified, not runtime-accepted.
Native/custom dialog inventory, remaining icons and uncommon widget variants
still need visual review. XOR and Opcode are reserved palette entries, not
new data decoders. Dark blue/purple colors may lighten for contrast against
selected backgrounds. The existing native light-mode path is preserved.

## End-of-work acceptance
1. Launch each candidate variant only when the user explicitly authorizes it
   or launches it themselves. Check startup without autorun/parent-window
   errors. No target process is needed for startup.
2. Test all three lists, semantic types, filter toggles, freeze controls,
   context menus, process list, toolbar icons, and Memory Viewer behavior.
3. Check editable and noneditable combos, text fields, keyboard controls,
   focus, disabled/hover/pressed states, sliders, progress and scrollbars.
4. Resize/reopen dialogs and check DPI at 100/125/150/200 percent, no white
   artifacts, menu clipping, resource leaks or startup errors.
5. Check native fallback and old table/Lua/plugin compatibility using an
   authorized self-owned offline test target. Do not change drivers or
   launch games from the build script.
6. Re-run the isolated catalog/theme tests if needed; verify alpha, GDI+
   fallback, and process lifetime. Build success alone is not GUI acceptance.
