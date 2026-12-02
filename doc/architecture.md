# Architecture

`flutter_v_keyboard` separates input state, editing logic, responsive geometry, and visual rendering into focused layers so typing never triggers full-keyboard rebuilds and custom UIs can replace or compose individual pieces cleanly.

## Core Design Principles

1. **Zero OS Soft Keyboard Trigger**: `VTextField` wraps a standard Flutter `TextField` configured with `readOnly: true` and `showCursor: true`. The host OS software keyboard stays suppressed while cursor positioning, selection drag handles, multiline scrolling, and obscured text remain native.
2. **Text Lives in `TextEditingController`**: The editable string, selection range, and composing region stay inside each field's `TextEditingController`. Switching fields or hiding the keyboard preserves state cleanly.
3. **Minimal Rebuilds During Typing**: `VKeyboardController` only notifies keyboard listeners on structural changes (focus attach/detach, page switch, modifier/lock toggle, candidate list update, or layout change). Normal character insertion mutates `TextEditingValue` directly on the bound `KeyboardSession`.

## Component Responsibilities

### Scope & Field Binding

- **`VKeyboardScope`**: Wraps the app/subtree, owns or accepts `VKeyboardController`, injects `MediaQuery.viewInsets.bottom` so `Scaffold` avoids the keyboard natively, renders `KeyboardView` / `DesktopFullKeyboard` / `EmojiPanel` / `ClipboardHistoryPanel` inside a shared `TapRegion` group, and hosts `VKeyboardLayoutPickerPanel` without requiring a `Navigator`.
- **`VTextField`**: Binds focus lifecycle (`_onFocusChanged`) to `VKeyboardController.attach` / `detach`, passes field configuration (`VKeyboardType`, `TextInputAction`, `inputFormatters`, `maxLength`, `sensitive`), and triggers scroll-into-view when focused.
- **`KeyboardSession`**: Holds the active field contract (controller, focus node, formatters, `sensitive` flag, context lookup) shared between `VTextField` and `VKeyboardController`.

### Controller & Input Engines

- **`VKeyboardController`**: Orchestrates active session, page navigation (`abc`, `123`, `symbols`, `emoji`, `clipboard`), `KeyboardModifierController`, shortcut dispatch via `VKeyboardShortcuts`, IME composing buffer, and clipboard actions.
- **`TextInputEngine`**: Stateless text-editing primitives (`insert`, `deleteBackward`, `deleteForward`, `newline`, selection replacement) respecting `maxLength` and `inputFormatters`.
- **Composition Engines**:
  - `HangulComposer`: Korean 2-Set syllable composition and step-by-step backspace decomposition.
  - `KanaComposer`: Japanese dakuten (`゛`) and handakuten (`゜`) voicing composer.
  - `TelexComposer`: Vietnamese Telex vowel and tone-mark composer.
  - `ImeEngine` implementations (`PinyinImeEngine`, `ZhuyinImeEngine`, `JapaneseImeEngine`): Offline dictionary/prefix lookup powering `CandidateBar`.

### Layouts, Responsive Sizing & Rendering

- **`VKeyboardLayouts` & `BuiltinLayouts`**: Registry for the 15 built-in international layouts, `AltGr` character tables, and custom developer-registered layouts; paired with `LayoutSelectionStorage` for cross-session persistence.
- **`KeyboardMetrics`**: Resolves height, width caps, padding, and form factor (`phone`, `tablet`, `desktop`) from `MediaQueryData` and `VKeyboardConfig`, differentiating laptop/tablet landscape displays from large external desktop monitors while keeping non-F-row height consistent across field types.
- **`KeyboardView` & `VirtualKey`**: Renders mobile, tablet, numeric, and OSK desktop grids with `RepaintBoundary` per key, repeat-on-hold backspace/characters, and long-press accent callout overlays.
- **`DesktopFullKeyboard`**: Renders proportional ANSI form factors (`layout60` through `layout100`) with Windows/macOS key conventions, hardware-style lock LEDs, live locale selector, and `CandidateBar` integration.
- **`EmojiPanel` & `ClipboardHistoryPanel`**: Dedicated panels rendered inside the same keyboard bounds and bottom utility bar.

## Source Map (`lib/src/`)

| Directory | Contents |
| :--- | :--- |
| `actions/` | `TextInputAction` handling (`next`, `previous`, `done`, `search`, etc.). |
| `clipboard/` | `ClipboardHistoryManager`, `ClipboardHistoryItem`, IO/stub persistence. |
| `config/` | `VKeyboardConfig` defaults and overrides. |
| `controller/` | `VKeyboardController`, `KeyboardSession`. |
| `desktop/` | Modifier state, word navigation, `KeyboardShortcutManager`, native Win32 FFI helper. |
| `emojis/` | Offline categorized emoji dataset (`EmojiData` / `Emojis`). |
| `engine/` | `TextInputEngine`, `HangulComposer`, `KanaComposer`, `TelexComposer`, CJK `ImeEngine`s. |
| `layouts/` | Built-in field layouts, `DesktopLayouts`, 15 locale definitions, `VKeyboardLayouts`, storage. |
| `models/` | `KeyData`, desktop key models, `KeyboardLayout`, `VKeyboardType`, `VKeyboardLocale`, intents. |
| `responsive/` | `KeyboardMetrics` viewport classification and sizing formulas. |
| `scope/` | `VKeyboardScope` inherited widget, overlay positioning, `viewInsets` animation. |
| `theme/` | `VKeyboardTheme` presets and `ThemeData` derivation. |
| `widgets/` | `VTextField`, `KeyboardView`, `DesktopFullKeyboard`, `CandidateBar`, panels, `VKeyboardShortcuts`. |
