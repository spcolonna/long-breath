import 'true_summit.dart';
import 'dart:math' as math;

import '../combat/combat_state.dart';
import '../model/card_def.dart';
import '../model/enemy_def.dart';
import '../model/enums.dart';
import '../model/event_def.dart';
import '../model/game_balance.dart';
import '../model/game_data.dart';
import '../model/meta_bonus.dart';
import '../model/room.dart';
import '../model/talisman_def.dart';
import '../rng.dart';
import 'ascent.dart';
import 'daily.dart';
import 'feats.dart';
import 'ghost.dart';
import 'legacy.dart';
import 'memorial.dart';
import 'path_gen.dart';
import 'run_state.dart';
import 'threads.dart';

/// Reglas de la run: mapa, recompensas, santuario, eventos, talismanes,
/// mercader, maestro errante y fuente de meditación.
class RunEngine {
  RunEngine(this.data);

  final GameData data;

  /// La run empieza como novicio; el camino se elige en el santuario.
  /// [meta]: los dones de la escuela (reinos y meridianos).
  RunState newRun({
    required int seed,
    Difficulty difficulty = Difficulty.normal,
    int pico = 0,
    List<String> locked = const [],
    MetaBonus meta = MetaBonus.none,
    Ghost? ghost,
    Memorial? memorial,
    Legacy? legacy,
    Set<String> threads = const {},
    Set<String> known = const {},
    bool trueSummit = false,
  }) {
    final starter = data.starterDeck;
    final hp = data.balance.difficulty(difficulty).playerHp +
        data.balance.picoMods(pico).playerHp +
        meta.maxHp;
    // El mapa sale de la misma semilla: la subida entera es reproducible.
    final fixed = data.balance.fixedMap;
    final map = fixed ?? const <MapNodeDef>[];
    final rng = Rng.seeded(seed);
    var r = RunState(
      difficulty: difficulty,
      pico: pico,
      style: null,
      hp: hp,
      maxHp: hp,
      deck: [
        for (var i = 0; i < starter.length; i++)
          CombatCard(uid: i, cardId: starter[i]),
      ],
      nextUid: starter.length,
      phase: RunPhase.map,
      currentNode: null,
      visited: const [],
      rewardOptions: const [],
      rng: rng,
      map: map,
      locked: locked,
      meta: meta,
      jade: meta.startJade,
      rerollsLeft: meta.rerolls,
      ghost: ghost,
      memorial: memorial,
      threads: threads,
      known: known,
      trueSummit: trueSummit,
    );
    if (fixed == null) r = _openDepth(r, 0);
    if (meta.upgradedStarters > 0) {
      final (pool, rng2) =
          r.rng.shuffle([for (final c in r.deck) if (canUpgrade(c)) c.uid]);
      r = r.copyWith(rng: rng2);
      for (final uid in pool.take(meta.upgradedStarters)) {
        r = _upgrade(r, uid);
      }
    }
    if (meta.startTalisman > 0) {
      // Un talismán a elección antes del primer nodo.
      final (shuffled, rng3) = r.rng.shuffle(missingTalismans(r, rare: false));
      final options = shuffled.take(data.balance.talismanChoices).toList();
      if (options.isNotEmpty) {
        r = r.copyWith(
          phase: RunPhase.talisman,
          talismanOptions: options,
          rng: rng3,
        );
      }
    }
    // La herencia va primero; el don de la escuela queda esperando.
    if (legacy != null) {
      r = r.copyWith(phase: RunPhase.legacy, legacy: legacy);
    }
    return r;
  }

  /// El legado del discípulo de [last] (la subida anterior, ganada o
  /// perdida), o null si no hubo ninguna.
  Legacy? legacyOf(Ascent? last) {
    final def = data.balance.legacy;
    if (last == null || !def.enabled) return null;
    final far = last.stage >= def.hpStage;
    return Legacy(
      n: last.n,
      card: data.cards.containsKey(last.keepsake) ? last.keepsake : null,
      upgrades: last.keepsakeUp * def.upgradePct ~/ 100,
      maxHp: far ? def.maxHp : 0,
      jade: far ? 0 : def.jade,
    );
  }

  /// Tomar la herencia: la carta entra al mazo o se suman los números.
  /// Después, el talismán de los meridianos si había, o el mapa.
  RunState chooseLegacy(RunState r, LegacyPick pick) {
    final l = r.legacy;
    if (r.phase != RunPhase.legacy || l == null) {
      throw StateError('No hay legado');
    }
    final next = r.talismanOptions.isEmpty ? RunPhase.map : RunPhase.talisman;
    return switch (pick) {
      LegacyPick.card when l.card != null => r.copyWith(
          deck: [
            ...r.deck,
            CombatCard(uid: r.nextUid, cardId: l.card!, upgrades: l.upgrades),
          ],
          nextUid: r.nextUid + 1,
          phase: next,
        ),
      LegacyPick.card => throw StateError('El legado no trae carta'),
      LegacyPick.stat => r.copyWith(
          maxHp: r.maxHp + l.maxHp,
          hp: r.hp + l.maxHp,
          jade: r.jade + l.jade,
          phase: next,
        ),
    };
  }

  // -------------------------------------------------------------- sendero

  /// El evento del cofre sellado: solo tras la senda oculta.
  static const sealedChest = 'sealed_chest';

  /// Tira las puertas de la profundidad [depth] de la etapa actual y las
  /// suma al mapa (colgando de [parent], la sala recién entrada). Lo que
  /// había más arriba de una puerta abandonada (retirada) se descarta.
  RunState _openDepth(RunState r, int depth, {MapNodeDef? parent}) {
    final st = stageOf(r);
    final b = data.balance;
    final trail = [for (final id in r.visited) r.node(id)];
    var rest = 0;
    for (final n in trail.reversed) {
      if (n.type == NodeType.combat) break;
      rest++;
    }
    final kept = [
      for (final n in r.map)
        if (n.depth < depth) n,
    ];
    final elites = {
      for (final n in kept)
        if (n.enemy != null && data.enemy(n.enemy!).rank == EnemyRank.elite)
          n.enemy!,
    };
    final detour = kept.any(
      (n) =>
          n.enemy != null &&
          n.depth < st.floors.length &&
          st.floors[n.depth].elite > 0 &&
          data.enemy(n.enemy!).rank == EnemyRank.elite,
    );
    final recent = <String>{
      for (final n in trail.reversed
          .where((n) => n.type == NodeType.combat)
          .take(2))
        ...n.foes,
    };
    final every = b.merchantEvery;
    final due = r.nextMerchantAt > 0 ? r.nextMerchantAt : every;
    final fought =
        r.combatsSinceMerchant + (parent?.type == NodeType.combat ? 1 : 0);
    final merchantDue = every > 0 &&
        parent?.type != NodeType.merchant &&
        (fought >= due ||
            (r.stageMerchants == 0 && depth + 1 >= b.path.merchantBy));
    final (doors, rng) = rollDoors(
      st.floors,
      DoorContext(
        depth: depth,
        restStreak: rest,
        fights: trail.where((n) => n.type == NodeType.combat).length,
        masterOffered: kept.any((n) => n.type == NodeType.master),
        detourOffered: detour,
        merchantDue: merchantDue,
        usedElites: elites,
        recent: recent,
        rules: b.path,
      ),
      r.rng,
      scenes: st.scenesAt(depth),
      lights: st.lights,
      packable: packable,
    );
    r = r.copyWith(rng: rng);
    final (paid, r2) = _assignRewards(r, doors, parent);
    final lit = [
      for (final d in paid) d.withLight(
          timeOfDay(
            d.light,
            depth,
            st.floors.length,
            act: st.acts.length == 3 ? st.actAt(depth) : null,
          ),
        ),
    ];
    final rewarded = _assignTolls(
      r2,
      _assignMarks(r2, _assignTrials(r2, lit, depth), depth, kept),
      depth,
      kept,
    );
    final ids = [for (final d in rewarded) d.id];
    return r2.copyWith(
      map: [
        for (final n in kept)
          n.id == parent?.id
              ? n.withNext(ids)
              : n.depth == depth - 1
              ? n.withNext(const [])
              : n,
        ...rewarded,
      ],
    );
  }

  /// La luz de una puerta según la altura de la etapa: de mañana al pie
  /// (sin ocaso), el atardecer dorado cerca del jefe (sin alba). La niebla
  /// puede estar a cualquier hora; nunca es de noche.
  /// Con tres tramos, la hora va con el tramo: falda de mañana, ladera al
  /// mediodía, umbral al atardecer.
  static String? timeOfDay(String? light, int depth, int depths, {int? act}) {
    if (light == null || depths <= 1) return light;
    final f = act != null ? act / 2 : depth / (depths - 1);
    if (f < 0.4 && light == 'ocaso') return 'alba';
    if (f >= 0.7 && light == 'alba') return 'ocaso';
    return light;
  }

