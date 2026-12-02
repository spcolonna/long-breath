import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../domain/combat/combat_action.dart';
import '../../domain/combat/combat_engine.dart';
import '../../domain/combat/combat_event.dart';
import '../../domain/combat/combat_state.dart';
import '../../domain/model/enums.dart';
import '../../domain/run/revelations.dart';
import '../../domain/run/feats.dart';
import '../../domain/run/ghost.dart';
import '../tutorial/lessons.dart';
import '../log/run_log.dart';
import '../../domain/model/room.dart';
import '../providers.dart';
import 'run_controller.dart';

/// Lo que ve la pantalla de combate: estado, últimos eventos y selección.
class CombatView {
  const CombatView({
    required this.state,
    this.events = const [],
    this.seq = 0,
    this.selected,
    this.retaining = false,
    this.retain = const {},
    this.lessonId,
    this.instance = 0,
  });

  final CombatState state;
  final List<CombatEvent> events;

  /// Crece con cada acción, para que la UI dispare animaciones una sola vez.
  final int seq;
  final int? selected;
  final bool retaining;
  final Set<int> retain;

  /// Lección del tutorial en curso: el combate no pertenece a ninguna run.
  final String? lessonId;
  bool get tutorial => lessonId != null;

  /// Distinto en cada combate nuevo (o lección reiniciada): la pantalla se
  /// arma de cero en vez de arrastrar animaciones del anterior.
  final int instance;

  CombatView copyWith({
    CombatState? state,
    List<CombatEvent>? events,
    int? seq,
    int? Function()? selected,
    bool? retaining,
    Set<int>? retain,
  }) => CombatView(
    state: state ?? this.state,
    events: events ?? this.events,
    seq: seq ?? this.seq,
    selected: selected == null ? this.selected : selected(),
    retaining: retaining ?? this.retaining,
    retain: retain ?? this.retain,
    lessonId: lessonId,
    instance: instance,
  );
}

class CombatController extends Notifier<CombatView?> {
  @override
  CombatView? build() => null;

  CombatEngine get engine => ref.read(combatEngineProvider);

  static int _instances = 0;

  void start() {
    final runCtl = ref.read(runControllerProvider.notifier);
    final (seed, pack) = runCtl.beginCombat();
    final run = ref.read(runControllerProvider)!;
    final room = ref.read(runEngineProvider).fightNodeOf(run);
    // El Discípulo Perdido pelea con el camino del caído que lleva.
    final foes = [
      for (final id in pack) id == ghostEnemy ? ghostFoe(run.ghost) : id,
    ];
    final r = engine.start(
      deck: run.deck,
      enemyId: foes.first,
      waves: foes.sublist(1),
      together: ref.read(runEngineProvider).togetherOf(run),
      style: run.style,
      playerHp: run.hp,
      maxHp: run.maxHp,
      difficulty: run.difficulty,
      pico: run.pico,
      stage: run.stage,
      act: ref.read(runEngineProvider).actOf(run),
      seed: seed,
      forms: run.knownForms,
      talismans: run.talismans,
      weapon: run.weapon,
      weaponLevel: run.weaponLevel,
      awakenings: run.awakenings,
      meta: run.meta,
      revealed: revealedOf(run.known),
      revealedPct: revealedStructurePct,
      room: room?.rule,
      challenge: room?.challenge,
      weakenPct: room?.mark == NodeMark.shuang
          ? ref.read(dataProvider).balance.rooms.shuangWeaken
          : 0,
      breathToll: room?.toll == PathToll.breath ? room!.tollCost : 0,
      stageRule: true,
    );
    state = CombatView(
      state: r.state,
      events: r.events,
      seq: 1,
      instance: ++_instances,
    );
    runCtl.log([
      ...combatHeader(r.state, foes),
      if (eventsLine(r.events) case final e when e.isNotEmpty) '     al empezar: $e',
      ...turnSnapshot(r.state, engine),
    ]);
  }

  /// Anota la jugada y sus efectos (no en las lecciones).
  void _log(CombatView before, CombatAction action, CombatResult r) {
    if (before.tutorial) return;
    final effects = eventsLine(r.events);
    ref.read(runControllerProvider.notifier).log([
      logLine(
        '  ${actionLine(action, before.state)}'
        '${effects.isEmpty ? '' : ' → $effects'}',
      ),
      // Al empezar cada turno, y al terminar la pelea (cómo quedó cada uno).
      if (r.events.any((e) => e is TurnStarted) || r.state.isOver)
        ...turnSnapshot(r.state, engine),
    ]);
  }

