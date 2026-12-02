import '../combat/combat_state.dart';
import '../model/enums.dart';
import '../model/game_balance.dart';
import '../model/meta_bonus.dart';
import '../rng.dart';
import 'ghost.dart';
import 'memorial.dart';
import 'legacy.dart';

/// Versión del formato de guardado de la subida. Subirla cuando un cambio
/// necesite migrar datos viejos en [RunState.fromJson].
const runSaveVersion = 1;

/// Lee un enum por nombre; un valor desconocido (de una versión vieja o
/// futura) cae en [fallback] en vez de romper el guardado.
T _enumOr<T extends Enum>(List<T> values, Object? name, T fallback) =>
    name is String ? values.asNameMap()[name] ?? fallback : fallback;

enum RunPhase {
  map,
  combat,

  /// Elegir la herencia del discípulo anterior (antes del primer nodo).
  legacy,

  /// Elegir un talismán (después de vencer al élite, antes de la recompensa).
  talisman,
  reward,
  fountain,
  shrine,

  /// Escena con una decisión.
  event,

  /// Tienda del mercader de pergaminos.
  merchant,

  /// Maestro errante.
  master,

  /// Se venció al jefe de una etapa intermedia: descanso antes de subir a
  /// la siguiente.
  stageClear,

  /// El dominio de la etapa llegó a un umbral: se elige una bendición del
  /// lugar (las opciones van en `talismanOptions`).
  blessing,

  victory,
  defeat,
}

/// Lo que pasó en el último evento (para mostrarlo y para los tests).
class EventResult {
  const EventResult({
    required this.eventId,
    required this.optionId,
    this.success,
    this.hp = 0,
    this.maxHp = 0,
    this.jade = 0,
    this.talisman,
    this.card,
    this.form,
    this.upgraded,
    this.lost,
    this.duel,
    this.tempered,
    this.mark,
  });

  final String eventId;
  final String optionId;

  /// Si la opción tenía riesgo: salió bien o mal. Null si no había riesgo.
  final bool? success;

  /// Cambio de Vida (negativo = se perdió).
  final int hp;
  final int maxHp;

  /// Cambio de jade (negativo = se pagó).
  final int jade;
  final String? talisman;
  final String? card;
  final String? form;

  /// Carta mejorada y carta perdida (ids).
  final String? upgraded;
  final String? lost;

  /// Rival del duelo que se aceptó.
  final String? duel;

  /// Arma templada (id) y marca que quedó para más arriba.
  final String? tempered;
  final String? mark;

  Map<String, dynamic> toJson() => {
        'eventId': eventId,
        'optionId': optionId,
        'success': success,
        'hp': hp,
        'maxHp': maxHp,
        'jade': jade,
        'talisman': talisman,
        'card': card,
        'form': form,
        'upgraded': upgraded,
        'lost': lost,
        'duel': duel,
        'tempered': tempered,
        'mark': mark,
      };

  factory EventResult.fromJson(Map<String, dynamic> j) => EventResult(
        eventId: j['eventId'] as String,
        optionId: j['optionId'] as String,
        success: j['success'] as bool?,
        hp: j['hp'] as int? ?? 0,
        maxHp: j['maxHp'] as int? ?? 0,
        jade: j['jade'] as int? ?? 0,
        talisman: j['talisman'] as String?,
        card: j['card'] as String?,
        form: j['form'] as String?,
        upgraded: j['upgraded'] as String?,
        lost: j['lost'] as String?,
        duel: j['duel'] as String?,
        tempered: j['tempered'] as String?,
        mark: j['mark'] as String?,
      );
}

