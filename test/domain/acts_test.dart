import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/domain/combat/combat_engine.dart';
import 'package:long_breath/domain/combat/combat_state.dart';
import 'package:long_breath/domain/model/enums.dart';
import 'package:long_breath/infrastructure/file_game_data_loader.dart';

/// Cada etapa en tres tramos: falda, ladera y umbral.
void main() {
  final data = loadGameDataFromDir();
  final engine = CombatEngine(data);

  test('cada tramo tiene escenarios propios y endurece a los rivales', () {
    for (final st in data.balance.stages) {
      expect([for (final a in st.acts) a.id], ['falda', 'ladera', 'umbral']);
      expect(st.actAt(0), 0);
      expect(st.actAt(5), 0);
      expect(st.actAt(6), 1);
      expect(st.actAt(17), 2);
      expect(st.actSpan(1), (6, 11));
      expect(st.actSpan(2), (12, 17));
      expect(st.scenesAt(3), st.acts[0].scenes);
      expect(st.scenesAt(14), st.acts[2].scenes);
      expect(st.acts[2].enemyMods.enemyHp,
          greaterThan(st.acts[1].enemyMods.enemyHp));
    }
  });

  test('el mismo rival trae más Vida en el umbral que en la falda', () {
    int hp(int act) => engine
        .start(
          deck: [for (var i = 0; i < 10; i++) CombatCard(uid: i, cardId: 'ge_dang')],
          enemyId: 'golem',
          style: null,
          playerHp: 60,
          seed: 3,
          difficulty: Difficulty.normal,
          act: act,
        )
        .state
        .enemy
        .maxHp;
    expect(hp(1), greaterThan(hp(0)));
    expect(hp(2), greaterThan(hp(1)));
  });
}