  /// El tramo de cada puerta y la pista que se ve desde él. El élite que se
  /// puede esquivar queda tras la cuesta empinada; a veces una pelea común
  /// queda tras un puente de peaje (y paga con talismán); con llave, puede
  /// abrirse la senda oculta al cofre sellado. Siempre queda un sendero
  /// llano. Con su propio generador, como las condiciones de sala.
  List<MapNodeDef> _assignTolls(
    RunState r,
    List<MapNodeDef> doors,
    int depth,
    List<MapNodeDef> kept,
  ) {
    final def = data.balance.tolls;
    final floors = stageOf(r).floors;
    // Pisos de una sola puerta (santuario, guardián, fuente, jefe): puntos
    // fijos, se ven tal cual. El maestro también (signOf da null).
    if (depth >= floors.length || floors[depth].maxWidth < 2) return doors;
    var rng = Rng.seeded(r.rng.state ^ 0x7011 + depth * 15485863);
    int roll(int max) {
      final (v, next) = rng.nextInt(max);
      rng = next;
      return v;
    }

    bool common(MapNodeDef d) =>
        d.type == NodeType.combat &&
        d.enemy != null &&
        data.enemy(d.enemy!).rank == EnemyRank.common;
    DoorSign? signOf(MapNodeDef d) => switch (d.type) {
      NodeType.combat when !common(d) => DoorSign.banner,
      NodeType.combat => roll(100) < 65 ? DoorSign.tracks : DoorSign.voices,
      NodeType.event => roll(2) == 0 ? DoorSign.voices : DoorSign.smoke,
      // Quien ya conoce a Tío Bao reconoce su campanilla.
      NodeType.merchant =>
        roll(2) == 0 && !r.threads.contains('${threadBao}_1')
            ? DoorSign.smoke
            : DoorSign.bells,
      _ => null,
    };
    var out = [
      for (final d in doors)
        d.type == NodeType.combat && !common(d)
            ? d.withToll(PathToll.breath, def.breath, DoorSign.banner)
            : d.withSign(signOf(d)),
    ];
    if (depth < def.fromDepth || depth >= floors.length - 3) return out;

    // Puente de peaje: solo si queda otra pelea común por el sendero
    // llano (sin jade no se esquiva pelear ni se queda sin camino).
    final commons = [
      for (var i = 0; i < out.length; i++)
        if (common(out[i]) && out[i].mark == null) i,
    ];
    final freeFights = out.where(common).length;
    if (commons.isNotEmpty &&
        freeFights >= 2 &&
        roll(100) < def.jadeChanceAt(r.stage)) {
      final i = commons[roll(commons.length)];
      out[i] = out[i]
          .withReward(RewardKind.talisman)
          .withToll(PathToll.jade, def.jadeAt(r.stage), out[i].sign);
    }

    // Senda oculta: una puerta de más, si hay llave y lugar. No en las
    // filas que obligan a pelear (todas peleas).
    final secrets = kept.where((n) => n.toll == PathToll.key).length;
    if (r.keys > 0 &&
        out.length < 3 &&
        out.any((d) => d.type != NodeType.combat) &&
        secrets < def.secretMax &&
        roll(100) < def.secretChance) {
      final letter = String.fromCharCode('a'.codeUnitAt(0) + out.length);
      out = [
        ...out,
        MapNodeDef(
          id: 'f${depth + 1}$letter',
          type: NodeType.event,
          next: const [],
          scene: out.first.scene,
          light: out.first.light,
          toll: PathToll.key,
          tollCost: 1,
          sign: DoorSign.seal,
        ),
      ];
    }
    return out;
  }

  /// Si alcanza para pagar el tramo hasta [id].
  bool canPay(RunState r, String id) {
    final n = r.node(id);
    return switch (n.toll) {
      PathToll.jade => r.jade >= n.tollCost,
      PathToll.key => r.keys >= n.tollCost,
      _ => true,
    };
  }

  /// Puertas a las que se puede ir ahora (con el tramo pagable).
  List<String> enterable(RunState r) =>
      [for (final id in available(r)) if (canPay(r, id)) id];

  /// La tablilla del caído en esta fila de esta etapa, si la hay.
  bool memorialAt(RunState r, int depth) =>
      r.memorial != null &&
      r.memorial!.stage == r.stage &&
      r.memorial!.depth == depth;

  /// Lo que la memoria de la escuela deja en las puertas: la revancha en
  /// la fila donde cayó el discípulo anterior y los atajos de Shuang (uno
  /// cada tanto por capítulo leído de su hilo). Con su propio generador,
  /// como las condiciones de sala.
  List<MapNodeDef> _assignMarks(
    RunState r,
    List<MapNodeDef> doors,
    int depth,
    List<MapNodeDef> kept,
  ) {
    final def = data.balance.rooms;
    var out = doors;
    final foe = r.memorial?.foe;
    if (memorialAt(r, depth) && foe != null && data.enemies.containsKey(foe)) {
      final rank = data.enemy(foe).rank;
      bool fight(MapNodeDef d) =>
          d.type == NodeType.combat &&
          d.enemy != null &&
          !isGhostFoe(d.enemy!);
      final i = [
        out.indexWhere((d) => fight(d) && d.foes.contains(foe)),
        out.indexWhere((d) => fight(d) && data.enemy(d.enemy!).rank == rank),
      ].firstWhere((i) => i >= 0, orElse: () => -1);
      if (i >= 0) {
        final d = out[i];
        out = [
          for (final (j, x) in out.indexed)
            j == i
                ? x.withMark(
                    NodeMark.revenge,
                    enemy: d.foes.contains(foe) ? null : foe,
                  )
                : x,
        ];
      }
    }
    final chapters = chapterOf(r.threads, threadShuang);
    final placed = kept.where((n) => n.mark == NodeMark.shuang).length;
    final cap = math.min(def.shuangMax, chapters);
    if (chapters > 0 &&
        placed < cap &&
        depth >= def.fromDepth &&
        depth < stageOf(r).floors.length - 2) {
      var rng = Rng.seeded(r.rng.state ^ 0x5B0A + depth * 104729);
      final (roll, next) = rng.nextInt(100);
      rng = next;
      final open = [
        for (final (j, d) in out.indexed)
          if (d.mark == null &&
              d.type == NodeType.combat &&
              d.enemy != null &&
              data.enemy(d.enemy!).rank == EnemyRank.common)
            j,
      ];
      if (roll < def.shuangChance * chapters && open.isNotEmpty) {
        final (pick, _) = rng.nextInt(open.length);
        out = [
          for (final (j, x) in out.indexed)
            j == open[pick] ? x.withMark(NodeMark.shuang) : x,
        ];
      }
    }
    return out;
  }

  /// La condición y el reto de cada puerta de pelea común. Usa su propio
  /// generador (sacado del de la subida, sin avanzarlo) para no cambiar el
  /// resto de la montaña.
  List<MapNodeDef> _assignTrials(
    RunState r,
    List<MapNodeDef> doors,
    int depth,
  ) {
    final def = data.balance.rooms;
    if (depth < def.fromDepth) return doors;
    final stages = data.balance.stages;
    final bamboo = r.stage < stages.length &&
        stages[r.stage].rule?.kind == StageRule.bamboo;
    var rng = Rng.seeded(r.rng.state ^ 0x5A1A + depth * 7919);
    int roll(int max) {
      final (v, next) = rng.nextInt(max);
      rng = next;
      return v;
    }

    return [
      for (final d in doors)
        if (d.type != NodeType.combat ||
            d.enemy == null ||
            data.enemy(d.enemy!).rank != EnemyRank.common)
          d
        else
          () {
            RoomRule? rule;
            if (roll(100) < def.ruleChanceAt(r.stage)) {
              final options = [
                RoomRule.wind,
                RoomRule.bell,
                if (d.waves.isNotEmpty) RoomRule.bridge,
                // La niebla solo en los caminos con niebla.
                if (d.light == 'niebla') ...[RoomRule.fog, RoomRule.fog],
                RoomRule.rain,
                // En el bosque, el bambú esconde emboscadas.
                if (bamboo)
                  for (var i = 0; i < def.ambushWeight; i++) RoomRule.ambush,
              ];
              rule = options[roll(options.length)];
            }
            Challenge? challenge;
            if (roll(100) < def.challengeChanceAt(r.stage)) {
              challenge = Challenge.values[roll(Challenge.values.length)];
            }
            return d.withTrial(rule, challenge);
          }(),
    ];
  }

  /// El premio que muestra cada puerta de pelea común: sin repetir entre
  /// las puertas y con cartas si ya se va una racha sin ellas.
  (List<MapNodeDef>, RunState) _assignRewards(
    RunState r,
    List<MapNodeDef> doors,
    MapNodeDef? parent,
  ) {
    final def = data.balance.combatRewards;
    final streak = r.cardlessStreak +
        (parent?.reward != null && parent!.reward != RewardKind.cards ? 1 : 0);
    var forceCards = streak >= def.maxWithoutCards;
    final used = <RewardKind>{};
    final out = <MapNodeDef>[];
    final free = r.copyWith(cardlessStreak: 0);
    var rng = r.rng;
    for (final d in doors) {
      final common = d.type == NodeType.combat &&
          d.enemy != null &&
          data.enemy(d.enemy!).rank == EnemyRank.common;
      if (!common) {
        out.add(d);
        continue;
      }
      RewardKind kind;
      if (forceCards) {
        kind = RewardKind.cards;
        forceCards = false;
      } else {
        var tries = 0;
        do {
          final (k, next) =
              _rollRewardKind(free.copyWith(rng: rng), allowTalisman: true);
          kind = k;
          rng = next;
        } while (used.contains(kind) && ++tries < 4);
      }
      used.add(kind);
      out.add(d.withReward(kind));
    }
    return (out, r.copyWith(rng: rng));
  }

  /// Salas que tiene la etapa actual (la última es su jefe).
  int depthsOf(RunState r) => stageOf(r).floors.length;

  /// Salas ya pisadas en la etapa (0 = al pie).
  int climbed(RunState r) => r.visited.length;

  /// Metros a los que está el discípulo: de la base a la cima de la etapa,
  /// según las salas pisadas.
  int altitudeOf(RunState r) {
    final (from, to) = stageOf(r).altitude;
    final n = depthsOf(r);
    return n <= 0 ? from : from + ((to - from) * climbed(r) / n).round();
  }

  /// La sala [n] es el jefe de la etapa (no hay puertas después).
  bool _isBossRoom(MapNodeDef n) =>
      n.type == NodeType.combat &&
      n.enemy != null &&
      data.enemy(n.enemy!).rank == EnemyRank.boss;

  /// Puede ir en grupo: los comunes que no se escapan.
  bool packable(String id) {
    final e = data.enemy(id);
    return e.rank == EnemyRank.common &&
        !e.phases.any((p) => p.pattern.any((i) => i.kind == IntentKind.flee));
  }

  /// Etapa que recorre la run.
  StageDef stageOf(RunState r) => data.balance.stages[r.stage];

  /// El combate actual es el élite opcional de la etapa (el desvío): un
  /// piso que puede ofrecer élite, fuera de los duelos de evento.
  bool atDetour(RunState r) {
    if (r.duel != null || r.currentNode == null) return false;
    final n = r.node(r.currentNode!);
    final floors = stageOf(r).floors;
    return n.type == NodeType.combat &&
        n.depth >= 0 &&
        n.depth < floors.length &&
        floors[n.depth].elite > 0 &&
        data.enemy(n.enemy!).rank == EnemyRank.elite;
  }

  /// La run está en la última etapa: su jefe es la cumbre.
  bool isLastStage(RunState r) => r.stage >= data.balance.stages.length - 1;

  /// El nodo actual es el jefe de la etapa (no tiene nada después).
  bool _atStageBoss(RunState r) {
    if (r.currentNode == null) return false;
    final n = r.node(r.currentNode!);
    // En el sendero, las salas de arriba se abren al entrar: solo el jefe
    // no tiene nada después. Los mapas armados a mano, por sus enlaces.
    return n.depth >= 0 ? _isBossRoom(n) : n.next.isEmpty;
  }

