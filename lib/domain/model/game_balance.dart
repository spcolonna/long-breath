import 'room.dart';
import 'awakening_def.dart';
import 'cultivation_def.dart';
import 'enums.dart';
import 'meta_bonus.dart';
import 'mastery_def.dart';
import 'school_def.dart';

/// Cómo se juega la mano: el del novicio o el del camino animal elegido.
class StyleStats {
  const StyleStats({
    required this.hanzi,
    required this.pinyin,
    required this.draw,
    required this.breath,
    required this.retain,
    this.firstStrike = 0,
    this.chain = 0,
    this.retainedDiscount = 0,
    this.awakenings = const [],
  });

  final String hanzi;
  final String pinyin;
  final int draw;
  final int breath;
  final int retain;

  /// Tigre: daño extra del primer ataque de cada turno.
  final int firstStrike;

  /// Serpiente: daño extra de cada ataque por cada ataque anterior del turno.
  final int chain;

  /// Grulla: las cartas retenidas cuestan esto menos el turno siguiente.
  final int retainedDiscount;

  /// Despertares que el camino puede enseñar al superar una etapa.
  final List<AwakeningDef> awakenings;

  factory StyleStats.fromJson(Map<String, dynamic> j) => StyleStats(
        hanzi: j['hanzi'] as String,
        pinyin: j['pinyin'] as String,
        draw: j['draw'] as int,
        breath: j['breath'] as int,
        retain: j['retain'] as int,
        firstStrike: j['firstStrike'] as int? ?? 0,
        chain: j['chain'] as int? ?? 0,
        retainedDiscount: j['retainedDiscount'] as int? ?? 0,
        awakenings: [
          for (final a in (j['awakenings'] as List?) ?? const [])
            AwakeningDef.fromJson(a as Map<String, dynamic>),
        ],
      );
}

enum NodeType {
  combat,
  fountain,

  /// Santuario de los animales: se elige el camino.
  shrine,

  /// Escena con una decisión (ermitaño, puente, manantial…).
  event,

  /// Mercader de pergaminos: se compra con jade.
  merchant,

  /// Maestro errante: enseña una forma o mejora una carta.
  master;

  /// El viejo paso de montaña ('pass') hoy es una estancia más: un combate.
  static NodeType parse(String s) =>
      s == 'pass' ? NodeType.combat : NodeType.values.byName(s);
}

/// Reglas del sendero de salas: las puertas no dejan esquivar las peleas.
class PathRules {
  const PathRules({
    this.minFights = 8,
    this.maxRest = 2,
    this.masterBy = 8,
    this.merchantBy = 10,
  });

  /// Peleas que tiene toda etapa (con élite y jefe), como mínimo.
  final int minFights;

  /// Salas seguidas sin pelea, como mucho.
  final int maxRest;

  /// Profundidad (1 = la primera) a la que ya se ofreció un maestro.
  final int masterBy;

  /// Profundidad a la que ya se ofreció un mercader en la etapa.
  final int merchantBy;

  factory PathRules.fromJson(Map<String, dynamic>? j) => j == null
      ? const PathRules()
      : PathRules(
          minFights: j['minFights'] as int? ?? 8,
          maxRest: j['maxRest'] as int? ?? 2,
          masterBy: j['masterBy'] as int? ?? 8,
          merchantBy: j['merchantBy'] as int? ?? 10,
        );
}

/// Una etapa de la subida: su nombre, sus pisos (el último es su jefe) y los
/// escenarios y luces que se reparten entre sus combates.
class StageDef {
  const StageDef({
    required this.id,
    required this.hanzi,
    required this.pinyin,
    this.floors = const [],
    this.scenes = const ['terraza'],
    this.lights = const ['alba'],
    this.enemyMods = const PicoDef(),
    this.altitude = (0, 1000),
    this.rule,
    this.acts = const [],
  });

  /// Los tramos de la etapa (falda, ladera, umbral): cada uno con sus
  /// escenarios. Vacío: la etapa es un solo tramo.
  final List<ActDef> acts;

  /// El tramo en que cae el piso [depth] (0 si la etapa no tiene tramos).
  int actAt(int depth) {
    var a = 0;
    for (var i = 0; i < acts.length; i++) {
      if (acts[i].from <= depth) a = i;
    }
    return a;
  }

  /// Primer y último piso (inclusive) del tramo [act].
  (int, int) actSpan(int act) {
    if (acts.isEmpty) return (0, floors.length - 1);
    final end = act + 1 < acts.length ? acts[act + 1].from - 1 : floors.length - 1;
    return (acts[act].from, end);
  }

  /// Escenarios del tramo del piso [depth] (o los de la etapa).
  List<String> scenesAt(int depth) {
    if (acts.isEmpty) return scenes;
    final s = acts[actAt(depth)].scenes;
    return s.isEmpty ? scenes : s;
  }

  /// La regla propia de la etapa (vale en todas sus peleas).
  final StageRuleDef? rule;

  /// Metros al pie y en la cima de la etapa (la barra de altitud).
  final (int, int) altitude;

  final String id;
  final String hanzi;
  final String pinyin;
  final List<FloorDef> floors;
  final List<String> scenes;
  final List<String> lights;

  /// Rivales más duros en esta etapa (mismas reglas que un Pico): compensan
  /// los despertares que se aprenden al subir.
  final PicoDef enemyMods;

  /// [run] aporta pisos, escenas y luces cuando la etapa no los trae
  /// (formato viejo: una sola etapa con `run.floors`).
  factory StageDef.fromJson(
    Map<String, dynamic> j, [
    Map<String, dynamic> run = const {},
  ]) {
    List<String>? strings(String k) =>
        ((j[k] ?? run[k]) as List?)?.cast<String>();
    return StageDef(
      id: j['id'] as String,
      hanzi: j['hanzi'] as String,
      pinyin: j['pinyin'] as String,
      floors: [
        for (final f in ((j['floors'] ?? run['floors']) as List?) ?? const [])
          FloorDef.fromJson(f as Map<String, dynamic>),
      ],
      scenes: strings('scenes') ?? const ['terraza'],
      lights: strings('lights') ?? const ['alba'],
      enemyMods: switch (j['enemyMods']) {
        final Map<String, dynamic> m => PicoDef.fromJson(m),
        _ => const PicoDef(),
      },
      altitude: switch (j['altitude']) {
        final List a => (a[0] as int, a[1] as int),
        _ => (0, 1000),
      },
      rule: StageRuleDef.fromJson(j['rule']),
      acts: [
        for (final a in (j['acts'] as List?) ?? const [])
          ActDef.fromJson(a as Map<String, dynamic>),
      ],
    );
  }
}

