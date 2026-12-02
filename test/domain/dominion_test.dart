import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/domain/model/enums.dart';
import 'package:long_breath/domain/model/game_balance.dart';
import 'package:long_breath/domain/run/legacy.dart';
import 'package:long_breath/domain/run/run_engine.dart';
import 'package:long_breath/domain/run/run_state.dart';
import 'package:long_breath/infrastructure/file_game_data_loader.dart';

/// El dominio de la etapa: la barra se llena ganando peleas y en cada umbral
/// se elige una bendición del lugar, que dura hasta dejar la etapa.
void main() {
  final run = RunEngine(loadGameDataFromDir('assets/data'));
  final data = run.data;
  final dom = data.balance.dominion;

  /// Sube la subida entera ganando todo; anota cada ofrecimiento de
  /// bendición (etapa, dominio, opciones).
  List<(int, int, List<String>)> climb(int seed) {
    final offers = <(int, int, List<String>)>[];
    var r = run.newRun(seed: seed);
    for (var guard = 0; guard < 400; guard++) {
      switch (r.phase) {
        case RunPhase.map:
          r = run.enter(r, run.enterable(r).first);
        case RunPhase.combat:
          r = run.finishCombat(r, won: true, hp: r.hp);
        case RunPhase.blessing:
          offers.add((r.stage, r.dominion, r.talismanOptions));
          r = run.chooseBlessing(r, r.talismanOptions.first);
          expect(run.blessingsTaken(r),
              lessThanOrEqualTo(dom.reached(r.dominion)));
        case RunPhase.talisman:
          r = run.chooseTalisman(r, r.talismanOptions.first);
        case RunPhase.reward when r.rewardKind == RewardKind.upgrade:
          r = run.chooseRewardUpgrade(r, r.deck.firstWhere(run.canUpgrade).uid);
        case RunPhase.reward when r.rewardKind == RewardKind.talisman:
          r = run.chooseRewardTalisman(r, r.talismanOptions.first);
        case RunPhase.reward when r.rewardKind == RewardKind.weapon:
          r = run.chooseRewardWeapon(r, r.weaponOptions.first);
        case RunPhase.reward when r.rewardKind != RewardKind.cards:
          r = run.collectReward(r);
        case RunPhase.reward:
          r = run.chooseReward(r, null);
        case RunPhase.event:
          final ev = data.event(r.eventId!);
          r = run.resolveEvent(
            r,
            ev.options
                .lastWhere((o) => o.duel == null && run.canChoose(r, o))
                .id,
          );
        case RunPhase.master:
          r = run.masterUpgrade(r, r.deck.first.uid);
        case RunPhase.fountain:
          r = run.fountainHeal(r);
        case RunPhase.shrine:
          r = run.choosePath(r, r.pathOptions.first);
        case RunPhase.merchant:
          r = run.leaveShop(r);
        case RunPhase.legacy:
          r = run.chooseLegacy(r, LegacyPick.stat);
        case RunPhase.stageClear:
          final maxHp = r.maxHp;
          final next = run.advanceStage(
            r,
            awakening: r.awakeningOptions.firstOrNull,
          );
          // Las bendiciones se quedan en la etapa vencida.
          expect(next.talismans.where((t) => data.talisman(t).blessing),
              isEmpty);
          expect(next.dominion, 0);
          expect(next.maxHp, maxHp);
          r = next;
        case RunPhase.victory || RunPhase.defeat:
          return offers;
      }
    }
    fail('la subida no terminó');
  }

  test('cada etapa tiene sus bendiciones, que no salen como premio', () {
    for (var st = 0; st < data.balance.stages.length; st++) {
      final own = data.talismans.values.where(
        (t) => t.blessing && t.stage == st,
      );
      expect(own.length, greaterThan(dom.choices), reason: 'etapa $st');
    }
    final r = run.newRun(seed: 1);
    for (final id in [
      ...run.missingTalismans(r),
      ...run.missingTalismans(r, rare: true),
      ...run.missingTalismans(r, boss: true),
      ...run.missingTalismans(r, shop: true),
    ]) {
      expect(data.talisman(id).fleeting, isFalse, reason: id);
    }
  });

  test('una bendición por umbral en cada etapa, de ese lugar', () {
    for (var seed = 1; seed <= 25; seed++) {
      final offers = climb(seed);
      for (var st = 0; st < data.balance.stages.length; st++) {
        final here = offers.where((o) => o.$1 == st).toList();
        expect(here, hasLength(dom.thresholds.length),
            reason: 'semilla $seed etapa $st');
        for (final (i, (_, points, options)) in here.indexed) {
          expect(points, greaterThanOrEqualTo(dom.thresholds[i]));
          expect(options, hasLength(dom.choices));
          expect(options.toSet(), hasLength(options.length));
          for (final id in options) {
            expect(data.talisman(id).stage, st, reason: id);
          }
        }
      }
    }
  });

  test('suma la pelea ganada; el élite, más; huir y el jefe, nada', () {
    var r = run.newRun(seed: 3);
    while (r.phase != RunPhase.map) {
      r = r.phase == RunPhase.legacy
          ? run.chooseLegacy(r, LegacyPick.stat)
          : r.copyWith(phase: RunPhase.map);
    }
    final door = run.enterable(r).map(r.node).firstWhere(
      (n) => n.type == NodeType.combat,
    );
    final inside = run.enter(r, door.id);
    final rank = data.enemy(run.packOf(inside).first).rank;
    final won = run.finishCombat(inside, won: true, hp: inside.hp);
    expect(won.dominion,
        r.dominion + (rank == EnemyRank.elite ? dom.elite : dom.win));
    final fled = run.finishCombat(inside, won: true, hp: inside.hp, fledWith: 0);
    expect(fled.dominion, r.dominion);
    expect(RunState.fromJson(won.toJson()).dominion, won.dominion);
    final feat = run.finishCombat(inside,
        won: true, hp: inside.hp, challengeMet: true);
    expect(feat.dominion, won.dominion + dom.challenge);
  });

  RunState onMap(int seed) {
    var r = run.newRun(seed: seed);
    while (r.phase != RunPhase.map) {
      r = r.phase == RunPhase.legacy
          ? run.chooseLegacy(r, LegacyPick.stat)
          : r.copyWith(phase: RunPhase.map);
    }
    return r;
  }

  test('explorar: resolver un evento sin pelea suma dominio', () {
    final r = onMap(4);
    final event = data.events.firstWhere((e) =>
        !e.ambush &&
        e.options.any((o) =>
            o.duel == null && o.chance == null && o.outcome.duel == null));
    final option = event.options.firstWhere((o) =>
        o.duel == null && o.chance == null && o.outcome.duel == null);
    final at = r.copyWith(phase: RunPhase.event, eventId: event.id);
    if (!run.canChoose(at, option)) return;
    final after = run.resolveEvent(at, option.id);
    expect(after.dominion, r.dominion + dom.explore);
  });

  test('al pasar de etapa se conserva la bendición elegida, y una sola', () {
    final r = onMap(5);
    final own = [
      for (final t in data.talismans.values)
        if (t.blessing && t.stage == 0) t.id,
    ];
    var clear = run.addTalisman(run.addTalisman(r, own[0]), own[1]);
    clear = clear.copyWith(phase: RunPhase.stageClear);
    expect(run.blessingsHeld(clear), [own[0], own[1]]);
    final next = run.advanceStage(clear,
        awakening: clear.awakeningOptions.firstOrNull, keep: own[1]);
    expect(run.blessingsHeld(next), [own[1]]);
    // La que viene de antes no cuenta para los umbrales de la etapa nueva.
    expect(run.blessingsTaken(next), 0);
    expect(
      () => run.advanceStage(clear,
          awakening: clear.awakeningOptions.firstOrNull, keep: 'nada'),
      throwsStateError,
    );
  });
}