  /// Después de la recompensa: al mapa, o al descanso si se venció al jefe
  /// de una etapa intermedia.
  RunPhase _afterReward(RunState r) =>
      _atStageBoss(r) && !isLastStage(r) ? RunPhase.stageClear : RunPhase.map;

  /// Termina la recompensa: al mapa, o al descanso de la etapa vencida, donde
  /// el camino ofrece sus despertares.
  RunState _leaveReward(RunState r) {
    final phase = _afterReward(r);
    if (phase != RunPhase.stageClear) return _toMap(r);
    final (options, rng) = _rollAwakenings(r);
    final (vows, rng2) = _rollVows(r, rng);
    return r.copyWith(
      phase: phase,
      awakeningOptions: options,
      vowOptions: vows,
      rng: rng2,
    );
  }


  // -------------------------------------------------------------- dominio

  /// Bendiciones que ya se eligieron en esta etapa.
  int blessingsTaken(RunState r) => r.talismans.where((t) {
        final d = data.talisman(t);
        return d.blessing && d.stage == r.stage;
      }).length;

  /// Bendiciones que se tienen (de esta etapa o la que viene de antes): al
  /// pasar de etapa se conserva una sola.
  List<String> blessingsHeld(RunState r) =>
      [for (final t in r.talismans) if (data.talisman(t).blessing) t];

  /// Bendiciones de la etapa actual que todavía no se tienen.
  List<String> missingBlessings(RunState r) => [
        for (final t in data.talismans.values)
          if (t.blessing && t.stage == r.stage && !r.talismans.contains(t.id))
            t.id,
      ];

  /// El dominio alcanzó un umbral cuya bendición todavía no se eligió.
  bool blessingDue(RunState r) =>
      data.balance.dominion.reached(r.dominion) > blessingsTaken(r) &&
      missingBlessings(r).isNotEmpty;

  /// Vuelve al mapa o, si el dominio llegó a un umbral, a elegir la
  /// bendición del lugar. Las opciones salen de su propio generador para no
  /// mover el resto de la subida.
  RunState _toMap(RunState r) {
    if (!blessingDue(r)) return r.copyWith(phase: RunPhase.map);
    final rng = Rng.seeded(r.rng.state ^ 0xB1E55 + r.dominion * 131);
    final (shuffled, _) = rng.shuffle(missingBlessings(r));
    return r.copyWith(
      phase: RunPhase.blessing,
      talismanOptions:
          shuffled.take(data.balance.dominion.choices).toList(),
    );
  }

  /// Elegir la bendición del lugar: dura hasta dejar la etapa.
  RunState chooseBlessing(RunState r, String id) {
    if (r.phase != RunPhase.blessing) throw StateError('No hay bendición');
    if (!r.talismanOptions.contains(id)) {
      throw StateError('Bendición no ofrecida: $id');
    }
    return _toMap(addTalisman(r, id).copyWith(talismanOptions: const []));
  }

  /// El mercader actual está en el camino (no es un nodo del mapa).
  bool isWanderingMerchant(RunState r) =>
      r.phase == RunPhase.merchant &&
      (r.currentNode == null ||
          r.node(r.currentNode!).type != NodeType.merchant);

  /// Despertares del camino que la run todavía no aprendió.
  List<String> missingAwakenings(RunState r) => [
        for (final a in data.balance.statsOf(r.style).awakenings)
          if (!r.awakenings.contains(a.id) && !r.locked.contains(a.id)) a.id,
      ];

  (List<String>, Rng) _rollAwakenings(RunState r) {
    final (shuffled, rng) = r.rng.shuffle(missingAwakenings(r));
    return (shuffled.take(data.balance.awakeningChoices).toList(), rng);
  }

  /// Los votos que ofrece el campamento entre etapas.
  (List<String>, Rng) _rollVows(RunState r, Rng rng) {
    final all = [
      for (final t in data.talismans.values)
        if (t.vow && t.id != r.vow) t.id,
    ];
    final (shuffled, next) = rng.shuffle(all);
    return (shuffled.take(data.balance.vowChoices).toList(), next);
  }

  /// Saca un talismán (y lo que sumaba a la Vida máxima).
  RunState removeTalisman(RunState r, String id) {
    if (!r.talismans.contains(id)) return r;
    final extra = data.talisman(id).effect.maxHp;
    final maxHp = math.max(1, r.maxHp - extra);
    return r.copyWith(
      talismans: [...r.talismans]..remove(id),
      maxHp: maxHp,
      hp: r.hp.clamp(1, maxHp),
    );
  }

  /// Vida que se recupera al pasar a la etapa siguiente.
  int stageHealOf(RunState r) =>
      ((r.maxHp - r.hp) *
              math.min(100, data.balance.stageHeal + r.meta.stageHealPct) /
              100)
          .round();

  /// Subir a la etapa siguiente: cura, mapa nuevo y se empieza desde abajo.
  /// Si el camino ofreció despertares, hay que elegir uno ([awakening]).
  /// El campamento puede dejar un [vow] (opcional) que rige la etapa nueva;
  /// el voto anterior, si había, se cumple y se quita.
  RunState advanceStage(
    RunState r, {
    String? awakening,
    String? vow,
    String? keep,
  }) {
    if (r.phase != RunPhase.stageClear) throw StateError('No hay etapa vencida');
    if (awakening != null
        ? !r.awakeningOptions.contains(awakening)
        : r.awakeningOptions.isNotEmpty) {
      throw StateError('Despertar no ofrecido: $awakening');
    }
    if (vow != null && !r.vowOptions.contains(vow)) {
      throw StateError('Voto no ofrecido: $vow');
    }
    if (keep != null && !blessingsHeld(r).contains(keep)) {
      throw StateError('Bendición que no se tiene: $keep');
    }
    if (r.vow != null) r = removeTalisman(r, r.vow!);
    // Las bendiciones son del lugar: se quedan en la etapa vencida, salvo
    // la que se elige llevar.
    for (final t in [...r.talismans]) {
      if (t != keep && data.talisman(t).blessing) r = removeTalisman(r, t);
    }
    if (vow != null) r = addTalisman(r, vow);
    final next = r.copyWith(
      vow: vow,
      clearVow: vow == null,
      vowOptions: const [],
      awakenings: [...r.awakenings, ?awakening],
      awakeningOptions: const [],
      stage: r.stage + 1,
      stageMerchants: 0,
      stageWins: 0,
      dominion: 0,
      stageJade: 0,
      stageLotus: 0,
      hp: r.hp + stageHealOf(r),
      map: const [],
      visited: const [],
      clearCurrentNode: true,
      phase: RunPhase.map,
    );
    return _openDepth(next, 0);
  }

  /// El desafío del día [day] (aaaammdd): la misma semilla y el mismo camino
  /// para todos, en Normal y sin nada de la partida.
  RunState newDaily(int day) =>
      newRun(seed: dailySeed(day)).copyWith(style: dailyStyle(day), daily: day);

  /// Menú de pruebas: una subida nueva que arranca en la etapa [stage]
  /// (0 = la primera) con el piso [floor] (1 = el primero) por delante. El
  /// camino ya elegido ([style]) y los pisos de abajo, recorridos.
  RunState debugStart({
    required int seed,
    required int stage,
    required int floor,
    Difficulty difficulty = Difficulty.normal,
    int pico = 0,
    Style style = Style.tiger,
    MetaBonus meta = MetaBonus.none,
    Ghost? ghost,
    String? weapon,
    int weaponLevel = 1,
  }) {
    var r = newRun(
      seed: seed,
      difficulty: difficulty,
      pico: pico,
      meta: meta,
      ghost: ghost,
    ).copyWith(style: style, jade: 150);
    if (weapon != null) r = equipWeapon(r, weapon, level: weaponLevel);
    final last = data.balance.stages.length - 1;
    for (var s = 0; s < stage.clamp(0, last); s++) {
      r = advanceStage(r.copyWith(phase: RunPhase.stageClear));
    }
    // Recorre un sendero real hasta la profundidad anterior a la pedida.
    for (var f = 1; f < floor && enterable(r).isNotEmpty; f++) {
      r = enter(r, enterable(r).first).copyWith(phase: RunPhase.map);
    }
    return r;
  }

  /// Nodos a los que se puede avanzar desde la posición actual.
  List<String> available(RunState r) {
    if (r.phase != RunPhase.map) return const [];
    final current = r.currentNode;
    return current == null ? r.starts : r.node(current).next;
  }

  /// Un combate a medias (se cerró la app o el jugador salió) se retoma
  /// desde el mapa, como si todavía no se hubiera entrado a ese nodo.
  RunState retreat(RunState r) {
    if (r.phase != RunPhase.combat) return r;
    // El Primer Discípulo espera en la cumbre: la pelea se retoma ahí.
    if (r.dreamFight) return r;
    // Un duelo a medias vuelve a la escena del evento.
    if (r.duel != null) {
      return r.copyWith(
        phase: RunPhase.event,
        eventId: r.lastEvent!.eventId,
        clearDuel: true,
      );
    }
    final visited = r.visited.sublist(0, r.visited.length - 1);
    // El peaje vuelve: reentrar lo cobra de nuevo.
    final left = r.node(r.visited.last);
    return r.copyWith(
      jade: r.jade + (left.toll == PathToll.jade ? left.tollCost : 0),
      keys: r.keys + (left.toll == PathToll.key ? left.tollCost : 0),
      phase: RunPhase.map,
      visited: visited,
      currentNode: visited.isEmpty ? null : visited.last,
      clearCurrentNode: visited.isEmpty,
    );
  }

  /// El estado al pisar [n], antes de tirar lo de arriba.
  RunState _stepInto(RunState r, MapNodeDef n) => r.copyWith(
    jade: r.jade - (n.toll == PathToll.jade ? n.tollCost : 0),
    keys: r.keys - (n.toll == PathToll.key ? n.tollCost : 0),
    currentNode: n.id,
    visited: [...r.visited, n.id],
    phase: switch (n.type) {
      NodeType.combat => RunPhase.combat,
      NodeType.fountain => RunPhase.fountain,
      NodeType.shrine => RunPhase.shrine,
      NodeType.event => RunPhase.event,
      NodeType.merchant => RunPhase.merchant,
      NodeType.master => RunPhase.master,
    },
  );

  /// Si entrar a [n] tira las puertas de la fila de arriba.
  bool _opensAbove(RunState r, MapNodeDef n) =>
      n.next.isEmpty &&
      n.depth >= 0 &&
      !_isBossRoom(n) &&
      n.depth + 1 < stageOf(r).floors.length;

