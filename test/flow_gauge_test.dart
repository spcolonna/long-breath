import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:long_breath/app.dart';
import 'package:long_breath/delivery/controllers/combat_controller.dart';
import 'package:long_breath/delivery/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Al vaciarse el medidor, la sombra de cada tramo rebotaba a un radio
/// negativo y la arena se rompía unos cuadros.
void main() {
  testWidgets('el Flujo se llena y se vacía sin errores, y la pausa abre '
      'Opciones', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [cinematicsProvider.overrideWithValue(false)],
        child: const LongBreathApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final home = tester.element(find.byType(Scaffold).first);
    final container = ProviderScope.containerOf(home);
    final combat = container.read(combatControllerProvider.notifier)
      ..startLesson('strike');
    GoRouter.of(home).go('/combat');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    for (final flow in [3, 0]) {
      combat.debugReplace(
        container.read(combatControllerProvider)!.state.copyWith(flow: flow),
      );
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
    }
    expect(find.text('流'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Desde la pausa se llega a los volúmenes sin salir de la pelea.
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Opciones'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Slider), findsNWidgets(3));
    // Los relojes pendientes de la entrada.
    await tester.pump(const Duration(seconds: 5));
  });
}
