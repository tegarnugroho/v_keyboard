# virtual_keyboard_example

Interactive example and showcase app for [`flutter_v_keyboard`](https://pub.dev/packages/flutter_v_keyboard).

## Running the Example App

```bash
cd example
flutter run
```

## Regenerating Package Screenshots

Package screenshots in [`../assets/showcase/`](../assets/showcase/) are generated directly from the real Flutter widgets using [`integration_test/showcase_test.dart`](integration_test/showcase_test.dart):

```bash
cd example
flutter test integration_test/showcase_test.dart
```

The script loads Material icon and system/Roboto fonts into `flutter_test`, renders reproducible mobile, multilingual, CJK IME, clipboard history, desktop form-factor, and responsive scenes, and writes the resulting PNGs to `assets/showcase/`.
