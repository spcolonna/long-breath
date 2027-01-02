import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:long_breath/app.dart';
import 'package:long_breath/delivery/controllers/combat_controller.dart';
import 'package:long_breath/delivery/controllers/run_controller.dart';
import 'package:long_breath/delivery/providers.dart';
import 'package:long_breath/delivery/screens/home_screen.dart';
import 'package:long_breath/delivery/widgets/trial_widgets.dart';
import 'package:long_breath/domain/model/game_balance.dart';
import 'package:long_breath/domain/run/run_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Recorre todas las pantallas del juego (cada nodo de las tres etapas, los
/// premios y los eventos) en un teléfono chico y en uno normal, en los dos
/// idiomas y con la letra del sistema al máximo: nada se sale de su lugar ni
/// queda cortado.
void main() {
  for (final lang in ['es', 'en']) {
    for (final (phone, size, top, bottom, scale) in const [
      ('SE', Size(375, 667), 20.0, 0.0, 3.1),
      ('17', Size(402, 874), 62.0, 34.0, 3.1),
    ]) {
      testWidgets('todo entra en un iPhone $phone ($lang, letra ×$scale)', (
        tester,
      ) async {
        // Lo cargado en el recorrido anterior quedó atado a su reloj de prueba.
        rootBundle.clear();
        await tester.runAsync(_loadFonts);
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        tester.view.padding = FakeViewPadding(top: top * 2, bottom: bottom * 2);
        final dispatcher = tester.platformDispatcher
          ..localeTestValue = Locale(lang)
          ..localesTestValue = [Locale(lang)]
          ..textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(dispatcher.clearTextScaleFactorTestValue);

        final found = <String>{};
        var where = 'inicio';
        final old = FlutterError.onError;
        FlutterError.onError = (d) {
          final at = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(
            d
                .toDiagnosticsNode(style: DiagnosticsTreeStyle.error)
                .toStringDeep(),
          );
          final what = d.exceptionAsString().split('\n').first;
          found.add('$where · $what · ${at?[0]}');
        };

        try {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [cinematicsProvider.overrideWithValue(false)],
              child: const LongBreathApp(),
            ),
          );
          for (
            var i = 0;
            i < 60 && find.byType(HomeScreen).evaluate().isEmpty;
            i++
          ) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 50)),
            );
            await tester.pump(const Duration(milliseconds: 100));
          }
          final c = ProviderScope.containerOf(
            tester.element(find.byType(HomeScreen).first),
          );
          final router = GoRouter.of(
            tester.element(find.byType(HomeScreen).first),
          );
          Future<void> show(String path, String name) async {
            where = name;
            router.go(path);
            for (var i = 0; i < 5; i++) {
              await tester.pump(const Duration(milliseconds: 600));
            }
            // Letra que no es la del juego (cae en la del sistema).
            for (final e in find.byType(RichText).evaluate()) {
              final span = (e.widget as RichText).text;
              final family = span.style?.fontFamily;
              if (family == null || family.startsWith('.')) {
                found.add('$name · OTRA FUENTE · ${span.toPlainText()}');
              }
            }
            // Los carteles de la izquierda (turno, altura, sala, camino) no
            // pueden tapar lo que hará el rival.
            Iterable<Element> named(String type) => find
                .byWidgetPredicate((w) => '${w.runtimeType}' == type)
                .evaluate();
            for (final e in named('_IntentBubble')) {
              for (final chip in [
                ...find.byType(TrialChip).evaluate(),
                ...named('_StyleChip'),
                ...named('_Chip'),
              ]) {
                final r = _rect(chip);
                if (r.top < _rect(e).bottom &&
                    r.overlaps(_rect(e).deflate(1))) {
                  found.add(
                    '$name · TAPADO por ${chip.widget.runtimeType} '
                    '${r.right.round()}×${r.bottom.round()} · '
                    'globo ${_rect(e).left.round()}×${_rect(e).top.round()}',
                  );
                }
              }
            }
            // El rival se ve entero: ni bajo el globo ni aplastado.
            final globes = named('_IntentBubble').toList();
            for (final e in named('EnemySprite')) {
              final fig = _rect(e);
              for (final g in globes) {
                final b = _rect(g);
                if (b.left >= fig.right || b.right <= fig.left) continue;
                if (fig.bottom - b.bottom < 60 || b.bottom - fig.top > 10) {
                  found.add(
                    '$name · RIVAL TAPADO · figura ${fig.top.round()}-'
                    '${fig.bottom.round()} · globo hasta ${b.bottom.round()}',
                  );
                }
              }
            }
            // Textos que terminan en puntos suspensivos.
            for (final e in find.byType(RichText).evaluate()) {
              final p = e.renderObject;
              if (p is RenderParagraph && p.hasSize && p.didExceedMaxLines) {
                found.add('$name · CORTADO · ${p.text.toPlainText()}');
              }
            }
          }

          for (final p in [
            '/', '/slots', '/school', '/lessons', '/lessons/climb', //
            '/registry', '/meridians', '/monastery', '/progress',
          ]) {
            await show(p, p);
          }

          final data = c.read(dataProvider);
          final engine = c.read(runEngineProvider);
          final runs = c.read(runControllerProvider.notifier);
          Future<void> at(RunState r, String name) async {
            runs.resume(r);
            if (r.phase == RunPhase.combat) {
              c.read(combatControllerProvider.notifier).start();
              r = c.read(runControllerProvider)!;
            }
            await show(
              r.phase == RunPhase.combat ? '/combat' : routeFor(r),
              name,
            );
          }

          for (var s = 0; s < data.balance.stages.length; s++) {
            var r = engine.debugStart(
              seed: 7 + s,
              stage: s,
              floor: 1,
              weapon: data.weapons.keys.first,
            );
            await at(r, 'mapa $s');
            // La etapa entera, ganando todo.
            for (
              var step = 0;
              step < 60 && engine.available(r).isNotEmpty;
              step++
            ) {
              final id = engine.available(r).last;
              r = engine.enter(r, id);
              final n = r.node(id);
              await at(
                r,
                'etapa $s ${n.type.name} ${n.enemy ?? r.eventId ?? ''}',
              );
              if (r.phase == RunPhase.combat) {
                final won = engine.finishCombat(r, won: true, hp: r.hp);
                await at(won, 'etapa $s premio ${won.phase.name}');
                r = won;
              }
              if (r.phase == RunPhase.stageClear ||
                  r.phase == RunPhase.victory) {
                break;
              }
              r = r.copyWith(phase: RunPhase.map, hp: r.maxHp);
              await at(r, 'etapa $s mapa');
            }
          }

          final base = engine.debugStart(seed: 3, stage: 0, floor: 2);
          for (final e in data.events) {
            await at(
              base.copyWith(phase: RunPhase.event, eventId: e.id),
              'evento ${e.id}',
            );
          }
          for (final k in RewardKind.values) {
            await at(
              base.copyWith(
                phase: RunPhase.reward,
                rewardKind: k,
                rewardAmount: 12,
                rewardOptions: data.cards.keys.take(3).toList(),
                talismanOptions: data.talismans.keys.take(3).toList(),
                weaponOptions: data.weapons.keys.take(3).toList(),
              ),
              'premio ${k.name}',
            );
          }
          await at(base.copyWith(phase: RunPhase.defeat, hp: 0), 'derrota');
          // El router es global: el próximo recorrido arranca en el inicio.
          await show('/', 'inicio');
        } catch (e, st) {
          found.add('$where · EXCEPCIÓN $e\n$st');
        } finally {
          FlutterError.onError = old;
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
        expect(found, isEmpty, reason: found.join('\n'));
      });
    }
  }
}

Future<void> _loadFonts() async {
  for (final (family, files) in [
    (
      'Alegreya',
      [
        'Alegreya-400',
        'Alegreya-Italic',
        'Alegreya-600',
        'Alegreya-700',
        'Alegreya-800',
      ],
    ),
    ('Cormorant', ['CormorantGaramond-600', 'CormorantGaramond-700']),
    ('MaShanZheng', ['MaShanZheng-subset']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }
}

Rect _rect(Element e) {
  final box = e.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}