  /// Lo que espera detrás de la puerta [id]: las puertas de la fila de
  /// arriba, tal como van a salir al entrar (mismo estado, mismo
  /// generador), para verlas de lejos. Vacío si arriba no hay fila.
  List<MapNodeDef> beyond(RunState r, String id) {
    final n = r.node(id);
    if (n.next.isNotEmpty) return [for (final x in n.next) r.node(x)];
    if (!_opensAbove(r, n)) return const [];
    final opened = _openDepth(_stepInto(r, n), n.depth + 1, parent: n);
    return [for (final x in opened.node(id).next) opened.node(x)];
  }

  RunState enter(RunState r, String nodeId) {
    if (!available(r).contains(nodeId)) {
      throw StateError('Nodo no disponible: $nodeId');
    }
    var n = r.node(nodeId);
    if (!canPay(r, nodeId)) {
      throw StateError('Tramo sin pagar: $nodeId');
    }
    var entered = _stepInto(r, n);
    // Las puertas de arriba se tiran al entrar: retirarse y reanudar
    // muestran las mismas.
    if (_opensAbove(r, n)) {
      entered = _openDepth(entered, n.depth + 1, parent: n);
      n = entered.node(nodeId);
    }
    if (n.toll == PathToll.key) return entered.copyWith(eventId: sealedChest);
    if (n.type == NodeType.event) return _rollEvent(entered);
    if (n.type == NodeType.merchant) {
      final b = data.balance;
      final (roll, rng) = entered.rng.nextInt(b.merchantSpread * 2 + 1);
      return _rollShop(
        _baoChapter(entered).copyWith(
          combatsSinceMerchant: 0,
          nextMerchantAt: math.max(1, b.merchantEvery - b.merchantSpread + roll),
          stageMerchants: entered.stageMerchants + 1,
          rng: rng,
        ),
      );
    }
    if (n.type == NodeType.master) return _rollMaster(entered);
    if (n.type != NodeType.shrine) return entered;
    final (shuffled, rng) = entered.rng.shuffle([
      for (final s in Style.values)
        if (!entered.locked.contains(s.name)) s,
    ]);
    // Con el camino ya puesto (el del desafío diario), el santuario lo
    // confirma.
    return entered.copyWith(
      pathOptions: entered.style != null
          ? [entered.style!]
          : shuffled.take(data.balance.pathChoices).toList(),
      rng: rng,
    );
  }

  /// Tomar uno de los caminos que ofrece el santuario.
  RunState choosePath(RunState r, Style style) {
    if (r.phase != RunPhase.shrine) throw StateError('No estás en el santuario');
    if (!r.pathOptions.contains(style)) {
      throw StateError('Camino no ofrecido: ${style.name}');
    }
    return r.copyWith(style: style, pathOptions: const [], phase: RunPhase.map);
  }

  /// Semilla del combate del nodo actual (derivada de la run, reproducible).
  (int, RunState) combatSeed(RunState r) {
    final (seed, rng) = r.rng.nextInt(0x7FFFFFFF);
    return (seed, r.copyWith(rng: rng));
  }

  String enemyOf(RunState r) => r.duel ?? packOf(r).first;

  /// Enemigos del combate actual, en el orden en que entran.
  List<String> packOf(RunState r) => r.dreamFight
      ? const [trueBoss]
      : r.duel != null
      ? [r.duel!]
      : r.node(r.currentNode!).foes;

  /// La sala del combate actual (null en duelos y en el sueño).
  /// Tramo de la etapa en que se pelea ahora (0 fuera del sendero).
  int actOf(RunState r) {
    final n = fightNodeOf(r);
    return n == null || n.depth < 0 ? 0 : stageOf(r).actAt(n.depth);
  }

  MapNodeDef? fightNodeOf(RunState r) =>
      r.dreamFight || r.duel != null || r.currentNode == null
      ? null
      : r.node(r.currentNode!);

  /// Si el grupo del combate actual pelea todo junto (no en oleadas).
  bool togetherOf(RunState r) =>
      !r.dreamFight && r.duel == null && r.node(r.currentNode!).together;

  /// [fledWith]: si el enemigo se escapó, el jade que se llevó (null si
  /// lo venciste). Escapado no deja jade ni loto. [tally]: lo que pasó en
  /// el combate para los hitos (formas y desvíos).
  RunState finishCombat(
    RunState r, {
    required bool won,
    required int hp,
    int? fledWith,
    Map<String, int> tally = const {},
    bool challengeMet = false,
  }) {
    final boss = _atStageBoss(r);
    final elite = !boss && data.enemy(packOf(r).first).rank == EnemyRank.elite;
    final fled = fledWith != null;
    final beaten = won && !fled;
    final flawless = beaten && hp >= r.hp;
    r = r.copyWith(
      challengeJade: 0,
      revengeJade: 0,
      feats: addFeats(r.feats, {
        ...tally,
        if (flawless) Feat.flawless: 1,
        if (beaten && challengeMet) Feat.challenges: 1,
        if (flawless && boss) Feat.flawlessBoss: 1,
        if (beaten && (boss || elite)) Feat.beat(enemyOf(r)): 1,
      }),
    );
    if (!won) return r.copyWith(hp: 0, phase: RunPhase.defeat);
    final b = data.balance;
    final lotus = b.meridians.lotus;
    final detour = elite && atDetour(r);
    // Cumplir el voto (vencer al jefe con él) también paga loto.
    final lotusBase = fled
        ? 0
        : lotus.perCombat +
            (elite ? lotus.elite : 0) +
            (boss ? lotus.boss : 0) +
            (boss && r.vow != null ? lotus.vow : 0);
    final mastery = b.mastery;
    if (boss && isLastStage(r) && r.trueSummit && !r.dreamFight) {
      // El dragón se calma y su sueño se levanta: el caldo de Ming cura
      // todo y la pelea sigue contra el Primer Discípulo.
      final gained = lotusOf(r, lotusBase);
      return r.copyWith(
        hp: r.maxHp,
        phase: RunPhase.combat,
        dreamFight: true,
        lotus: r.lotus + gained,
        lotusGained: gained,
      );
    }
    if (boss && isLastStage(r)) {
      final gained = lotusOf(r, lotusBase + lotus.victory);
      return r.copyWith(
        hp: hp,
        phase: RunPhase.victory,
        lotus: r.lotus + gained,
        lotusGained: gained,
        masteryXp: r.masteryXp +
            mastery.xpFor(elite: elite, boss: true, victory: true),
      );
    }
    if (boss) {
      // Jefe de una etapa intermedia: jade para la etapa que viene.
      r = r.copyWith(jade: r.jade + b.stageJade, jadeGained: b.stageJade);
    } else if (fled) {
      final lost = math.min(r.jade, fledWith);
      r = r.copyWith(jade: r.jade - lost, jadeGained: -lost);
    } else {
      final (rolled, rngJ) = _rollJade(r);
      // El reto de la sala, si se cumplió.
      final bonus = challengeMet ? b.rooms.challengeJadeAt(r.stage) : 0;
      // La revancha del caído anterior.
      final node = fightNodeOf(r);
      final revenge = node?.mark == NodeMark.revenge
          ? b.rooms.revengeJadeAt(r.stage)
          : 0;
      // Llaves: el élite de la cuesta y la revancha.
      r = r.copyWith(
        keys: r.keys +
            (node?.toll == PathToll.breath ? b.tolls.eliteKeys : 0) +
            (node?.mark == NodeMark.revenge ? b.tolls.revengeKeys : 0),
      );
      // Cada enemigo de más en el grupo suma jade.
      final jade = rolled +
          b.packJade * (packOf(r).length - 1) +
          talismanSum(r, (e) => e.winJade) +
          (detour ? b.jadeDetour : 0) +
          bonus +
          revenge;
      r = r.copyWith(
        jade: r.jade + jade,
        jadeGained: jade,
        challengeJade: bonus,
        revengeJade: revenge,
        rng: rngJ,
      );
    }
    final gained = lotusOf(r, lotusBase);
    r = r.copyWith(
      combatsSinceMerchant: r.combatsSinceMerchant + 1,
      lotus: r.lotus + gained,
      lotusGained: gained,
      masteryXp: r.masteryXp +
          (fled ? 0 : mastery.xpFor(elite: elite, boss: boss)),
      stageWins: r.stageWins + 1,
      dominion: r.dominion +
          (fled || boss
              ? 0
              : elite
              ? b.dominion.elite
              : b.dominion.win) +
          (!fled && challengeMet ? b.dominion.challenge : 0),
      stageJade: r.stageJade + math.max(0, r.jadeGained),
      stageLotus: r.stageLotus + gained,
    );
    final healed = math.min(
      r.maxHp,
      hp + talismanSum(r, (e) => e.winHeal) + r.meta.winHeal,
    );
    r = _ghostDrop(r.copyWith(hp: healed));
    // El élite, el jefe y el rival de un duelo dejan elegir un talismán
    // antes del premio (el duelo, con el del camino entre ellos).
    // La pelea de una emboscada paga como un combate común.
    final ambush = r.duel != null &&
        r.lastEvent != null &&
        data.event(r.lastEvent!.eventId).ambush;
    final duel = r.duel != null && !ambush;
    final (talismans, rngT) = elite || boss || (duel && !fled)
        ? _rollTalismans(
            r.rng,
            r,
            b.talismanChoices + r.meta.talismanChoices,
            boss: boss,
            path: duel,
            rare: detour,
          )
        : (const <String>[], r.rng);
    r = r.copyWith(rng: rngT, clearDuel: true);
    // El jefe deja cartas; el que se escapó, también (no hay otro premio).
    // El primer élite sin arma la garantiza.
    final door = r.duel == null && r.currentNode != null
        ? r.node(r.currentNode!).reward
        : null;
    final (kind, rngK) = boss || fled
        ? (RewardKind.cards, r.rng)
        : elite && r.weapon == null && data.weapons.isNotEmpty
        ? (RewardKind.weapon, r.rng)
        : detour
        ? (RewardKind.cards, r.rng)
        : door != null
        ? (_usable(r, door), r.rng)
        : _rollRewardKind(r, allowTalisman: !elite && !duel);
    if (!fled) r = _page(r);
    // El desvío paga con la vitrina: cartas raras o legendarias.
    final offered = detour && kind == RewardKind.cards
        ? _offerRareCards(r.copyWith(rng: rngK))
        : _offer(r.copyWith(rng: rngK), kind);
    return offered.copyWith(
      phase: talismans.isEmpty ? RunPhase.reward : RunPhase.talisman,
      talismanOptions: kind == RewardKind.talisman ? null : talismans,
      cardlessStreak: kind == RewardKind.cards ? 0 : r.cardlessStreak + 1,
    );
  }