/// Estado inmutable de una run (serializable para el guardado local).
class RunState {
  const RunState({
    required this.style,
    required this.hp,
    required this.maxHp,
    required this.deck,
    required this.nextUid,
    required this.phase,
    required this.currentNode,
    required this.visited,
    required this.rewardOptions,
    this.pathOptions = const [],
    required this.rng,
    this.difficulty = Difficulty.normal,
    this.pico = 0,
    this.knownForms = const [],
    this.rewardForm,
    this.talismans = const [],
    this.talismanOptions = const [],
    this.awakenings = const [],
    this.awakeningOptions = const [],
    this.vow,
    this.vowOptions = const [],
    this.locked = const [],
    this.eventId,
    this.seenEvents = const [],
    this.story = const [],
    this.marks = const {},
    this.threads = const {},
    this.known = const {},
    this.threadRun = const [],
    this.threadLine,
    this.lastEvent,
    this.duel,
    required this.map,
    this.jade = 0,
    this.keys = 0,
    this.jadeGained = 0,
    this.combatsSinceMerchant = 0,
    this.nextMerchantAt = 0,
    this.stageMerchants = 0,
    this.shopCards = const [],
    this.shopTalisman,
    this.shopRare,
    this.shopRemoved = false,
    this.shopUpgraded = false,
    this.shopSale,
    this.shopTea = false,
    this.masterForms = const [],
    this.weapon,
    this.weaponLevel = 0,
    this.weaponOptions = const [],
    this.shopWeapon,
    this.shopForged = false,
    this.trueSummit = false,
    this.daily,
    this.dreamFight = false,
    this.stage = 0,
    this.meta = MetaBonus.none,
    this.lotus = 0,
    this.lotusGained = 0,
    this.challengeJade = 0,
    this.revengeJade = 0,
    this.masteryXp = 0,
    this.rewardKind = RewardKind.cards,
    this.rewardAmount = 0,
    this.rerollsLeft = 0,
    this.cardlessStreak = 0,
    this.introShown = -1,
    this.stageWins = 0,
    this.stageJade = 0,
    this.stageLotus = 0,
    this.dominion = 0,
    this.feats = const {},
    this.ghost,
    this.memorial,
    this.legacy,
  });

  /// Etapa de la subida (0 = la primera). El [map] es el de esta etapa.
  final int stage;

  /// Camino animal; null mientras sea novicio (antes del santuario).
  final Style? style;
  final int hp;
  final int maxHp;
  final List<CombatCard> deck;
  final int nextUid;
  final RunPhase phase;

  /// Nodo actual (null antes de entrar al primero).
  final String? currentNode;
  final List<String> visited;
  final List<String> rewardOptions;

  /// Caminos que ofrece el santuario (solo en la fase shrine).
  final List<Style> pathOptions;
  final Rng rng;
  final Difficulty difficulty;

  /// Pico de la subida (0 = sin Picos). Se suma encima de la dificultad.
  final int pico;

  /// Formas aprendidas en la subida (se arranca sin ninguna).
  final List<String> knownForms;

  /// Forma que se ofrece junto a las cartas en la recompensa.
  final String? rewardForm;

  /// Talismanes conseguidos en la subida.
  final List<String> talismans;

  /// Talismanes que ofrece el élite (solo en la fase talisman).
  final List<String> talismanOptions;

  /// Despertares del camino aprendidos al superar etapas.
  final List<String> awakenings;

  /// Despertares que se ofrecen (solo en la fase stageClear).
  final List<String> awakeningOptions;

  /// Voto del campamento que rige la etapa en curso (un talismán de voto
  /// que se quita al subir a la etapa siguiente).
  final String? vow;

  /// Votos que ofrece el campamento (solo en la fase stageClear).
  final List<String> vowOptions;

  /// Lo que la escuela todavía no abrió cuando empezó la subida (caminos,
  /// cartas, talismanes y formas del cultivo). Queda fijo toda la run.
  final List<String> locked;

  /// Evento del nodo actual (solo en la fase event).
  final String? eventId;

  /// Eventos que ya salieron en esta subida (no se repiten).
  final List<String> seenEvents;

  /// Momentos de la historia de etapa ya contados en esta subida
  /// (`<etapa>:<momento>`, p.ej. `0:ladera`).
  final List<String> story;

  /// Marcas de eventos en dos partes, con la etapa en que se dejaron.
  final Map<String, int> marks;

  /// Marcas de los hilos que cruzan subidas (ver `threads.dart`): las que
  /// la partida traía al empezar más las que dejó esta subida.
  final Set<String> threads;

