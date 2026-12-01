import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/domain/combat/combat_action.dart';
import 'package:long_breath/domain/combat/combat_engine.dart';
import 'package:long_breath/domain/combat/combat_event.dart';
import 'package:long_breath/domain/combat/combat_state.dart';
import 'package:long_breath/domain/model/enemy_def.dart';
import 'package:long_breath/domain/model/enums.dart';
import 'package:long_breath/infrastructure/file_game_data_loader.dart';

/// Cada élite hace una pregunta antes de su golpe fuerte y cada fase de jefe
/// trae un momento firma.
void main() {
  final data = loadGameDataFromDir();
  final engine = CombatEngine(data);
  final punish = data.balance.askPunish;
  final deck = [
    for (var i = 0; i < 10; i++) CombatCard(uid: i, cardId: 'ge_dang'),
  ];

  /// El rival [id] a punto de usar el paso [step] de su fase [phase].
  CombatState at(String id, int step, {int phase = 0, int? hp}) {
    final s = engine
        .start(
          deck: deck,
          enemyId: id,
          style: null,
          playerHp: 80,
          seed: 5,
          stage: 0,
          stageRule: false,
        )
        .state;
    return s.copyWith(
      enemy: s.enemy.copyWith(patternIndex: step, phaseIndex: phase, hp: hp),
    );
  }

  int stepOf(String id, AskKind kind) => data
      .enemy(id)
      .phases
      .first
      .pattern
      .indexWhere((i) => i.ask?.kind == kind);

  test('todos los élites preguntan y todas las fases de jefe tienen momento', () {
    for (final e in data.enemies.values) {
      final asks = [
        for (final p in e.phases)
          for (final i in p.pattern)
            if (i.ask != null) i,
      ];
      switch (e.rank) {
        case EnemyRank.elite:
          expect(asks, isNotEmpty, reason: e.id);
          for (final i in asks) {
            expect(i.kind, IntentKind.attack, reason: e.id);
          }
        case EnemyRank.boss:
          for (final p in e.phases.skip(1)) {
            expect(p.moment, isNotNull, reason: e.id);
          }
        case EnemyRank.common:
          expect(asks, isEmpty, reason: e.id);
      }
    }
  });

  test('cada momento tiene nombre y frase en los dos idiomas', () {
    for (final lang in ['es', 'en']) {
      final c = jsonDecode(
        File('assets/l10n/content/$lang.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final enemies = c['enemies'] as Map<String, dynamic>;
      for (final e in data.enemies.values) {
        for (final (i, p) in e.phases.indexed) {
          if (p.moment == null) continue;
          final m = (enemies[e.id]['moments'] as Map)['$i'] as Map;
          expect(m['name'], isNotEmpty, reason: '$lang ${e.id} $i');
          expect(m['line'], isNotEmpty, reason: '$lang ${e.id} $i');
        }
      }
    }
  });

  test('respondida: el golpe no sale, gana Flujo y el ciclo sigue', () {
    final step = stepOf('bell_keeper', AskKind.breathe);
    var s = at('bell_keeper', step).copyWith(breathesLeft: 1);
    expect(engine.intentView(s).ask?.kind, AskKind.breathe);
    expect(engine.intentView(s).askAnswered, isFalse);
    s = engine.reduce(s, const Breathe(BreatheMode.breath)).state;
    expect(engine.intentView(s).askAnswered, isTrue);
    final r = engine.reduce(s, const EndTurn());
    expect(r.events.whereType<QuestionAnswered>(), hasLength(1));
    expect(r.events.whereType<PlayerHit>(), isEmpty);
    expect(r.state.flow, s.flow + 1);
    final len = data.enemy('bell_keeper').phases.first.pattern.length;
    expect(r.state.enemy.patternIndex, (step + 1) % len);
  });

  test('sin responder: pega más fuerte', () {
    final step = stepOf('bell_keeper', AskKind.breathe);
    final s = at('bell_keeper', step);
    final expected = engine.intentView(s).damage + punish;
    final r = engine.reduce(s, const EndTurn());
    expect(r.events.whereType<QuestionFailed>().single.punish, punish);
    expect(r.events.whereType<PlayerHit>().single.damage, expected);
  });

  test('quieto: no golpearlo responde la pregunta del abanico', () {
    final s = at('fan', stepOf('fan', AskKind.still));
    expect(engine.intentView(s).askAnswered, isTrue);
    final r = engine.reduce(s, const EndTurn());
    expect(r.events.whereType<QuestionAnswered>(), hasLength(1));
  });

  test('progreso por rival: daño, golpes y tipos del turno', () {
    const a = AskDef(AskKind.damage, 10);
    final t = TurnTally.empty.copyWith(
      hurt: TurnTally.bump(const [], 1, 12),
      types: 1 << CardType.fist.index | 1 << CardType.kick.index,
    );
    expect(t.answers(a, 1, guard: 0, stance: Stance.values.first), isTrue);
    expect(t.answers(a, 0, guard: 0, stance: Stance.values.first), isFalse);
    expect(t.typeCount(), 2);
  });

  test('momento del dragón: al despertar te golpea y la Guardia lo frena', () {
    final def = data.enemy('dragon');
    final s0 = at('dragon', 0);
    final at50 = (s0.enemy.maxHp * def.phases[1].hpThreshold!).floor();
    var s = s0.copyWith(enemy: s0.enemy.copyWith(hp: at50 + 1, scales: 0));
    // Una carta de defensa para tener Guardia y una de ataque para cruzar.
    s = engine.reduce(s, PlayCard(s.hand.first.uid)).state;
    expect(s.player.guard, greaterThan(0));
    final attack = data.cards.values.firstWhere(
      (c) => c.type.isAttack && c.damage >= 4 && c.cost <= 1,
    );
    s = CombatState(
      turn: s.turn,
      phase: s.phase,
      handSize: s.handSize,
      breathPerTurn: s.breathPerTurn,
      retainMax: s.retainMax,
      player: s.player.copyWith(breath: 5),
      enemies: s.enemies,
      drawPile: s.drawPile,
      hand: [...s.hand, CombatCard(uid: 99, cardId: attack.id)],
      discard: s.discard,
      exhausted: s.exhausted,
      nextTurnBreathMod: s.nextTurnBreathMod,
      dingbuUsed: s.dingbuUsed,
      breathesLeft: s.breathesLeft,
      turnStructureBonus: s.turnStructureBonus,
      deflectBonusDamage: s.deflectBonusDamage,
      deflectBonusStructure: s.deflectBonusStructure,
      lastTurnEndStance: s.lastTurnEndStance,
      punishPending: s.punishPending,
      formProgress: s.formProgress,
      pendingDiscard: s.pendingDiscard,
      formsCompleted: s.formsCompleted,
      deflects: s.deflects,
      rng: s.rng,
    );
    final r = engine.reduce(s, const PlayCard(99));
    final m = r.events.whereType<BossMoment>().single;
    expect(m.kind, MomentKind.strike);
    expect(m.phase, 1);
    final g = s.player.guard;
    expect(r.state.player.guard, (g - m.value).clamp(0, g));
    expect(r.state.player.hp, s.player.hp - (m.value - g).clamp(0, m.value));
  });
}
