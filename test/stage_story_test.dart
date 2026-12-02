import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:long_breath/app.dart';
import 'package:long_breath/delivery/controllers/run_controller.dart';
import 'package:long_breath/delivery/providers.dart';
import 'package:long_breath/delivery/widgets/story_scene.dart';
import 'package:long_breath/domain/model/enums.dart';
import 'package:long_breath/domain/run/run_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La historia de cada etapa: quien acompaña habla al empezar, al entrar a
/// la ladera y al umbral, y al vencer al jefe; una sola vez por subida.
void main() {
  test('cada etapa tiene acompañante y sus cuatro momentos, en los dos idiomas', () {
    for (final lang in ['es', 'en']) {
      final data =
          jsonDecode(File('assets/l10n/content/$lang.json').readAsStringSync())
              as Map<String, dynamic>;
      final story = data['stageStory'] as Map<String, dynamic>;
      for (final stage in ['qianyunshan', 'xuankongsi', 'wolongding']) {
        final s = story[stage] as Map<String, dynamic>;
        expect(s['who'], isA<String>(), reason: '$lang $stage');
        for (final beat in ['open', 'ladera', 'umbral', 'close']) {
          final b = s[beat] as Map<String, dynamic>;
          expect((b['text'] as String).length, greaterThan(40));
          expect((b['again'] as String).length, lessThan((b['text'] as String).length));
        }
      }
    }
  });

  testWidgets('Ming abre la etapa y vuelve al entrar al bambusal', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
    }

    await tester.pumpWidget(const ProviderScope(child: LongBreathApp()));
    await settle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final run = container.read(runControllerProvider.notifier);
    run.newRun(Difficulty.normal);
    final r = container.read(runControllerProvider)!;
    run.resume(r.copyWith(phase: RunPhase.map, introShown: 0));
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/map');
    await settle();

    expect(find.byType(StoryScene), findsOneWidget);
    expect(find.textContaining('HERMANO MING'), findsOneWidget);
    await tester.tap(find.byType(StoryScene));
    await settle();
    expect(find.byType(StoryScene), findsNothing);
    expect(container.read(runControllerProvider)!.story, ['0:open']);

    // Al pisar la ladera, otra vez (la primera vez, entera).
    final ladera = container
        .read(runEngineProvider)
        .debugStart(seed: 2, stage: 0, floor: 7);
    run.resume(
      ladera.copyWith(phase: RunPhase.map, introShown: 0, story: ['0:open']),
    );
    await settle();
    expect(find.textContaining('BAMBUSAL'), findsOneWidget);
    expect(find.textContaining('nadie pelea de frente'), findsOneWidget);
    await tester.tap(find.byType(StoryScene));
    await settle();
    final told = container.read(runControllerProvider)!;
    expect(told.story, ['0:open', '0:ladera']);
    // Se guardan con la subida (y una subida vieja arranca sin ninguno).
    expect(RunState.fromJson(told.toJson()).story, told.story);
    expect(RunState.fromJson(told.toJson()..remove('story')).story, isEmpty);

    // En la subida siguiente se cuenta la versión corta.
    run.resume(
      ladera.copyWith(phase: RunPhase.map, introShown: 0, story: ['0:open']),
    );
    await settle();
    expect(find.textContaining('Escuchá las cañas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