  /// A veces el cofre trae una página suelta (la próxima que falta). Se
  /// tira con su propio generador para no mover el resto de la subida.
  RunState _page(RunState r) {
    final b = data.balance;
    final page = nextPage(r.threads);
    final found = r.threadRun.where((t) => t == threadPage).length;
    if (page != null && found < b.pagesPerRun) {
      final (roll, _) = Rng.seeded(r.rng.state ^ 0x5BD1E995).nextInt(100);
      if (roll < b.pagePct) {
        return r.copyWith(
          threads: {...r.threads, page},
          threadRun: [...r.threadRun, threadPage],
          threadLine: page,
        );
      }
    }
    return r.threadLine == null ? r : r.copyWith(clearThreadLine: true);
  }

  /// Los contadores de la subida al terminar, con lo que se llevaba:
  /// despertares y talismanes (para los hitos).
  Map<String, int> finalFeats(RunState r) => {
    ...r.feats,
    for (final a in r.awakenings) Feat.awakening(a): 1,
    for (final t in r.talismans)
      if (!data.talisman(t).fleeting) Feat.talisman(t): 1,
    Feat.talismans:
        r.talismans.where((t) => !data.talisman(t).fleeting).length,
    if (r.talismans.any((t) => data.talisman(t).tier == TalismanTier.boss))
      Feat.bossTalisman: 1,
  };

  /// Vencido el Discípulo Perdido, suelta la carta del caído que lo
  /// llevaba (una sola vez por subida). Si su registro no guardó carta, una
  /// de su camino.
  RunState _ghostDrop(RunState r) {
    final g = r.ghost;
    if (g == null || g.claimedAt != null) return r;
    if (!packOf(r).contains(ghostEnemy)) return r;
    var id = g.card;
    var upgrades = g.upgrades;
    var rng = r.rng;
    if (id == null || !data.cards.containsKey(id)) {
      final pool = [
        for (final c in data.cards.values)
          if (!r.locked.contains(c.id) &&
              (c.pool == (g.style?.name ?? '') ||
                  (g.style == null &&
                      data.balance.rewardPools.contains(c.pool))))
            c.id,
      ];
      if (pool.isEmpty) return r;
      final (picked, next) = _pick(rng, pool);
      id = picked;
      rng = next;
      upgrades = 0;
    }
    final card = id;
    return r.copyWith(
      deck: [
        ...r.deck,
        CombatCard(uid: r.nextUid, cardId: card, upgrades: upgrades),
      ],
      nextUid: r.nextUid + 1,
      rng: rng,
      ghost: g.claim(r.currentNode!, card),
    );
  }

  /// Semillas de loto con el extra del árbol.
  int lotusOf(RunState r, int base) =>
      (base * (100 + r.meta.lotusPct) / 100).round();

  /// Semillas que deja el jade que sobró al terminar la subida: se ofrenda
  /// a la escuela en vez de perderse.
  /// Jade que va al tesoro de la escuela al terminar la subida: todo el que
  /// sobró, si hay edificios para restaurar.
  int schoolJadeOf(RunState r) =>
      data.balance.school.isEmpty ? 0 : math.max(0, r.jade);

  int offeringOf(RunState r) {
    final per = data.balance.meridians.lotus.jadePer;
    return per <= 0 || r.jade <= 0 ? 0 : lotusOf(r, r.jade ~/ per);
  }

  /// Sorteo del premio de un combate común o de élite.
  (RewardKind, Rng) _rollRewardKind(RunState r, {required bool allowTalisman}) {
    final def = data.balance.combatRewards;
    if (r.cardlessStreak >= def.maxWithoutCards) return (RewardKind.cards, r.rng);
    final weights = {
      for (final e in def.weightsAt(r.stage).entries)
        if (e.value > 0 && (allowTalisman || e.key != RewardKind.talisman))
          e.key: e.value,
    };
    final total = weights.values.fold(0, (a, w) => a + w);
    if (total == 0) return (RewardKind.cards, r.rng);
    var (roll, rng) = r.rng.nextInt(total);
    var kind = RewardKind.cards;
    for (final e in weights.entries) {
      if (roll < e.value) {
        kind = e.key;
        break;
      }
      roll -= e.value;
    }
    return (_usable(r, kind), rng);
  }

  /// Si el premio no sirve de nada, se cambia por otro.
  RewardKind _usable(RunState r, RewardKind kind) => switch (kind) {
    RewardKind.tea when r.hp >= r.maxHp => RewardKind.jade,
    RewardKind.upgrade when !r.deck.any(canUpgrade) => RewardKind.cards,
    RewardKind.talisman when missingTalismans(r).isEmpty => RewardKind.jade,
    RewardKind.weapon when !canGainWeapon(r) => RewardKind.jade,
    _ => kind,
  };

  /// Prepara el premio [kind]: cartas y forma, talismanes o una cantidad.
  RunState _offer(RunState r, RewardKind kind) {
    final def = data.balance.combatRewards;
    final cleared = r.copyWith(
      rewardKind: kind,
      rewardOptions: const [],
      clearRewardForm: true,
      rewardAmount: 0,
    );
    switch (kind) {
      case RewardKind.cards:
        return _rollCardReward(cleared);
      case RewardKind.talisman:
        final (options, rng) =
            _rollTalismans(r.rng, r, def.talismanChoices);
        return cleared.copyWith(talismanOptions: options, rng: rng);
      case RewardKind.jade:
        return cleared.copyWith(rewardAmount: def.jadeAt(r.stage));
      case RewardKind.lotus:
        return cleared.copyWith(
          rewardAmount:
              lotusOf(r, data.balance.meridians.lotus.rewardAt(r.stage)),
        );
      case RewardKind.tea:
        return cleared.copyWith(
          rewardAmount: math.max(
            1,
            (r.maxHp * def.teaPctAt(r.stage) / 100).round() + r.meta.teaHeal,
          ),
        );
      case RewardKind.upgrade:
        return cleared.copyWith(rewardAmount: data.balance.fountainUpgrade);
      case RewardKind.weapon:
        final (options, rng) = _rollWeapons(r);
        return cleared.copyWith(weaponOptions: options, rng: rng);
    }
  }

  /// Premio de cartas raras o legendarias (el desvío del élite).
  RunState _offerRareCards(RunState r) {
    final (options, rng) = _rollRareCards(r.rng, r);
    return r.copyWith(
      rewardKind: RewardKind.cards,
      rewardOptions: options,
      clearRewardForm: true,
      rewardAmount: 0,
      rng: rng,
    );
  }

    RunState _rollCardReward(RunState r) {
    final (options, rng) = _rollRewards(
      r.rng,
      r,
      data.balance.rewardChoices + r.meta.rewardChoices,
    );
    final (form, rng2) = _rollForm(rng, r);
    return r.copyWith(
      rewardOptions: options,
      rewardForm: form,
      clearRewardForm: form == null,
      rng: rng2,
    );
  }

  /// Vida que curaría el té del premio (no pasa del máximo).
  int teaHealOf(RunState r) => math.min(r.rewardAmount, r.maxHp - r.hp);

  /// Tomar el premio que no se elige (jade, loto o té) o dejar pasar el que
  /// se elige (mejora o talismán).
  RunState collectReward(RunState r) {
    _checkReward(r);
    final n = r.rewardAmount;
    return _leaveReward(
      switch (r.rewardKind) {
        RewardKind.jade => r.copyWith(
            jade: r.jade + n,
            jadeGained: r.jadeGained + n,
            stageJade: r.stageJade + n,
          ),
        RewardKind.lotus => r.copyWith(
            lotus: r.lotus + n,
            lotusGained: r.lotusGained + n,
            stageLotus: r.stageLotus + n,
          ),
        RewardKind.tea => r.copyWith(hp: r.hp + teaHealOf(r)),
        _ => r,
      }
          .copyWith(
        rewardOptions: const [],
        clearRewardForm: true,
        talismanOptions: const [],
        weaponOptions: const [],
        rewardAmount: 0,
      ),
    );
  }

  /// Premio de mejora: una carta del mazo gana +N.
  RunState chooseRewardUpgrade(RunState r, int uid) {
    _checkReward(r, RewardKind.upgrade);
    final card = r.deck.firstWhere((c) => c.uid == uid);
    if (!canUpgrade(card)) throw StateError('No se puede mejorar');
    return _leaveReward(_upgrade(r, uid).copyWith(rewardAmount: 0));
  }

  /// Premio de talismán: uno de los que se ofrecen.
  RunState chooseRewardTalisman(RunState r, String id) {
    _checkReward(r, RewardKind.talisman);
    if (!r.talismanOptions.contains(id)) {
      throw StateError('Talismán no ofrecido: $id');
    }
    return _leaveReward(
      addTalisman(r, id).copyWith(talismanOptions: const []),
    );
  }

  /// Volver a tirar las cartas del premio (los del árbol de meridianos).
  RunState rerollReward(RunState r) {
    _checkReward(r, RewardKind.cards);
    if (r.rerollsLeft <= 0) throw StateError('No quedan');
    final spent = r.copyWith(rerollsLeft: r.rerollsLeft - 1);
    // Las cartas de un evento de camino se vuelven a tirar del camino.
    if (r.node(r.currentNode!).type == NodeType.event) {
      final (options, rng) = _rollPathCards(spent.rng, spent);
      return spent.copyWith(rewardOptions: options, rng: rng);
    }
    return _rollCardReward(spent);
  }

  void _checkReward(RunState r, [RewardKind? kind]) {
    if (r.phase != RunPhase.reward) throw StateError('No hay recompensa');
    if (kind != null && r.rewardKind != kind) {
      throw StateError('El premio es ${r.rewardKind.name}');
    }
  }

  // ----------------------------------------------------------------- armas

  /// Recompensas posibles: las del camino más las del arma.
  List<CardDef> _pool(RunState r) => data.rewardPoolFor(
    r.style,
    locked: r.locked,
    weapon: r.weapon,
    weaponLevel: r.weaponLevel,
  );

  /// Lo que da el arma equipada (con el bonus de su camino).
  TalismanEffect weaponEffectOf(RunState r) => r.weapon == null
      ? TalismanEffect.none
      : data.weapon(r.weapon!).effectAt(r.weaponLevel, r.style);

