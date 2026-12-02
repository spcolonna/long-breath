import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/model/enums.dart';
import '../domain/model/meta_bonus.dart';
import '../domain/model/school_def.dart';
import '../domain/run/ascent.dart';
import '../domain/run/chronicle.dart';
import '../domain/run/feats.dart';

/// Progreso de una partida: en qué dificultades ganó, la escuela, el
/// registro, el loto y lo que ya vio. Cada partida guarda sus claves con su
/// propio [prefix] (la 1 usa las de siempre, sin prefijo de partida).
class ProgressStorage {
  ProgressStorage([this.prefix = 'long_breath.']);

  final String prefix;

  /// Claves (sin prefijo) que son de una partida; borrarla las quita todas.
  static const slotKeys = [
    'winsByDifficulty',
    'picoUnlocked',
    'picoMarks',
    'disciple',
    'ascents',
    'lore',
    'breath',
    'lotus',
    'meridians',
    'meridianTree',
    'cinematics',
    'run',
    'hitos',
    'threads',
    'bestiary',
    'school',
    'schoolJade',
    'mastery',
    'schoolStory',
    'bestFloors',
    'baoLast',
  ];

  String get _key => '${prefix}winsByDifficulty';
  String get _picoKey => '${prefix}picoUnlocked';
  String get _picoMarksKey => '${prefix}picoMarks';
  String get _discipleKey => '${prefix}disciple';
  String get _ascentsKey => '${prefix}ascents';
  String get _loreKey => '${prefix}lore';
  String get _breathKey => '${prefix}breath';
  String get _lotusKey => '${prefix}lotus';
  String get _meridiansKey => '${prefix}meridians';
  String get _meridianTreeKey => '${prefix}meridianTree';
  String get _cinematicsKey => '${prefix}cinematics';
  String get _hitosKey => '${prefix}hitos';
  String get _threadsKey => '${prefix}threads';
  String get _bestiaryKey => '${prefix}bestiary';
  String get _schoolKey => '${prefix}school';
  String get _schoolJadeKey => '${prefix}schoolJade';
  String get _masteryKey => '${prefix}mastery';
  String get _schoolStoryKey => '${prefix}schoolStory';
  String get _bestFloorsKey => '${prefix}bestFloors';
  String get _baoLastKey => '${prefix}baoLast';

  /// Subidas que guarda el registro (las más viejas se borran).
  static const maxAscents = 50;

  /// Último Pico que se puede elegir: 10 es la cima.
  static const maxPico = 10;

  Future<Set<Difficulty>> wins() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final s in prefs.getStringList(_key) ?? const <String>[])
        if (Difficulty.values.any((d) => d.name == s)) Difficulty.parse(s),
    };
  }

  Future<void> markWin(Difficulty d) async {
    final prefs = await SharedPreferences.getInstance();
    final done = await wins();
    await prefs.setStringList(_key, {...done, d}.map((d) => d.name).toList());
  }

  /// Pico más alto abierto (0 = todavía ninguno). Quien ganó antes de que
  /// existieran los Picos ya tiene el 1.
  Future<int> picoUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_picoKey);
    if (saved != null) return saved.clamp(0, maxPico);
    final won = (await wins()).any((d) => d != Difficulty.easy);
    return won ? 1 : 0;
  }

  /// Ganar en Normal (o más difícil) abre el Pico siguiente al jugado y
  /// deja la marca del camino con que se ganó.
  Future<void> markPicoWin(Difficulty d, int pico, {Style? style}) async {
    if (d == Difficulty.easy) return;
    final prefs = await SharedPreferences.getInstance();
    final open = await picoUnlocked();
    final next = (pico + 1).clamp(0, maxPico);
    if (next > open) await prefs.setInt(_picoKey, next);
    if (style != null && pico > 0) {
      final marks = await picoMarks();
      if (pico > (marks[style] ?? 0)) {
        marks[style] = pico;
        await prefs.setStringList(_picoMarksKey, [
          for (final e in marks.entries) '${e.key.name}:${e.value}',
        ]);
      }
    }
  }

  /// Marcas de los Picos: el más alto ganado con cada camino.
  Future<Map<Style, int>> picoMarks() async {
    final prefs = await SharedPreferences.getInstance();
    final out = <Style, int>{};
    for (final s in prefs.getStringList(_picoMarksKey) ?? const <String>[]) {
      final parts = s.split(':');
      final v = parts.length == 2 ? int.tryParse(parts[1]) : null;
      if (v == null) continue;
      try {
        out[Style.parse(parts[0])] = v.clamp(0, maxPico);
      } on ArgumentError {
        continue;
      }
    }
    return out;
  }
}

