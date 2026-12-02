# Getting Started

This guide walks through installing `flutter_v_keyboard`, wrapping your widget tree in `VKeyboardScope`, connecting fields with `VTextField`, and driving the keyboard programmatically with `VKeyboardController`.

## Installation

Requirements:

- Flutter `>=3.22.0`
- Dart `>=3.4.0 <4.0.0`

Add the package to your project:

```bash
flutter pub add flutter_v_keyboard
```

## Setup with `VKeyboardScope`

Place `VKeyboardScope` near the root of your app (typically inside `MaterialApp.builder`). When a descendant `VTextField` gains focus, `VKeyboardScope` animates the virtual keyboard in at the bottom and expands `MediaQuery.viewInsets.bottom` so `Scaffold` content adjusts without activating the host OS keyboard.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_v_keyboard/flutter_v_keyboard.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      builder: (context, child) => VKeyboardScope(
        config: const VKeyboardConfig(
          hideOnDone: true,
          closeOnOutsideTap: true,
          scrollFocusedIntoView: true,
        ),
        child: child!,
      ),
      home: const SignInPage(),
    );
  }
}
```

### Scope Options

- `floating: true` overlays the keyboard without modifying `MediaQuery.viewInsets.bottom`.
- `renderKeyboard: false` preserves session attachment and controller state without rendering the bottom overlay (useful when embedding `DesktopFullKeyboard` or `KeyboardView` manually in a custom layout).
- `theme` overrides the visual theme; when omitted, `VKeyboardScope` derives one from the ambient `ThemeData` via `VKeyboardTheme.fromTheme(Theme.of(context))`.
- `controller` lets you supply and own a custom `VKeyboardController` instance instead of having the scope create one.

## Using `VTextField`

`VTextField` mirrors `TextField` parameters (`controller`, `focusNode`, `decoration`, `style`, `obscureText`, `readOnly`, `maxLines`, `minLines`, `maxLength`, `inputFormatters`, `textInputAction`, `onChanged`, `onSubmitted`, `onEditingComplete`, `onSelectionChanged`) and adds:

- `keyboardType` (`VKeyboardType`)
- `customLayout` (`KeyboardLayout?`, required when `keyboardType` is `VKeyboardType.custom`)
- `config` (`VKeyboardConfig?`, per-field override of the scope config)
- `sensitive` (`bool?`, prevents clipboard history recording)
- `onAction` (`ValueChanged<TextInputAction>?`, notified when an action key fires)

```dart
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _email = TextEditingController();
  final _pin = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            VTextField(
              controller: _email,
              keyboardType: VKeyboardType.email,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            VTextField(
              controller: _pin,
              keyboardType: VKeyboardType.pin,
              textInputAction: TextInputAction.done,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'PIN'),
            ),
          ],
        ),
      ),
    );
  }
}
```

### Focus Traversal and Form Actions

Tapping the keyboard action key delegates to Flutter's `FocusScope` traversal and configured callbacks:

- `TextInputAction.next` moves focus to the next focusable field when `moveFocusOnNext` is `true`.
- `TextInputAction.previous` moves focus backward when `moveFocusOnPrevious` is `true`.
- `TextInputAction.done`, `go`, and `send` invoke `onEditingComplete` / `onSubmitted` when `submitOnDone` is `true` and dismiss the keyboard when `hideOnDone` is `true`.
- `TextInputAction.search` keeps the keyboard visible by default when `maintainFocusOnSearch` is `true`.
- `TextInputAction.newline` or `VKeyboardType.multiline` inserts `\n`.

## Programmatic Control

Retrieve the scope's controller from any descendant `BuildContext`:

```dart
final controller = VKeyboardScope.of(context);

// Hide the active keyboard and unfocus the active field
controller.hide();

// Switch pages ('abc', '123', 'symbols', 'emoji', 'clipboard')
controller.switchPage('symbols');

// Programmatic locale switching
controller.setLocale(VKeyboardLocale.deDE);
controller.nextLayout();

// Open the built-in layout picker overlay
final selectedId = await controller.openLayoutPicker();

// Direct text insertion and clipboard operations
controller.insertText('flutter');
controller.openClipboardHistory();
```

## Platform Notes

- **Mobile (`Android`, `iOS`)**: Suppresses the host soft keyboard (`readOnly: true` internally on the underlying `TextField` with `showCursor: true`) while preserving native cursor dragging, selection handles, and scroll-into-view.
- **Desktop (`macOS`, `Windows`, `Linux`)**: Supports hardware keyboard typing while focused (`hardwareKeyboardFallback: true` by default) and offers full desktop key grids via `DesktopFullKeyboard`. See [Desktop Keyboard](./desktop-keyboard.md).
- **Web**: Runs fully in browser environments. Clipboard history and layout selection persistence automatically use in-memory storage on web targets, while file-backed persistence (`dart:io`) is used on mobile and desktop platforms.

---

Next: [Keyboard Types](./keyboard-types.md) · [Internationalization](./internationalization.md) · [Customization](./customization.md)
