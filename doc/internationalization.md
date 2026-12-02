# Internationalization & Input Engines

`flutter_v_keyboard` ships with 15 built-in locale layouts, runtime switching via the spacebar or optional globe key, persistent selection, and offline composition engines for CJK, Hangul, Kana, and Vietnamese Telex.

## Built-in Locales (`VKeyboardLocale`)

| `VKeyboardLocale` | Layout ID | Display Name | Script / Layout | Composition & Key Notes |
| :--- | :--- | :--- | :--- | :--- |
| `enUS` | `en_US` | English (US) | QWERTY | Standard US keys, `$` currency (default). |
| `enGB` | `en_GB` | English (UK) | QWERTY | UK symbol arrangement, `£` currency. |
| `deDE` | `de_DE` | Deutsch | QWERTZ | Swapped `Y`/`Z`, `ä`, `ö`, `ü`, `ß`, `€`. |
| `frFR` | `fr_FR` | Français | AZERTY | Swapped `A`/`Q`, `Z`/`W`, `é`, `è`, `à`, `ç`, `ù`, `€`. |
| `esES` | `es_ES` | Español | QWERTY | Dedicated `ñ`, `¿`, `¡`, `€`. |
| `nordic` | `nordic` | Nordic | QWERTY | `å`, `ä`, `ö`, `æ`, `ø`, `€`/`kr`. |
| `trTR` | `tr_TR` | Türkçe | Turkish Q | `ğ`, `ü`, `ş`, `ı`, `ö`, `ç`, `₺`, dotted/dotless casing (`i ↔ İ`, `ı ↔ I`). |
| `ruRU` | `ru_RU` | Русский | ЙЦУКЕН | Full Cyrillic alphabet, `₽`. |
| `elGR` | `el_GR` | Ελληνικά (Greek) | Greek | Full Greek alphabet, `€`. |
| `koKR` | `ko_KR` | 한국어 | 2-Set Hangul (두벌식) | Algorithmic `HangulComposer`, `₩`. |
| `jaJP` | `ja_JP` | 日本語 | JIS Kana | `JapaneseImeEngine` + `KanaComposer` (`゛`, `゜`), `¥`. |
| `zhCN` | `zh_CN` | 简体中文 | Pinyin | `PinyinImeEngine`, fullwidth punctuation (`，`, `。`, `、`), `¥`. |
| `zhTW` | `zh_TW` | 繁體中文 | Zhuyin (注音) | `ZhuyinImeEngine`, Bopomofo + tone marks. |
| `thTH` | `th_TH` | ภาษาไทย | Kedmanee (เกษมณี) | Thai alphabet, vowels, tone marks, Thai numerals, `฿`. |
| `viVN` | `vi_VN` | Tiếng Việt | Telex QWERTY | Algorithmic `TelexComposer`, diacritics, `₫`. |

## Configuration

Enable multiple languages in `VKeyboardConfig` using the type-safe `enabledLocales` list (or `enabledLayouts` for custom registered string IDs):

```dart
VKeyboardScope(
  config: const VKeyboardConfig(
    enabledLocales: [
      VKeyboardLocale.enUS,
      VKeyboardLocale.deDE,
      VKeyboardLocale.frFR,
      VKeyboardLocale.jaJP,
      VKeyboardLocale.zhCN,
    ],
    defaultLocale: VKeyboardLocale.enUS,
    persistLayoutSelection: true,
    showGlobeKey: false,
    openPickerOnTap: true,
  ),
  onLayoutChanged: (layoutId) {
    debugPrint('Switched to $layoutId');
  },
  child: child!,
);
```

To enable every built-in language, pass `enabledLocales: VKeyboardLocale.values`.

### Switching at Runtime

- **Space bar long-press**: When two or more layouts are enabled, holding the space bar opens `VKeyboardLayoutPickerPanel`. It is rendered directly inside `VKeyboardScope` (no `Navigator` route required), keeping focus on the active field.
- **Space bar indicator**: Displays the active locale name when multiple layouts are enabled and briefly announces newly selected layouts.
- **Optional globe key**: Set `showGlobeKey: true` to show a dedicated switcher button in the bottom utility bar. With `openPickerOnTap: true` (default), tapping opens the picker; set `openPickerOnTap: false` to cycle layouts directly.
- **Persistence**: When `persistLayoutSelection` is `true`, the chosen layout ID is saved via `LayoutSelectionStorage` (JSON file on IO platforms, in-memory on web) and restored on startup.

## Input Composition Engines

All engines run purely offline in Dart with no platform-channel dependencies.

### CJK IME & `CandidateBar`

When `enableImeCandidates` is `true` (default), `zh_CN` (`PinyinImeEngine`), `zh_TW` (`ZhuyinImeEngine`), and `ja_JP` (`JapaneseImeEngine`) buffer keystrokes into `controller.composingText` and populate `controller.candidates`.

- Tapping a candidate in `CandidateBar` commits it to the active field via `controller.commitCandidate(...)`.
- Pressing `Space` commits the top candidate (when `commitOnSpace` applies).
- Pressing `Enter` commits the raw composing string if desired.
- Adjust the candidate strip height and result cap via `VKeyboardConfig.candidateBarHeight` and `maxImeCandidates`.

### Korean 2-Set Hangul (`ko_KR`)

`HangulComposer` handles Unicode Hangul syllable composition (`ㅎ` + `ㅏ` + `ㄴ` → `한`), compound vowels (`ㅗ` + `ㅏ` → `ㅘ`), compound batchim (`달` + `ㄱ` → `닭`), automatic batchim splitting on following vowels (`간` + `ㅏ` → `가나`), and step-by-step backspace decomposition (`닭` → `달` → `다` → `ㄷ`).

### Japanese Kana Voicing (`ja_JP`)

`KanaComposer` applies dakuten (`゛`) and handakuten (`゜`) voicing marks directly to Kana characters (`か` + `゛` → `が`, `は` + `゜` → `ぱ`), both inside the active `composingText` buffer and in committed text, and decomposes marks on backspace (`が` → `か`).

### Vietnamese Telex (`vi_VN`)

`TelexComposer` applies vowel transformations (`aa` → `â`, `aw` → `ă`, `ee` → `ê`, `oo` → `ô`, `ow` → `ơ`, `uw`/`w` → `ư`, `uow` → `ươ`, `dd` → `đ`), tone marks (`s`, `f`, `r`, `x`, `j`, `z` to strip tone), toggle-to-undo on repeated modifiers, modern orthographic tone placement (`việt`, `toán`, `thương`), and step-by-step backspace decomposition.

## Smart Latin Auto-Fallback

Non-Latin locales (`VKeyboardLocale.isLatin == false`: `ru_RU`, `el_GR`, `ko_KR`, `ja_JP`, `zh_TW`, `th_TH`) automatically fall back to Latin QWERTY when the focused field has type `VKeyboardType.email`, `VKeyboardType.url`, or `VKeyboardType.password`. Registered custom layouts can set `isLatin: false` in `VKeyboardLayouts.register(...)` for the same behavior.

---

See also: [Keyboard Types](./keyboard-types.md) · [Custom Layouts](./customization.md)