/// Un tramo de la etapa: desde qué piso empieza y sus escenarios.
class ActDef {
  const ActDef({
    required this.id,
    required this.from,
    this.scenes = const [],
    this.enemyMods = const PicoDef(),
  });

  final String id;
  final int from;
  final List<String> scenes;

  /// Lo que se endurecen los rivales en este tramo (sobre los de la etapa).
  final PicoDef enemyMods;

  factory ActDef.fromJson(Map<String, dynamic> j) => ActDef(
    id: j['id'] as String,
    from: j['from'] as int? ?? 0,
    scenes: ((j['scenes'] as List?) ?? const []).cast<String>(),
    enemyMods: switch (j['enemyMods']) {
      final Map<String, dynamic> m => PicoDef.fromJson(m),
      _ => const PicoDef(),
    },
  );
}

class MapNodeDef {
  const MapNodeDef({
    required this.id,
    required this.type,
    required this.next,
    this.enemy,
    this.waves = const [],
    this.together = false,
    this.scene,
    this.light,
    this.reward,
    this.rule,
    this.challenge,
    this.mark,
    this.toll = PathToll.free,
    this.tollCost = 0,
    this.sign,
  });

  final String id;
  final NodeType type;

  /// Lo que cuesta el tramo hasta esta puerta y cuánto (jade, Aliento o
  /// llaves).
  final PathToll toll;
  final int tollCost;

  /// La pista que se ve desde el tramo; null: un punto fijo de la etapa
  /// (maestro, fuente, guardián, jefe), que se ve tal cual.
  final DoorSign? sign;

  /// Lo que dejó la memoria de la escuela (revancha, atajo de Shuang).
  final NodeMark? mark;

  /// Condición de la sala y reto opcional (peleas comunes); null: ninguno.
  final RoomRule? rule;
  final Challenge? challenge;

  /// Premio que la puerta muestra antes de entrar (salas de pelea comunes);
  /// null: el de siempre (élite, jefe) o mapas viejos.
  final RewardKind? reward;

  /// Profundidad en la etapa (0 = la primera), sacada del id `f{n}x`; -1
  /// si el id no sigue ese formato (mapas armados a mano).
  int get depth {
    final m = _depthRe.firstMatch(id);
    return m == null ? -1 : int.parse(m.group(1)!) - 1;
  }

  static final _depthRe = RegExp(r'^f(\d+)[a-z]$');

  MapNodeDef _copy({
    List<String>? next,
    String? enemy,
    bool? together,
    String? light,
    RewardKind? reward,
    bool clearReward = false,
    RoomRule? rule,
    Challenge? challenge,
    bool trial = false,
    NodeMark? mark,
    bool clearMark = false,
    PathToll? toll,
    int? tollCost,
    DoorSign? sign,
  }) => MapNodeDef(
        id: id,
        type: type,
        next: next ?? this.next,
        enemy: enemy ?? this.enemy,
        waves: waves,
        together: together ?? this.together,
        scene: scene,
        light: light ?? this.light,
        reward: clearReward ? reward : reward ?? this.reward,
        rule: trial ? rule : this.rule,
        challenge: trial ? challenge : this.challenge,
        mark: clearMark ? mark : mark ?? this.mark,
        toll: toll ?? this.toll,
        tollCost: tollCost ?? this.tollCost,
        sign: sign ?? this.sign,
      );

  MapNodeDef withNext(List<String> next) => _copy(next: next);

  MapNodeDef withReward(RewardKind? reward) =>
      _copy(reward: reward, clearReward: true);

  /// La misma sala con [rule] y [challenge]. Con el puente angosto, los
  /// rivales vienen de a uno.
  MapNodeDef withTrial(RoomRule? rule, Challenge? challenge) => _copy(
        together: together && rule != RoomRule.bridge,
        rule: rule,
        challenge: challenge,
        trial: true,
      );

  /// La luz del momento (la hora del día que va con la altitud).
  MapNodeDef withLight(String? light) => _copy(light: light);

  /// La misma sala con la marca de la memoria; [enemy] cambia quién espera
  /// (la revancha trae al que venció al caído).
  MapNodeDef withMark(NodeMark? mark, {String? enemy}) =>
      _copy(mark: mark, clearMark: true, enemy: enemy);

  /// La misma puerta con su tramo y su pista.
  MapNodeDef withToll(PathToll toll, int cost, DoorSign? sign) =>
      _copy(toll: toll, tollCost: cost, sign: sign);

  /// La misma puerta con otra pista.
  MapNodeDef withSign(DoorSign? sign) => _copy(sign: sign);

  /// El que espera en la sala: el común que encabeza el grupo, el élite o
  /// el jefe.
  final String? enemy;

  /// Enemigos que entran después de [enemy], uno por vez (grupo).
  final List<String> waves;

  /// Todos los de la sala, en el orden en que entran.
  List<String> get foes => [?enemy, ...waves];

  /// Los de [waves] no esperan: pelean junto a [enemy], todos en escena.
  final bool together;
  final List<String> next;

  /// Escenario del combate y la luz del momento (alba, niebla, ocaso): de
  /// ahí sale el nombre del camino en el mapa, que no dice quién espera.
  final String? scene;
  final String? light;

