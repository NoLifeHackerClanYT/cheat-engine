# UI2 dialog and scrollbar surfaces

- Address list: removed hover bookkeeping, hover handlers and native hot-track option. Normal selection and active state remain.
- EZDialogSkin applies the dark palette to standard LCL prompt and question dialogs at first show, and to the existing InputBoxTop. It retains existing modal results, events, and controls. File dialogs and Windows-native message boxes are not replaced.
- InputBoxTop has larger margins and button minimum sizes. Settings navigation has a flatter surface, a wider category tree and increased row height; settings logic remains unchanged.
- EZScrollSkin paints visible native scrollbar rectangles using GetScrollBarInfo. It does not substitute input, scrolling, accessibility or range handling. Integrated into tree/list/checklist/memo/scrollbox adapters. Native-only or third-party scrollbars not exposed through these adapters retain their previous painting.
- Header and status bar text use shared insets and a flatter presentation.

Acceptance pending: message dialog defaults and Escape, input history layout, settings category selection and clipping, scrollbar thumb movement, wheel/keyboard/drag input, DPI scaling, handle recreation and resource usage. No GUI program is started automatically. The new scroll skin is an experimental visual overlay, not a fully independent scrollbar widget.