  /// Nivel más alto de [id] que se puede alcanzar: un nivel cuyas cartas
  /// siguen cerradas (la maestría del camino) corta ahí.
  int weaponMaxOf(RunState r, String id) {
    final levels = data.weapon(id).levels;
    var max = 0;
    while (max < levels.length &&
        !levels[max].cards.any(r.locked.contains)) {
      max++;
    }
    return math.max(1, max);
  }

  /// Si el arma equipada todavía se puede templar.
  bool canForge(RunState r) =>
      r.weapon != null && r.weaponLevel < weaponMaxOf(r, r.weapon!);

  /// Si un premio de arma sirve: conseguir la primera o templar la propia.
  bool canGainWeapon(RunState r) =>
      data.weapons.isNotEmpty && (r.weapon == null || canForge(r));

  /// Equipa [id]; la forja de la escuela lo da ya templado
  /// ([MetaBonus.weaponLevel]), sin pasar del máximo.
  RunState equipWeapon(RunState r, String id, {int level = 1}) {
    final max = weaponMaxOf(r, id);
    return r.copyWith(
      weapon: id,
      weaponLevel: math.min(max, level + r.meta.weaponLevel),
    );
  }

  RunState forgeWeapon(RunState r) {
    if (!canForge(r)) throw StateError('No se puede templar');
    return r.copyWith(weaponLevel: r.weaponLevel + 1);
  }

  /// Las armas del botín: la propia (para templarla) o las tres, con la del
  /// camino primero.
  (List<String>, Rng) _rollWeapons(RunState r) {
    if (r.weapon != null) return ([r.weapon!], r.rng);
    final (all, rng) = r.rng.shuffle([...data.weapons.keys]);
    bool own(String w) => data.weapon(w).path == r.style;
    return ([...all.where(own), ...all.where((w) => !own(w))], rng);
  }

  /// Premio de arma: equipar una de las ofrecidas o templar la propia.
  RunState chooseRewardWeapon(RunState r, String id) {
    _checkReward(r, RewardKind.weapon);
    if (!r.weaponOptions.contains(id)) throw StateError('Arma no ofrecida: $id');
    final armed = id == r.weapon ? forgeWeapon(r) : equipWeapon(r, id);
    return _leaveReward(armed.copyWith(weaponOptions: const []));
  }

  // ------------------------------------------------------------ talismanes

  /// Suma un efecto de todos los talismanes de la run.
  /// El arma cuenta como uno más.
  int talismanSum(RunState r, int Function(TalismanEffect e) of) =>
      r.talismans.fold(0, (a, id) => a + of(data.talisman(id).effect)) +
      of(weaponEffectOf(r));

  /// Talismanes que todavía no se tienen ([rare]: null = común o raro).
  /// Los de jefe solo salen con [boss], los del mercader solo con [shop] y
  /// los de camino solo a ese camino.
  List<String> missingTalismans(
    RunState r, {
    bool? rare,
    bool boss = false,
    bool shop = false,
  }) => [
    for (final t in data.talismans.values)
      if (!t.fleeting &&
          !r.talismans.contains(t.id) &&
          !r.locked.contains(t.id) &&
          t.boss == boss &&
          t.shop == shop &&
          (t.pool == null || t.pool == r.style) &&
          (boss || shop || rare == null || t.rare == rare))
        t.id,
  ];

  /// El jefe de etapa ofrece los suyos primero y completa con los demás;
  /// con [path], el talismán del camino va primero.
  (List<String>, Rng) _rollTalismans(
    Rng rng,
    RunState r,
    int n, {
    bool boss = false,
    bool path = false,
    bool rare = false,
  }) {
    final (own, rng2) = rng.shuffle(
      boss
          ? missingTalismans(r, boss: true)
          : path
              ? [
                  for (final id in missingTalismans(r))
                    if (data.talisman(id).pool != null) id,
                ]
              : rare
                  ? missingTalismans(r, rare: true)
                  : <String>[],
    );
    final (rest, next) = rng2.shuffle(missingTalismans(r));
    return ([...own, ...rest].take(n).toList(), next);
  }

  /// Suma un talismán: los de Vida máxima también curan lo mismo (y los
  /// que la quitan nunca dejan al discípulo en 0).
  RunState addTalisman(RunState r, String id) {
    final extra = data.talisman(id).effect.maxHp;
    final maxHp = math.max(1, r.maxHp + extra);
    return r.copyWith(
      talismans: [...r.talismans, id],
      maxHp: maxHp,
      hp: (r.hp + extra).clamp(1, maxHp),
    );
  }

  /// Elegir uno de los talismanes del élite; después viene la recompensa.
  RunState chooseTalisman(RunState r, String id) {
    if (r.phase != RunPhase.talisman) throw StateError('No hay talismán');
    if (!r.talismanOptions.contains(id)) {
      throw StateError('Talismán no ofrecido: $id');
    }
    // Al empezar la subida (meridianos) y después de un duelo se vuelve al
    // mapa: el talismán es todo el premio.
    final done = r.currentNode == null ||
        r.node(r.currentNode!).type == NodeType.event;
    final next = addTalisman(r, id).copyWith(
      talismanOptions: const [],
      rewardOptions: done ? const [] : null,
      phase: done ? RunPhase.map : RunPhase.reward,
    );
    return done && r.currentNode != null ? _toMap(next) : next;
  }

  // --------------------------------------------------------------- eventos

  /// Primero el del camino en esta etapa, después el capítulo de hilo que
  /// toca, la segunda parte de un
  /// evento de más abajo, los propios de la etapa que no viste, los
  /// generales que no viste y, si ya viste todo, cualquiera de la etapa. Los
  /// de otro camino nunca salen; una segunda parte, solo con su marca.
  RunState _rollEvent(RunState r) {
    final stageId = stageOf(r).id;
    // El capítulo de hilo que toca en esta subida (uno por hilo).
    final chapters = [
      for (final e in data.events)
        if (e.thread != null &&
            e.fitsStage(stageId) &&
            !r.threadRun.contains(e.thread) &&
            e.chapter == chapterOf(r.threads, e.thread!) + 1 &&
            (e.bond == null || e.bond == bondOf(r.threads, e.thread!)))
          e.id,
    ];
    final here = [
      for (final e in data.events)
        if (e.thread == null &&
            e.id != sealedChest &&
            e.fitsStage(stageId) &&
            (e.path == null || e.path == r.style) &&
            (e.after == null || (r.marks[e.after] ?? r.stage) < r.stage))
          e,
    ];
    final fresh = [for (final e in here) if (!r.seenEvents.contains(e.id)) e];
    final path = [for (final e in fresh) if (e.path != null) e.id];
    // Después del propio del camino, el capítulo de hilo que toca.
    if (path.isEmpty && chapters.isNotEmpty) {
      final (picked, rng) = _pick(r.rng, chapters);
      return r.copyWith(eventId: picked, rng: rng);
    }
    final back = [for (final e in fresh) if (e.after != null) e.id];
    final own = [for (final e in fresh) if (e.stages != null) e.id];
    final pool = path.isNotEmpty
        ? path
        : back.isNotEmpty
        ? back
        : own.isNotEmpty
        ? own
        : fresh.isNotEmpty
            ? [for (final e in fresh) e.id]
            : [for (final e in here) e.id];
    final (shuffled, rng) = r.rng.shuffle(pool);
    return r.copyWith(eventId: shuffled.first, rng: rng);
  }

  /// Lo que habilita una opción con requisito (el talismán, el arma o la
  /// forma que se tiene), o null si no se cumple o no pide nada.
  String? needMet(RunState r, EventOptionDef o) {
    final n = o.needs;
    if (n == null) return null;
    final owned = switch (n.kind) {
      EventNeedKind.talisman => r.talismans,
      EventNeedKind.weapon => [?r.weapon],
      EventNeedKind.form => r.knownForms,
      EventNeedKind.lore => r.known,
    };
    for (final id in owned) {
      if (n.ids.isEmpty || n.ids.contains(id)) return id;
    }
    return null;
  }

  /// Las opciones que se ven: las que piden algo, solo si se tiene, y
  /// primero (son lo que se ganó con lo que se lleva).
  List<EventOptionDef> eventOptions(RunState r, EventDef e) => [
    for (final o in e.options)
      if (o.needs != null && needMet(r, o) != null) o,
    for (final o in e.options)
      if (o.needs == null) o,
  ];

  /// Una opción con costo de Vida solo se puede pagar si no te deja en 0;
  /// una con precio, si alcanza el jade; una con requisito, si se cumple.
  bool canChoose(RunState r, EventOptionDef o) =>
      r.hp > o.cost &&
      r.jade >= o.price &&
      (o.needs == null || needMet(r, o) != null);

