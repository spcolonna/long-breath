import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/run_controller.dart';
import 'home_screen.dart' show routeFor;
import 'talisman_screen.dart' show TalismanChoice;

/// El dominio de la etapa llegó a un umbral: elegir una bendición del lugar,
/// que dura hasta dejar la etapa.
class BlessingScreen extends ConsumerWidget {
  const BlessingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final run = ref.watch(runControllerProvider);
    if (run == null) return const SizedBox();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TalismanChoice(
            title: t.blessingTitle,
            hint: t.blessingHint,
            options: run.talismanOptions,
            onChosen: (id) {
              ref.read(runControllerProvider.notifier).chooseBlessing(id);
              context.go(routeFor(ref.read(runControllerProvider)!));
            },
          ),
        ),
      ),
    );
  }
}
