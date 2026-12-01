import 'dart:math' as math;

import '../model/awakening_def.dart';
import '../model/enemy_def.dart';
import '../model/enums.dart';
import '../model/room.dart';
import '../model/talisman_def.dart';
import '../rng.dart';

/// Una carta concreta dentro de un mazo (uid único por run).
class CombatCard {
  const CombatCard({required this.uid, required this.cardId, this.upgrades = 0});

  final int uid;
  final String cardId;

  /// Mejoras de la fuente: +N a su daño o a su Guardia.
  final int upgrades;

  Map<String, dynamic> toJson() =>
      {'uid': uid, 'cardId': cardId, 'upgrades': upgrades};

  factory CombatCard.fromJson(Map<String, dynamic> j) => CombatCard(
        uid: j['uid'] as int,
        cardId: j['cardId'] as String,
        upgrades: j['upgrades'] as int? ?? 0,
      );

  @override
  String toString() => '$cardId#$uid';
}

enum CombatPhase { playerTurn, discarding, breather, won, lost }

/// Respiro entre oleadas: un premio chico antes de que entre el siguiente.
enum Breather { rest, focus, fist }

class PlayerCombat {
  const PlayerCombat({
    required this.hp,
    required this.maxHp,
    required this.structure,
    required this.maxStructure,
    required this.guard,
    required this.guardHeight,
    required this.stance,
    required this.breath,
  });

  final int hp;
  final int maxHp;
  final int structure;
  final int maxStructure;
  final int guard;
  final Height? guardHeight;
  final Stance stance;
  final int breath;

  PlayerCombat copyWith({int? hp, int? structure, int? breath, Stance? stance}) =>
      PlayerCombat(
        hp: hp ?? this.hp,
        maxHp: maxHp,
        structure: structure ?? this.structure,
        maxStructure: maxStructure,
        guard: guard,
        guardHeight: guardHeight,
        stance: stance ?? this.stance,
        breath: breath ?? this.breath,
      );
}

class EnemyCombat {
  const EnemyCombat({
    required this.id,
    required this.hp,
    required this.maxHp,
    required this.structure,
    required this.maxStructure,
    required this.guard,
    required this.phaseIndex,
    required this.patternIndex,
    required this.staggered,
    required this.staggerEndsTurn,
    required this.skipNextAction,
    required this.chargeBonus,
    this.scales = 0,
    this.wrath = 0,
    this.parryReady = false,
    this.stolen = 0,
    this.fled = false,
    this.guardBlocks,
    this.thorns = 0,
    this.fury = 0,
    this.furyStep = 0,
    this.phaseTurn = -1,
    this.reaction,
    this.regen = 0,
    this.extraPhase = false,
  });

  final String id;
  final int hp;
  final int maxHp;
  final int structure;
  final int maxStructure;
  final int guard;
  final int phaseIndex;
  final int patternIndex;

  /// Desequilibrado: recibe el doble de daño y pierde la acción anunciada.
  final bool staggered;

  /// Turno del jugador al final del cual se recupera del desequilibrio.
  final int staggerEndsTurn;
  final bool skipNextAction;

  /// Bonus acumulado para su próximo ataque (Carga del Gólem).
  final int chargeBonus;

  /// Escamas que le quedan (resta daño a cada golpe).
  final int scales;

  /// Fuerza acumulada al despertar (León de Piedra).
  final int wrath;

  /// El abanico todavía puede desviar un golpe este turno.
  final bool parryReady;

  /// Jade que te robó en este combate.
  final int stolen;

  /// Se escapó (el combate termina sin vencerlo).
  final bool fled;

  /// Tipo de golpe que frena su Guardia (null = todos). Los otros la esquivan.
  final CardType? guardBlocks;

  /// Espinas que suma a las suyas (élites en los Picos).
  final int thorns;

  /// Furia de la montaña acumulada (suma a cada golpe) y cuánto crece
  /// después de cada acción (0 = en esta etapa no hay furia).
  final int fury;
  final int furyStep;

  /// Turno en que cambió de fase por última vez (una fase por turno; ese
  /// turno no puede caer).
  final int phaseTurn;