  /// Resuelve la opción elegida y vuelve al mapa.
  RunState resolveEvent(RunState r, String optionId) {
    if (r.phase != RunPhase.event) throw StateError('No hay evento');
    final event = data.event(r.eventId!);
    final option = event.option(optionId);
    if (!canChoose(r, option)) throw StateError('No alcanza la Vida o el jade');
    var rng = r.rng;
    bool? success;
    var outcome = option.outcome;
    if (option.chance != null) {
      final (roll, next) = rng.nextInt(100);
      rng = next;
      success = roll < option.chance!;
      if (!success) outcome = option.failure!;
    }
    var next = r.copyWith(
      rng: rng,
      jade: r.jade - option.price + outcome.jade,
    );
    final startHp = next.hp;
    if (outcome.maxHp > 0) {
      next = next.copyWith(
        maxHp: next.maxHp + outcome.maxHp,
        hp: next.hp + outcome.maxHp,
      );
    }
    if (outcome.hp > 0) next = next.copyWith(hp: math.max(1, next.hp - outcome.hp));
    if (outcome.heal > 0) {
      next = next.copyWith(hp: math.min(next.maxHp, next.hp + outcome.heal));
    }
    String? talisman, card, form, upgraded, lost, tempered;
    // Las ganancias que se eligen pasan por la pantalla del premio.
    RunState? offer;
    switch (outcome.gain) {
      case null:
        break;
      case EventGain.form:
        final (forms, rng2) = _shuffleForms(next.rng, next);
        if (forms.isNotEmpty) {
          final pick = forms.first;
          form = pick;
          next = next.copyWith(knownForms: [...next.knownForms, pick], rng: rng2);
        } else {
          (next, card) = _gainCard(next);
        }
      case EventGain.talisman ||
          EventGain.rareTalisman ||
          EventGain.pathTalisman:
        final rare = outcome.gain != EventGain.talisman;
        final own = [
          for (final id in missingTalismans(next, rare: true))
            if (data.talisman(id).pool != null) id,
        ];
        var pool = outcome.gain == EventGain.pathTalisman && own.isNotEmpty
            ? own
            : missingTalismans(next, rare: rare);
        if (pool.isEmpty) pool = missingTalismans(next);
        if (pool.isNotEmpty) {
          final (pick, rng2) = _pick(next.rng, pool);
          talisman = pick;
          next = addTalisman(next.copyWith(rng: rng2), pick);
        }
      case EventGain.card:
        (next, card) = _gainCard(next);
      case EventGain.pathCards:
        final (options, rng2) = _rollPathCards(next.rng, next);
        offer = next.copyWith(
          rewardKind: RewardKind.cards,
          rewardOptions: options,
          clearRewardForm: true,
          rewardAmount: 0,
          jadeGained: 0,
          lotusGained: 0,
          rng: rng2,
        );
      case EventGain.rareCards:
        final (options, rng2) = _rollRareCards(next.rng, next);
        offer = next.copyWith(
          rewardKind: RewardKind.cards,
          rewardOptions: options,
          clearRewardForm: true,
          rewardAmount: 0,
          jadeGained: 0,
          lotusGained: 0,
          rng: rng2,
        );
      case EventGain.pickUpgrade:
        if (next.deck.any(canUpgrade)) {
          offer = next.copyWith(
            rewardKind: RewardKind.upgrade,
            rewardOptions: const [],
            clearRewardForm: true,
            rewardAmount: data.balance.fountainUpgrade,
            jadeGained: 0,
            lotusGained: 0,
          );
        }
      case EventGain.upgrade:
        (next, upgraded) = _upgradeAny(next);
      case EventGain.temper:
        if (canForge(next)) {
          tempered = next.weapon;
          next = forgeWeapon(next);
        } else {
          (next, upgraded) = _upgradeAny(next);
        }
      case EventGain.loseStarter:
        final pool = [
          for (final c in next.deck)
            if (data.card(c.cardId).pool == 'starter') c.uid,
        ];
        if (pool.isNotEmpty) {
          final (uid, rng2) = _pick(next.rng, pool);
          lost = next.deck.firstWhere((c) => c.uid == uid).cardId;
          next = next.copyWith(
            deck: [for (final c in next.deck) if (c.uid != uid) c],
            rng: rng2,
          );
        }
    }
    if (offer != null) next = offer;
    if (outcome.mark != null) {
      next = next.copyWith(marks: {...next.marks, outcome.mark!: r.stage});
    }
    if (event.thread case final thread?) {
      final chapter = '${thread}_${event.chapter}';
      next = next.copyWith(
        threads: {
          ...next.threads,
          chapter,
          if (option.bond != null) '${chapter}_${option.bond}',
        },
        threadRun: [...next.threadRun, thread],
      );
    }
    // El duelo de la opción; o el del resultado (escabullirse y que te vean).
    final duel = success == false ? outcome.duel : option.duel ?? outcome.duel;
    // Explorar también hace tuyo el lugar (el duelo suma al ganarlo).
    if (duel == null) {
      next = next.copyWith(
        dominion: next.dominion + data.balance.dominion.explore,
      );
    }
    final done = next.copyWith(
      phase: duel != null
          ? RunPhase.combat
          : offer != null
              ? RunPhase.reward
              : RunPhase.map,
      duel: duel,
      clearEventId: true,
      seenEvents: [...next.seenEvents, event.id],
      lastEvent: EventResult(
        eventId: event.id,
        optionId: optionId,
        success: success,
        hp: next.hp - startHp - (next.maxHp - r.maxHp),
        maxHp: next.maxHp - r.maxHp,
        jade: next.jade - r.jade,
        talisman: talisman,
        card: card,
        form: form,
        upgraded: upgraded,
        lost: lost,
        duel: duel,
        tempered: tempered,
        mark: outcome.mark,
      ),
    );
    return done.phase == RunPhase.map ? _toMap(done) : done;
  }

  /// Mejora una carta al azar de las que se pueden mejorar.
  (RunState, String?) _upgradeAny(RunState r) {
    final pool = [for (final c in r.deck) if (canUpgrade(c)) c.uid];
    if (pool.isEmpty) return (r, null);
    final (uid, rng) = _pick(r.rng, pool);
    final id = r.deck.firstWhere((c) => c.uid == uid).cardId;
    return (_upgrade(r, uid).copyWith(rng: rng), id);
  }

  /// Tres cartas del camino de la run para elegir (sin camino, de las de
  /// recompensa).
  (List<String>, Rng) _rollPathCards(Rng rng, RunState r) {
    final style = r.style;
    final pool = [
      for (final c in data.rewardPoolFor(style, locked: r.locked))
        if (style == null || c.pool == style.name) c.id,
    ];
    final (shuffled, next) = rng.shuffle(pool);
    return (shuffled.take(data.balance.rewardChoices).toList(), next);
  }

  /// Tres cartas raras o legendarias para elegir (si no quedan, de las
  /// comunes).
  (List<String>, Rng) _rollRareCards(Rng rng, RunState r) {
    final all = _pool(r);
    final rare = [
      for (final c in all)
        if (c.rarity != CardRarity.common) c.id,
    ];
    final (shuffled, next) =
        rng.shuffle(rare.isNotEmpty ? rare : [for (final c in all) c.id]);
    return (shuffled.take(data.balance.rewardChoices).toList(), next);
  }

  (RunState, String) _gainCard(RunState r) {
    final pool = [
      for (final c in _pool(r)) c.id,
    ];
    final (id, rng) = _pick(r.rng, pool);
    return (
      r.copyWith(
        deck: [...r.deck, CombatCard(uid: r.nextUid, cardId: id)],
        nextUid: r.nextUid + 1,
        rng: rng,
      ),
      id,
    );
  }

  (T, Rng) _pick<T>(Rng rng, List<T> items) {
    final (i, next) = rng.nextInt(items.length);
    return (items[i], next);
  }

  /// Formas que todavía se pueden aprender en este camino.
  List<String> learnableForms(RunState r) => [
        for (final f in data.forms)
          if (!r.knownForms.contains(f.id) &&
              !r.locked.contains(f.id) &&
              (f.pool == null || f.pool == r.style))
            f.id,
      ];

  (String?, Rng) _rollForm(Rng rng, RunState r) {
    final (shuffled, next) = _shuffleForms(rng, r);
    return (shuffled.firstOrNull, next);
  }

  /// Formas aprendibles barajadas; con camino, dos de cada tres veces va
  /// primero una del camino (son las que su mazo puede completar).
  (List<String>, Rng) _shuffleForms(Rng rng, RunState r) {
    final (shuffled, next) = rng.shuffle(learnableForms(r));
    final own = [
      for (final id in shuffled)
        if (data.forms.firstWhere((f) => f.id == id).pool != null) id,
    ];
    if (own.isEmpty) return (shuffled, next);
    final (roll, next2) = next.nextInt(3);
    if (roll == 0) return (shuffled, next2);
    return ([own.first, ...shuffled.where((id) => id != own.first)], next2);
  }

  /// Sorteo sin reposición pesado por rareza: lo común sale más seguido y
  /// lo legendario es un hallazgo.
  (List<String>, Rng) _rollRewards(Rng rng, RunState r, int n) {
    final pool = [..._pool(r)];
    final picked = <String>[];
    var next = rng;
    while (picked.length < n && pool.isNotEmpty) {
      final weights = [for (final c in pool) data.balance.rarityWeight(c.rarity)];
      final total = weights.fold(0, (a, b) => a + b);
      final (roll, n2) = next.nextInt(total);
      next = n2;
      var acc = 0, i = 0;
      while (roll >= acc + weights[i]) {
        acc += weights[i];
        i++;
      }
      picked.add(pool.removeAt(i).id);
    }
    return (picked, next);
  }

  /// Elegir una recompensa o saltear (cardId null).
  RunState chooseReward(RunState r, String? cardId) {
    _checkReward(r);
    if (cardId != null && !r.rewardOptions.contains(cardId)) {
      throw StateError('Recompensa inválida: $cardId');
    }
    return _leaveReward(r.copyWith(
      deck: cardId == null
          ? r.deck
          : [...r.deck, CombatCard(uid: r.nextUid, cardId: cardId)],
      nextUid: cardId == null ? r.nextUid : r.nextUid + 1,
      rewardOptions: const [],
      clearRewardForm: true,
    ));
  }

  /// Aprender la forma ofrecida en vez de sumar una carta.
  RunState chooseForm(RunState r, String formId) {
    if (r.phase != RunPhase.reward) throw StateError('No hay recompensa');
    if (r.rewardForm != formId) {
      throw StateError('Forma no ofrecida: $formId');
    }
    return _leaveReward(r.copyWith(
      knownForms: [...r.knownForms, formId],
      rewardOptions: const [],
      clearRewardForm: true,
    ));
  }

  /// Vida que cura la fuente en la dificultad de la run (un talismán con
  /// costo la achica, pero nunca le quita Vida).
  int healOf(RunState r) => math.max(
    0,
    data.balance.difficulty(r.difficulty).fountainHeal +
        data.balance.picoMods(r.pico).fountainHeal +
        talismanSum(r, (e) => e.fountainHeal) +
        r.meta.fountainHeal,
  );

  RunState fountainHeal(RunState r) {
    _checkFountain(r);
    return r.copyWith(
      hp: math.min(r.maxHp, r.hp + healOf(r)),
      phase: RunPhase.map,
    );
  }

  /// Purificar: quita una carta y la fuente suma Vida máxima (y esa
  /// misma Vida), así quien cuida la Vida también tiene por qué elegirla.
  RunState fountainRemove(RunState r, int uid) {
    _checkFountain(r);
    final extra = data.balance.fountainRemoveMaxHp;
    return r.copyWith(
      deck: [for (final c in r.deck) if (c.uid != uid) c],
      maxHp: r.maxHp + extra,
      hp: r.hp + extra,
      phase: RunPhase.map,
    );
  }

  /// Una carta se puede mejorar si tiene daño o Guardia.
  bool canUpgrade(CombatCard c) {
    final def = data.card(c.cardId);
    return def.damage > 0 || def.guard > 0;
  }

  /// Templar: mejora hasta [GameBalance.fountainTemper] cartas distintas.
  RunState fountainUpgrade(RunState r, List<int> uids) {
    _checkFountain(r);
    final picked = uids.toSet().take(data.balance.fountainTemper);
    var next = r;
    for (final uid in picked) {
      next = _upgrade(next, uid);
    }
    return next.copyWith(phase: RunPhase.map);
  }

