import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/domain/model/enums.dart';
import 'package:long_breath/domain/model/meta_bonus.dart';
import 'package:long_breath/domain/run/ascent.dart';
import 'package:long_breath/infrastructure/progress_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Shifu se desbloquea al ganar en Difícil', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    expect(await storage.wins(), isEmpty);
    expect(isUnlocked(Difficulty.shifu, await storage.wins()), isFalse);
    expect(isUnlocked(Difficulty.hard, await storage.wins()), isTrue);

    await storage.markWin(Difficulty.normal);
    expect(isUnlocked(Difficulty.shifu, await storage.wins()), isFalse);

    await storage.markWin(Difficulty.hard);
    expect(await storage.wins(), {Difficulty.normal, Difficulty.hard});
    expect(isUnlocked(Difficulty.shifu, await storage.wins()), isTrue);
  });

  test('ganar abre el Pico siguiente al jugado, hasta el 10', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    expect(await storage.picoUnlocked(), 0);
    // Ganar en Fácil no abre Picos.
    await storage.markPicoWin(Difficulty.easy, 0);
    expect(await storage.picoUnlocked(), 0);
    await storage.markPicoWin(Difficulty.normal, 0);
    expect(await storage.picoUnlocked(), 1);
    await storage.markPicoWin(Difficulty.normal, 1);
    expect(await storage.picoUnlocked(), 2);
    // Ganar un Pico más bajo no cierra los abiertos.
    await storage.markPicoWin(Difficulty.hard, 0);
    expect(await storage.picoUnlocked(), 2);
    await storage.markPicoWin(Difficulty.normal, 10);
    expect(await storage.picoUnlocked(), ProgressStorage.maxPico);
  });

  test('quien ganó antes de los Picos ya tiene el 1', () async {
    SharedPreferences.setMockInitialValues({
      'long_breath.winsByDifficulty': ['normal'],
    });
    expect(await ProgressStorage().picoUnlocked(), 1);
  });

  test('ignora valores desconocidos guardados', () async {
    SharedPreferences.setMockInitialValues({
      'long_breath.winsByDifficulty': ['hard', 'legend'],
    });
    expect(await ProgressStorage().wins(), {Difficulty.hard});
  });

  Ascent fell(String enemy, {Style? style}) => Ascent(
    n: 0,
    fell: true,
    floor: 3,
    floors: 9,
    difficulty: Difficulty.normal,
    enemy: enemy,
    style: style,
  );

  test('cada subida terminada pasa al discípulo siguiente', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    expect(await storage.discipleNumber(), 1);
    final first = await storage.recordAscent(fell('bat'));
    expect(first.n, 1);
    expect(await storage.discipleNumber(), 2);
    final second = await storage.recordAscent(
      const Ascent(
        n: 0,
        fell: false,
        floor: 9,
        floors: 9,
        difficulty: Difficulty.normal,
        enemy: 'dragon',
      ),
    );
    expect(second.n, 2);
    expect(await storage.discipleNumber(), 3);
    expect([for (final a in await storage.ascents()) a.n], [1, 2]);
  });

  test('quien ya había ganado arranca después de sus victorias', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    await storage.markWin(Difficulty.normal);
    await storage.markWin(Difficulty.hard);
    expect(await storage.discipleNumber(), 3);
  });

  test('caer abre pergaminos, una sola vez cada uno', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    final a = await storage.recordAscent(fell('disciple', style: Style.snake));
    expect(a.lore, ['reach_shrine', 'first_fall', 'fell_disciple', 'dream_1']);
    // Lo ya abierto no se repite; cada caída trae el sueño siguiente.
    final b = await storage.recordAscent(fell('disciple'));
    expect(b.lore, ['dream_2']);
    for (var i = 0; i < 3; i++) {
      await storage.recordAscent(fell('bat'));
    }
    expect(await storage.lore(), contains('fallen_5'));
    expect(await storage.lore(), isNot(contains('fallen_10')));
    expect(await storage.unlockLore('prologue'), isTrue);
    expect(await storage.unlockLore('prologue'), isFalse);
  });

  test('el registro sobrevive guardar y leer', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    await storage.recordAscent(
      const Ascent(
        n: 0,
        fell: true,
        floor: 8,
        floors: 9,
        difficulty: Difficulty.hard,
        pico: 3,
        enemy: 'monk',
        scene: 'campanas',
        light: 'niebla',
        style: Style.crane,
        maxHp: 54,
        deck: 15,
      ),
    );
    final a = (await storage.ascents()).single;
    expect(a.difficulty, Difficulty.hard);
    expect(a.pico, 3);
    expect(a.style, Style.crane);
    expect(a.scene, 'campanas');
    expect(a.lore, contains('fell_monk'));
  });

  test('cada subida suma su aliento a la escuela, se caiga o se gane', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    expect(await storage.breath(), 0);
    final a = await storage.recordAscent(
      Ascent.fromJson({...fell('bat').toJson(), 'breath': 12}),
    );
    expect(a.breathBefore, 0);
    // La primera subida cumple «El primer paso» (+10).
    expect(a.hitos, ['first_climb']);
    expect(a.breath, 22);
    final b = await storage.recordAscent(
      Ascent.fromJson({...fell('monk').toJson(), 'fell': false, 'breath': 40}),
    );
    expect(b.breathBefore, 22);
    // Ganar con un mazo chico: «La cumbre» (+30) y «Lo justo» (+30).
    expect(b.hitos, ['summit', 'light_deck']);
    expect(await storage.breath(), 122);
    expect((await storage.ascents()).map((x) => x.breath), [22, 100]);
  });

  test('un hito se cumple una sola vez por partida', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    await storage.recordAscent(fell('bat'));
    final again = await storage.recordAscent(fell('bat'));
    expect(again.hitos, isEmpty);
    expect(await storage.hitos(), {'first_climb'});
  });

  test('las partidas de antes de los hitos los cobran de su registro', () async {
    SharedPreferences.setMockInitialValues({
      'long_breath.breath': 100,
      'long_breath.ascents': [
        jsonEncode(fell('bat').toJson()),
        jsonEncode(
          Ascent.fromJson({
            ...fell('monk', style: Style.tiger).toJson(),
            'fell': false,
            'deck': 25,
            'stage': 2,
          }).toJson(),
        ),
      ],
    });
    final storage = ProgressStorage();
    expect(await storage.hitos(), {
      'first_climb',
      'reach_monastery',
      'reach_peak',
      'summit',
      'win_tiger',
    });
    expect(await storage.breath(), 100 + 10 + 15 + 20 + 30 + 25);
    // Ya cobrados: no se vuelven a sumar.
    await storage.hitos();
    expect(await storage.breath(), 200);
  });

  test('el aliento de antes del cultivo sale del registro', () async {
    SharedPreferences.setMockInitialValues({
      'long_breath.ascents': [
        jsonEncode(fell('bat').toJson()),
        jsonEncode(fell('golem').toJson()),
      ],
    });
    final storage = ProgressStorage();
    expect(await storage.breath(migrate: (a) => a.floor * 10), 60);
    // Ya migrado: no se vuelve a calcular.
    expect(await storage.breath(migrate: (a) => 999), 60);
  });

  test('el loto se deposita al caer y abre puntos del árbol', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    expect(await storage.lotus(), 0);
    final done = await storage.recordAscent(
      const Ascent(
        n: 0,
        fell: true,
        floor: 5,
        floors: 33,
        difficulty: Difficulty.normal,
        lotus: 30,
      ),
    );
    expect(done.lotusBefore, 0);
    expect(await storage.lotus(), 30);
    const def = MeridianDef(
      nodes: [
        MeridianNode(
          id: 'a',
          branch: MeridianBranch.body,
          realm: 0,
          cost: 20,
          effect: MetaBonus(maxHp: 2),
        ),
        MeridianNode(
          id: 'b',
          branch: MeridianBranch.body,
          realm: 1,
          cost: 5,
          effect: MetaBonus(maxHp: 2),
          requires: ['a'],
        ),
      ],
    );
    expect(await storage.openMeridian(def, def.node('b'), 1), isFalse,
        reason: 'falta el anterior');
    expect(await storage.openMeridian(def, def.node('a'), 0), isTrue);
    expect(await storage.lotus(), 10);
    expect(await storage.openMeridian(def, def.node('b'), 0), isFalse,
        reason: 'falta el reino');
    expect(await storage.openMeridian(def, def.node('b'), 1), isTrue);
    expect(await storage.openMeridian(def, def.node('b'), 1), isFalse,
        reason: 'ya está abierto');
    expect(await storage.meridians(), ['a', 'b']);
    expect(await storage.lotus(), 5);
  });

  test('las elecciones del árbol cierran el otro punto', () async {
    SharedPreferences.setMockInitialValues({'long_breath.lotus': 500});
    final storage = ProgressStorage();
    const def = MeridianDef(
      nodes: [
        MeridianNode(
          id: 'x',
          branch: MeridianBranch.body,
          realm: 0,
          cost: 10,
          choice: 'c',
          effect: MetaBonus(maxHp: 2),
        ),
        MeridianNode(
          id: 'y',
          branch: MeridianBranch.body,
          realm: 0,
          cost: 10,
          choice: 'c',
          effect: MetaBonus(structure: 2),
        ),
        MeridianNode(
          id: 'z',
          branch: MeridianBranch.body,
          realm: 0,
          cost: 10,
          requires: ['x', 'y'],
          effect: MetaBonus(winHeal: 1),
        ),
      ],
    );
    expect(def.rows(MeridianBranch.body).map((r) => r.length), [2, 1]);
    expect(def.maxOwned, 2);
    expect(await storage.openMeridian(def, def.node('z'), 0), isFalse);
    expect(await storage.openMeridian(def, def.node('y'), 0), isTrue);
    expect(await storage.openMeridian(def, def.node('x'), 0), isFalse,
        reason: 'ya eligió el otro');
    expect(await storage.openMeridian(def, def.node('z'), 0), isTrue,
        reason: 'basta con uno de la elección');
    expect(await storage.meridians(), ['y', 'z']);
  });

  test('el árbol viejo de 15 devuelve el loto gastado', () async {
    SharedPreferences.setMockInitialValues({
      'long_breath.lotus': 7,
      'long_breath.meridians': ['body_1', 'body_2', 'spirit_1', 'tech_5'],
    });
    final storage = ProgressStorage();
    expect(await storage.meridians(), isEmpty);
    expect(await storage.lotus(), 7 + 25 + 50 + 25 + 160);
    // Una sola vez.
    expect(await storage.meridians(), isEmpty);
    expect(await storage.lotus(), 267);
  });

  test('la crónica suma victorias y caídas por partida', () async {
    SharedPreferences.setMockInitialValues({});
    final a = ProgressStorage();
    final b = ProgressStorage('long_breath.slot2.');
    expect(await a.bestiary(), isEmpty);
    await a.addSightings(won: ['monkey', 'monkey']);
    await a.addSightings(won: ['monk'], fellTo: 'monkey');
    final got = await a.bestiary();
    expect(got['monkey']!.wins, 2);
    expect(got['monkey']!.falls, 1);
    expect(got['monk']!.wins, 1);
    expect(got['monk']!.seen, isTrue);
    expect(await b.bestiary(), isEmpty);
  });

  test('una crónica ilegible no rompe nada', () async {
    SharedPreferences.setMockInitialValues({'long_breath.bestiary': '{roto'});
    expect(await ProgressStorage().bestiary(), isEmpty);
  });

  test('el piso más alto por camino se guarda y una partida vieja lo arma', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    Ascent at(int floor, Style? s) => Ascent(
      n: 0, fell: true, floor: floor, floors: 54,
      difficulty: Difficulty.normal, style: s,
    );
    // Sin la clave nueva, sale del registro.
    await storage.recordAscent(at(7, Style.tiger));
    SharedPreferences.setMockInitialValues({
      'long_breath.ascents': (await SharedPreferences.getInstance())
          .getStringList('long_breath.ascents')!,
    });
    expect(await storage.bestFloors(), {Style.tiger: 7});
    await storage.recordAscent(at(12, Style.crane));
    await storage.recordAscent(at(5, Style.tiger));
    await storage.recordAscent(at(30, null));
    expect(await storage.bestFloors(), {Style.tiger: 7, Style.crane: 12});
    await storage.recordAscent(at(15, Style.tiger));
    expect(await storage.bestFloors(), {Style.tiger: 15, Style.crane: 12});
  });

  test('Tío Bao se acuerda de la última carta que se le compró', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProgressStorage();
    expect(await storage.baoLast(), isNull);
    await storage.setBaoLast('palm');
    await storage.setBaoLast('sweep');
    expect(await storage.baoLast(), 'sweep');
  });
}
