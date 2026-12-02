// Generates the curated README / pub.dev showcase screenshots from real
// package widgets (VKeyboardScope, VTextField, KeyboardView, DesktopFullKeyboard,
// ClipboardHistoryPanel, VKeyboardLayoutPickerPanel, and ExampleApp).
//
// Run from `example/`:
//   flutter test integration_test/showcase_test.dart
//
// Output PNGs are written to ../assets/showcase/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_v_keyboard/flutter_v_keyboard.dart';
import 'package:virtual_keyboard_example/main.dart';

const _accent = Color(0xFF2563EB);

final _outDir = Directory('../assets/showcase').existsSync()
    ? '../assets/showcase'
    : (Directory('assets/showcase').existsSync()
        ? 'assets/showcase'
        : '${Directory.current.path}/assets/showcase');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadShowcaseFonts();
  });

  testWidgets('generate showcase screenshots', (tester) async {
    Directory(_outDir).createSync(recursive: true);

    for (final scene in _scenes()) {
      await _captureScene(tester, scene);
    }
  });
}

Future<void> _loadShowcaseFonts() async {
  final materialFontsDir = _findMaterialFontsDir();
  if (materialFontsDir == null) return;

  final icons = File('${materialFontsDir.path}/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons');
    loader.addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }

  final cachedFontBytes = <Uint8List>[];
  for (final fileName in const [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]) {
    final f = File('${materialFontsDir.path}/$fileName');
    if (f.existsSync()) cachedFontBytes.add(f.readAsBytesSync());
  }
  for (final sysPath in const [
    '/System/Library/Fonts/Hiragino Sans GB.ttc',
    '/System/Library/Fonts/Apple Symbols.ttf',
  ]) {
    final f = File(sysPath);
    if (f.existsSync()) cachedFontBytes.add(f.readAsBytesSync());
  }
  if (cachedFontBytes.isEmpty) return;

  for (final family in const [
    'Roboto',
    '-apple-system',
    'SF Pro Text',
    'SF Pro',
    'Segoe UI',
    'Helvetica Neue',
    'Arial',
    'sans-serif',
    '.AppleSystemUIFont',
  ]) {
    final loader = FontLoader(family);
    for (final bytes in cachedFontBytes) {
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

Directory? _findMaterialFontsDir() {
  // Walk up from `flutter_tester` executable inside `<flutter>/bin/cache/artifacts/...`
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 6; i++) {
    final candidate = Directory('${dir.path}/material_fonts');
    if (candidate.existsSync()) return candidate;
    final binCandidate =
        Directory('${dir.path}/bin/cache/artifacts/material_fonts');
    if (binCandidate.existsSync()) return binCandidate;
    dir = dir.parent;
  }
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    final candidate =
        Directory('$flutterRoot/bin/cache/artifacts/material_fonts');
    if (candidate.existsSync()) return candidate;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Capture runner
// ---------------------------------------------------------------------------

class _Scene {
  _Scene(
    this.name,
    this.size,
    this.build, {
    this.dpr = 2.0,
    this.afterPump,
  });

  final String name;
  final Size size;
  final Widget Function() build;
  final double dpr;
  final Future<void> Function(WidgetTester tester)? afterPump;
}

Future<void> _captureScene(WidgetTester tester, _Scene scene) async {
  final boundaryKey = GlobalKey();
  tester.view.physicalSize = scene.size * scene.dpr;
  tester.view.devicePixelRatio = scene.dpr;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    RepaintBoundary(
      key: boundaryKey,
      child: MediaQuery(
        data: MediaQueryData(size: scene.size, devicePixelRatio: scene.dpr),
        child: scene.build(),
      ),
    ),
  );
  await tester.pumpAndSettle();

  if (scene.afterPump != null) {
    await scene.afterPump!(tester);
    await tester.pumpAndSettle();
  }

  final bytes = await tester.runAsync(() async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: scene.dpr);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  final outPath = '$_outDir/${scene.name}.png';
  File(outPath).writeAsBytesSync(bytes!);
  // ignore: avoid_print
  print('wrote $outPath (${scene.size.width.toInt()}x${scene.size.height.toInt()} @${scene.dpr}x)');
}

// ---------------------------------------------------------------------------
// Curated screenshot collection (8 focused scenes)
// ---------------------------------------------------------------------------

const _portraitSize = Size(400, 580);
const _desktopSize = Size(1240, 730);

List<_Scene> _scenes() => [
      // 1. Hero — Interactive playground app (compact landscape)
      _Scene(
        'hero_playground',
        _desktopSize,
        () => const ExampleApp(
          initialTab: 0,
          initialDarkMode: true,
          initialLayoutId: 'en_US',
          persistLayoutSelection: false,
        ),
        dpr: 1.5,
        afterPump: (tester) async {
          final field = tester.widget<VTextField>(find.byType(VTextField).first);
          field.controller?.value = const TextEditingValue(
            text: 'Deploying v0.3.7 build',
            selection: TextSelection.collapsed(offset: 23),
          );
        },
      ),

      // 2. Standard mobile keyboard (Light theme)
      _Scene(
        'mobile_standard',
        _portraitSize,
        () => const _RealMobileDemo(
          dark: false,
          title: 'New Message',
          fields: [
            _DemoFieldSpec(
              label: 'To',
              initialText: 'release-team@acme.dev',
              type: VKeyboardType.email,
            ),
            _DemoFieldSpec(
              label: 'Message',
              initialText: 'All checks passed on CI.',
              type: VKeyboardType.standard,
              autofocus: true,
            ),
          ],
        ),
      ),

      // 3. Password input + Dark theme
      _Scene(
        'mobile_dark_password',
        _portraitSize,
        () => const _RealMobileDemo(
          dark: true,
          title: 'Account Sign In',
          fields: [
            _DemoFieldSpec(
              label: 'Work Email',
              initialText: 'alex.morgan@acme.dev',
              type: VKeyboardType.email,
            ),
            _DemoFieldSpec(
              label: 'Password',
              initialText: 'correct-horse-92',
              type: VKeyboardType.password,
              obscureText: true,
              autofocus: true,
            ),
          ],
        ),
      ),

      // 4. Numeric & PIN keypad (Light theme)
      _Scene(
        'mobile_numeric_pin',
        _portraitSize,
        () => const _RealMobileDemo(
          dark: false,
          title: 'Confirm Payment',
          fields: [
            _DemoFieldSpec(
              label: 'Amount (USD)',
              initialText: '149.00',
              type: VKeyboardType.decimal,
            ),
            _DemoFieldSpec(
              label: 'Card PIN',
              initialText: '4829',
              type: VKeyboardType.pin,
              obscureText: true,
              autofocus: true,
            ),
          ],
        ),
      ),

      // 5. Multilingual layout + runtime picker
      _Scene(
        'mobile_multilingual',
        _portraitSize,
        () => _RealMobileDemo(
          dark: false,
          title: 'Localization',
          enabledLocales: const [
            VKeyboardLocale.enUS,
            VKeyboardLocale.deDE,
            VKeyboardLocale.frFR,
            VKeyboardLocale.jaJP,
            VKeyboardLocale.koKR,
            VKeyboardLocale.zhCN,
          ],
          defaultLocale: VKeyboardLocale.deDE,
          fields: const [
            _DemoFieldSpec(
              label: 'Localized Greeting',
              initialText: 'Grüße aus München',
              type: VKeyboardType.standard,
              autofocus: true,
            ),
          ],
          onReady: (controller) {
            controller.openLayoutPicker();
          },
        ),
      ),

      // 6. CJK IME candidate selection (zh_CN Pinyin)
      _Scene(
        'cjk_ime',
        _portraitSize,
        () => _RealMobileDemo(
          dark: false,
          title: 'Pinyin Input (zh_CN)',
          enabledLocales: const [
            VKeyboardLocale.enUS,
            VKeyboardLocale.zhCN,
            VKeyboardLocale.zhTW,
            VKeyboardLocale.jaJP,
          ],
          defaultLocale: VKeyboardLocale.zhCN,
          fields: const [
            _DemoFieldSpec(
              label: 'Message',
              initialText: '今天 ',
              type: VKeyboardType.standard,
              autofocus: true,
            ),
          ],
          onReady: (controller) {
            for (final ch in ['n', 'i', 'h', 'a', 'o']) {
              controller.handleKey(KeyData.char(ch));
            }
          },
        ),
      ),

      // 7. Integrated Clipboard History panel
      _Scene(
        'mobile_clipboard',
        _portraitSize,
        () {
          final now = DateTime.now();
          final manager = ClipboardHistoryManager(
            syncSystemClipboard: false,
            storage: InMemoryClipboardHistoryStorage([
              ClipboardHistoryItem(
                id: '1',
                text: 'https://pub.dev/packages/flutter_v_keyboard',
                createdAt: now.subtract(const Duration(minutes: 2)),
                isPinned: true,
              ),
              ClipboardHistoryItem(
                id: '2',
                text: 'flutter pub add flutter_v_keyboard',
                createdAt: now.subtract(const Duration(minutes: 9)),
                isPinned: false,
              ),
              ClipboardHistoryItem(
                id: '3',
                text: 'INV-2026-0418',
                createdAt: now.subtract(const Duration(hours: 1)),
                isPinned: false,
              ),
            ]),
          );
          return _RealMobileDemo(
            dark: false,
            title: 'Order Note',
            clipboardHistory: manager,
            fields: const [
              _DemoFieldSpec(
                label: 'Reference',
                initialText: 'Order ',
                type: VKeyboardType.standard,
                autofocus: true,
              ),
            ],
            onReady: (controller) {
              controller.openClipboardHistory();
            },
          );
        },
      ),

      // 8. Full Desktop Keyboard (100% Full-Size inside ExampleApp)
      _Scene(
        'desktop_keyboard',
        const Size(1240, 790),
        () => const ExampleApp(
          initialTab: 3,
          initialDarkMode: true,
          initialSidebarVisible: false,
          initialDesktopLayoutType: KeyboardLayoutType.layout100,
          initialDesktopPlatform: DesktopKeyboardPlatform.windows,
          initialLayoutId: 'en_US',
          persistLayoutSelection: false,
        ),
        dpr: 1.5,
        afterPump: (tester) async {
          final field = tester.widget<VTextField>(find.byType(VTextField).first);
          field.controller?.value = const TextEditingValue(
            text: 'SELECT id, total FROM orders WHERE status = \'paid\';',
            selection: TextSelection.collapsed(offset: 52),
          );
        },
      ),

      // 9. Responsive comparison across Phone, Tablet, and Desktop
      _Scene(
        'responsive_layouts',
        const Size(1240, 720),
        () => const _ResponsiveComparison(),
        dpr: 1.5,
      ),
    ];

// ---------------------------------------------------------------------------
// Real VKeyboardScope + VTextField mobile demo wrapper
// ---------------------------------------------------------------------------

class _DemoFieldSpec {
  const _DemoFieldSpec({
    required this.label,
    required this.initialText,
    required this.type,
    this.obscureText = false,
    this.autofocus = false,
  });

  final String label;
  final String initialText;
  final VKeyboardType type;
  final bool obscureText;
  final bool autofocus;
}

class _RealMobileDemo extends StatefulWidget {
  const _RealMobileDemo({
    required this.dark,
    required this.title,
    required this.fields,
    this.enabledLocales,
    this.defaultLocale,
    this.clipboardHistory,
    this.onReady,
  });

  final bool dark;
  final String title;
  final List<_DemoFieldSpec> fields;
  final List<VKeyboardLocale>? enabledLocales;
  final VKeyboardLocale? defaultLocale;
  final ClipboardHistoryManager? clipboardHistory;
  final void Function(VKeyboardController controller)? onReady;

  @override
  State<_RealMobileDemo> createState() => _RealMobileDemoState();
}

class _RealMobileDemoState extends State<_RealMobileDemo> {
  late final VKeyboardController _kbController;
  late final List<TextEditingController> _textControllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _kbController = VKeyboardController(
      config: VKeyboardConfig(
        enabledLocales: widget.enabledLocales ?? const [VKeyboardLocale.enUS],
        defaultLocale: widget.defaultLocale,
        persistLayoutSelection: false,
        syncSystemClipboard: false,
        enableClipboardHistory: true,
      ),
      clipboardHistory: widget.clipboardHistory ??
          ClipboardHistoryManager(
            storage: InMemoryClipboardHistoryStorage(),
            syncSystemClipboard: false,
          ),
    );
    _textControllers = widget.fields
        .map((f) => TextEditingController(
              text: f.initialText,
            ))
        .toList();
    _focusNodes = widget.fields.map((_) => FocusNode()).toList();

    for (var i = 0; i < widget.fields.length; i++) {
      _textControllers[i].selection =
          TextSelection.collapsed(offset: widget.fields[i].initialText.length);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final autoIdx = widget.fields.indexWhere((f) => f.autofocus);
      if (autoIdx >= 0) {
        _focusNodes[autoIdx].requestFocus();
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onReady?.call(_kbController);
      });
    });
  }

  @override
  void dispose() {
    _kbController.dispose();
    for (final c in _textControllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.dark;
    final kbTheme = isDark
        ? VKeyboardTheme.dark(accentColor: _accent)
        : VKeyboardTheme.light(accentColor: _accent);

    final cardBg = isDark ? const Color(0xFF161B26) : Colors.white;
    final scaffoldBg =
        isDark ? const Color(0xFF0D1117) : const Color(0xFFF8FAFC);
    final borderColor =
        isDark ? const Color(0xFF283145) : const Color(0xFFCBD5E1);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: scaffoldBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _accent,
          brightness: isDark ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      ),
      builder: (context, child) => VKeyboardScope(
        controller: _kbController,
        theme: kbTheme,
        config: _kbController.config,
        child: child!,
      ),
      home: Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          toolbarHeight: 46,
          backgroundColor: cardBg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: Text(
            widget.title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(height: 1, color: borderColor),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.fields.length; i++) ...[
                Text(
                  widget.fields[i].label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 6),
                VTextField(
                  controller: _textControllers[i],
                  focusNode: _focusNodes[i],
                  keyboardType: widget.fields[i].type,
                  obscureText: widget.fields[i].obscureText,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    filled: true,
                    fillColor: cardBg,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _accent, width: 1.6),
                    ),
                  ),
                ),
                if (i < widget.fields.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Flat neutral responsive comparison (real KeyboardView + DesktopFullKeyboard)
// ---------------------------------------------------------------------------

class _ResponsiveComparison extends StatelessWidget {
  const _ResponsiveComparison();

  @override
  Widget build(BuildContext context) {
    final phoneCtrl = VKeyboardController(
      config: const VKeyboardConfig(persistLayoutSelection: false),
    );
    final tabletCtrl = VKeyboardController(
      config: const VKeyboardConfig(persistLayoutSelection: false),
    );
    final desktopCtrl = VKeyboardController(
      config: const VKeyboardConfig(persistLayoutSelection: false),
    );
    final lightTheme = VKeyboardTheme.light(accentColor: _accent);
    final abc = BuiltinLayouts.qwerty.rowsFor('abc');

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Phone viewport
              SizedBox(
                width: 310,
                child: _ViewportCard(
                  title: 'Mobile · Compact',
                  subtitle: 'Phone QWERTY',
                  child: Column(
                    children: [
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(14),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _StaticFieldPreview(
                                label: 'To',
                                value: 'team@acme.dev',
                              ),
                              SizedBox(height: 12),
                              _StaticFieldPreview(
                                label: 'Note',
                                value: 'flutter_v_keyboard',
                              ),
                            ],
                          ),
                        ),
                      ),
                      KeyboardView(
                        controller: phoneCtrl,
                        theme: lightTheme,
                        metrics: const KeyboardMetrics(
                          height: 225,
                          maxWidth: double.infinity,
                          horizontalPadding: 4,
                          rowSpacing: 5,
                          formFactor: DeviceFormFactor.phone,
                          isLandscape: false,
                        ),
                        rows: abc,
                        bottomSafeArea: 0,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Right column: Tablet on top, Desktop 87% TKL below
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 47,
                      child: _ViewportCard(
                        title: 'Tablet Landscape · Width-Capped & Centered',
                        subtitle: '10"–11" balanced proportions',
                        child: Column(
                          children: [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 10, 16, 6),
                              child: _StaticFieldPreview(
                                label: 'Order Reference',
                                value: 'PO-2026-8841',
                              ),
                            ),
                            const Spacer(),
                            KeyboardView(
                              controller: tabletCtrl,
                              theme: lightTheme,
                              metrics: const KeyboardMetrics(
                                height: 146,
                                maxWidth: 620,
                                horizontalPadding: 8,
                                rowSpacing: 5,
                                formFactor: DeviceFormFactor.tablet,
                                isLandscape: true,
                              ),
                              rows: abc,
                              bottomSafeArea: 0,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      flex: 53,
                      child: _ViewportCard(
                        title: 'Desktop · 87% TKL (DesktopFullKeyboard)',
                        subtitle: 'Edge-to-edge F-row & navigation cluster',
                        child: Column(
                          children: [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 10, 16, 6),
                              child: _StaticFieldPreview(
                                label: 'Terminal Command',
                                value: 'dart pub publish --dry-run',
                              ),
                            ),
                            const Spacer(),
                            Material(
                              type: MaterialType.transparency,
                              child: DesktopFullKeyboard(
                                controller: desktopCtrl,
                                layoutType: KeyboardLayoutType.layout87TKL,
                                platform: DesktopKeyboardPlatform.windows,
                                showHeader: false,
                                isFullWidth: true,
                                height: 185,
                                themeData: DesktopKeyboardThemeData.light(
                                  accentColor: _accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewportCard extends StatelessWidget {
  const _ViewportCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const Spacer(),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _StaticFieldPreview extends StatelessWidget {
  const _StaticFieldPreview({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label:',
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _accent, width: 1.2),
            ),
            child: Text(
              '$value|',
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