  /// Revelaciones leídas que cambian la montaña (ver `revelations.dart`).
  final Set<String> known;

  /// Hilos que ya avanzaron un capítulo en esta subida.
  final List<String> threadRun;

  /// Capítulo del hilo que se cuenta en el lugar de ahora (el pergamino que
  /// dice Tío Bao al abrir la tienda), o null.
  final String? threadLine;

  /// Resultado del último evento resuelto.
  final EventResult? lastEvent;

  /// Rival del duelo de un evento (el combate de la fase combat es contra
  /// él y no contra el enemigo del nodo).
  final String? duel;

  /// Mapa de esta subida (generado con la semilla de la run).
  final List<MapNodeDef> map;

  /// Monedas de jade para el mercader.
  final int jade;

  /// Llaves de la subida: abren la senda oculta (élite de la cuesta y
  /// revancha dan una).
  final int keys;

  /// Jade ganado en el último combate (para mostrarlo en la recompensa).
  final int jadeGained;

  /// Mercader ambulante: combates ganados desde el último, a cuántos
  /// aparece el próximo (0 = el valor base) y cuántos hubo en la etapa.
  final int combatsSinceMerchant;

  final int nextMerchantAt;
  final int stageMerchants;

  /// Cartas y talismán en venta (solo en la fase merchant).
  final List<String> shopCards;
  final String? shopTalisman;

  /// Talismán raro de la vitrina (los mercaderes de más arriba).
  final String? shopRare;

  /// Servicios del mercader ya usados en esta visita.
  final bool shopRemoved;
  final bool shopUpgraded;

  /// Carta en oferta (más barata) y si ya se tomó el té.
  final String? shopSale;
  final bool shopTea;

  /// Formas que ofrece el maestro errante (solo en la fase master).
  final List<String> masterForms;

  /// Arma equipada y su nivel (0 = sin arma).
  final String? weapon;
  final int weaponLevel;

  /// Armas que ofrece el botín (con arma, solo la propia para templarla).
  final List<String> weaponOptions;

  /// Arma en venta (sin arma) o la propia para templar, y si ya se templó.
  final String? shopWeapon;
  final bool shopForged;

  /// La subida va por el final verdadero (ver `true_summit.dart`): después
  /// del último jefe se levanta el Primer Discípulo.
  final bool trueSummit;

  /// Día del desafío diario (aaaammdd) o null si es una subida de la
  /// partida. El diario no deja nada en la escuela.
  final int? daily;

  /// El combate en curso es contra el Primer Discípulo.
  final bool dreamFight;

  /// Dones de la escuela con los que empezó la subida (reinos y meridianos).
  final MetaBonus meta;

  /// Semillas de loto ganadas en la subida (se depositan al terminarla).
  final int lotus;

  /// Loto ganado en el último combate (para mostrarlo en el botín).
  final int lotusGained;

  /// Jade del reto cumplido en el último combate (ya está en [jadeGained]).
  final int challengeJade;

  /// Jade de la revancha ganada en el último combate (ya está en
  /// [jadeGained]).
  final int revengeJade;

  /// Experiencia de maestría ganada en la subida (va al camino que tenga al
  /// terminarla).
  final int masteryXp;

  /// Premio del último combate y cuánto da (jade, loto o Vida del té).
  /// Se cobra al tomarlo; con cartas, [rewardOptions] y [rewardForm].
  final RewardKind rewardKind;
  final int rewardAmount;

  /// Veces que todavía se pueden volver a tirar las cartas.
  final int rerollsLeft;

  /// Premios seguidos sin cartas.
  final int cardlessStreak;

  /// Última etapa cuya presentación ya se vio en esta subida (-1: ninguna).
  final int introShown;

  /// Botín de la etapa: combates ganados, jade y loto.
  final int stageWins;
  final int stageJade;
  final int stageLotus;

  /// Dominio de la etapa: puntos ganados peleando en ella. Vuelve a 0 al
  /// subir a la siguiente.
  final int dominion;

  /// Contadores de la subida para los hitos (formas, desvíos, combates
  /// sin recibir daño). Ver `feats.dart`.
  final Map<String, int> feats;

