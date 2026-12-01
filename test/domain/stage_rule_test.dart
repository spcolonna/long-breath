import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/domain/combat/combat_action.dart';
import 'package:long_breath/domain/combat/combat_engine.dart';
import 'package:long_breath/domain/combat/combat_state.dart';
import 'package:long_breath/domain/model/room.dart';
import 'package:long_breath/infrastructure/file_game_data_loader.dart';

/// Cada etapa trae una regla propia que vale en todas sus peleas: bambú en
/// el bosque, campana en el monasterio y aire fino en la cumbre.
void main() {
  final data = loadGameDataFromDir();
  final engine = CombatEngine(data);
  final stages = data.balance.stages;
  final deck = [
    for (var i = 0; i < 10; i++) CombatCard(uid: i, cardId: 'ge_dang'),
  ];

  CombatState start(
    int stage, {
    bool rule = true,
    String enemy = 'bat',
    RoomRule? room,
  }) => engine
      .start(
        deck: deck,
        enemyId: enemy,
        style: null,
        playerHp: 50,
        seed: 3,
        stage: stage,
        room: room,
        stageRule: rule,
      )
      .state;

  test('cada etapa tiene su regla y no se repiten', () {
    final kinds = [for (final s in stages) s.rule?.kind];
    expect(kinds, [StageRule.bamboo, StageRule.bells, StageRule.thinAir]);
  });

  test('bosque: vos y cada rival arrancan cubiertos por el bambú', () {
    final rule = stages[0].rule!;
    final s = start(0);
    expect(s.player.guard, rule.value);
    expect(s.enemies.map((e) => e.guard), everyElement(rule.enemy));
    expect(s.trial.cover, rule.value);
    expect(s.trial.shown, isTrue);
    // La cobertura del rival es solo para su primer golpe.
    final next = engine.reduce(s, const EndTurn()).state;
    expect(next.player.guard, 0);
  });

  test('monasterio: campana en las peleas sin otra condición', () {
    expect(start(1).trial.room, RoomRule.bell);
    expect(start(1, enemy: 'monk').trial.room, RoomRule.bell);
    // La condición de la sala manda.
    expect(start(1, room: RoomRule.wind).trial.room, RoomRule.wind);
    expect(start(0).trial.room, isNull);
  });

  test('cumbre: aire fino hasta que respirás', () {
    final base = start(2, rule: false);
    final thin = start(2);
    expect(thin.trial.thinAir, stages[2].rule!.value);
    expect(thin.player.breath, base.player.breath - stages[2].rule!.value);
    final breathed = engine
        .reduce(thin, const Breathe(BreatheMode.breath))
        .state;
    expect(breathed.trial.thinAir, 0);
  });

  test('fuera de la subida (lecciones, herramientas) no hay regla', () {
    for (var st = 0; st < stages.length; st++) {
      final s = start(st, rule: false);
      expect(s.trial.cover, 0);
      expect(s.trial.thinAir, 0);
      expect(s.trial.room, isNull);
    }
  });
}
