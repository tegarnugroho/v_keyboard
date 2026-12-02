# flutter_v_keyboard

[![pub package](https://img.shields.io/pub/v/flutter_v_keyboard.svg)](https://pub.dev/packages/flutter_v_keyboard)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/tegarnugroho/v_keyboard/blob/main/LICENSE)

A customizable virtual keyboard and text-input system for Flutter across Android, iOS, macOS, Windows, Linux, and Web.

`flutter_v_keyboard` pairs `VKeyboardScope` and a drop-in `VTextField` with a Dart text-input engine. It handles cursor positioning, selection replacement, multiline editing, `inputFormatters`, focus traversal, and offline composition/IME directly without invoking the host operating system's software keyboard.

## Showcase

![Interactive playground and live keyboard preview](https://raw.githubusercontent.com/tegarnugroho/v_keyboard/main/assets/showcase/hero_playground.png)

### Mobile, Themes & Field Types

| Standard (Light Theme) | Password (Dark Theme) |
| :---: | :---: |
| ![Standard mobile QWERTY keyboard in light theme](https://raw.githubusercontent.com/tegarnugroho/v_keyboard/main/assets/showcase/mobile_standard.png) | ![Password keyboard and obscured field in dark theme](https://raw.githubusercontent.com/tegarnugroho/v_keyboard/main/assets/showcase/mobile_dark_password.png) |

| Numeric & PIN | Multilingual Switcher |
| :---: | :---: |
| ![PIN and numeric keypad with obscured input](https://raw.githubusercontent.com/tegarnugroho/v_keyboard/main/assets/showcase/mobile_numeric_pin.png) | ![Localized German QWERTZ layout with runtime layout picker](https://raw.githubusercontent.com/tegarnugroho/v_keyboard/main/assets/showcase/mobile_multilingual.png) |

| CJK IME Candidate Bar | Clipboard History |
| :---: | :---: |
| ![Chinese Pinyin candidate bar above the keyboard](https://raw.githubusercontent.com/tegarnugroho/v_keyboard/main/assets/showcase/cjk_ime.png) | ![Integrated clipboard history panel with search and pinned items](https://raw.githubusercontent.com/tegarnugroho/v_keyboard/main/assets/showcase/mobile_clipboard.png) |

### Desktop & Responsive Scaling

![Full desktop 100% keyboard inside interactive workspace](https://raw.githubusercontent.com/tegarnugroho/v_keyboard/main/assets/showcase/desktop_keyboard.png)

![Responsive virtual keyboard across mobile, tablet, and desktop viewports](https://raw.githubusercontent.com/tegarnugroho/v_keyboard/main/assets/showcase/responsive_layouts.png)

## Key Features

- **Drop-in text input**: `VTextField` preserves real cursor movement, drag selection, `TextInputAction` focus traversal, `inputFormatters`, `maxLength`, and automatic `MediaQuery.viewInsets.bottom` avoidance.
- **12 built-in keyboard types**: `standard`, `text`, `email`, `url`, `password`, `multiline`, `number`, `decimal`, `phone`, `pin`, `desktop`, and `custom`.
- **15 international layouts & offline engines**: Includes Latin, Cyrillic, Greek, Thai, Korean 2-Set Hangul, Japanese Kana + voicing, Simplified Chinese Pinyin, Traditional Chinese Zhuyin, and Vietnamese Telex — plus smart Latin fallback on email, URL, and password fields.
- **Desktop OSK form factors**: `DesktopFullKeyboard` supports `60%`, `65%`, `75%`, `87% TKL`, `98%`, and `100%` presets with Windows/macOS key conventions, hardware-style lock LEDs, `Ctrl`/`Cmd` editing shortcuts, and `VKeyboardShortcuts`.
- **Theming & extensibility**: Built-in light/dark presets (`VKeyboardTheme.light`, `.dark`, `.fromTheme`), declarative multi-page `KeyboardLayout` definitions, long-press accented alternates, and custom widget keys (`KeyData.custom`).
- **Clipboard history**: Automatic copy/cut capture, OS clipboard sync, snippet pinning, search filtering, persistent local storage, and automatic exclusion of sensitive fields.

## Installation

```bash
flutter pub add flutter_v_keyboard
```

Or add the dependency manually in `pubspec.yaml`:

```yaml
dependencies:
  flutter_v_keyboard: ^0.3.8
```

## Quick Start

Wrap your app once with `VKeyboardScope` and replace `TextField` with `VTextField`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_v_keyboard/flutter_v_keyboard.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      builder: (context, child) => VKeyboardScope(child: child!),
      home: const FormPage(),
    );
  }
}

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Virtual Keyboard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: VTextField(
          controller: _controller,
          keyboardType: VKeyboardType.standard,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Message',
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}
```

## Usage

### Keyboard Types

Select an input mode per field using `VKeyboardType`:

```dart
VTextField(
  controller: _pinController,
  keyboardType: VKeyboardType.pin,
  obscureText: true,
  textInputAction: TextInputAction.done,
)
```

### Themes

Provide a built-in preset or inherit colors from `ThemeData`:

```dart
VKeyboardScope(
  theme: VKeyboardTheme.dark(accentColor: Colors.blue),
  child: child!,
)
```

### Multi-Language Configuration

Configure active locales in `VKeyboardConfig`. When two or more layouts are enabled, long-pressing the space bar opens the layout picker overlay without stealing field focus:

```dart
VKeyboardScope(
  config: const VKeyboardConfig(
    enabledLocales: [
      VKeyboardLocale.enUS,
      VKeyboardLocale.deDE,
      VKeyboardLocale.jaJP,
      VKeyboardLocale.zhCN,
    ],
    defaultLocale: VKeyboardLocale.enUS,
    persistLayoutSelection: true,
  ),
  child: child!,
)
```

### Desktop Keyboards

Use `desktopFormFactor` in `VKeyboardConfig` for scope-managed `VKeyboardType.desktop` fields, or embed `DesktopFullKeyboard` directly:

```dart
VKeyboardScope(
  config: const VKeyboardConfig(
    desktopFormFactor: KeyboardLayoutType.layout87TKL,
    enabledLocales: VKeyboardLocale.values,
  ),
  child: child!,
)
```

For standalone or docked layouts, place `DesktopFullKeyboard(layoutType: KeyboardLayoutType.layout100, controller: controller)` anywhere in your widget tree.

### Clipboard History & Sensitive Fields

Clipboard history is enabled by default via the bottom utility bar key (or `Win+V` / `Ctrl+Shift+V` on desktop). Password and PIN fields are automatically excluded from history; mark any other confidential field with `sensitive: true`:

```dart
VTextField(
  controller: _tokenController,
  keyboardType: VKeyboardType.text,
  sensitive: true,
)
```

## Documentation

- [Getting Started](https://github.com/tegarnugroho/v_keyboard/blob/main/doc/getting-started.md) — Installation, `VKeyboardScope`, `VTextField`, focus traversal, and controller APIs.
- [Keyboard Types](https://github.com/tegarnugroho/v_keyboard/blob/main/doc/keyboard-types.md) — Built-in field modes, auto-shift, formatters, and Latin fallback behavior.
- [Internationalization](https://github.com/tegarnugroho/v_keyboard/blob/main/doc/internationalization.md) — 15 built-in locales, CJK IME (`CandidateBar`), Hangul, Kana, and Vietnamese Telex.
- [Desktop Keyboard](https://github.com/tegarnugroho/v_keyboard/blob/main/doc/desktop-keyboard.md) — Form factors (`layout60`–`layout100`), Windows/macOS conventions, shortcuts, and responsive sizing.
- [Customization](https://github.com/tegarnugroho/v_keyboard/blob/main/doc/customization.md) — Themes, `VKeyboardConfig`, custom `KeyboardLayout` pages, long-press accents, and `KeyData.custom`.
- [Clipboard History](https://github.com/tegarnugroho/v_keyboard/blob/main/doc/clipboard-history.md) — Persistence, OS sync, pinning, search filtering, and sensitive field rules.
- [Architecture](https://github.com/tegarnugroho/v_keyboard/blob/main/doc/architecture.md) — Internal layers, rendering boundaries, and source layout.
- [API Reference](https://pub.dev/documentation/flutter_v_keyboard/latest/) — Generated Dartdoc reference on pub.dev.

## Platform Support

| Platform | Support | Notes |
| :--- | :--- | :--- |
| **Android** | Supported | File-backed clipboard and layout persistence. |
| **iOS** | Supported | File-backed clipboard and layout persistence. |
| **macOS** | Supported | Hardware keyboard fallback; Windows/macOS key conventions. |
| **Windows** | Supported | Hardware keyboard fallback; Windows virtual-key dispatch. |
| **Linux** | Supported | Hardware keyboard fallback; file-backed persistence. |
| **Web** | Supported | Runs with in-memory clipboard and layout storage. |

**SDK requirements:** Flutter `>=3.22.0` · Dart `>=3.4.0 <4.0.0`.

## Contributing & License

- Explore the full interactive demo in [`example/lib/main.dart`](https://github.com/tegarnugroho/v_keyboard/blob/main/example/lib/main.dart).
- Review release notes in [`CHANGELOG.md`](https://github.com/tegarnugroho/v_keyboard/blob/main/CHANGELOG.md).
- Report issues or contribute on [GitHub](https://github.com/tegarnugroho/v_keyboard/issues).
- Licensed under the [MIT License](https://github.com/tegarnugroho/v_keyboard/blob/main/LICENSE).
