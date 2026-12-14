# EZ UI 2.0 — U0/U1/U2 checkpoint
Baseline: cf248a6f; isolated branch feature/ez-ui-engine-v2.

## Scope and evidence
- Static inventory: 6550 LFM declarations, 222 classes, 1543 Pascal
  constructor candidates, 239 Lua control-factory candidates, 32 adapters.
  These are lexical counts; dynamic and external UI coverage is not complete.
- Seven new independent units under Cheat Engine/EZUI: theme, control state,
  renderer contract/backbuffer, GDI, GDI+ candidate, bridge, icon atlas.
- 56 original SVGs; 8x8 atlas with eight reserved slots; 24/48/72 px per slot.
  All 168 occupied slots passed nonempty/partial-alpha/tile-edge checks.
  Second export matched all three PNG SHA-256 hashes.
- SDK rc.exe used because the bundled windres could not locate its C
  preprocessor. The compiled .res is architecture-independent and is
  included by EZIcons; the source .rc and original PNGs are also retained.
- Isolated console theme/state test and GUI catalog compiled for x86/x64
  with FPC 3.2.2. No CE program or test program was launched.
- GUI catalog shows GDI and optional GDI+ rounded shapes, sample native
  inputs, semantic colors, hover/click state and all atlas icons. It has no
  scanner, process attach, driver or memory-access code.

## Reproduction
Run BuildCatalog.ps1 from this directory. It only compiles and checks the
isolated catalog; it does not launch it. Default atlas data are embedded;
an optional asset-directory argument exercises the loose-asset loader.
See D:\repos\EZ-GAME-build-logs\UI2\U1\x86 and x64.
The icon generator is Cheat Engine/EZUI/assets/GenerateIcons.ps1.
After changing icon definitions, regenerate PNGs and rebuild .res with SDK
rc.exe /nologo /fo ez-icons.res ez-icons.rc from the assets directory.
No other runtime dependency is introduced.

## Runtime gates pending
Summonforge was active during this work; no automatic program startup.
- Execute EZUIThemeTest on each architecture and record assertions.
- Start catalog, verify embedded PNG load, tint/alpha, GDI+ and fallback,
  resize/reopen/close, pointer capture/hover, focus and resource counts.
- Test 96/120/144/192 DPI, visual and keyboard regression, GDI object counts.
- Renderer and catalog are prototypes; native sample controls are not yet
  custom controls. GDI+ is a candidate, not an accepted production backend.
- Complete dynamic-control and external dialog inventory before full rollout.
- U3 integration and U4-U7 are gated by U1/U2 runtime approval. Icon mapping
  onto actual CE ImageLists and menu actions is not yet implemented.
- CE kernel, scanner, Lua, freeze logic, existing forms, and fixed test
  package were not modified. 53/53 baseline binary hashes matched.