  /// Reacción que reemplaza su próxima acción (null: sigue su ciclo).
  final Reaction? reaction;

  /// Vida que recupera antes de cada acción, además de la suya (la segunda
  /// pregunta de un élite en los Picos).
  final int regen;

  /// Jefe de los Picos altos: se levanta una vez más (una fase de más).
  final bool extraPhase;

  EnemyCombat copyWith({
    int? hp,
    int? structure,
    int? phaseIndex,
    int? patternIndex,
    int? scales,
    int? guard,
  }) =>
      EnemyCombat(
        id: id,
        hp: hp ?? this.hp,
        maxHp: maxHp,
        structure: structure ?? this.structure,
        maxStructure: maxStructure,
        guard: guard ?? this.guard,
        phaseIndex: phaseIndex ?? this.phaseIndex,
        patternIndex: patternIndex ?? this.patternIndex,
        staggered: staggered,
        staggerEndsTurn: staggerEndsTurn,
        skipNextAction: skipNextAction,
        chargeBonus: chargeBonus,
        scales: scales ?? this.scales,
        wrath: wrath,
        parryReady: parryReady,
        stolen: stolen,
        fled: fled,
        guardBlocks: guardBlocks,
        thorns: thorns,
        fury: fury,
        furyStep: furyStep,
        phaseTurn: phaseTurn,
        reaction: reaction,
        regen: regen,
        extraPhase: extraPhase,
      );
}

/// Estado inmutable de un combate. Solo el [CombatEngine] produce estados nuevos.
class CombatState {
  const CombatState({
    required this.turn,
    required this.phase,
    required this.handSize,
    required this.breathPerTurn,
    required this.retainMax,
    required this.player,
    required this.enemies,
    this.target = 0,
    required this.drawPile,
    required this.hand,
    required this.discard,
    required this.exhausted,
    required this.nextTurnBreathMod,
    required this.dingbuUsed,
    required this.breathesLeft,
    required this.turnStructureBonus,
    required this.deflectBonusDamage,
    required this.deflectBonusStructure,
    required this.lastTurnEndStance,
    this.lastAttackType,
    required this.punishPending,
    required this.formProgress,
    required this.pendingDiscard,
    required this.formsCompleted,
    required this.deflects,
    required this.rng,
    this.enemyDamagePct = 100,
    this.fistBonus = 0,
    this.talismans = const [],
    this.weapon,
    this.weaponLevel = 0,
    this.weaponEffect,
    this.firstStrike = 0,
    this.chain = 0,
    this.retainedDiscount = 0,
    this.attacksThisTurn = 0,
    this.cardsThisTurn = 0,
    this.chainedStances = 0,
    this.retained = const [],
    this.drawPenalty = 0,
    this.awakened = AwakeningEffect.none,
    this.reserve = const [],
    this.wave = 0,
    this.flow = 0,
    this.breathCharge = 0,
    this.counterReady = false,
    this.counterFree = false,
    this.style,
    this.trial = Trial.none,
    this.tally = TurnTally.empty,
  });

  /// Lo que hiciste en este turno (para las preguntas de los élites).
  final TurnTally tally;

  /// Condición de la sala y reto de la pelea (ver `room.dart`).
  final Trial trial;

  final int turn;
  final CombatPhase phase;
  final int handSize;
  final int breathPerTurn;
  final int retainMax;
  final PlayerCombat player;

  /// Los enemigos que están en escena a la vez (casi siempre uno; dos en
  /// los nodos «a la vez»). Los caídos quedan con Vida 0.
  final List<EnemyCombat> enemies;

  /// A cuál de [enemies] le pegan las cartas.
  final int target;

  /// El enemigo al que apuntás.
  EnemyCombat get enemy => enemies[target];

  /// Índices de los enemigos en escena que siguen en pie.
  List<int> get alive => [
        for (var i = 0; i < enemies.length; i++)
          if (enemies[i].hp > 0) i,
      ];
  final List<CombatCard> drawPile;
  final List<CombatCard> hand;
  final List<CombatCard> discard;
  final List<CombatCard> exhausted;

