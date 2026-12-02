# Clipboard History

`flutter_v_keyboard` includes a built-in clipboard manager and keyboard panel (`ClipboardHistoryPanel`) with local persistence, OS clipboard synchronization, snippet pinning, search filtering, and sensitive-field protection.

## How It Works

- **Automatic Recording**: Copy and cut actions performed through the virtual keyboard (`Ctrl+C`, `Ctrl+X`, or `ClipboardActions`) are recorded into `ClipboardHistoryManager`.
- **OS Clipboard Sync**: When `syncSystemClipboard` is `true` (default), focusing a `VTextField`, resuming the app, or opening the clipboard panel imports non-empty text from Flutter's system `Clipboard.getData`.
- **Deduplication**: Recording text that already exists moves it to the top of the list and updates its timestamp while preserving existing pin state.
- **Pinning & Eviction**: Pinned items are excluded from the `maxClipboardHistoryItems` cap (default `50`) so critical snippets remain available while older unpinned entries are evicted.
- **Persistence**: Uses `ClipboardHistoryStorage.defaultStorage()` — JSON file storage on `dart:io` platforms (Android, iOS, macOS, Windows, Linux) and in-memory storage on Web.

## Opening Clipboard History

Users can open `ClipboardHistoryPanel` in three ways:

1. **Bottom utility bar button**: Shown automatically on mobile/tablet views and `desktopFormFactor` scopes when `enableClipboardHistory: true` and `showClipboardButton: true`.
2. **Custom key**: Add `KeyData.clipboardHistory()` inside a custom `KeyboardLayout`.
3. **Desktop shortcut or code**: Press `Win+V` / `Ctrl+Shift+V` on `DesktopFullKeyboard` or call `controller.openClipboardHistory()`.

Inside the panel, users can search saved entries, filter by `All`, `Pinned`, or `Recent`, pin/delete items, clear unpinned entries, or tap any card to paste directly at the active field cursor.

## Protecting Sensitive Fields

Passwords and PINs should never enter clipboard history:

- Fields with `keyboardType: VKeyboardType.password`, `VKeyboardType.pin`, or `obscureText: true` are automatically treated as sensitive.
- For other sensitive inputs (such as CVV, recovery codes, or API tokens), set `sensitive: true` explicitly on `VTextField`:

```dart
VTextField(
  controller: _cvvController,
  keyboardType: VKeyboardType.number,
  obscureText: true,
  sensitive: true,
  decoration: const InputDecoration(labelText: 'CVV'),
);
```

## Configuration & Programmatic API

Configure or disable clipboard features via `VKeyboardConfig`:

```dart
VKeyboardScope(
  config: const VKeyboardConfig(
    enableClipboardHistory: true,
    maxClipboardHistoryItems: 50,
    syncSystemClipboard: true,
    showClipboardButton: true,
  ),
  child: child!,
);
```

Access `ClipboardHistoryManager` directly through `VKeyboardController.clipboardHistory`, or supply custom storage (`ClipboardHistoryStorage`, or `InMemoryClipboardHistoryStorage` for tests) when instantiating `VKeyboardController`:

```dart
final kbController = VKeyboardController(
  clipboardHistory: ClipboardHistoryManager(
    storage: InMemoryClipboardHistoryStorage(),
    maxItems: 25,
    syncSystemClipboard: false,
  ),
);
```

---

See also: [Getting Started](./getting-started.md) · [Architecture](./architecture.md)