  /// El caído que lleva el Discípulo Perdido en esta subida (null si
  /// nadie cayó todavía en la partida).
  final Ghost? ghost;

  /// La tablilla del discípulo anterior, si cayó (fila y rival).
  final Memorial? memorial;

  /// Lo que dejó el discípulo anterior (se elige en [RunPhase.legacy]).
  final Legacy? legacy;

  RunState copyWith({
    Style? style,
    int? hp,
    int? maxHp,
    List<CombatCard>? deck,
    int? nextUid,
    RunPhase? phase,
    String? currentNode,
    bool clearCurrentNode = false,
    List<String>? visited,
    List<String>? rewardOptions,
    List<Style>? pathOptions,
    Rng? rng,
    List<String>? knownForms,
    String? rewardForm,
    bool clearRewardForm = false,
    List<String>? talismans,
    List<String>? talismanOptions,
    List<String>? awakenings,
    List<String>? awakeningOptions,
    String? vow,
    bool clearVow = false,
    List<String>? vowOptions,
    String? eventId,
    bool clearEventId = false,
    List<String>? seenEvents,
    List<String>? story,
    Map<String, int>? marks,
    Set<String>? threads,
    Set<String>? known,
    List<String>? threadRun,
    String? threadLine,
    bool clearThreadLine = false,
    EventResult? lastEvent,
    String? duel,
    bool clearDuel = false,
    int? jade,
    int? keys,
    int? jadeGained,
    int? combatsSinceMerchant,
    int? nextMerchantAt,
    int? stageMerchants,
    List<String>? shopCards,
    String? shopTalisman,
    bool clearShopTalisman = false,
    String? shopRare,
    bool clearShopRare = false,
    bool? shopRemoved,
    bool? shopUpgraded,
    String? shopSale,
    bool clearShopSale = false,
    bool? shopTea,
    List<String>? masterForms,
    String? weapon,
    int? weaponLevel,
    List<String>? weaponOptions,
    String? shopWeapon,
    bool clearShopWeapon = false,
    bool? shopForged,
    bool? trueSummit,
    int? daily,
    bool? dreamFight,
    List<MapNodeDef>? map,
    int? stage,
    int? lotus,
    int? lotusGained,
    int? challengeJade,
    int? revengeJade,
    int? masteryXp,
    RewardKind? rewardKind,
    int? rewardAmount,
    int? rerollsLeft,
    int? cardlessStreak,
    int? introShown,
    int? stageWins,
    int? stageJade,
    int? stageLotus,
    int? dominion,
    Map<String, int>? feats,
    Ghost? ghost,
    Memorial? memorial,
    Legacy? legacy,
  }) =>
      RunState(
        style: style ?? this.style,
        hp: hp ?? this.hp,
        maxHp: maxHp ?? this.maxHp,
        deck: deck ?? this.deck,
        nextUid: nextUid ?? this.nextUid,
        phase: phase ?? this.phase,
        currentNode: clearCurrentNode ? null : currentNode ?? this.currentNode,
        visited: visited ?? this.visited,
        rewardOptions: rewardOptions ?? this.rewardOptions,
        pathOptions: pathOptions ?? this.pathOptions,
        rng: rng ?? this.rng,
        difficulty: difficulty,
        pico: pico,
        knownForms: knownForms ?? this.knownForms,
        rewardForm: clearRewardForm ? null : rewardForm ?? this.rewardForm,
        talismans: talismans ?? this.talismans,
        talismanOptions: talismanOptions ?? this.talismanOptions,
        awakenings: awakenings ?? this.awakenings,
        awakeningOptions: awakeningOptions ?? this.awakeningOptions,
        vow: clearVow ? null : vow ?? this.vow,
        vowOptions: vowOptions ?? this.vowOptions,
        locked: locked,
        eventId: clearEventId ? null : eventId ?? this.eventId,
        seenEvents: seenEvents ?? this.seenEvents,
        story: story ?? this.story,
        marks: marks ?? this.marks,
        threads: threads ?? this.threads,
        known: known ?? this.known,
        threadRun: threadRun ?? this.threadRun,
        threadLine: clearThreadLine ? null : threadLine ?? this.threadLine,
        lastEvent: lastEvent ?? this.lastEvent,
        duel: clearDuel ? null : duel ?? this.duel,
        map: map ?? this.map,
        jade: jade ?? this.jade,
        keys: keys ?? this.keys,
        jadeGained: jadeGained ?? this.jadeGained,
        combatsSinceMerchant: combatsSinceMerchant ?? this.combatsSinceMerchant,
        nextMerchantAt: nextMerchantAt ?? this.nextMerchantAt,
        stageMerchants: stageMerchants ?? this.stageMerchants,
        shopCards: shopCards ?? this.shopCards,
        shopTalisman:
            clearShopTalisman ? null : shopTalisman ?? this.shopTalisman,
        shopRare: clearShopRare ? null : shopRare ?? this.shopRare,
        shopRemoved: shopRemoved ?? this.shopRemoved,
        shopUpgraded: shopUpgraded ?? this.shopUpgraded,
        shopSale: clearShopSale ? null : shopSale ?? this.shopSale,
        shopTea: shopTea ?? this.shopTea,
        masterForms: masterForms ?? this.masterForms,
        weapon: weapon ?? this.weapon,
        weaponLevel: weaponLevel ?? this.weaponLevel,
        weaponOptions: weaponOptions ?? this.weaponOptions,
        shopWeapon: clearShopWeapon ? null : shopWeapon ?? this.shopWeapon,
        shopForged: shopForged ?? this.shopForged,
        trueSummit: trueSummit ?? this.trueSummit,
        daily: daily ?? this.daily,
        dreamFight: dreamFight ?? this.dreamFight,
        stage: stage ?? this.stage,
        meta: meta,
        lotus: lotus ?? this.lotus,
        lotusGained: lotusGained ?? this.lotusGained,
        challengeJade: challengeJade ?? this.challengeJade,
        revengeJade: revengeJade ?? this.revengeJade,
        masteryXp: masteryXp ?? this.masteryXp,
        rewardKind: rewardKind ?? this.rewardKind,
        rewardAmount: rewardAmount ?? this.rewardAmount,
        rerollsLeft: rerollsLeft ?? this.rerollsLeft,
        cardlessStreak: cardlessStreak ?? this.cardlessStreak,
        introShown: introShown ?? this.introShown,
        stageWins: stageWins ?? this.stageWins,
        stageJade: stageJade ?? this.stageJade,
        stageLotus: stageLotus ?? this.stageLotus,
        dominion: dominion ?? this.dominion,
        feats: feats ?? this.feats,
        ghost: ghost ?? this.ghost,
        memorial: memorial ?? this.memorial,
        legacy: legacy ?? this.legacy,
      );