  /// Hasta cuántas cartas mejorar en la fuente: las que se pueden, con tope.
  int fountainTemperOf(RunState r) => math.min(
        data.balance.fountainTemper,
        r.deck.where(canUpgrade).length,
      );

  RunState _upgrade(RunState r, int uid) => r.copyWith(
        deck: [
          for (final c in r.deck)
            if (c.uid == uid)
              CombatCard(
                uid: c.uid,
                cardId: c.cardId,
                upgrades: c.upgrades + data.balance.fountainUpgrade,
              )
            else
              c,
        ],
      );

  // ----------------------------------------------------------------- jade

  (int, Rng) _rollJade(RunState r) {
    final b = data.balance;
    final elite = data.enemy(enemyOf(r)).rank == EnemyRank.elite;
    // La élite paga con un talismán; si no da jade, no se tira.
    if (elite && b.jadeElite == 0) return (0, r.rng);
    final (extra, rng) = r.rng.nextInt(b.jadeSpread + 1);
    return ((elite ? b.jadeElite : b.jadeCommon) + extra, rng);
  }

  // ------------------------------------------------------------- mercader

  /// Mercader de la etapa en la que está la run (los Picos lo encarecen).
  MerchantDef merchantOf(RunState r) => data.balance
      .merchantAt(r.stage)
      .discounted(
        r.meta.merchantDiscountPct +
            (baoFriend(r.threads) ? data.balance.baoFriendPct : 0) +
            talismanSum(r, (e) => e.shopDiscountPct) -
            data.balance.picoMods(r.pico).merchantPct,
      );

  /// Tío Bao cuenta un capítulo más de su historia si le toca en esta
  /// subida (uno por subida, y si la otra vez le compraste algo).
  RunState _baoChapter(RunState r) {
    final n = r.threadRun.contains(threadBao) ? null : nextBaoChapter(r.threads);
    if (n == null) return r.copyWith(clearThreadLine: true);
    final mark = '${threadBao}_$n';
    return r.copyWith(
      threads: {...r.threads, mark},
      threadRun: [...r.threadRun, threadBao],
      threadLine: mark,
    );
  }

  RunState _rollShop(RunState r) {
    final m = merchantOf(r);
    final (cards, rng) = _rollRewards(r.rng, r, m.cards);
    // La mitad de las veces trae uno de los suyos, que solo él vende. Si
    // no, más arriba se venden raros; si no queda ninguno, uno común.
    final own = missingTalismans(r, shop: true);
    final (pick, rng1) = rng.nextInt(2);
    final rares = m.rareTalisman ? missingTalismans(r, rare: true) : <String>[];
    final (talismans, rng2) = rng1.shuffle(
      own.isNotEmpty && pick == 0
          ? own
          : rares.isNotEmpty
          ? rares
          : missingTalismans(r, rare: false),
    );
    // La vitrina: un raro aparte, caro, distinto del de arriba.
    final shown = talismans.isEmpty ? null : talismans.first;
    final (showcase, rng2b) = m.rare > 0
        ? rng2.shuffle([
            for (final t in missingTalismans(r, rare: true))
              if (t != shown) t,
          ])
        : (const <String>[], rng2);
    final (sale, rng3) = rng2b.nextInt(math.max(1, cards.length));
    // Sin arma vende una (la del camino la mitad de las veces); con arma,
    // la templa.
    var rng4 = rng3;
    String? weapon;
    if (canForge(r)) {
      weapon = r.weapon;
    } else if (r.weapon == null && data.weapons.isNotEmpty) {
      final (ws, next) = _rollWeapons(r);
      final (coin, next2) = next.nextInt(2);
      weapon = coin == 0 ? ws.first : ws.last;
      rng4 = next2;
    }
    return r.copyWith(
      shopWeapon: weapon,
      clearShopWeapon: weapon == null,
      shopForged: false,
      shopCards: cards,
      shopSale: cards.isEmpty ? null : cards[sale],
      clearShopSale: cards.isEmpty,
      shopTea: false,
      shopTalisman: talismans.isEmpty ? null : talismans.first,
      clearShopTalisman: talismans.isEmpty,
      shopRare: showcase.isEmpty ? null : showcase.first,
      clearShopRare: showcase.isEmpty,
      shopRemoved: false,
      shopUpgraded: false,
      rng: rng4,
    );
  }

  bool canAfford(RunState r, int price) => r.jade >= price;

  /// Precio de una carta de la tienda (la de oferta sale más barata).
  /// Las raras y legendarias llevan recargo.
  int cardPrice(RunState r, String cardId) =>
      (cardId == r.shopSale ? merchantOf(r).salePrice : merchantOf(r).card) +
      data.balance.surchargeFor(data.card(cardId).rarity);

  RunState buyCard(RunState r, String cardId) {
    final price = cardPrice(r, cardId);
    _checkShop(r, price);
    if (!r.shopCards.contains(cardId)) throw StateError('No está en venta');
    return _trust(r.copyWith(
      jade: r.jade - price,
      deck: [...r.deck, CombatCard(uid: r.nextUid, cardId: cardId)],
      nextUid: r.nextUid + 1,
      shopCards: [for (final c in r.shopCards) if (c != cardId) c],
    ));
  }

  RunState buyTalisman(RunState r) {
    final price = merchantOf(r).talisman;
    _checkShop(r, price);
    if (r.shopTalisman == null) throw StateError('No hay talismán');
    return _trust(addTalisman(r, r.shopTalisman!)
        .copyWith(jade: r.jade - price, clearShopTalisman: true));
  }

  /// Comprar el raro de la vitrina.
  RunState buyRare(RunState r) {
    final price = merchantOf(r).rare;
    _checkShop(r, price);
    if (r.shopRare == null) throw StateError('No hay vitrina');
    return _trust(addTalisman(r, r.shopRare!)
        .copyWith(jade: r.jade - price, clearShopRare: true));
  }

  /// Comprar el arma en venta (sin arma).
  RunState buyWeapon(RunState r) {
    final price = merchantOf(r).weapon;
    _checkShop(r, price);
    final w = r.shopWeapon;
    if (w == null || r.weapon != null) throw StateError('No hay arma');
    return _trust(equipWeapon(r, w).copyWith(
      jade: r.jade - price,
      clearShopWeapon: true,
    ));
  }

  /// Templar el arma con el mercader (una vez por tienda).
  RunState buyForge(RunState r) {
    final price = merchantOf(r).weaponForge;
    _checkShop(r, price);
    if (r.shopForged || r.shopWeapon != r.weapon) throw StateError('Ya se usó');
    return _trust(forgeWeapon(r).copyWith(jade: r.jade - price, shopForged: true));
  }

  RunState buyRemove(RunState r, int uid) {
    final price = merchantOf(r).remove;
    _checkShop(r, price);
    if (r.shopRemoved) throw StateError('Ya se usó');
    return _trust(r.copyWith(
      jade: r.jade - price,
      deck: [for (final c in r.deck) if (c.uid != uid) c],
      shopRemoved: true,
    ));
  }

  RunState buyUpgrade(RunState r, int uid) {
    final price = merchantOf(r).upgrade;
    _checkShop(r, price);
    if (r.shopUpgraded) throw StateError('Ya se usó');
    return _trust(_upgrade(r, uid).copyWith(jade: r.jade - price, shopUpgraded: true));
  }

  /// Lo que cura el té del mercader (con la casa de té de la escuela).
  int shopTeaHealOf(RunState r) => merchantOf(r).teaHeal + r.meta.teaHeal;

  /// Té de jengibre: cura un poco, una vez por tienda.
  RunState buyTea(RunState r) {
    final m = merchantOf(r);
    _checkShop(r, m.tea);
    if (r.shopTea) throw StateError('Ya se usó');
    return _trust(r.copyWith(
      jade: r.jade - m.tea,
      hp: math.min(r.maxHp, r.hp + shopTeaHealOf(r)),
      shopTea: true,
    ));
  }

  /// Comprarle algo a Tío Bao suma confianza: abre su próximo capítulo
  /// para otra subida.
  RunState _trust(RunState r) {
    final n = chapterOf(r.threads, threadBao);
    final mark = '${threadBao}_${n}_trust';
    if (n == 0 || r.threads.contains(mark)) return r;
    return r.copyWith(threads: {...r.threads, mark});
  }

  RunState leaveShop(RunState r) {
    if (r.phase != RunPhase.merchant) throw StateError('No hay mercader');
    return r.copyWith(
      phase: RunPhase.map,
      clearThreadLine: true,
      shopCards: const [],
      clearShopTalisman: true,
      clearShopRare: true,
      clearShopSale: true,
      clearShopWeapon: true,
    );
  }

  void _checkShop(RunState r, int price) {
    if (r.phase != RunPhase.merchant) throw StateError('No hay mercader');
    if (!canAfford(r, price)) throw StateError('No alcanza el jade');
  }

  // -------------------------------------------------------- maestro errante

  RunState _rollMaster(RunState r) {
    final (forms, rng) = _shuffleForms(r.rng, r);
    return r.copyWith(
      masterForms: forms.take(data.balance.masterForms).toList(),
      rng: rng,
    );
  }

  /// Aprender una de las formas que enseña el maestro.
  RunState masterTeach(RunState r, String formId) {
    _checkMaster(r);
    if (!r.masterForms.contains(formId)) throw StateError('Forma no ofrecida');
    return r.copyWith(
      knownForms: [...r.knownForms, formId],
      masterForms: const [],
      phase: RunPhase.map,
    );
  }

  /// Mejorar una carta con el maestro (en vez de aprender una forma).
  RunState masterUpgrade(RunState r, int uid) {
    _checkMaster(r);
    return _upgrade(r, uid)
        .copyWith(masterForms: const [], phase: RunPhase.map);
  }

  /// El maestro templa hasta el nivel 2; el último, solo el botín o el
  /// mercader.
  static const masterForgeMax = 2;

  bool canMasterForge(RunState r) =>
      canForge(r) && r.weaponLevel < masterForgeMax;

  /// Templar el arma con el maestro (en vez de forma o mejora).
  RunState masterForge(RunState r) {
    _checkMaster(r);
    if (!canMasterForge(r)) throw StateError('El maestro no la templa');
    return forgeWeapon(r).copyWith(masterForms: const [], phase: RunPhase.map);
  }

  void _checkMaster(RunState r) {
    if (r.phase != RunPhase.master) throw StateError('No hay maestro');
  }

  void _checkFountain(RunState r) {
    if (r.phase != RunPhase.fountain) throw StateError('No estás en la fuente');
  }
}