  factory MapNodeDef.fromJson(Map<String, dynamic> j) {
    final waves = ((j['waves'] as List?) ?? const []).cast<String>();
    final enemy = j['enemy'] as String?;
    // Guardados con el viejo paso de montaña: un combate contra el último
    // de la cadena (las salas de antes ya no existen).
    if (j['type'] == 'pass' && enemy != null && waves.isNotEmpty) {
      return MapNodeDef(
        id: j['id'] as String,
        type: NodeType.combat,
        enemy: waves.last,
        next: (j['next'] as List).cast<String>(),
        scene: j['scene'] as String?,
        light: j['light'] as String?,
      );
    }
    return MapNodeDef(
      id: j['id'] as String,
      type: NodeType.parse(j['type'] as String),
      enemy: enemy,
      waves: waves,
      together: j['together'] as bool? ?? false,
      next: (j['next'] as List).cast<String>(),
      scene: j['scene'] as String?,
      light: j['light'] as String?,
      reward: switch (j['reward']) {
        final String k => RewardKind.values.asNameMap()[k],
        _ => null,
      },
      rule: RoomRule.parse(j['rule']),
      challenge: Challenge.parse(j['challenge']),
      mark: NodeMark.parse(j['mark']),
      toll: PathToll.parse(j['toll']),
      tollCost: j['tollCost'] as int? ?? 0,
      sign: DoorSign.parse(j['sign']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        if (enemy != null) 'enemy': enemy,
        if (waves.isNotEmpty) 'waves': waves,
        if (together) 'together': true,
        'next': next,
        if (scene != null) 'scene': scene,
        if (light != null) 'light': light,
        if (reward != null) 'reward': reward!.name,
        if (rule != null) 'rule': rule!.name,
        if (challenge != null) 'challenge': challenge!.name,
        if (mark != null) 'mark': mark!.name,
        if (toll != PathToll.free) 'toll': toll.name,
        if (tollCost != 0) 'tollCost': tollCost,
        if (sign != null) 'sign': sign!.name,
      };
}

/// Un piso del mapa generado: cuántos nodos tiene, de qué tipo pueden ser
/// (con su peso) y qué enemigos pueden salir en sus combates.
class FloorDef {
  const FloorDef({
    required this.minWidth,
    required this.maxWidth,
    required this.types,
    this.enemies = const [],
    this.packs = const {1: 1},
    this.together = 0,
    this.escort = 0,
    this.escorts = const [],
    this.elite = 0,
    this.elites = const [],
    this.scene,
  });

  final int minWidth;
  final int maxWidth;
  final Map<NodeType, int> types;
  final List<String> enemies;

  /// Peso de cada tamaño de grupo en los combates comunes ({1: 3, 2: 2}).
  final Map<int, int> packs;

  /// Chance (en %) de que un grupo de dos pelee a la vez en vez de en
  /// oleadas.
  final int together;

  /// Chance (en %) de que el élite del piso venga con uno de [escorts] a su
  /// lado, peleando a la vez.
  final int escort;
  final List<String> escorts;

  /// Chance (en %) de que uno de los combates del piso sea un élite
  /// opcional (uno de [elites]): un desvío con más riesgo y talismán, si el
  /// piso tiene otro lugar por donde pasar.
  final int elite;
  final List<String> elites;

  /// Escenario fijo de los combates del piso (la cumbre del jefe); si no,
  /// sale al azar de [GameBalance.scenes].
  final String? scene;

  factory FloorDef.fromJson(Map<String, dynamic> j) {
    final width = j['width'];
    final (min, max) = switch (width) {
      final List w => (w[0] as int, w[1] as int),
      final int w => (w, w),
      _ => (1, 1),
    };
    return FloorDef(
      minWidth: min,
      maxWidth: max,
      types: {
        for (final e in (j['types'] as Map<String, dynamic>).entries)
          NodeType.parse(e.key): e.value as int,
      },
      enemies: ((j['enemies'] as List?) ?? const []).cast<String>(),
      packs: switch (j['packs']) {
        final Map<String, dynamic> m => {
            for (final e in m.entries) int.parse(e.key): e.value as int,
          },
        _ => const {1: 1},
      },
      together: j['together'] as int? ?? 0,
      escort: j['escort'] as int? ?? 0,
      escorts: ((j['escorts'] as List?) ?? const []).cast<String>(),
      elite: j['elite'] as int? ?? 0,
      elites: ((j['elites'] as List?) ?? const []).cast<String>(),
      scene: j['scene'] as String?,
    );
  }
}

/// Precios del mercader, en jade.
class MerchantDef {
  const MerchantDef({
    this.cards = 3,
    this.card = 25,
    this.talisman = 60,
    this.remove = 35,
    this.upgrade = 30,
    this.sale = 40,
    this.tea = 15,
    this.teaHeal = 15,
    this.rareTalisman = false,
    this.weapon = 50,
    this.weaponForge = 35,
    this.rare = 0,
  });

  /// Cartas en venta.
  final int cards;
  final int card;
  final int talisman;
  final int remove;
  final int upgrade;

  /// Descuento (%) de la carta en oferta.
  final int sale;

  /// Té de jengibre: precio y Vida que cura (una vez por tienda).
  final int tea;
  final int teaHeal;

  /// Si el talismán en venta es raro (los mercaderes de más arriba).
  final bool rareTalisman;

  /// Arma (si no tenés) y templarla un nivel (si ya tenés).
  final int weapon;
  final int weaponForge;

  /// Vitrina: un talismán raro aparte, caro (0 = este mercader no tiene).
  final int rare;

  /// Precio de una carta en oferta.
  int get salePrice => (card * (100 - sale) / 100).round();

  /// Los mismos precios con [pct] % de descuento (meridianos); negativo es
  /// recargo (Picos).
  MerchantDef discounted(int pct) {
    if (pct == 0) return this;
    int off(int v) => (v * (100 - pct) / 100).round();
    return MerchantDef(
      cards: cards,
      card: off(card),
      talisman: off(talisman),
      remove: off(remove),
      upgrade: off(upgrade),
      sale: sale,
      tea: off(tea),
      teaHeal: teaHeal,
      rareTalisman: rareTalisman,
      weapon: off(weapon),
      weaponForge: off(weaponForge),
      rare: off(rare),
    );
  }

  factory MerchantDef.fromJson(Map<String, dynamic> j) => MerchantDef(
        cards: j['cards'] as int? ?? 3,
        card: j['card'] as int? ?? 25,
        talisman: j['talisman'] as int? ?? 60,
        remove: j['remove'] as int? ?? 35,
        upgrade: j['upgrade'] as int? ?? 30,
        sale: j['sale'] as int? ?? 40,
        tea: j['tea'] as int? ?? 15,
        teaHeal: j['teaHeal'] as int? ?? 15,
        rareTalisman: j['rareTalisman'] as bool? ?? false,
        weapon: j['weapon'] as int? ?? 50,
        weaponForge: j['weaponForge'] as int? ?? 35,
        rare: j['rare'] as int? ?? 0,
      );
}

/// Ajustes de una dificultad. Los porcentajes se aplican a los enemigos
/// de la subida (no a los muñecos de las lecciones).
class DifficultyDef {
  const DifficultyDef({
    required this.hanzi,
    required this.playerHp,
    required this.fountainHeal,
    this.enemyHp = 100,
    this.enemyDamage = 100,
    this.enemyStructure = 100,
  });

  final String hanzi;
  final int playerHp;
  final int fountainHeal;
  final int enemyHp;
  final int enemyDamage;
  final int enemyStructure;

  factory DifficultyDef.fromJson(Map<String, dynamic> j) => DifficultyDef(
        hanzi: j['hanzi'] as String,
        playerHp: j['playerHp'] as int,
        fountainHeal: j['fountainHeal'] as int,
        enemyHp: j['enemyHp'] as int? ?? 100,
        enemyDamage: j['enemyDamage'] as int? ?? 100,
        enemyStructure: j['enemyStructure'] as int? ?? 100,
      );
}

/// Una regla de Pico. Se acumulan: el Pico N suma las reglas del 1 al N.
/// Los porcentajes se suman a los de la dificultad.
class PicoDef {
  const PicoDef({
    this.enemyHp = 0,
    this.commonHp = 0,
    this.eliteHp = 0,
    this.bossHp = 0,
    this.enemyDamage = 0,
    this.enemyStructure = 0,
    this.fountainHeal = 0,
    this.playerHp = 0,
    this.enemyGuard = 0,
    this.eliteThorns = 0,
    this.breathes = 0,
    this.merchantPct = 0,
    this.fury = 0,
    this.fog = 0,
    this.bells = 0,
    this.eliteSecond = 0,
    this.thinAir = 0,
    this.bossPhase = 0,
  });

  final int enemyHp;
  final int commonHp;
  final int eliteHp;
  final int bossHp;
  final int enemyDamage;
  final int enemyStructure;
  final int fountainHeal;
  final int playerHp;

  /// Guardia con la que arranca cada rival (se le cae al actuar).
  final int enemyGuard;

  /// Espinas que suman los élites.
  final int eliteThorns;

  /// Respiros de más (o de menos) por combate.
  final int breathes;

  /// Recargo (%) en los precios del mercader.
  final int merchantPct;

  /// Furia de la montaña: después de cada acción, los golpes del rival
  /// suman esto (se acumula y no se calma al desequilibrarlo, pero un
  /// rival desequilibrado que pierde la acción tampoco se enfurece).
  final int fury;

  /// Reglas de los Picos (1 = está; se acumulan como los números).
  /// Niebla de altura: en toda pelea, el primer turno del rival no se ve.
  final int fog;

  /// Campanas: élites y jefes pelean con la campana de las salas.
  final int bells;

  /// Élites con dos preguntas: cada élite suma su segunda (`second`).
  final int eliteSecond;

  /// Aire fino: este Aliento de menos por turno hasta que respirás.
  final int thinAir;

  /// El jefe se levanta una vez más: una fase de más al final.
  final int bossPhase;

  PicoDef operator +(PicoDef o) => PicoDef(
        enemyHp: enemyHp + o.enemyHp,
        commonHp: commonHp + o.commonHp,
        eliteHp: eliteHp + o.eliteHp,
        bossHp: bossHp + o.bossHp,
        enemyDamage: enemyDamage + o.enemyDamage,
        enemyStructure: enemyStructure + o.enemyStructure,
        fountainHeal: fountainHeal + o.fountainHeal,
        playerHp: playerHp + o.playerHp,
        enemyGuard: enemyGuard + o.enemyGuard,
        eliteThorns: eliteThorns + o.eliteThorns,
        breathes: breathes + o.breathes,
        merchantPct: merchantPct + o.merchantPct,
        fury: fury + o.fury,
        fog: fog + o.fog,
        bells: bells + o.bells,
        eliteSecond: eliteSecond + o.eliteSecond,
        thinAir: thinAir + o.thinAir,
        bossPhase: bossPhase + o.bossPhase,
      );

  factory PicoDef.fromJson(Map<String, dynamic> j) => PicoDef(
        enemyHp: j['enemyHp'] as int? ?? 0,
        commonHp: j['commonHp'] as int? ?? 0,
        eliteHp: j['eliteHp'] as int? ?? 0,
        bossHp: j['bossHp'] as int? ?? 0,
        enemyDamage: j['enemyDamage'] as int? ?? 0,
        enemyStructure: j['enemyStructure'] as int? ?? 0,
        fountainHeal: j['fountainHeal'] as int? ?? 0,
        playerHp: j['playerHp'] as int? ?? 0,
        enemyGuard: j['enemyGuard'] as int? ?? 0,
        eliteThorns: j['eliteThorns'] as int? ?? 0,
        breathes: j['breathes'] as int? ?? 0,
        merchantPct: j['merchantPct'] as int? ?? 0,
        fury: j['fury'] as int? ?? 0,
        fog: j['fog'] as int? ?? 0,
        bells: j['bells'] as int? ?? 0,
        eliteSecond: j['eliteSecond'] as int? ?? 0,
        thinAir: j['thinAir'] as int? ?? 0,
        bossPhase: j['bossPhase'] as int? ?? 0,
      );
}

/// Tipos de premio de un combate ganado (se revela al ganar).
enum RewardKind { cards, jade, lotus, upgrade, tea, talisman, weapon }

/// Legado: la carta del anterior conserva [upgradePct]% de sus mejoras;
/// la otra opción es [maxHp] de Vida máxima si llegó a la etapa [hpStage]
/// (0 = la primera) o [jade] si no.
/// Respiro entre oleadas (`packs.breather`): cuánto da cada premio.
/// En 0 no se ofrece; sin datos, las oleadas entran sin pausa.
class BreatherDef {
  const BreatherDef({this.healPct = 0, this.draw = 0, this.breath = 0, this.fist = 0});

  static const none = BreatherDef();

  /// Respirar: cura este % de la Vida máxima.
  final int healPct;

  /// Concentrarte: robás [draw] cartas y sumás [breath] de aliento.
  final int draw;
  final int breath;

  /// Afilar los puños: + daño a los puños por el resto del combate.
  final int fist;

  factory BreatherDef.fromJson(Map<String, dynamic> j) => BreatherDef(
        healPct: j['healPct'] as int? ?? 0,
        draw: j['draw'] as int? ?? 0,
        breath: j['breath'] as int? ?? 0,
        fist: j['fist'] as int? ?? 0,
      );
}

class LegacyDef {
  const LegacyDef({
    this.enabled = false,
    this.upgradePct = 50,
    this.maxHp = 0,
    this.jade = 0,
    this.hpStage = 1,
  });

  /// Sin datos: no hay legado.
  static const none = LegacyDef();

  final bool enabled;
  final int upgradePct;
  final int maxHp;
  final int jade;
  final int hpStage;

  factory LegacyDef.fromJson(Map<String, dynamic> j) => LegacyDef(
        enabled: true,
        upgradePct: j['upgradePct'] as int? ?? 50,
        maxHp: j['maxHp'] as int? ?? 0,
        jade: j['jade'] as int? ?? 0,
        hpStage: j['hpStage'] as int? ?? 1,
      );
}

/// Qué premio deja un combate común: pesos por etapa y cuánto da cada uno.
class CombatRewardsDef {
  const CombatRewardsDef({
    this.weights = const [],
    this.jade = const [],
    this.teaPct = const [],
    this.talismanChoices = 2,
    this.maxWithoutCards = 2,
  });

  /// Sin datos: siempre cartas (datos viejos y pruebas).
  static const none = CombatRewardsDef();

  final List<Map<RewardKind, int>> weights;
  final List<int> jade;

  /// Vida máxima (%) que cura el té.
  final List<int> teaPct;
  final int talismanChoices;

  /// Premios seguidos sin cartas como máximo.
  final int maxWithoutCards;

  static T _at<T>(List<T> l, int stage, T fallback) =>
      l.isEmpty ? fallback : l[stage.clamp(0, l.length - 1)];

  Map<RewardKind, int> weightsAt(int stage) =>
      _at(weights, stage, const {RewardKind.cards: 1});
  int jadeAt(int stage) => _at(jade, stage, 0);
  int teaPctAt(int stage) => _at(teaPct, stage, 0);

  factory CombatRewardsDef.fromJson(Map<String, dynamic> j) =>
      CombatRewardsDef(
        weights: [
          for (final w in (j['weights'] as List?) ?? const [])
            {
              for (final e in (w as Map<String, dynamic>).entries)
                RewardKind.values.byName(e.key): e.value as int,
            },
        ],
        jade: ((j['jade'] as List?) ?? const []).cast<int>(),
        teaPct: ((j['teaPct'] as List?) ?? const []).cast<int>(),
        talismanChoices: j['talismanChoices'] as int? ?? 2,
        maxWithoutCards: j['maxWithoutCards'] as int? ?? 2,
      );
}

class GameBalance {
  const GameBalance({
    required this.playerHp,
    required this.playerStructure,
    required this.startStance,
    required this.breathesPerCombat,
    this.breatheCost = 1,
    this.breatheMinDraw = 3,
    this.breatheChargeAt = 3,
    this.breatheMax = 2,
    this.breatheBreath = 2,
    this.breatheStructure = 5,
    this.counterDraw = 2,
    this.techTigerDamage = 12,
    this.techTigerStructure = 5,
    this.techSnakeHits = 3,
    this.techSnakeDamage = 4,
    this.techSnakeStructure = 2,
    this.techCraneDamage = 6,
    this.techCraneGuard = 8,
    this.techCraneDraw = 2,
    required this.novice,
    required this.styles,
    required this.pathChoices,
    required this.deflectEnemyStructureLoss,
    required this.deflectBreathBonus,
    required this.playerBreakBreathPenalty,
    required this.enemyBreakDamagePct,
    this.phaseGuard = 0,
    this.askPunish = 0,
    required this.rewardChoices,
    required this.rewardPools,
    this.rarityWeights = const {},
    this.raritySurcharge = const {},
    this.talismanChoices = 3,
    required this.fountainHeal,
    required this.fountainUpgrade,
    this.fountainTemper = 1,
    this.fountainRemoveMaxHp = 0,
    required this.stages,
    this.fixedMap,
    this.stageHeal = 100,
    this.stageJade = 0,
    this.jadeCommon = 0,
    this.jadeElite = 0,
    this.jadeDetour = 0,
    this.jadeSpread = 0,
    this.merchant = const MerchantDef(),
    this.stageMerchants = const [],
    this.masterForms = 2,
    this.packHp = const [100],
    this.packJade = 0,
    this.packTogetherHp = 100,
    this.packTogetherDamage = 100,
    this.escortEliteHp = 100,
    this.escortHp = 100,
    this.escortDamage = 100,
    this.breather = BreatherDef.none,
    this.rooms = RoomsDef.none,
    this.tolls = TollsDef.none,
    this.merchantEvery = 0,
    this.merchantSpread = 0,
    this.path = const PathRules(),
    this.baoFriendPct = 0,
    this.pagePct = 0,
    this.pagesPerRun = 0,
    required this.difficulties,
    this.picos = const [],
    this.awakeningChoices = 3,
    this.vowChoices = 3,
    this.dominion = DominionDef.none,
    this.cultivation = CultivationDef.none,
    this.meridians = MeridianDef.none,
    this.school = SchoolDef.none,
    this.mastery = MasteryDef.none,
    this.combatRewards = CombatRewardsDef.none,
    this.legacy = LegacyDef.none,
  });

  final int playerHp;
  final int playerStructure;
  final Stance startStance;
  final int breathesPerCombat;

  /// Aliento que cuesta Respirar (cambiar toda la mano).
  final int breatheCost;

  /// Cartas que roba Respirar como mínimo (aunque la mano esté vacía).
  final int breatheMinDraw;

  /// Pasos de carga (desvío, forma, aliento contenido) por cada Respirar.
  final int breatheChargeAt;

  /// Cargas de Respirar que se pueden guardar a la vez.
  final int breatheMax;

  /// Aliento que devuelve Respirar en modo Aliento.
  final int breatheBreath;

  /// Estructura que devuelve Respirar en modo Estructura.
  final int breatheStructure;

  /// Cartas que roba el Contragolpe en modo robar.
  final int counterDraw;

  /// Técnica del Camino. Tigre: un golpe grande.
  final int techTigerDamage;
  final int techTigerStructure;

  /// Serpiente: varios golpes seguidos.
  final int techSnakeHits;
  final int techSnakeDamage;
  final int techSnakeStructure;

  /// Grulla: golpe, Guardia a la altura actual y cartas.
  final int techCraneDamage;
  final int techCraneGuard;
  final int techCraneDraw;
  final StyleStats novice;
  final Map<Style, StyleStats> styles;

  /// Cuántos caminos (al azar) ofrece el santuario.
  final int pathChoices;
  final int deflectEnemyStructureLoss;
  final int deflectBreathBonus;
  final int playerBreakBreathPenalty;
  /// Daño que recibe un enemigo desequilibrado, en % (150 = ×1,5).
  final int enemyBreakDamagePct;

  /// Guardia que gana un enemigo al cambiar de fase.
  final int phaseGuard;

  /// Daño de más del golpe de un élite si no respondiste su pregunta.
  final int askPunish;
  final int rewardChoices;
  final List<String> rewardPools;

  /// Peso de cada rareza al sortear premios y tienda (sin dato: 1).
  final Map<CardRarity, int> rarityWeights;

  /// Recargo en la tienda según la rareza (sin dato: 0).
  final Map<CardRarity, int> raritySurcharge;

  int rarityWeight(CardRarity r) => rarityWeights[r] ?? 1;
  int surchargeFor(CardRarity r) => raritySurcharge[r] ?? 0;

  /// Talismanes que ofrece el élite al vencerlo.
  final int talismanChoices;
  final int fountainHeal;
  final int fountainUpgrade;
  /// Cartas que templa la fuente de una vez (cada una +[fountainUpgrade]).
  final int fountainTemper;
  /// Vida máxima que suma la fuente al purificar (quitar una carta).
  final int fountainRemoveMaxHp;
  /// Etapas de la subida, de abajo hacia arriba. Vencer al jefe de una
  /// lleva a la siguiente; vencer al de la última es la cumbre.
  final List<StageDef> stages;

  /// Primera etapa (y la única con el formato viejo).
  StageDef get stage => stages.first;

  /// Pisos de la primera etapa.
  List<FloorDef> get floors => stage.floors;
  List<String> get scenes => stage.scenes;
  List<String> get lights => stage.lights;

  /// Pisos de toda la subida (para el registro: "piso 14 de 27").
  int get totalFloors => stages.fold(0, (a, s) => a + s.floors.length);

  /// Mapa fijo (solo para el simulador); si no hay, se genera por run.
  final List<MapNodeDef>? fixedMap;

  /// Al vencer al jefe de una etapa intermedia: porcentaje de la Vida que
  /// falta que se recupera y jade para gastar en la etapa siguiente.
  final int stageHeal;
  final int stageJade;

  /// Jade que se gana al vencer a un común o a un élite (más 0..spread).
  final int jadeCommon;
  final int jadeElite;

  /// Jade extra del élite opcional (el desvío), además del suyo.
  final int jadeDetour;
  final int jadeSpread;
  final MerchantDef merchant;

  /// Mercader de cada etapa: el base con lo que la etapa cambia (`merchant`
  /// dentro de la etapa). Más arriba, todo cuesta más y hay otras cosas.
  final List<MerchantDef> stageMerchants;

  /// Vida (%) de cada enemigo según el tamaño del grupo: [100, 70, 58].
  final List<int> packHp;

  /// Jade extra por cada enemigo de más en el grupo.
  final int packJade;

  /// Vida (en %) de cada uno cuando dos pelean a la vez.
  final int packTogetherHp;

  /// Daño (en %) de los golpes de cada uno cuando dos pelean a la vez.
  final int packTogetherDamage;

  /// Élite con escolta: Vida (%) del élite, Vida (%) del que lo acompaña y
  /// daño (%) de los dos. El élite casi entero; la escolta, liviana.
  final int escortEliteHp;
  final int escortHp;
  final int escortDamage;

  /// Premio chico entre una oleada y la siguiente.
  final BreatherDef breather;

  /// Condiciones de sala y retos de las peleas comunes.
  final RoomsDef rooms;

  /// Los tramos con costo entre puertas.
  final TollsDef tolls;

  int packHpPct(int size) =>
      packHp.isEmpty ? 100 : packHp[(size - 1).clamp(0, packHp.length - 1)];

  /// El mercader ambulante aparece cada [merchantEvery] combates ganados
  /// (± [merchantSpread]); 0 = solo en sus nodos del mapa.
  final int merchantEvery;
  final int merchantSpread;

  /// Reglas de las puertas del sendero.
  final PathRules path;

  /// Descuento (%) de Tío Bao cuando ya contó toda su historia.
  final int baoFriendPct;

  /// Probabilidad (%) de que un cofre traiga una página suelta, y cuántas
  /// como mucho por subida.
  final int pagePct;
  final int pagesPerRun;

  MerchantDef merchantAt(int stage) =>
      stage < stageMerchants.length ? stageMerchants[stage] : merchant;

  /// Formas que ofrece el maestro errante.
  final int masterForms;
  final Map<Difficulty, DifficultyDef> difficulties;

  DifficultyDef difficulty(Difficulty d) => difficulties[d]!;

  /// Reglas de los Picos, del 1 al 10.
  final List<PicoDef> picos;

  /// Reglas acumuladas hasta el Pico [n] (0 = ninguna).
  PicoDef picoMods(int n) =>
      picos.take(n).fold(const PicoDef(), (a, p) => a + p);

  /// Estadísticas del camino, o las del novicio si todavía no eligió.
  StyleStats statsOf(Style? s) => s == null ? novice : styles[s]!;

  /// Un despertar de cualquier camino.
  AwakeningDef awakening(String id) =>
      styles.values.expand((s) => s.awakenings).firstWhere(
            (a) => a.id == id,
            orElse: () => throw ArgumentError('Despertar desconocido: $id'),
          );

  /// Suma de los despertares de una run.
  AwakeningEffect awakeningsEffect(Iterable<String> ids) => ids.fold(
        AwakeningEffect.none,
        (a, id) => a + awakening(id).effect,
      );

  /// Cuántos despertares se ofrecen al superar una etapa.
  final int awakeningChoices;

  /// Votos que ofrece el campamento entre etapas.
  final int vowChoices;

  /// Dominio de la etapa: la barra que se llena ganando peleas y, en cada
  /// umbral, deja elegir una bendición del lugar.
  final DominionDef dominion;

  /// Reinos del cultivo y cuánto aliento deja cada subida.
  final CultivationDef cultivation;

  /// Árbol de meridianos, dones de los reinos y semillas de loto.
  final MeridianDef meridians;

  /// Edificios de la escuela que se restauran con jade.
  final SchoolDef school;

  /// Maestría por camino: experiencia y lo que abre cada nivel.
  final MasteryDef mastery;

  /// Premios variados de los combates.
  final CombatRewardsDef combatRewards;

  /// Lo que el discípulo anterior le deja al siguiente.
  final LegacyDef legacy;

  static int _escort(Map<String, dynamic> run, String key) =>
      ((run['packs'] as Map<String, dynamic>?)?['escort']
              as Map<String, dynamic>?)?[key] as int? ??
      100;

  factory GameBalance.fromJson(Map<String, dynamic> j) {
    final player = j['player'] as Map<String, dynamic>;
    final styles = j['styles'] as Map<String, dynamic>;
    final deflect = j['deflect'] as Map<String, dynamic>;
    final rewards = j['rewards'] as Map<String, dynamic>;
    final fountain = j['fountain'] as Map<String, dynamic>;
    final run = j['run'] as Map<String, dynamic>;
    final jade = (j['jade'] as Map<String, dynamic>?) ?? const {};
    return GameBalance(
      playerHp: player['hp'] as int,
      playerStructure: player['structure'] as int,
      startStance: Stance.parse(player['startStance'] as String)!,
      breathesPerCombat: player['breathesPerCombat'] as int,
      breatheCost: player['breatheCost'] as int? ?? 1,
      breatheMinDraw: player['breatheMinDraw'] as int? ?? 3,
      breatheChargeAt: player['breatheChargeAt'] as int? ?? 3,
      breatheMax: player['breatheMax'] as int? ?? 2,
      breatheBreath: player['breatheBreath'] as int? ?? 2,
      breatheStructure: player['breatheStructure'] as int? ?? 5,
      counterDraw: player['counterDraw'] as int? ?? 2,
      techTigerDamage: player['techTigerDamage'] as int? ?? 12,
      techTigerStructure: player['techTigerStructure'] as int? ?? 5,
      techSnakeHits: player['techSnakeHits'] as int? ?? 3,
      techSnakeDamage: player['techSnakeDamage'] as int? ?? 4,
      techSnakeStructure: player['techSnakeStructure'] as int? ?? 2,
      techCraneDamage: player['techCraneDamage'] as int? ?? 6,
      techCraneGuard: player['techCraneGuard'] as int? ?? 8,
      techCraneDraw: player['techCraneDraw'] as int? ?? 2,
      novice: StyleStats.fromJson(j['novice'] as Map<String, dynamic>),
      styles: {
        for (final e in styles.entries)
          Style.parse(e.key): StyleStats.fromJson(e.value as Map<String, dynamic>),
      },
      pathChoices: (j['paths'] as Map<String, dynamic>)['choices'] as int,
      deflectEnemyStructureLoss: deflect['enemyStructureLoss'] as int,
      deflectBreathBonus: deflect['breathBonus'] as int,
      playerBreakBreathPenalty:
          (j['playerBreak'] as Map<String, dynamic>)['breathPenalty'] as int,
      enemyBreakDamagePct: switch (j['enemyBreak'] as Map<String, dynamic>) {
        {'damagePct': final int pct} => pct,
        final m => (m['damageMultiplier'] as int) * 100,
      },
      phaseGuard: (j['enemyBreak'] as Map<String, dynamic>)['phaseGuard'] as int? ?? 0,
      askPunish: (j['enemyBreak'] as Map<String, dynamic>)['askPunish'] as int? ?? 0,
      rewardChoices: rewards['choices'] as int,
      rewardPools: (rewards['pools'] as List).cast<String>(),
      rarityWeights: {
        for (final e in ((rewards['rarityWeights'] as Map<String, dynamic>?) ??
                const {})
            .entries)
          CardRarity.parse(e.key): e.value as int,
      },
      raritySurcharge: {
        for (final e in ((rewards['raritySurcharge'] as Map<String, dynamic>?) ??
                const {})
            .entries)
          CardRarity.parse(e.key): e.value as int,
      },
      talismanChoices: rewards['talismanChoices'] as int? ?? 3,
      fountainHeal: fountain['heal'] as int,
      fountainUpgrade: fountain['upgrade'] as int,
      fountainTemper: fountain['temper'] as int? ?? 1,
      fountainRemoveMaxHp: fountain['removeMaxHp'] as int? ?? 0,
      stages: switch (run['stages']) {
        final List stages => [
            for (final st in stages) StageDef.fromJson(st as Map<String, dynamic>),
          ],
        _ => [StageDef.fromJson(run['stage'] as Map<String, dynamic>, run)],
      },
      stageHeal: (run['stageClear'] as Map<String, dynamic>?)?['heal'] as int? ?? 100,
      stageJade: (run['stageClear'] as Map<String, dynamic>?)?['jade'] as int? ?? 0,
      fixedMap: switch (run['nodes']) {
        final List nodes => [
            for (final n in nodes) MapNodeDef.fromJson(n as Map<String, dynamic>),
          ],
        _ => null,
      },
      jadeCommon: jade['common'] as int? ?? 0,
      jadeElite: jade['elite'] as int? ?? 0,
      jadeDetour: jade['detour'] as int? ?? 0,
      jadeSpread: jade['spread'] as int? ?? 0,
      merchant: MerchantDef.fromJson(
        (j['merchant'] as Map<String, dynamic>?) ?? const {},
      ),
      stageMerchants: [
        for (final st in (run['stages'] as List?) ?? const [])
          MerchantDef.fromJson({
            ...(j['merchant'] as Map<String, dynamic>?) ?? const {},
            ...((st as Map<String, dynamic>)['merchant']
                    as Map<String, dynamic>?) ??
                const {},
          }),
      ],
      awakeningChoices: run['awakeningChoices'] as int? ?? 3,
      vowChoices: run['vowChoices'] as int? ?? 3,
      dominion: DominionDef.fromJson(run['dominion'] as Map<String, dynamic>?),
      packHp: ((run['packs'] as Map<String, dynamic>?)?['hpPct'] as List?)
              ?.cast<int>() ??
          const [100],
      packJade:
          (run['packs'] as Map<String, dynamic>?)?['jadePerExtra'] as int? ?? 0,
      packTogetherHp:
          (run['packs'] as Map<String, dynamic>?)?['togetherHpPct'] as int? ??
          100,
      packTogetherDamage:
          (run['packs'] as Map<String, dynamic>?)?['togetherDamagePct']
              as int? ??
          100,
      escortEliteHp: _escort(run, 'eliteHpPct'),
      escortHp: _escort(run, 'hpPct'),
      escortDamage: _escort(run, 'damagePct'),
      rooms: RoomsDef.fromJson(run['rooms'] as Map<String, dynamic>?),
      tolls: TollsDef.fromJson(run['tolls'] as Map<String, dynamic>?),
      breather: switch ((run['packs'] as Map<String, dynamic>?)?['breather']) {
        final Map<String, dynamic> m => BreatherDef.fromJson(m),
        _ => BreatherDef.none,
      },
      merchantEvery:
          (run['wanderingMerchant'] as Map<String, dynamic>?)?['every'] as int? ??
              0,
      merchantSpread:
          (run['wanderingMerchant'] as Map<String, dynamic>?)?['spread']
                  as int? ??
              0,
      path: PathRules.fromJson(run['path'] as Map<String, dynamic>?),
      baoFriendPct:
          (run['threads'] as Map<String, dynamic>?)?['baoFriendPct'] as int? ?? 0,
      pagePct:
          (run['threads'] as Map<String, dynamic>?)?['pagePct'] as int? ?? 0,
      pagesPerRun:
          (run['threads'] as Map<String, dynamic>?)?['pagesPerRun'] as int? ?? 0,
      masterForms:
          ((j['master'] as Map<String, dynamic>?) ?? const {})['forms'] as int? ??
              2,
      difficulties: {
        for (final e in (j['difficulties'] as Map<String, dynamic>).entries)
          Difficulty.parse(e.key):
              DifficultyDef.fromJson(e.value as Map<String, dynamic>),
      },
      picos: [
        for (final p in (j['picos'] as List?) ?? const [])
          PicoDef.fromJson(p as Map<String, dynamic>),
      ],
      cultivation: switch (j['cultivation']) {
        final Map<String, dynamic> c => CultivationDef.fromJson(c),
        _ => CultivationDef.none,
      },
      meridians: switch (j['meridians']) {
        final Map<String, dynamic> m => MeridianDef.fromJson(m),
        _ => MeridianDef.none,
      },
      school: switch (j['school']) {
        final Map<String, dynamic> m => SchoolDef.fromJson(m),
        _ => SchoolDef.none,
      },
      mastery: MasteryDef.fromJson(j['mastery'] as Map<String, dynamic>?),
      combatRewards: switch (j['combatRewards']) {
        final Map<String, dynamic> m => CombatRewardsDef.fromJson(m),
        _ => CombatRewardsDef.none,
      },
      legacy: switch (j['legacy']) {
        final Map<String, dynamic> m => LegacyDef.fromJson(m),
        _ => LegacyDef.none,
      },
    );
  }
}

/// Dominio de la etapa: cada pelea ganada suma [win] (el élite, [elite]) y
/// al llegar a cada umbral se elige una de [choices] bendiciones del lugar.
class DominionDef {
  const DominionDef({
    this.thresholds = const [],
    this.win = 1,
    this.elite = 2,
    this.choices = 3,
    this.challenge = 1,
    this.explore = 1,
  });

  static const none = DominionDef();

  final List<int> thresholds;
  final int win;
  final int elite;
  final int choices;

  /// Extra por cumplir el reto de la sala.
  final int challenge;

  /// Por resolver un evento sin pelea (explorar).
  final int explore;

  /// El umbral siguiente a [points] (null = ya se alcanzaron todos).
  int? next(int points) {
    for (final t in thresholds) {
      if (t > points) return t;
    }
    return null;
  }

  /// Cuántos umbrales alcanza [points].
  int reached(int points) => thresholds.where((t) => t <= points).length;

  factory DominionDef.fromJson(Map<String, dynamic>? j) => j == null
      ? none
      : DominionDef(
          thresholds: ((j['thresholds'] as List?) ?? const []).cast<int>(),
          win: j['win'] as int? ?? 1,
          elite: j['elite'] as int? ?? 2,
          choices: j['choices'] as int? ?? 3,
          challenge: j['challenge'] as int? ?? 1,
          explore: j['explore'] as int? ?? 1,
        );
}
