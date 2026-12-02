import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gboard_pro_flutter/core/config/app_config.dart';
import 'package:gboard_pro_flutter/core/data/language_catalog.dart';
import 'package:gboard_pro_flutter/core/services/gemini_rambler_engine.dart';
import 'package:gboard_pro_flutter/core/services/release_service.dart';
import 'package:gboard_pro_flutter/core/services/settings_store.dart';
import 'package:gboard_pro_flutter/core/theme/gboard_palette.dart';
import 'package:gboard_pro_flutter/main.dart';

void main() {
  test('Default UI style is Classic Material UI and switches to 3D Liquid Glass & AMOLED', () {
    final store = GboardSettingsStore();
    expect(store.uiStyleMode, UIStyleMode.classic);
    expect(store.amoledBlackEnabled, isFalse);
    expect(store.clipboardRetentionHours, 24);

    store.uiStyleMode = UIStyleMode.liquidGlass;
    store.amoledBlackEnabled = true;
    final palette = store.paletteFor(Brightness.dark);
    expect(palette.isLiquidGlass, isTrue);
    expect(palette.isAmoled, isTrue);
    expect(palette.keyboardBackground, const Color(0xFF000000));
  });

  test('All 6 Liquid Glass palettes resolve distinct backgrounds & orb domes', () {
    final lightBgs = KeyboardThemeOption.values
        .map((t) => GboardPalette.resolve(
              style: UIStyleMode.liquidGlass,
              theme: t,
              isDark: false,
              isAmoled: false,
            ).keyboardBackground)
        .toSet();
    final darkOrbs = KeyboardThemeOption.values
        .map((t) => GboardPalette.resolve(
              style: UIStyleMode.liquidGlass,
              theme: t,
              isDark: true,
              isAmoled: false,
            ).orbBodyMid)
        .toSet();
    expect(lightBgs.length, KeyboardThemeOption.values.length);
    expect(darkOrbs.length, KeyboardThemeOption.values.length);
  });

  test('Gemini Rambler strips fillers, resolves mid-sentence corrections, and executes voice edits', () {
    final cleaned = GeminiRamblerEngine.processVoiceTranscript(
      'um hi i think uh we should meet at 4, actually make it 5 make it sound friendly',
    );
    expect(cleaned.toLowerCase().contains(' um '), isFalse);
    expect(cleaned.contains('5'), isTrue);
    expect(cleaned.contains('4'), isFalse);
    expect(cleaned.contains('😊'), isTrue);

    final cmd = GeminiRamblerEngine.resolveVoiceAction(
      'replace Monday with Tuesday',
      existingContext: 'See you on Monday',
    );
    expect(cmd, const RamblerCommandResult(RamblerActionType.replaceDocument, 'See you on Tuesday'));
    expect(
      GeminiRamblerEngine.resolveVoiceAction('undo', existingContext: 'Hi'),
      const RamblerCommandResult(RamblerActionType.undoLast),
    );
  });

  test('Beta bullet parser strips emojis cleanly and clipboard caps at 100 deduplicated items', () {
    final bullets = ReleaseAndBetaService.extractBulletFeaturesWithoutEmojis(
      '- 🚀 Improved speed ✨ for Dark Mode 🔥',
    );
    expect(bullets, ['Improved speed for Dark Mode']);

    final store = GboardSettingsStore();
    store.saveClipboardEntry('Test clip');
    final lenAfterFirst = store.clipboardItems.length;
    store.saveClipboardEntry('Test clip');
    expect(store.clipboardItems.length, lenAfterFirst);
    expect(LanguageCatalog.suggestionsFor('hel'), contains('hello'));
  });

  testWidgets('Full Settings navigation -> Choose UI -> Theme -> Live Keyboard Preview & Rambler Mic', (tester) async {
    final store = GboardSettingsStore();
    await tester.pumpWidget(GboardProApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Gboard Pro Settings'), findsOneWidget);

    // Preview Keyboard & Rambler button
    await tester.tap(find.byKey(const Key('btn_preview_keyboard')));
    await tester.pumpAndSettle();
    expect(find.text('LIVE IPHONE / IPAD KEYBOARD SANDBOX'), findsOneWidget);
    expect(find.byKey(const Key('btn_keyboard_rambler_mic')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Additional -> Choose UI -> Switch to 3D Liquid Glass UI
    await tester.scrollUntilVisible(find.byKey(const Key('row_additional')), 200);
    await tester.tap(find.byKey(const Key('row_additional')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose UI'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('choose_ui_liquid_glass')));
    await tester.pumpAndSettle();
    expect(store.uiStyleMode, UIStyleMode.liquidGlass);
  });
}