  /// Lección contra un muñeco de madera, con el mazo en orden fijo.
  void startLesson(String lessonId) {
    final setup = lessonById(lessonId).setup!;
    final r = engine.start(
      deck: [
        for (final (i, id) in setup.deck.indexed)
          CombatCard(uid: i, cardId: id),
      ],
      enemyId: setup.enemyId,
      style: null,
      playerHp: ref.read(dataProvider).balance.playerHp,
      seed: 1,
      shuffle: false,
      forms: setup.forms,
    );
    state = CombatView(
      state: r.state,
      events: r.events,
      seq: 1,
      lessonId: lessonId,
      instance: ++_instances,
    );
  }

  void _dispatch(CombatAction action) {
    final v = state!;
    if (engine.validate(v.state, action) != null) return;
    final r = engine.reduce(v.state, action);
    state = CombatView(
      state: r.state,
      events: r.events,
      seq: v.seq + 1,
      lessonId: v.lessonId,
      instance: v.instance,
    );
    _log(v, action, r);
  }

  void tapCard(int uid) {
    final v = state!;
    final s = v.state;
    if (s.isOver) return;
    if (s.phase == CombatPhase.discarding) return _dispatch(ChooseDiscard(uid));
    if (v.retaining) {
      final retain = {...v.retain};
      if (!retain.remove(uid)) {
        if (retain.length >= s.retainMax) retain.remove(retain.first);
        retain.add(uid);
      }
      state = v.copyWith(retain: retain);
      return;
    }
    if (v.selected == uid) {
      if (engine.validate(s, PlayCard(uid)) == null) _dispatch(PlayCard(uid));
      return;
    }
    state = v.copyWith(selected: () => uid);
  }

  void clearSelection() => state = state!.copyWith(selected: () => null);

  void dingbu(Stance stance) => _dispatch(Dingbu(stance));

  /// Apuntar a otro enemigo (con dos en escena); la carta elegida sigue
  /// elegida.
  void target(int index) {
    final v = state!;
    if (v.retaining || engine.validate(v.state, Target(index)) != null) return;
    final r = engine.reduce(v.state, Target(index));
    _log(v, Target(index), r);
    state = CombatView(
      state: r.state,
      events: r.events,
      seq: v.seq + 1,
      selected: v.selected,
      lessonId: v.lessonId,
      instance: v.instance,
    );
  }

  void breathe([BreatheMode mode = BreatheMode.hand]) =>
      _dispatch(Breathe(mode));

  /// Cambia el estado del combate a mano (solo tests).
  @visibleForTesting
  void debugReplace(CombatState s) => state = state!.copyWith(state: s);

  /// Respiro elegido entre una oleada y la siguiente.
  void counter(CounterMode mode) => _dispatch(Counter(mode));
  void technique() => _dispatch(const Technique());

  void breather(Breather b) => _dispatch(ChooseBreather(b));

  /// Si se puede retener, entra en modo retener; si no, termina el turno.
  void endTurnPressed() {
    final v = state!;
    if (v.state.retainMax > 0 && v.state.hand.isNotEmpty) {
      state = v.copyWith(retaining: true, retain: {}, selected: () => null);
    } else {
      _dispatch(const EndTurn());
    }
  }

  void cancelRetain() => state = state!.copyWith(retaining: false, retain: {});

  void confirmRetain() => _dispatch(EndTurn(retain: state!.retain.toList()));

  /// Vuelca el resultado del combate en la run.
  void finish() {
    final s = state!.state;
    if (state!.tutorial) {
      state = null;
      return;
    }
    ref
        .read(runControllerProvider.notifier)
        .finishCombat(
          won: s.phase == CombatPhase.won,
          hp: s.player.hp,
          fledWith: s.enemy.fled ? s.enemy.stolen : null,
          foe: s.enemy.id,
          tally: {
            Feat.forms: s.formsCompleted.values.fold(0, (a, n) => a + n),
            Feat.deflects: s.deflects,
          },
          challengeMet: s.trial.met,
        );
    state = null;
  }
}

final combatControllerProvider =
    NotifierProvider<CombatController, CombatView?>(CombatController.new);
