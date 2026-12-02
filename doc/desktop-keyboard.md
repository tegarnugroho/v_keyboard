# Desktop Keyboard

`flutter_v_keyboard` supports desktop-style virtual keyboards in two ways: through `VKeyboardScope` (`VKeyboardType.desktop`) and as a standalone/embedded `DesktopFullKeyboard` widget.

## Integration Modes

### 1. Scope-Managed Overlay (`desktopFormFactor`)

Set `VKeyboardConfig.desktopFormFactor` on `VKeyboardScope` to render `DesktopFullKeyboard` whenever a `VTextField(keyboardType: VKeyboardType.desktop)` gains focus:

```dart
VKeyboardScope(
  config: const VKeyboardConfig(
    desktopFormFactor: KeyboardLayoutType.layout87TKL,
    enabledLocales: VKeyboardLocale.values,
  ),
  child: child!,
);

VTextField(
  controller: controller,
  keyboardType: VKeyboardType.desktop,
);
```

- When `desktopFormFactor` is `null` (default), `VKeyboardType.desktop` renders the responsive OSK-style grid inside `KeyboardView`.
- When `desktopFormFactor` is set, `VKeyboardScope` mirrors the non-desktop bottom utility bar (down-arrow close button on the left and optional clipboard / globe triggers).

### 2. Embedded or Standalone `DesktopFullKeyboard`

Embed `DesktopFullKeyboard` inside a dedicated pane or custom overlay:

```dart
DesktopFullKeyboard(
  layoutType: KeyboardLayoutType.layout100,
  platform: DesktopKeyboardPlatform.fromTargetPlatform(Theme.of(context).platform),
  layoutId: 'en_US',
  isFullWidth: true,
  maxWidth: 1200,
  showFunctionRow: true,
  showNumpad: true,
  showPlatformToggle: true,
  showLocaleSelector: true,
  showCandidateBar: true,
  controller: controller,
  themeData: DesktopKeyboardThemeData.dark(),
  onKeyPressed: (char) => debugPrint('Typed: $char'),
  onSpecialKeyPressed: (action) => debugPrint('Action: ${action.name}'),
  onShortcutTriggered: (combo) => debugPrint('Shortcut: $combo'),
);
```

Omit `controller` for standalone callback-driven usage, or pass a `VKeyboardController` to drive attached `VTextField` sessions and CJK `CandidateBar` composition directly.

## Form-Factor Presets (`KeyboardLayoutType`)

| Preset | Label | Rows / Width | Layout Summary |
| :--- | :--- | :--- | :--- |
| `layout60` | `60% Compact` | 5 rows (`15u`) | Main alphanumeric + number row; `Fn` layer provides `Esc`, `F1`–`F12`, `Del`, navigation, and `W`/`A`/`S`/`D` arrows. |
| `layout65` | `65% Compact` | 5 rows (`16u`) | Number + alphanumeric + 1-column right nav strip (`Del`, `PgUp`, `PgDn`, `Home`) + integrated arrows. |
| `layout75` | `75% Compact` | 6 rows (`16u`) | Dedicated top F-row + 1-column right nav strip + tucked arrows. |
| `layout87TKL` | `87% TKL` | 6 rows (`18u`) | Full alphanumeric, F-row, 3×2 navigation block, Inverted-T arrows (tenkeyless). |
| `layout98` | `98% Compact` | 6 rows (`19u`) | 1800-style compact layout combining tucked arrows and a 4-column numpad with zero cluster gap. |
| `layout100` | `100% Full-Size` | 6 rows (`22u`) | Full ANSI grid: alphanumeric (`15u`), navigation cluster (`3u`), and 4-column numpad (`4u`). |

All keycaps use proportional `Expanded(flex: N)` sizing. Narrower containers gracefully collapse navigation/numpad sections before risking horizontal overflow.

## Windows & macOS Conventions (`DesktopKeyboardPlatform`)

Switch between `DesktopKeyboardPlatform.windows` and `DesktopKeyboardPlatform.macos` programmatically or live via the header toggle (`showPlatformToggle: true`):

- **Windows**: `Ctrl`, `Win`, `Alt`, `AltGr`, `Menu`, `Esc`, `Backspace`, `Enter`, `PrtSc`, `ScrLk`, `Pause`, `Num`.
- **macOS**: `fn`, `⌃ control`, `⌥ option`, `⌘ command`, `esc`, `delete`, `return`, `F13`–`F15`, `clear`.

AltGr character mappings defined per locale in `VKeyboardLayouts` (e.g. `de_DE` `AltGr+E` → `€`, `AltGr+Q` → `@`) resolve automatically when `AltGr` is active.

## Modifiers, Navigation, and Shortcuts

- **Locks & LEDs**: Caps Lock, Num Lock (toggles numpad digits vs navigation), and Scroll Lock display active LED indicators.
- **Navigation & Word Editing**: Arrow keys, `Home`, `End`, `PgUp`, `PgDn`, `Insert`, `Delete`, `Shift + Arrow` selection expansion, `Ctrl + Arrow` word jump, and `Ctrl + Backspace` / `Ctrl + Delete` word deletion.
- **Built-in Editing Combos**: `Ctrl+A` (select all), `Ctrl+C` (copy), `Ctrl+X` (cut), `Ctrl+V` (paste), and `Win+V` / `Ctrl+Shift+V` (open clipboard history).
- **Physical Keyboard Support**: `VKeyboardConfig.hardwareKeyboardFallback` keeps hardware keyboard input active alongside on-screen clicks.

### Custom Shortcuts (`VKeyboardShortcuts`)

Wrap subtrees with `VKeyboardShortcuts` to intercept custom `LogicalKeySet` combinations, media keys, OS function keys, or override default clipboard callbacks:

```dart
VKeyboardShortcuts(
  shortcuts: {
    LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyS): () {
      saveDocument();
    },
  },
  onMedia: (intent) => handleMediaKey(intent),
  onMetaKey: () => debugPrint('Meta key tapped'),
  onMenuKey: () => debugPrint('Context menu key tapped'),
  onFunctionKey: (logicalKey) => debugPrint('Function key: ${logicalKey.keyLabel}'),
  child: child!,
);
```

## Responsive Sizing Notes

`KeyboardMetrics` adapts keyboard height dynamically across laptop/macOS windows, tablets, and large external monitors:

- Large desktop monitors (`width >= 1800 && height >= 960`, such as 1080p, 27" 2K/QHD, and 4K) scale key row heights generously for comfortable touch targets while capping vertical height proportionally.
- Laptop displays (such as 13"–16" MacBook screens) and landscape tablets stay in compact landscape ratios (~32%–35% of screen height) so forms and dialogs remain visible above the keyboard.
- Non-F-row 5-row layouts (`layout60`, `layout65`) share the same canonical baseline height as `standard` and `number` layouts on desktop and tablet targets, preventing vertical layout shifts when focusing between field types.
- Override defaults explicitly in `VKeyboardConfig` (`keyboardHeight`, `keyboardHeightFactor`, `minKeyboardHeight`, `maxKeyboardHeight`, `keyHeight`, `maxKeyboardWidth`).

---

See also: [Customization](./customization.md) · [Architecture](./architecture.md)