  /// Nodo del mapa por id.
  MapNodeDef node(String id) => map.firstWhere((n) => n.id == id);

  /// Nodos por los que se empieza (los que no tienen ninguno antes).
  List<String> get starts {
    final reached = {for (final n in map) ...n.next};
    return [for (final n in map) if (!reached.contains(n.id)) n.id];
  }

  Map<String, dynamic> toJson() => {
        'v': runSaveVersion,
        'style': style?.name,
        'hp': hp,
        'maxHp': maxHp,
        'deck': [for (final c in deck) c.toJson()],
        'nextUid': nextUid,
        'phase': phase.name,
        'currentNode': currentNode,
        'visited': visited,
        'rewardOptions': rewardOptions,
        'pathOptions': [for (final s in pathOptions) s.name],
        'rng': rng.state,
        'difficulty': difficulty.name,
        'pico': pico,
        'knownForms': knownForms,
        'rewardForm': rewardForm,
        'talismans': talismans,
        'talismanOptions': talismanOptions,
        'awakenings': awakenings,
        'awakeningOptions': awakeningOptions,
        if (vow != null) 'vow': vow,
        if (vowOptions.isNotEmpty) 'vowOptions': vowOptions,
        'locked': locked,
        'eventId': eventId,
        'seenEvents': seenEvents,
        'story': story,
        'marks': marks,
        if (threads.isNotEmpty) 'threads': [...threads],
        if (known.isNotEmpty) 'known': [...known],
        if (threadRun.isNotEmpty) 'threadRun': threadRun,
        if (threadLine != null) 'threadLine': threadLine,
        'lastEvent': lastEvent?.toJson(),
        'duel': duel,
        'map': [for (final n in map) n.toJson()],
        'jade': jade,
        if (keys > 0) 'keys': keys,
        'jadeGained': jadeGained,
        'combatsSinceMerchant': combatsSinceMerchant,
        'nextMerchantAt': nextMerchantAt,
        'stageMerchants': stageMerchants,
        'shopCards': shopCards,
        'shopTalisman': shopTalisman,
        'shopRare': shopRare,
        'shopRemoved': shopRemoved,
        'shopUpgraded': shopUpgraded,
        'shopSale': shopSale,
        'shopTea': shopTea,
        'masterForms': masterForms,
        'weapon': weapon,
        'weaponLevel': weaponLevel,
        'weaponOptions': weaponOptions,
        'shopWeapon': shopWeapon,
        'shopForged': shopForged,
        if (trueSummit) 'trueSummit': true,
        if (daily != null) 'daily': daily,
        if (dreamFight) 'dreamFight': true,
        'stage': stage,
        'meta': meta.toJson(),
        'lotus': lotus,
        'lotusGained': lotusGained,
        'challengeJade': challengeJade,
        'revengeJade': revengeJade,
        'masteryXp': masteryXp,
        'rewardKind': rewardKind.name,
        'rewardAmount': rewardAmount,
        'rerollsLeft': rerollsLeft,
        'cardlessStreak': cardlessStreak,
        'introShown': introShown,
        'stageWins': stageWins,
        'stageJade': stageJade,
        'stageLotus': stageLotus,
        if (dominion > 0) 'dominion': dominion,
        'feats': feats,
        'ghost': ghost?.toJson(),
        'memorial': memorial?.toJson(),
        'legacy': legacy?.toJson(),
      };