extension SchoolRecord on ProgressStorage {
  /// El piso más alto al que se llegó con cada camino (caída o cumbre).
  /// Una partida de antes lo arma con su registro.
  Future<Map<Style, int>> bestFloors() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_bestFloorsKey);
    if (raw == null) {
      final out = <Style, int>{};
      for (final a in await ascents()) {
        final s = a.style;
        if (s != null && a.floor > (out[s] ?? 0)) out[s] = a.floor;
      }
      return out;
    }
    final out = <Style, int>{};
    for (final e in raw) {
      final parts = e.split(':');
      final v = parts.length == 2 ? int.tryParse(parts[1]) : null;
      if (v == null) continue;
      try {
        out[Style.parse(parts[0])] = v;
      } on ArgumentError {
        continue;
      }
    }
    return out;
  }

  /// La última carta que se le compró a Tío Bao (él se acuerda).
  Future<String?> baoLast() async =>
      (await SharedPreferences.getInstance()).getString(_baoLastKey);

  Future<void> setBaoLast(String cardId) async =>
      (await SharedPreferences.getInstance()).setString(_baoLastKey, cardId);

  Future<void> _markBestFloor(Ascent a) async {
    final s = a.style;
    if (s == null) return;
    final best = await bestFloors();
    if (a.floor > (best[s] ?? 0)) best[s] = a.floor;
    await (await SharedPreferences.getInstance()).setStringList(
      _bestFloorsKey,
      [for (final e in best.entries) '${e.key.name}:${e.value}'],
    );
  }

  /// Número del discípulo que sube ahora. Cada subida terminada (se caiga o
  /// se llegue a la cumbre) suma uno: la escuela manda al siguiente. Quien
  /// ya había ganado antes del registro arranca después de esas victorias.
  Future<int> discipleNumber() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_discipleKey);
    if (saved != null) return saved;
    return 1 + (await wins()).length;
  }

  Future<List<Ascent>> ascents() async {
    final prefs = await SharedPreferences.getInstance();
    // Una tablilla ilegible se saltea sola; no tira abajo el registro.
    final out = <Ascent>[];
    for (final s in prefs.getStringList(_ascentsKey) ?? const <String>[]) {
      try {
        out.add(Ascent.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } on Object catch (e) {
        debugPrint('Tablilla ilegible, se saltea: $e');
      }
    }
    return out;
  }

  /// Marcas de los hilos (ver `threads.dart`).
  Future<Set<String>> threads() async {
    final prefs = await SharedPreferences.getInstance();
    return {...?prefs.getStringList(_threadsKey)};
  }

  /// Suma marcas de los hilos (nunca se borran).
  Future<void> addThreads(Iterable<String> marks) async {
    final prefs = await SharedPreferences.getInstance();
    final have = await threads();
    if (have.containsAll(marks)) return;
    await prefs.setStringList(_threadsKey, [...have, ...marks.where((m) => !have.contains(m))]);
  }

  /// La crónica de la montaña: por enemigo, cuántas veces se lo venció y
  /// cuántas veces te venció.
  Future<Map<String, Sighting>> bestiary() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bestiaryKey);
    if (raw == null) return {};
    try {
      return {
        for (final e in (jsonDecode(raw) as Map<String, dynamic>).entries)
          e.key: Sighting.fromJson(e.value as List<dynamic>),
      };
    } on Object catch (e) {
      debugPrint('Crónica ilegible, se empieza de nuevo: $e');
      return {};
    }
  }

  /// Suma victorias ([won]) o una caída ([fellTo]) a la crónica.
  Future<void> addSightings({
    Iterable<String> won = const [],
    String? fellTo,
  }) async {
    if (won.isEmpty && fellTo == null) return;
    final prefs = await SharedPreferences.getInstance();
    final have = await bestiary();
    for (final id in won) {
      final s = have[id] ?? const Sighting();
      have[id] = Sighting(wins: s.wins + 1, falls: s.falls);
    }
    if (fellTo != null) {
      final s = have[fellTo] ?? const Sighting();
      have[fellTo] = Sighting(wins: s.wins, falls: s.falls + 1);
    }
    await prefs.setString(
      _bestiaryKey,
      jsonEncode({for (final e in have.entries) e.key: e.value.toJson()}),
    );
  }

  Future<Set<String>> lore() async {
    final prefs = await SharedPreferences.getInstance();
    return {...?prefs.getStringList(_loreKey)};
  }

  /// Abre un pergamino; devuelve true si es nuevo.
  Future<bool> unlockLore(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final have = await lore();
    if (have.contains(id)) return false;
    await prefs.setStringList(_loreKey, [...have, id]);
    return true;
  }

  /// Aliento acumulado por la escuela. La primera vez (guardados de antes
  /// del cultivo) se calcula con las subidas del registro usando [migrate].
  Future<int> breath({int Function(Ascent)? migrate}) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_breathKey);
    if (saved != null) return saved;
    final past = await ascents();
    final total = migrate == null
        ? 0
        : past.fold(0, (a, x) => a + migrate(x));
    await prefs.setInt(_breathKey, total);
    return total;
  }

  /// Hitos cumplidos en la partida. La primera vez (partidas de antes de
  /// los hitos) se revisan las subidas del registro y su aliento se suma.
  Future<Set<String>> hitos({int Function(Ascent)? migrate}) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_hitosKey);
    if (saved != null) return {...saved};
    final had = await breath(migrate: migrate);
    final past = await ascents();
    final got = <String>{};
    for (final (i, a) in past.indexed) {
      got.addAll(earnedHitos(a, past.take(i).toList(), got));
    }
    await prefs.setStringList(_hitosKey, got.toList());
    await prefs.setInt(_breathKey, had + hitoBreath(got));
    return got;
  }

  /// Anota la subida con el número del discípulo actual, abre los
  /// pergaminos y los hitos que corresponden y pasa al siguiente discípulo.
  /// Devuelve la subida tal como quedó (con su número, sus pergaminos y sus
  /// hitos nuevos). También suma su aliento ([Ascent.breath], con el extra
  /// de los hitos) al de la escuela.
  Future<Ascent> recordAscent(
    Ascent a, {
    int Function(Ascent)? migrate,
    int schoolJade = 0,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await _markBestFloor(a);
    final n = await discipleNumber();
    final got = await hitos(migrate: migrate);
    final had = await breath(migrate: migrate);
    final seeds = await lotus();
    final before = await ascents();
    final have = await lore();
    final numbered = Ascent.fromJson({
      ...a.toJson(),
      'n': n,
      'breathBefore': had,
      'lotusBefore': seeds,
    });
    final fresh = earnedHitos(numbered, before, got);
    final done = Ascent.fromJson({
      ...numbered.toJson(),
      'breath': numbered.breath + hitoBreath(fresh),
      'hitos': fresh,
    }).withLore(earnedLore(numbered, before, have));
    final all = [...before, done];
    await prefs.setStringList(_ascentsKey, [
      for (final x in all.skip(
        all.length > ProgressStorage.maxAscents
            ? all.length - ProgressStorage.maxAscents
            : 0,
      ))
        jsonEncode(x.toJson()),
    ]);
    await prefs.setStringList(_loreKey, [
      ...have,
      ...done.lore,
    ]);
    await prefs.setStringList(_hitosKey, [...got, ...fresh]);
    await prefs.setInt(_discipleKey, n + 1);
    await prefs.setInt(_breathKey, had + done.breath);
    await prefs.setInt(_lotusKey, seeds + done.lotus);
    if (schoolJade > 0) {
      await prefs.setInt(_schoolJadeKey, await schoolJadeTotal() + schoolJade);
    }
    if (done.style case final s? when done.mastery > 0) {
      await addMastery(s, done.mastery);
    }
    return done;
  }

  /// Semillas de loto de la escuela (para el árbol de meridianos).
  Future<int> lotus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_lotusKey) ?? 0;
  }

  /// Suma loto a mano (menú de pruebas).
  Future<void> addLotus(int n) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lotusKey, await lotus() + n);
  }

  /// Experiencia de maestría de cada camino (los que faltan están en 0).
  Future<Map<Style, int>> mastery() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final e in prefs.getStringList(_masteryKey) ?? const <String>[])
        if (e.split(':') case [final id, final xp]
            when Style.values.any((s) => s.name == id))
          Style.values.byName(id): int.tryParse(xp) ?? 0,
    };
  }

  /// Suma experiencia al camino [s] (al terminar una subida, o a mano en el
  /// menú de pruebas).
  Future<void> addMastery(Style s, int xp) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await mastery();
    all[s] = (all[s] ?? 0) + xp;
    await prefs.setStringList(_masteryKey, [
      for (final e in all.entries) '${e.key.name}:${e.value}',
    ]);
  }

  /// Jade guardado para restaurar la escuela (el que sobró de las subidas).
  Future<int> schoolJadeTotal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_schoolJadeKey) ?? 0;
  }

  /// Suma jade de la escuela a mano (menú de pruebas).
  Future<void> addSchoolJade(int n) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_schoolJadeKey, await schoolJadeTotal() + n);
  }

  /// Nivel de cada edificio restaurado (los que faltan están en 0).
  Future<Map<String, int>> schoolLevels() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final e in prefs.getStringList(_schoolKey) ?? const <String>[])
        if (e.split(':') case [final id, final n] when int.tryParse(n) != null)
          id: int.parse(n),
    };
  }

  /// Restaura el próximo nivel de [id] si alcanza el jade.
  Future<bool> restoreBuilding(SchoolDef def, String id) async {
    final prefs = await SharedPreferences.getInstance();
    final levels = await schoolLevels();
    final next = def.nextLevel(id, levels);
    final jade = await schoolJadeTotal();
    if (next == null || jade < next.cost) return false;
    final at = def.levelOf(id, levels) + 1;
    await prefs.setInt(_schoolJadeKey, jade - next.cost);
    await prefs.setStringList(_schoolKey, [
      for (final e in {...levels, id: at}.entries) '${e.key}:${e.value}',
    ]);
    return true;
  }

  /// Versión del árbol de meridianos: la 2 es el árbol de 36 puntos (24/11).
  static const meridianTree = 2;

  /// Lo que costaba cada punto del árbol viejo de 15 (rama_1 … rama_5).
  static const _oldTreeCost = [25, 50, 75, 110, 160];

  /// Puntos del árbol de meridianos ya abiertos. Una partida con el árbol
  /// viejo recupera todo el loto que gastó y vuelve a elegir.
  Future<List<String>> meridians() async {
    final prefs = await SharedPreferences.getInstance();
    final owned = [...?prefs.getStringList(_meridiansKey)];
    if ((prefs.getInt(_meridianTreeKey) ?? 1) >= meridianTree) return owned;
    var refund = 0;
    for (final id in owned) {
      final m = RegExp(r'^(body|spirit|tech)_([1-5])$').firstMatch(id);
      if (m != null) refund += _oldTreeCost[int.parse(m.group(2)!) - 1];
    }
    if (refund > 0) {
      await prefs.setInt(_lotusKey, (prefs.getInt(_lotusKey) ?? 0) + refund);
    }
    await prefs.setStringList(_meridiansKey, const []);
    await prefs.setInt(_meridianTreeKey, meridianTree);
    return const [];
  }

  /// Abre un punto del árbol si se puede y alcanza el loto.
  Future<bool> openMeridian(MeridianDef def, MeridianNode n, int realm) async {
    final prefs = await SharedPreferences.getInstance();
    final owned = await meridians();
    final seeds = await lotus();
    if (!def.canOpen(n, realm, owned) || seeds < n.cost) return false;
    await prefs.setInt(_lotusKey, seeds - n.cost);
    await prefs.setStringList(_meridiansKey, [...owned, n.id]);
    return true;
  }

  /// Presentaciones (etapas y jefes) que ya se vieron completas: después
  /// se muestran en versión corta.
  Future<bool> cinematicSeen(String id) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_cinematicsKey)?.contains(id) ??
        false;
  }

  /// Todas las presentaciones ya vistas (también las de los sistemas de la
  /// escuela: `intro_*`).
  Future<Set<String>> cinematics() async {
    final prefs = await SharedPreferences.getInstance();
    return {...?prefs.getStringList(_cinematicsKey)};
  }

  Future<void> markCinematicSeen(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getStringList(_cinematicsKey) ?? [];
    if (seen.contains(id)) return;
    await prefs.setStringList(_cinematicsKey, [...seen, id]);
  }

  /// Por cada hilo de la escuela, el número del último discípulo que había
  /// bajado cuando se leyó su capítulo anterior (ver `school_story.dart`).
  Future<Map<String, int>> schoolStoryReadAt() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final e in prefs.getStringList(_schoolStoryKey) ?? const <String>[])
        if (e.split(':') case [final id, final n] when int.tryParse(n) != null)
          id: int.parse(n),
    };
  }

  /// Lee el capítulo [id] del hilo [thread]: queda como pergamino y anota
  /// que se leyó con [disciple] como último discípulo bajado.
  Future<void> readSchoolChapter(String thread, String id, int disciple) async {
    final prefs = await SharedPreferences.getInstance();
    await unlockLore(id);
    final at = await schoolStoryReadAt();
    await prefs.setStringList(_schoolStoryKey, [
      for (final e in {...at, thread: disciple}.entries) '${e.key}:${e.value}',
    ]);
  }
}

/// Shifu se gana: hace falta haber subido completa la montaña en Difícil.
bool isUnlocked(Difficulty d, Set<Difficulty> wins) =>
    d != Difficulty.shifu ||
    wins.contains(Difficulty.hard) ||
    wins.contains(Difficulty.shifu);