  /// Ajuste de Aliento para el próximo turno (+desvíos, −Estructura rota).
  final int nextTurnBreathMod;
  final bool dingbuUsed;
  final int breathesLeft;

  /// Bonus a todo daño a Estructura este turno (Hǔ Xiào).
  final int turnStructureBonus;
  final int deflectBonusDamage;
  final int deflectBonusStructure;
  final Stance? lastTurnEndStance;

  /// Tipo del último golpe del jugador (lo copia la guardia espejo).
  final CardType? lastAttackType;

  /// Castigo del Discípulo pendiente para su próximo ataque.
  final bool punishPending;
  final Map<String, int> formProgress;
  final int pendingDiscard;
  final Map<String, int> formsCompleted;
  final int deflects;
  final Rng rng;

  /// Daño de los ataques enemigos según la dificultad (100 = normal).
  final int enemyDamagePct;

  /// Daño extra de los puños por el resto del combate (Puño encadenado).
  final int fistBonus;

  /// Talismanes de la run que acompañan este combate.
  final List<String> talismans;

  /// Arma equipada, su nivel y lo que da (con el bonus de su camino).
  final String? weapon;
  final int weaponLevel;
  final TalismanEffect? weaponEffect;

  /// Pasivas del camino (ver [StyleStats]).
  final int firstStrike;
  final int chain;
  final int retainedDiscount;

  /// Ataques jugados en este turno (Tigre y Serpiente cuentan con esto).
  final int attacksThisTurn;

  /// Cartas jugadas en este turno (talismán Vacío).
  final int cardsThisTurn;

  /// Posturas desde las que ya encadenaste este turno (máscara por índice).
  /// Con las tres, el círculo se cierra.
  final int chainedStances;

  /// Cartas que vienen retenidas del turno anterior (Grulla).
  final List<int> retained;

  /// Cartas menos que se roban el próximo turno (escarcha).
  final int drawPenalty;

  /// Despertares del camino sumados (los que cambian la regla en combate).
  final AwakeningEffect awakened;

  /// Enemigos que esperan su turno en este nodo (oleadas), en orden.
  final List<EnemyCombat> reserve;

  /// Oleada actual (0 = el primero del grupo).
  final int wave;

  /// Flujo (0–[CombatEngine.flowMax]): sube al encadenar, desviar y cerrar
  /// formas; baja con los golpes que entran sin Guardia y los turnos sin
  /// jugar. Cada nivel suma algo (ver [CombatEngine.flowDamage]).
  final int flow;

  /// Pasos hacia la próxima carga de Respirar (0 a
  /// `balance.breatheChargeAt` − 1); las cargas listas son [breathesLeft].
  final int breathCharge;

  /// Contragolpe: un desvío en el turno del rival deja una elección para
  /// este turno (carta gratis, robar o Flujo). Se pierde al terminarlo.
  final bool counterReady;

  /// Contragolpe elegido como carta gratis: la próxima carta no cuesta.
  final bool counterFree;

  /// Camino del héroe (define la Técnica del Camino); null en lecciones.
  final Style? style;

  /// Enemigos del grupo: los caídos, el actual y los que esperan.
  int get waveCount => wave + 1 + reserve.length;

