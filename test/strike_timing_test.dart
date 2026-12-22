import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/delivery/providers.dart';
import 'package:long_breath/delivery/widgets/enemy_sprite.dart';
import 'package:long_breath/delivery/widgets/hero_sprite.dart';
import 'package:long_breath/delivery/widgets/juice.dart';
import 'package:long_breath/domain/model/enums.dart';

/// Los golpes llegan cuando se muestra el daño, y con movimiento reducido
/// nadie se mueve del lugar.
void main() {
  Widget host(Widget child, {bool still = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Center(child: child),
    ),
  );

  // Lo más a la derecha que llega la imagen, por el centro del cuerpo.
  double x(WidgetTester t) => t.getCenter(find.byType(Image).first).dx;
  double y(WidgetTester t) => t.getBottomLeft(find.byType(Image).first).dy;

  testWidgets('el héroe llega al rival justo en el impacto, sin ir hacia atrás', (
    tester,
  ) async {
    HeroSprite hero(int k) =>
        HeroSprite(style: Style.tiger, height: 200, strikeKey: k);
    await tester.pumpWidget(host(hero(0)));
    final rest = x(tester);
    await tester.pumpWidget(host(hero(1)));
    final path = <double>[];
    for (var ms = 0; ms < 560; ms += 20) {
      await tester.pump(const Duration(milliseconds: 20));
      path.add(x(tester) - rest);
    }
    final top = path.reduce((a, b) => a > b ? a : b);
    expect(top, greaterThan(12));
    expect(path[HeroSprite.impactDelay.inMilliseconds ~/ 20 - 1],
        greaterThan(top * 0.9));
    expect(path.every((v) => v > -1.5), isTrue, reason: '$path');
  });

  testWidgets('con movimiento reducido el héroe no se mueve', (tester) async {
    HeroSprite hero(int k) =>
        HeroSprite(style: Style.tiger, height: 200, strikeKey: k);
    await tester.pumpWidget(host(hero(0), still: true));
    final rest = x(tester);
    await tester.pumpWidget(host(hero(1), still: true));
    await tester.pump(const Duration(milliseconds: 240));
    expect(x(tester), closeTo(rest, 0.5));
    await tester.pumpAndSettle();
  });

  testWidgets('en una ráfaga el rival se lanza de nuevo con cada golpe', (
    tester,
  ) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    late Widget Function(int) foe;
    await tester.runAsync(() async {
      final data = await c.read(gameDataProvider.future);
      final def = data.enemies.values.first;
      foe = (k) => EnemySprite(
        def: def,
        staggered: false,
        hitKey: 0,
        attackKey: k,
      );
    });
    await tester.pumpWidget(host(foe(0)));
    final rest = y(tester);
    await tester.pumpWidget(host(foe(1)));
    // El primer pump solo arranca el reloj.
    await tester.pump();
    await tester.pump(EnemySprite.impactDelay);
    final first = y(tester) - rest;
    await tester.pump(const Duration(milliseconds: 90));
    final before = y(tester);
    await tester.pumpWidget(host(foe(2)));
    // Encadena desde donde estaba: sin salto.
    expect(y(tester), closeTo(before, 1.5));
    await tester.pump(const Duration(milliseconds: 60));
    final back = y(tester) - rest;
    await tester.pump(const Duration(milliseconds: 90));
    final second = y(tester) - rest;
    expect(first, greaterThan(20));
    expect(back, lessThan(first / 2));
    expect(second, greaterThan(20));
  });

  testWidgets('el sello avisa una sola vez, al tocar el papel', (tester) async {
    var stamps = 0;
    Widget seal(int k) =>
        host(FinisherSeal(trigger: k, onStamp: () => stamps++));
    await tester.pumpWidget(seal(0));
    await tester.pumpWidget(seal(1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(stamps, 0);
    await tester.pump(const Duration(milliseconds: 150));
    expect(stamps, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(stamps, 1);
  });
}
