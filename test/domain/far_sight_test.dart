import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/domain/model/enums.dart';
import 'package:long_breath/domain/model/game_balance.dart';
import 'package:long_breath/domain/model/room.dart';
import 'package:long_breath/domain/run/legacy.dart';
import 'package:long_breath/domain/run/run_engine.dart';
import 'package:long_breath/domain/run/run_state.dart';
import 'package:long_breath/infrastructure/file_game_data_loader.dart';

/// Ver de lejos: lo que hay detrás de cada puerta se calcula igual que al
/// entrar, así que lo que se muestra es lo que sale. Y el puesto de Tío
/// Bao se reconoce por su campanilla.
void main() {
  final run = RunEngine(loadGameDataFromDir('assets/data'));
  final data = run.data;

  // Estandartes y puertas selladas vistos de lejos.
  final farOff = <DoorSign>{};

  String key(MapNodeDef n) => [
    n.id, n.type.name, n.enemy, n.toll.name, n.sign?.name,
    n.reward?.name, n.rule?.name, n.challenge?.name, n.mark?.name,
    n.waves.join('+'), n.scene, n.light,
  ].join('|');

  /// Sube eligiendo puertas distintas según la semilla; en cada fila compara
  /// lo que se veía detrás de la puerta con lo que salió al entrar. Anota
  /// las pistas de los puestos en [shops].
  int climb(int seed, List<DoorSign> shops, {Set<String> threads = const {}}) {
    var looked = 0;
    var r = run.newRun(seed: seed).copyWith(threads: threads);
    for (var guard = 0; guard < 400; guard++) {
      switch (r.phase) {
        case RunPhase.map:
          final doors = run.enterable(r);
          for (final d in run.available(r)) {
            final n = r.node(d);
            if (n.type == NodeType.merchant && n.sign != null) {
              shops.add(n.sign!);
            }
          }
          final id = doors[seed % doors.length];
          final seen = {for (final d in doors) d: run.beyond(r, d)};
          r = run.enter(r, id);
          final after = [for (final x in r.node(id).next) r.node(x)];
          expect([for (final n in seen[id]!) key(n)], [for (final n in after) key(n)],
              reason: 'semilla $seed puerta $id');
          looked += seen[id]!.length;
          for (final l in seen.values) {
            for (final n in l) {
              if (n.sign == DoorSign.banner || n.sign == DoorSign.seal) {
                farOff.add(n.sign!);
              }
            }
          }
        case RunPhase.combat:
          r = run.finishCombat(r, won: true, hp: r.hp);
        case RunPhase.blessing:
          r = run.chooseBlessing(r, r.talismanOptions.first);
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
          r = run.advanceStage(r, awakening: r.awakeningOptions.firstOrNull);
        case RunPhase.victory || RunPhase.defeat:
          return looked;
      }
    }
    fail('la subida no terminó');
  }

  test('lo que se ve detrás de cada puerta es lo que sale al entrar', () {
    var looked = 0;
    for (var seed = 1; seed <= 20; seed++) {
      looked += climb(seed, []);
    }
    expect(looked, greaterThan(200));
    // Se llegan a ver de lejos el élite y el cofre sellado.
    expect(farOff, {DoorSign.banner, DoorSign.seal});
  });

  test('quien conoce a Tío Bao oye su campanilla en cada puesto', () {
    final known = <DoorSign>[];
    final strangers = <DoorSign>[];
    for (var seed = 1; seed <= 30; seed++) {
      climb(seed, known, threads: {'bao_1'});
      climb(seed, strangers);
    }
    expect(known, isNotEmpty);
    expect(known.toSet(), {DoorSign.bells});
    // Sin conocerlo, a veces es humo.
    expect(strangers, contains(DoorSign.smoke));
  });
}