  /// Copia con jugador, enemigos o el enemigo apuntado reemplazados (tests,
  /// herramientas y la arena).
  CombatState copyWith({
    PlayerCombat? player,
    EnemyCombat? enemy,
    List<EnemyCombat>? enemies,
    int? flow,
    int? breathesLeft,
    int? breathCharge,
    bool? counterReady,
    bool? counterFree,
    Style? style,
  }) =>
      CombatState(
        turn: turn,
        phase: phase,
        handSize: handSize,
        breathPerTurn: breathPerTurn,
        retainMax: retainMax,
        player: player ?? this.player,
        enemies: [
          for (final (i, e) in (enemies ?? this.enemies).indexed)
            i == target && enemy != null ? enemy : e,
        ],
        target: target,
        drawPile: drawPile,
        hand: hand,
        discard: discard,
        exhausted: exhausted,
        nextTurnBreathMod: nextTurnBreathMod,
        dingbuUsed: dingbuUsed,
        breathesLeft: breathesLeft ?? this.breathesLeft,
        turnStructureBonus: turnStructureBonus,
        deflectBonusDamage: deflectBonusDamage,
        deflectBonusStructure: deflectBonusStructure,
        lastTurnEndStance: lastTurnEndStance,
        lastAttackType: lastAttackType,
        punishPending: punishPending,
        formProgress: formProgress,
        pendingDiscard: pendingDiscard,
        formsCompleted: formsCompleted,
        deflects: deflects,
        rng: rng,
        enemyDamagePct: enemyDamagePct,
        fistBonus: fistBonus,
        talismans: talismans,
        weapon: weapon,
        weaponLevel: weaponLevel,
        weaponEffect: weaponEffect,
        firstStrike: firstStrike,
        chain: chain,
        retainedDiscount: retainedDiscount,
        attacksThisTurn: attacksThisTurn,
        cardsThisTurn: cardsThisTurn,
        chainedStances: chainedStances,
        retained: retained,
        drawPenalty: drawPenalty,
        awakened: awakened,
        reserve: reserve,
        wave: wave,
        flow: flow ?? this.flow,
        breathCharge: breathCharge ?? this.breathCharge,
        counterReady: counterReady ?? this.counterReady,
        counterFree: counterFree ?? this.counterFree,
        style: style ?? this.style,
        trial: trial,
        tally: tally,
      );

  bool get isOver => phase == CombatPhase.won || phase == CombatPhase.lost;

  CombatCard? handCard(int uid) {
    for (final c in hand) {
      if (c.uid == uid) return c;
    }
    return null;
  }
}

/// Lo que hiciste en el turno en curso: con esto se responden las preguntas
/// de los élites. Se reinicia al empezar cada turno.
class TurnTally {
  const TurnTally({
    this.types = 0,
    this.breathed = false,
    this.forms = 0,
    this.startStance,
    this.hurt = const [],
    this.hits = const [],
  });

  static const empty = TurnTally();

  /// Tipos de ataque usados (máscara por índice de [CardType]).
  final int types;
  final bool breathed;
  final int forms;

  /// Postura con la que empezó el turno.
  final Stance? startStance;

  /// Daño a la Vida y golpes de carta que recibió cada rival (por índice).
  final List<int> hurt;
  final List<int> hits;

  int typeCount() {
    var n = 0;
    for (var m = types; m > 0; m >>= 1) {
      n += m & 1;
    }
    return n;
  }

  int _at(List<int> l, int i) => i < l.length ? l[i] : 0;

  /// Cuánto llevás de la pregunta [a] del rival [i] (para mostrarlo).
  int progress(AskDef a, int i, {required int guard, required Stance stance}) =>
      switch (a.kind) {
        AskKind.variety => typeCount(),
        AskKind.damage => _at(hurt, i),
        AskKind.still => _at(hits, i),
        AskKind.flurry => _at(hits, i),
        AskKind.guard => guard,
        AskKind.breathe => breathed ? 1 : 0,
        AskKind.shift => startStance != null && stance != startStance ? 1 : 0,
        AskKind.form => forms,
      };

  /// La pregunta [a] del rival [i] está respondida.
  bool answers(AskDef a, int i, {required int guard, required Stance stance}) {
    final p = progress(a, i, guard: guard, stance: stance);
    return switch (a.kind) {
      AskKind.still => p == 0,
      AskKind.breathe || AskKind.shift || AskKind.form => p > 0,
      _ => p >= a.value,
    };
  }

  TurnTally copyWith({
    int? types,
    bool? breathed,
    int? forms,
    List<int>? hurt,
    List<int>? hits,
  }) => TurnTally(
    types: types ?? this.types,
    breathed: breathed ?? this.breathed,
    forms: forms ?? this.forms,
    startStance: startStance,
    hurt: hurt ?? this.hurt,
    hits: hits ?? this.hits,
  );

  /// Suma [n] al rival [i] en [l].
  static List<int> bump(List<int> l, int i, int n) => [
    for (var k = 0; k < math.max(l.length, i + 1); k++)
      (k < l.length ? l[k] : 0) + (k == i ? n : 0),
  ];
}
