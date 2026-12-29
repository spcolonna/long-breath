import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/delivery/audio/game_audio.dart';
import 'package:long_breath/delivery/feel.dart';
import 'package:long_breath/delivery/providers.dart';
import 'package:long_breath/delivery/widgets/options_sheet.dart';
import 'package:long_breath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Opciones: movimiento reducido y vibración se aplican y se '
      'guardan', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    addTearDown(() => Haptics.enabled = true);

    late bool calmNow;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => MotionScope(child: child!),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                calmNow = calm(context);
                return const Center(child: OptionsButton());
              },
            ),
          ),
        ),
      ),
    );
    expect(calmNow, isFalse);

    await tester.tap(find.byType(OptionsButton));
    await tester.pumpAndSettle();
    expect(find.text('Opciones'), findsOneWidget);

    await tester.tap(find.text('Reducido'));
    await tester.pumpAndSettle();
    expect(calmNow, isTrue);

    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    expect(Haptics.enabled, isFalse);

    final prefs = await SharedPreferences.getInstance();
    final saved = FeelSettings.read(prefs);
    expect(saved.motion, MotionPref.reduced);
    expect(saved.haptics, isFalse);
  });

  testWidgets('Opciones: cada volumen se regula solo y el ícono lo silencia y '
      'lo devuelve', (tester) async {
    tester.view.physicalSize = const Size(960, 1704); // 320 × 568
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final audio = SilentAudio();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [audioProvider.overrideWithValue(audio)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Center(child: OptionsButton())),
        ),
      ),
    );
    await tester.tap(find.byType(OptionsButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Slider).first);
    await tester.pumpAndSettle();
    expect(audio.volumeOf(AudioBus.music), 0.5);
    expect(audio.volumeOf(AudioBus.ambience), 1);

    await tester.tap(find.byTooltip('Música'));
    await tester.pumpAndSettle();
    expect(audio.volumeOf(AudioBus.music), 0);
    await tester.tap(find.byTooltip('Música'));
    await tester.pumpAndSettle();
    expect(audio.volumeOf(AudioBus.music), 0.5);
    expect(audio.volumeOf(AudioBus.sfx), 1);
  });
}
