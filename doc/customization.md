# Customization

Tailor visual styling, runtime geometry and repeat timing, declarative custom layouts, accented long-press alternatives, and custom key widgets.

## Themes

### `VKeyboardTheme`

Supply `theme` to `VKeyboardScope` using a built-in preset or inherit from Material `ThemeData`:

```dart
// Light preset with custom accent
VKeyboardScope(
  theme: VKeyboardTheme.light(accentColor: Colors.teal),
  child: child!,
);

// Dark preset with customized engaged key styling
VKeyboardScope(
  theme: VKeyboardTheme.dark(accentColor: Colors.blue).copyWith(
    activeKeyColor: Colors.blue,
    activeForegroundColor: Colors.white,
    borderRadius: const BorderRadius.all(Radius.circular(10)),
  ),
  child: child!,
);

// Derive from ambient Material ThemeData (includes cross-platform CJK/emoji font fallbacks)
VKeyboardScope(
  theme: VKeyboardTheme.fromTheme(Theme.of(context)),
  child: child!,
);
```

### `DesktopKeyboardThemeData`

Customize standalone `DesktopFullKeyboard` widgets with `DesktopKeyboardThemeData.dark()`, `.light()`, or `.fromVKeyboardTheme(VKeyboardTheme)`. When `DesktopFullKeyboard` is managed via `VKeyboardScope` (`desktopFormFactor`), it automatically adapts from the scope's `VKeyboardTheme`.

## Runtime Configuration (`VKeyboardConfig`)

`VKeyboardConfig` controls sizing, repeat behavior, layout switching, and clipboard options at the `VKeyboardScope` level and can be overridden per `VTextField`:

```dart
VKeyboardScope(
  config: const VKeyboardConfig(
    hideOnDone: true,
    submitOnDone: true,
    moveFocusOnNext: true,
    closeOnOutsideTap: true,
    scrollFocusedIntoView: true,
    enableLongPressDelete: true,
    longPressDeleteDelay: Duration(milliseconds: 350),
    enableKeyRepeat: true,
    keyRepeatDelay: Duration(milliseconds: 400),
    keyRepeatInterval: Duration(milliseconds: 55),
    keyboardHeightFactor: 0.38,
    maxKeyboardWidth: 1000.0,
    numericPadMaxWidth: 480.0,
  ),
  child: child!,
);
```

Key sizing parameters on `VKeyboardConfig`:

- `keyboardHeight`: Explicit fixed content height in logical pixels (overrides dynamic calculation).
- `keyboardHeightFactor`: Target fraction of viewport height.
- `minKeyboardHeight` / `maxKeyboardHeight`: Explicit lower and upper height bounds.
- `keyHeight`: Preferred individual key row height.
- `maxKeyboardWidth`: Maximum content width before horizontal centering.
- `numericPadMaxWidth`: Maximum width for `number`, `decimal`, `phone`, and `pin` pads (`480.0` on screens `>= 1200` wide, `420.0` on tablets, `360.0` on phones by default).

## Declarative Custom Layouts (`KeyboardLayout`)

Define multi-page layouts with `KeyboardLayout` and pass them to `VKeyboardType.custom`:

```dart
final mathLayout = KeyboardLayout(
  id: 'math_pad',
  initialPage: 'main',
  pages: {
    'main': [
      'πθλμσωΔΩ²³'.split('').map(KeyData.char).toList(),
      '√∛±≠≈≤≥∞÷×'.split('').map(KeyData.char).toList(),
      [
        KeyData.shift(flex: 1.5),
        ...'+-=%/()'.split('').map(KeyData.char),
        KeyData.backspace(flex: 1.5),
      ],
      [
        KeyData.switchTo('digits', label: '123', flex: 1.5),
        KeyData.space(),
        KeyData.enter(flex: 2),
      ],
    ],
    'digits': [
      '1234567890'.split('').map(KeyData.char).toList(),
      '+-*/=()[]{}'.split('').map(KeyData.char).toList(),
      [
        KeyData.switchTo('main', label: 'Math', flex: 2),
        KeyData.space(),
        KeyData.backspace(flex: 1.5),
      ],
    ],
  },
);

VTextField(
  keyboardType: VKeyboardType.custom,
  customLayout: mathLayout,
);
```

### Registering Custom Locales Globally

To include a custom layout in runtime switching (`enabledLayouts`, spacebar long-press picker, and `DesktopFullKeyboard` locale selector), register it once with `VKeyboardLayouts`:

```dart
VKeyboardLayouts.register(
  mathLayout,
  displayName: 'Math Symbols',
  shortLabel: 'MATH',
  altGrMap: const {'p': 'π'},
  isLatin: true,
);
```

Once registered, add its `id` to `VKeyboardConfig(enabledLayouts: ['en_US', 'math_pad'])`.

## Long-Press Accented Alternates

Provide alternative characters for any `KeyData.char` key:

```dart
KeyData.char('e', alternates: ['é', 'è', 'ê', 'ë', 'ē'])
```

Holding the key opens a bubble callout above the key so users can pick a variant directly.

## Custom Key Widgets (`KeyData.custom`)

Render arbitrary Flutter widgets inside any row using `KeyData.custom`. Supply `insert` to automatically insert text when tapped, or handle custom actions inside your builder:

```dart
KeyData.custom(
  (context) => const Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.percent, size: 16),
      SizedBox(width: 4),
      Text('15%'),
    ],
  ),
  flex: 1.5,
  insert: '15%',
)
```

Other built-in `KeyData` factories include `KeyData.charWithHint`, `KeyData.symbol`, `KeyData.shift`, `KeyData.backspace`, `KeyData.space`, `KeyData.enter`, `KeyData.switchTo`, `KeyData.clipboardHistory`, `KeyData.spacer`, and desktop helpers `KeyData.modifier`, `KeyData.lock`, `KeyData.nav`, and `KeyData.function`.

---

See also: [Keyboard Types](./keyboard-types.md) · [Clipboard History](./clipboard-history.md)
