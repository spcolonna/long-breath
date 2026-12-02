import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/domain/run/revelations.dart';
import 'package:long_breath/domain/run/ascent.dart';
import 'package:long_breath/domain/run/chronicle.dart';
import 'package:long_breath/domain/run/feats.dart';
import 'package:long_breath/domain/model/enums.dart';
import 'package:long_breath/domain/model/event_def.dart';
import 'package:long_breath/domain/model/game_balance.dart';
import 'package:long_breath/domain/model/meta_bonus.dart';
import 'package:long_breath/infrastructure/file_game_data_loader.dart';

void main() {
  final data = loadGameDataFromDir();

  test('cartas: 12 iniciales, 11 generales y las propias de cada camino', () {
    expect(data.cards.length, 64); // definiciones únicas (12 de armas)
    expect(data.starterDeck.length, 12);
    expect(data.cards.values.where((c) => c.pool == 'reward').length, 11);
    const own = {Style.tiger: 11, Style.snake: 11, Style.crane: 11};
    for (final s in Style.values) {
      expect(data.cards.values.where((c) => c.pool == s.name).length, own[s],
          reason: s.name);
    }
    expect(data.rewardPool.length, 44);
  });

  test('rareza: iniciales comunes, una legendaria por camino', () {
    expect(
        data.starterDeck.every((id) => data.card(id).rarity == CardRarity.common),
        isTrue);
    for (final s in Style.values) {
      final own = data.cards.values.where((c) => c.pool == s.name);
      expect(own.where((c) => c.rarity == CardRarity.legendary), hasLength(1),
          reason: s.name);
      expect(own.where((c) => c.rarity == CardRarity.rare).length,
          greaterThanOrEqualTo(3), reason: s.name);
    }
    final b = data.balance;
    expect(b.rarityWeight(CardRarity.common),
        greaterThan(b.rarityWeight(CardRarity.legendary)));
    expect(b.surchargeFor(CardRarity.common), 0);
    expect(b.surchargeFor(CardRarity.legendary),
        greaterThan(b.surchargeFor(CardRarity.rare)));
  });

  test('armas: 3, con 3 niveles y sus cartas propias', () {
    expect(data.weapons.keys, ['gun', 'jian', 'pudao']);
    expect({for (final w in data.weapons.values) w.path}, hasLength(3),
        reason: 'cada una afín a un camino distinto');
    for (final w in data.weapons.values) {
      expect(w.maxLevel, 3, reason: w.id);
      final cards = w.cardsUpTo(3);
      expect(cards.toSet(), hasLength(cards.length), reason: w.id);
      expect(cards, hasLength(4), reason: w.id);
      for (final id in cards) {
        expect(data.card(id).pool, w.id, reason: id);
      }
      expect(
        data.cards.values.where((c) => c.pool == w.id).map((c) => c.id),
        unorderedEquals(cards),
        reason: 'toda carta del arma figura en un nivel',
      );
    }
    expect(data.rewardPoolFor(Style.crane, weapon: 'gun', weaponLevel: 1),
        hasLength(24));
    expect(data.rewardPoolFor(Style.crane, weapon: 'gun', weaponLevel: 3),
        hasLength(26));
  });

  test('las cartas de cada camino solo le salen a ese camino', () {
    for (final s in Style.values) {
      final pool = data.rewardPoolFor(s);
      expect(pool.length, 22, reason: s.name);
      expect(
        pool.where((c) => Style.values.any((o) => o.name == c.pool)),
        everyElement(predicate((c) => (c as dynamic).pool == s.name)),
      );
    }
    expect(data.rewardPoolFor(null).length, 11,
        reason: 'el novicio todavía no eligió');
  });

  test('posturas, formas y enemigos', () {
    expect(data.stances.keys, containsAll(Stance.values));
    expect(data.transition.cost, 1);
    expect(data.forms.map((f) => f.id), [
      'xiao_hong_quan', 'wu_bu_quan', 'she_quan', 'he_quan',
      'lian_huan_quan', 'men_hu_tui', 'hu_quan', 'da_hong_quan',
      'meng_hu_chu_shan', 'ling_she_chu_dong', 'he_zhan_chi',
      'fu_hu_quan', 'jin_she_chan_si', 'bai_he_quan',
    ]);
    // Cada camino: una forma corta abierta desde el inicio y una larga.
    for (final s in Style.values) {
      final own = data.forms.where((f) => f.pool == s);
      expect(own.where((f) => f.steps.length == 3).length, greaterThanOrEqualTo(2));
      expect(own.where((f) => f.steps.length == 5).length, 1, reason: s.name);
    }
    expect(data.forms.firstWhere((f) => f.id == 'he_quan').pool, Style.crane);
    expect(data.forms.firstWhere((f) => f.id == 'hu_quan').pool, Style.tiger);
    expect(data.forms.firstWhere((f) => f.id == 'she_quan').pool, Style.snake);
    for (final f in data.forms) {
      for (final step in f.steps) {
        expect(data.cards.containsKey(step), isTrue, reason: step);
      }
    }
    // 10 de la etapa 1, 8 del monasterio, 8 de la cumbre, 6 muñecos y 3 de
    // concepto nuevo (la grulla, la ópera y el pixiu), más el títere y el zorro.
    expect(data.enemies.length, 50);
    expect(data.enemy('pixiu').steal, 5);
    expect(data.enemy('opera_mask').phases.single.pattern.length, 6);
    expect(data.enemy('bell_keeper').rank, EnemyRank.elite);
    expect(data.enemy('dragon_dream').scales, 3);
    expect(data.enemy('dragon').phases.length, 3);
  });

  test('pisos del mapa: enemigos válidos, santuario, fuente, élite y jefe', () {
    final floors = data.balance.floors;
    expect(floors, hasLength(18));
    for (final f in floors) {
      for (final e in f.enemies) {
        expect(data.enemies.containsKey(e), isTrue, reason: e);
      }
      expect(f.minWidth, lessThanOrEqualTo(f.maxWidth));
    }
    expect(floors[2].types.keys, [NodeType.shrine]);
    // Guardián y fuente al cerrar cada tramo; arriba, fuente y jefe.
    for (final d in [4, 10]) {
      expect(floors[d].enemies, ['monk', 'lion', 'fan']);
      expect(floors[d + 1].types.keys, [NodeType.fountain]);
    }
    expect(floors[16].types.keys, [NodeType.fountain]);
    expect(floors.last.enemies, ['dragon']);
    expect(data.balance.jadeElite, 0, reason: 'la élite paga con un talismán');
    // El mercader es una puerta que aparece cuando toca, no un tipo de piso.
    for (final st in data.balance.stages) {
      for (final f in st.floors) {
        expect(f.types.keys, isNot(contains(NodeType.merchant)));
      }
    }
    expect(data.balance.merchantEvery, greaterThan(0));
    expect(floors[3].packs.keys, contains(2));
  });

  test('tres etapas de 18 salas en tres tramos, con guardianes, fuentes y '
      'jefe', () {
    final stages = data.balance.stages;
    expect(stages.map((s) => s.id), ['qianyunshan', 'xuankongsi', 'wolongding']);
    expect(data.balance.totalFloors, 54);
    for (final st in stages) {
      expect(st.floors, hasLength(18), reason: st.id);
      expect([for (final a in st.acts) a.from], [0, 6, 12], reason: st.id);
      for (final d in [4, 10]) {
        expect(st.floors[d + 1].types.keys, [NodeType.fountain], reason: st.id);
        for (final e in st.floors[d].enemies) {
          expect(data.enemy(e).rank, EnemyRank.elite, reason: e);
        }
      }
      expect(st.floors[16].types.keys, [NodeType.fountain], reason: st.id);
      expect(data.enemy(st.floors.last.enemies.single).rank, EnemyRank.boss);
      for (final f in st.floors) {
        for (final e in f.enemies) {
          expect(data.enemies.containsKey(e), isTrue, reason: e);
        }
        // Los élites opcionales son los mismos élites de la etapa.
        for (final e in f.elites) {
          expect(st.floors[10].enemies, contains(e), reason: e);
        }
      }
    }
    // Solo la primera etapa tiene santuario: el camino se elige una vez.
    expect(
      stages.skip(1).expand((s) => s.floors).any(
            (f) => f.types.containsKey(NodeType.shrine),
          ),
      isFalse,
    );
  });

  test('cada camino tiene 4 despertares con nombre', () {
    final content = jsonDecode(
      File('assets/l10n/content/es.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final names = content['awakenings'] as Map<String, dynamic>;
    final ids = <String>{};
    for (final s in Style.values) {
      final aw = data.balance.styles[s]!.awakenings;
      expect(aw, hasLength(4), reason: s.name);
      for (final a in aw) {
        expect(ids.add(a.id), isTrue, reason: 'repetido: ${a.id}');
        expect(names.containsKey(a.id), isTrue, reason: a.id);
        expect(data.balance.awakening(a.id), same(a));
      }
    }
    expect(data.balance.awakeningChoices, 3);
  });

  test('talismanes y eventos', () {
    expect(data.talismans, hasLength(53));
    expect(data.talismans.values.where((t) => t.blessing), hasLength(15));
    expect(data.talismans.values.where((t) => t.rare), hasLength(14));
    expect(data.talismans.values.where((t) => t.pool != null), hasLength(3));
    expect(data.talismans.values.where((t) => t.shop), hasLength(2));
    expect(data.talismans.values.where((t) => t.boss), hasLength(7));
    expect(data.talismans.values.map((t) => t.hanzi).toSet(), hasLength(53),
        reason: 'cada uno se reconoce por su carácter');
    expect(data.events, hasLength(44));
    for (final e in data.events) {
      final open = [for (final o in e.options) if (o.needs == null) o];
      expect(open.length, inInclusiveRange(2, 3), reason: e.id);
      expect(
        open.any((o) => o.cost == 0 && o.price == 0),
        isTrue,
        reason: '${e.id}: siempre queda una opción que se puede tomar',
      );
      for (final o in e.options) {
        if (o.duel != null) data.enemy(o.duel!);
        // Lo que pide una opción existe.
        for (final id in o.needs?.ids ?? const <String>[]) {
          switch (o.needs!.kind) {
            case EventNeedKind.talisman:
              data.talisman(id);
            case EventNeedKind.weapon:
              data.weapon(id);
            case EventNeedKind.form:
              expect(data.forms.any((f) => f.id == id), isTrue, reason: id);
            case EventNeedKind.lore:
              expect(revelationEventLore, contains(id));
          }
        }
      }
    }
    expect(
      data.events.expand((e) => e.options).where((o) => o.needs != null),
      hasLength(15),
    );
    // Cada segunda parte tiene quien la marque en una etapa más abajo.
    final order = [for (final st in data.balance.stages) st.id];
    for (final e in data.events.where((e) => e.after != null)) {
      final first = data.events.singleWhere(
        (f) => f.options.any(
          (o) => o.outcome.mark == e.after || o.failure?.mark == e.after,
        ),
      );
      final from = order.indexOf(first.stages!.single);
      expect(
        e.stages!.every((st) => order.indexOf(st) > from),
        isTrue,
        reason: e.id,
      );
    }
    // Un evento por camino en cada etapa, con su duelo.
    for (final s in Style.values) {
      final own = [for (final e in data.events) if (e.path == s) e];
      expect(
        own.map((e) => e.stages!.single).toSet(),
        {for (final st in data.balance.stages) st.id},
        reason: s.name,
      );
      expect(own.every((e) => e.options.any((o) => o.duel != null)), isTrue);
    }
  });

  test('árbol de meridianos: 3 ramas de 10 filas, con dos elecciones', () {
    final m = data.balance.meridians;
    final c = data.balance.cultivation;
    final content = jsonDecode(
      File('assets/l10n/content/es.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final names = content['meridians'] as Map<String, dynamic>;
    expect(m.nodes, hasLength(36));
    expect({for (final n in m.nodes) n.id}, hasLength(36));
    expect(m.maxOwned, 30);
    expect(m.totalCost, inInclusiveRange(5000, 7000));
    for (final b in MeridianBranch.values) {
      final rows = m.rows(b);
      expect(rows, hasLength(10), reason: b.name);
      expect(rows.where((r) => r.length == 2), hasLength(2), reason: b.name);
      expect(rows.first.single.requires, isEmpty);
      for (var i = 1; i < rows.length; i++) {
        for (final n in rows[i]) {
          // Pide la fila anterior entera (cualquiera de los de la elección).
          expect(n.requires.toSet(), {for (final p in rows[i - 1]) p.id},
              reason: n.id);
          expect(n.realm, greaterThanOrEqualTo(rows[i - 1].first.realm));
          expect(n.cost, greaterThan(rows[i - 1].first.cost));
        }
      }
    }
    for (final n in m.nodes) {
      expect(n.effect.isNone, isFalse, reason: n.id);
      expect(n.realm, lessThan(c.realms.length), reason: n.id);
      expect(names.containsKey(n.id), isTrue, reason: n.id);
    }
    for (final id in m.realmPerks.keys) {
      expect(c.realms.any((r) => r.id == id), isTrue, reason: id);
    }
    expect(data.balance.combatRewards.weights, hasLength(3));
    // Todo abierto suma los dones de todos los reinos y puntos.
    final all = m.bonusOf(c, c.realms.length - 1, [for (final n in m.nodes) n.id]);
    expect(all.maxHp, greaterThan(0));
    expect(m.bonusOf(c, 0, const []).isNone, isTrue);
  });

  test('historia: textos de pergaminos, eventos, jefes y maestro', () {
    final content = jsonDecode(
      File('assets/l10n/content/es.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final lore = content['lore'] as Map<String, dynamic>;
    for (final id in loreOrder) {
      expect(lore.containsKey(id), isTrue, reason: id);
    }
    // La crónica: todo rival (menos los muñecos) tiene su ficha y su
    // historia.
    final chronicle = chronicleOrder(data);
    expect(chronicle.toSet().length, chronicle.length);
    for (final id in data.enemies.keys) {
      if (id.startsWith('dummy')) continue;
      expect(chronicle, contains(id));
      final lore = (content['enemies'][id] as Map<String, dynamic>?)?['lore'];
      expect(lore, isA<String>(), reason: id);
    }
    final events = content['events'] as Map<String, dynamic>;
    for (final e in data.events) {
      final text = events[e.id] as Map<String, dynamic>?;
      expect(text, isNotNull, reason: e.id);
      for (final o in e.options) {
        expect(text!.containsKey(o.id), isTrue, reason: '${e.id}.${o.id}');
        expect(text.containsKey('${o.id}Result'), isTrue, reason: o.id);
        if (o.chance != null) {
          expect(text.containsKey('${o.id}Fail'), isTrue, reason: o.id);
        }
      }
    }
    // Cada jefe y cada élite habla al presentarse, al caer y si gana.
    final enemies = content['enemies'] as Map<String, dynamic>;
    for (final stage in data.balance.stages) {
      for (final f in stage.floors) {
        for (final id in f.enemies) {
          if (data.enemy(id).rank == EnemyRank.common) continue;
          final e = enemies[id] as Map<String, dynamic>;
          for (final k in ['intro', 'reply', 'defeat', 'triumph']) {
            expect(e.containsKey(k), isTrue, reason: '$id.$k');
          }
        }
      }
      final master = content['masterLines'] as Map<String, dynamic>;
      expect(master.containsKey('${stage.id}_1'), isTrue, reason: stage.id);
    }
  });

  test('los hitos conocen a los élites, despertares y talismanes del juego', () {
    for (final (i, stage) in data.balance.stages.indexed) {
      final elites = {
        for (final f in stage.floors)
          for (final e in f.enemies)
            if (data.enemy(e).rank == EnemyRank.elite) e,
      };
      expect(elites, stageElites[i].toSet(), reason: stage.id);
    }
    for (final s in Style.values) {
      expect(data.balance.statsOf(s).awakenings, hasLength(awakeningsPerPath));
    }
    // Los votos del campamento no cuentan para el hito de los talismanes.
    expect(
      data.talismans.values.where((t) => !t.fleeting),
      hasLength(talismanCount),
    );
  });
}