  factory RunState.fromJson(Map<String, dynamic> j) => RunState(
        style: switch (j['style'] ?? j['age']) {
          final String s => Style.parse(s),
          _ => null,
        },
        hp: j['hp'] as int,
        maxHp: j['maxHp'] as int,
        deck: [
          for (final c in j['deck'] as List)
            CombatCard.fromJson(c as Map<String, dynamic>),
        ],
        nextUid: j['nextUid'] as int,
        phase: switch (j['phase'] as String) {
          // Guardados con la vieja pausa entre salas de una estancia (o del
          // paso de montaña): siguen por las puertas.
          'roomBreak' || 'passChoice' => RunPhase.map,
          final p => _enumOr(RunPhase.values, p, RunPhase.map),
        },
        currentNode: j['currentNode'] as String?,
        visited: (j['visited'] as List).cast<String>(),
        rewardOptions: (j['rewardOptions'] as List).cast<String>(),
        pathOptions: [
          for (final s in (j['pathOptions'] as List?) ?? const []) Style.parse(s as String),
        ],
        rng: Rng(j['rng'] as int),
        difficulty: Difficulty.parse(j['difficulty'] as String?),
        pico: j['pico'] as int? ?? 0,
        knownForms: ((j['knownForms'] as List?) ?? const []).cast<String>(),
        rewardForm: j['rewardForm'] as String?,
        talismans: ((j['talismans'] as List?) ?? const []).cast<String>(),
        talismanOptions:
            ((j['talismanOptions'] as List?) ?? const []).cast<String>(),
        awakenings: ((j['awakenings'] as List?) ?? const []).cast<String>(),
        awakeningOptions:
            ((j['awakeningOptions'] as List?) ?? const []).cast<String>(),
        vow: j['vow'] as String?,
        vowOptions: ((j['vowOptions'] as List?) ?? const []).cast<String>(),
        locked: ((j['locked'] as List?) ?? const []).cast<String>(),
        eventId: j['eventId'] as String?,
        seenEvents: ((j['seenEvents'] as List?) ?? const []).cast<String>(),
        story: ((j['story'] as List?) ?? const []).cast<String>(),
        marks: ((j['marks'] as Map?) ?? const {}).cast<String, int>(),
        threads: {...((j['threads'] as List?) ?? const []).cast<String>()},
        known: {...((j['known'] as List?) ?? const []).cast<String>()},
        threadRun: ((j['threadRun'] as List?) ?? const []).cast<String>(),
        threadLine: j['threadLine'] as String?,
        lastEvent: switch (j['lastEvent']) {
          final Map<String, dynamic> e => EventResult.fromJson(e),
          _ => null,
        },
        duel: j['duel'] as String?,
        // Las subidas guardadas antes del mapa generado no tienen 'map' y se
        // descartan al cargar.
        map: [
          for (final n in j['map'] as List)
            MapNodeDef.fromJson(n as Map<String, dynamic>),
        ],
        jade: j['jade'] as int? ?? 0,
        keys: j['keys'] as int? ?? 0,
        jadeGained: j['jadeGained'] as int? ?? 0,
        combatsSinceMerchant: j['combatsSinceMerchant'] as int? ?? 0,
        nextMerchantAt: j['nextMerchantAt'] as int? ?? 0,
        stageMerchants: j['stageMerchants'] as int? ?? 0,
        shopCards: ((j['shopCards'] as List?) ?? const []).cast<String>(),
        shopTalisman: j['shopTalisman'] as String?,
        shopRare: j['shopRare'] as String?,
        shopRemoved: j['shopRemoved'] as bool? ?? false,
        shopUpgraded: j['shopUpgraded'] as bool? ?? false,
        shopSale: j['shopSale'] as String?,
        shopTea: j['shopTea'] as bool? ?? false,
        masterForms: ((j['masterForms'] as List?) ?? const []).cast<String>(),
        weapon: j['weapon'] as String?,
        weaponLevel: j['weaponLevel'] as int? ?? 0,
        weaponOptions:
            ((j['weaponOptions'] as List?) ?? const []).cast<String>(),
        shopWeapon: j['shopWeapon'] as String?,
        shopForged: j['shopForged'] as bool? ?? false,
        trueSummit: j['trueSummit'] as bool? ?? false,
        daily: (j['daily'] as num?)?.toInt(),
        dreamFight: j['dreamFight'] as bool? ?? false,
        stage: j['stage'] as int? ?? 0,
        meta: switch (j['meta']) {
          final Map<String, dynamic> m => MetaBonus.fromJson(m),
          _ => MetaBonus.none,
        },
        lotus: j['lotus'] as int? ?? 0,
        lotusGained: j['lotusGained'] as int? ?? 0,
        challengeJade: j['challengeJade'] as int? ?? 0,
        revengeJade: j['revengeJade'] as int? ?? 0,
        masteryXp: j['masteryXp'] as int? ?? 0,
        rewardKind: switch (j['rewardKind']) {
          final String k => _enumOr(RewardKind.values, k, RewardKind.cards),
          _ => RewardKind.cards,
        },
        rewardAmount: j['rewardAmount'] as int? ?? 0,
        rerollsLeft: j['rerollsLeft'] as int? ?? 0,
        cardlessStreak: j['cardlessStreak'] as int? ?? 0,
        introShown: j['introShown'] as int? ?? -1,
        stageWins: j['stageWins'] as int? ?? 0,
        stageJade: j['stageJade'] as int? ?? 0,
        stageLotus: j['stageLotus'] as int? ?? 0,
        dominion: j['dominion'] as int? ?? 0,
        feats: {
          for (final e in ((j['feats'] as Map?) ?? const {}).entries)
            e.key as String: e.value as int,
        },
        ghost: switch (j['ghost']) {
          final Map<String, dynamic> g => Ghost.fromJson(g),
          _ => null,
        },
        memorial: switch (j['memorial']) {
          final Map<String, dynamic> m => Memorial.fromJson(m),
          _ => null,
        },
        legacy: switch (j['legacy']) {
          final Map<String, dynamic> l => Legacy.fromJson(l),
          _ => null,
        },
      );
}
