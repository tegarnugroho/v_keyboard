# Keyboard Types

Specify a field's input mode via `VTextField.keyboardType` using `VKeyboardType`. Each type selects a tailored page structure, key set, and input behavior.

## Built-in Types

| Enum Value | Label | Description |
| :--- | :--- | :--- |
| `VKeyboardType.standard` | `QWERTY` | Alphabetic layout with numbers, symbols (`123`, `#+=`), and emoji pages. Default type. |
| `VKeyboardType.text` | `Text` | Alphabetic, numbers, and symbols pages without the emoji switcher key. |
| `VKeyboardType.email` | `Email` | Promotes `@` and `.` keys directly on the main row; suppresses non-Latin IME/auto-fallback. |
| `VKeyboardType.url` | `URL` | Promotes `/`, `.`, and `.com` shortcuts; disables auto-shift and uses Latin keys. |
| `VKeyboardType.password` | `Password` | Full QWERTY tuned for credentials: disables auto-shift, forces Latin keys, marks field sensitive. |
| `VKeyboardType.multiline` | `Multiline` | Full QWERTY where the primary action key inserts a newline (`\n`). |
| `VKeyboardType.number` | `Number` | Compact digits pad (`0`–`9`) with optional right-hand action key. |
| `VKeyboardType.decimal` | `Decimal` | Compact digits pad (`0`–`9`) plus a decimal separator (`.`). |
| `VKeyboardType.phone` | `Phone` | Telephone dialpad (`0`–`9` with letter hints, plus `*`, `#`, `+`). |
| `VKeyboardType.pin` | `PIN` | Large numeric pad tailored for PIN entry; automatically marked `sensitive`. |
| `VKeyboardType.desktop` | `Desktop` | Full desktop layout: either built-in responsive OSK grid or `DesktopFullKeyboard` when `desktopFormFactor` is configured. |
| `VKeyboardType.custom` | `Custom` | Renders the `KeyboardLayout` supplied to `VTextField.customLayout`. |

> **Note:** `VKeyboardType.standard` is used instead of `default` because `default` is a reserved keyword in Dart.

## Behavior Differences

### Numeric Action Key

Numeric and compact pads (`number`, `decimal`, `phone`, `pin`) include a primary action key (`Done`, `Next`, etc.) by default via `VKeyboardConfig.numericActionKey`. Set `numericActionKey: false` in `VKeyboardConfig` to render a pure keypad without an action key.

### Auto-Shift

By default (`VKeyboardConfig.autoShiftFirstLetter: true`), temporary Shift arms automatically on an empty text field and after sentence-ending punctuation (`.`, `!`, `?` followed by space or newline) on `standard`, `text`, and `multiline` fields. Auto-shift is disabled on `email`, `url`, `password`, and `desktop` fields.

### Raw ASCII / Sensitive Fields

For `email`, `url`, `password`, and `pin` fields:

- Non-Latin locales (such as Korean, Japanese, Traditional Chinese Zhuyin, Thai, Russian, and Greek) automatically fall back to Latin QWERTY so ASCII credentials, addresses, and domains can always be entered cleanly.
- Algorithmic IME and syllable composers (Pinyin, Zhuyin, Kana, Hangul, Telex) remain bypassed on these fields.
- `password`, `pin`, and any `VTextField` with `obscureText: true` default to `sensitive: true`, preventing copied or cut text from being saved to clipboard history.

### Formatting and Constraints

All `VTextField` types execute standard Flutter `inputFormatters` and `maxLength` truncation inside `TextInputEngine` before committing updates to the underlying `TextEditingController`. Fields with `readOnly: true` or `enabled: false` still display or suppress interaction accurately without opening mutating edits.

---

See also: [Internationalization](./internationalization.md) · [Custom Layouts & Themes](./customization.md)
