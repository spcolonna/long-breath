import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/run/run_state.dart';
import '../../domain/run/school_story.dart';
import '../../l10n/app_localizations.dart';
import '../audio/game_audio.dart';
import '../controllers/run_controller.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets/mastery_view.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/debug_menu.dart';
import '../widgets/hero_sprite.dart';
import '../widgets/difficulty_sheet.dart';
import '../widgets/menu_button.dart';
import '../widgets/daily_line.dart';
import '../widgets/press.dart';
import '../widgets/slot_badge.dart';
import '../widgets/lore_scroll.dart';
import '../widgets/npc_portrait.dart';
import '../widgets/cloud_drift.dart';
import '../widgets/cultivation_view.dart';
import '../widgets/school_life.dart';
import '../widgets/system_intro.dart';
import '../widgets/lotus.dart';
import '../widgets/jade.dart';
import '../../infrastructure/progress_storage.dart';
import '../../infrastructure/slot_storage.dart';
import '../controllers/climb.dart';
import 'home_screen.dart' show routeFor;
import '../../domain/model/enums.dart';
import '../feel.dart';
import '../widgets/options_sheet.dart';

/// La escuela de una partida: quién sube, el reino, los meridianos, el
/// registro y la subida.
class SchoolScreen extends ConsumerStatefulWidget {
  const SchoolScreen({super.key});

  @override
  ConsumerState<SchoolScreen> createState() => _SchoolScreenState();
}

class _SchoolScreenState extends ConsumerState<SchoolScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(audioProvider)
      ..music(Music.menu)
      ..ambience(null);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final saved = ref.watch(savedRunProvider).value;
    final stats = ref.watch(dataProvider).balance.novice;
    final aura = auraLevel(ref);
    final info = ref.watch(slotInfoProvider).value;
    final slot = ref.watch(activeSlotProvider);
    final resumable =
        saved != null &&
        saved.phase != RunPhase.victory &&
        saved.phase != RunPhase.defeat;

    void tap() {
      Haptics.selectionClick();
      ref.read(audioProvider).play(Sfx.uiButton);
    }

    Future<void> climb() async {
      tap();
      if (resumable) {
        final ok = await confirmDialog(
          context,
          title: t.menuReplaceRunTitle,
          body: t.menuReplaceRunBody,
          ok: t.menuReplaceRunOk,
        );
        if (!ok || !context.mounted) return;
      }
      // La primera vez, antes de subir, la escuela cuenta por qué se sube.
      final lore = await ref.read(loreProvider.future);
      if (!context.mounted) return;
      if (!lore.contains('prologue')) {
        final go = await _prologue(context);
        if (go != true || !context.mounted) return;
        await ref.read(progressStorageProvider).unlockLore('prologue');
        ref.invalidate(loreProvider);
        if (!context.mounted) return;
      }
      // La dificultad es la de la partida: no se pregunta en cada subida.
      await startClimb(context, ref);
    }

    void resume() {
      tap();
      // Un combate a medias se reinicia desde el mapa.
      final r = ref.read(runEngineProvider).retreat(saved!);
      ref.read(runControllerProvider.notifier).resume(r);
      context.go(routeFor(r));
    }

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: Palette.backdrop),
            ),
          ),
          Positioned.fill(child: CloudDrift(seed: slot)),
          SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: t.slotsChange,
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () {
                      tap();
                      context.go('/slots');
                    },
                  ),
                  Expanded(
                    child: info == null
                        ? const SizedBox.shrink()
                        : SlotBadge(slot: slot, info: info),
                  ),
                  if (kDebugMode) DebugButton(onDone: () => setState(() {})),
                  const _ProgressButton(),
                  const OptionsButton(),
                ],
              ),
              // El héroe empieza de lino crudo: el camino se elige en la montaña.
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => StaggerIn(
                    index: 0,
                    // El aura y las motas de aliento crecen con el cultivo.
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(child: QiMotes(level: aura)),
                        HeroSprite(
                          style: null,
                          height: math.min(box.maxHeight, box.maxWidth * 1.3),
                          glyph: stats.hanzi,
                          aura: aura,
                        ),
                        const Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Center(child: MasterRecap()),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const StaggerIn(index: 1, child: _SchoolLine()),
              const SizedBox(height: 6),
              StaggerIn(
                index: 1,
                child: SchoolMemory(
                  difficulty: info?.difficulty ?? Difficulty.normal,
                ),
              ),
              const SizedBox(height: 4),
              const StaggerIn(index: 2, child: RealmLine()),
              const StaggerIn(index: 3, child: _MeridianLine()),
              const StaggerIn(index: 3, child: _MonasteryLine()),
              const StaggerIn(index: 3, child: _MasteryLine()),
              if (info != null && info.difficulty == Difficulty.normal)
                StaggerIn(index: 3, child: _PicoLine(info: info)),
              const SizedBox(height: 10),
              StaggerIn(
                index: 4,
                child: MenuButton(
                icon: Icons.landscape_rounded,
                title: t.menuClimb,
                subtitle: t.menuClimbSubtitle,
                primary: !resumable,
                onTap: climb,
              ),
              ),
              // El desafío de hoy, cuando ya subió algún discípulo.
              if ((ref.watch(ascentsProvider).value ?? const []).isNotEmpty)
                StaggerIn(index: 4, child: DailyLine(replacing: resumable)),
              if (resumable) ...[
                const SizedBox(height: 10),
                StaggerIn(
                  index: 5,
                  child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: resume,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      t.continueRun,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                ),
              ],
            ],
          ),
        ),
      ),
        ],
      ),
    );
  }
}

/// Pico con el que sube esta partida: se cambia con − y + entre el 1 y el
/// más alto abierto en ella. Solo aparece si ya se abrió alguno. El número
/// cambia al toque aunque el guardado tarde: tocar rápido no pierde pasos.
class _PicoLine extends ConsumerStatefulWidget {
  const _PicoLine({required this.info});

  final SlotInfo info;

  @override
  ConsumerState<_PicoLine> createState() => _PicoLineState();
}

class _PicoLineState extends ConsumerState<_PicoLine> {
  late int _pico = widget.info.pico;

  @override
  void didUpdateWidget(_PicoLine old) {
    super.didUpdateWidget(old);
    if (old.info.slot != widget.info.slot) _pico = widget.info.pico;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final info = widget.info;
    final open = math.max(
      ref.watch(picoUnlockedProvider).value ?? 0,
      info.pico,
    );
    if (open < 1) return const SizedBox.shrink();
    final pico = _pico;
    Future<void> set(int p) async {
      Haptics.selectionClick();
      ref.read(audioProvider).play(Sfx.cardSelect);
      setState(() => _pico = p);
      await ref.read(slotStorageProvider).setPico(info.slot, p);
      ref.invalidate(slotsProvider);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: t.picoLower,
            visualDensity: VisualDensity.compact,
            color: picoColor,
            onPressed: pico > 0 ? () => set(pico - 1) : null,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Palette.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: picoColor.withValues(alpha: 0.6)),
            ),
            child: Text(
              pico == 0 ? t.picoNone : '${t.picoName(pico)} · 峰',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: picoColor,
              ),
            ),
          ),
          IconButton(
            tooltip: t.picoHigher,
            visualDensity: VisualDensity.compact,
            color: picoColor,
            onPressed: pico < open ? () => set(pico + 1) : null,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
    );
  }
}

/// Jade guardado para la escuela y el acceso a sus edificios; un punto late
/// si alcanza para restaurar alguno.
class _MonasteryLine extends ConsumerWidget {
  const _MonasteryLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final s = ref.watch(schoolProvider).value;
    final def = ref.watch(dataProvider).balance.school;
    final seen = (ref.watch(ascentsProvider).value ?? const []).isNotEmpty;
    if (s == null || def.isEmpty || !seen) return const SizedBox.shrink();
    final story = (ref.watch(schoolStoryProvider).value ?? const {}).values
        .contains(StoryWait.none);
    final ready = story || def.buildings.any((b) {
      final next = def.nextLevel(b.id, s.levels);
      return next != null && s.jade >= next.cost;
    });
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          Haptics.selectionClick();
          ref.read(audioProvider).play(Sfx.uiButton);
          await showSystemIntro(context, ref, SystemIntro.school);
          if (context.mounted) context.go('/monastery');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Palette.jade.withValues(alpha: ready ? 0.9 : 0.5),
              width: ready ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              JadeCount(jade: s.jade, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${t.schoolButton} · ${def.restored(s.levels)}/${def.maxLevels}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isNew(ref, SystemIntro.school))
                const NewTag()
              else if (ready) ...[
                const SizedBox(width: 6),
                const _Dot(),
              ],
              const Icon(Icons.chevron_right, size: 18, color: Palette.textDim),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nivel de maestría de cada camino; abre la hoja con lo que abre cada uno.
class _MasteryLine extends ConsumerWidget {
  const _MasteryLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final xp = ref.watch(masteryProvider).value;
    final balance = ref.watch(dataProvider).balance;
    final def = balance.mastery;
    final seen = (ref.watch(ascentsProvider).value ?? const []).isNotEmpty;
    if (xp == null || def.isEmpty || !seen) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          Haptics.selectionClick();
          ref.read(audioProvider).play(Sfx.uiButton);
          await showSystemIntro(context, ref, SystemIntro.mastery);
          if (context.mounted) showMasterySheet(context);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Palette.gold.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final s in Style.values) ...[
                Text(
                  balance.statsOf(s).hanzi,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: Fonts.display,
                    color: styleColor(s),
                  ),
                ),
                Text(
                  ' ${def.levelOf(xp[s] ?? 0)}  ',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              Flexible(
                child: Text(
                  t.masteryButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isNew(ref, SystemIntro.mastery)) const NewTag(),
              const Icon(Icons.chevron_right, size: 18, color: Palette.textDim),
            ],
          ),
        ),
      ),
    );
  }
}

/// Semillas de loto de la escuela y el acceso al árbol de meridianos; un
/// punto late si hay algo para abrir.
class _MeridianLine extends ConsumerWidget {
  const _MeridianLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final c = ref.watch(cultivationProvider).value;
    final m = ref.watch(meridianProvider).value;
    final def = ref.watch(dataProvider).balance.meridians;
    final seen = (ref.watch(ascentsProvider).value ?? const []).isNotEmpty;
    if (c == null || m == null || def.nodes.isEmpty || !seen) {
      return const SizedBox(height: 4);
    }
    final ready = def.nodes.any(
      (n) => def.canOpen(n, c.realm, m.owned) && m.lotus >= n.cost,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          Haptics.selectionClick();
          ref.read(audioProvider).play(Sfx.uiButton);
          await showSystemIntro(context, ref, SystemIntro.meridians);
          if (context.mounted) context.go('/meridians');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: (ready ? Palette.jade : Palette.blossom).withValues(
                alpha: 0.6,
              ),
              width: ready ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LotusCount(lotus: m.lotus, size: 18),
              const SizedBox(width: 8),
              Text(
                t.meridiansButton,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (isNew(ref, SystemIntro.meridians))
                const NewTag()
              else if (ready) ...[
                const SizedBox(width: 6),
                const _Dot(),
              ],
              const Icon(Icons.chevron_right, size: 18, color: Palette.textDim),
            ],
          ),
        ),
      ),
    );
  }
}

/// Acceso a la pantalla de progreso (después de la primera subida), con un
/// punto mientras no se vio.
class _ProgressButton extends ConsumerWidget {
  const _ProgressButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = (ref.watch(ascentsProvider).value ?? const []).isNotEmpty;
    if (!seen) return const SizedBox.shrink();
    return IconButton(
      tooltip: AppLocalizations.of(context).progressTitle,
      onPressed: () {
        Haptics.selectionClick();
        ref.read(audioProvider).play(Sfx.uiButton);
        context.go('/progress');
      },
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.insights_rounded),
          if (isNew(ref, SystemIntro.progress))
            const Positioned(right: -2, top: -2, child: _Dot()),
        ],
      ),
    );
  }
}

/// Punto que late: hay algo nuevo para hacer.
class _Dot extends StatefulWidget {
  const _Dot();

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loopUnlessCalm(context, _c, reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(begin: 0.7, end: 1.15).animate(_c),
    child: Container(
      width: 9,
      height: 9,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Palette.jade,
      ),
    ),
  );
}

/// Quién sube ahora y, si ya hubo subidas, el registro de la escuela.
class _SchoolLine extends ConsumerWidget {
  const _SchoolLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final n = ref.watch(discipleProvider).value;
    final ascents = ref.watch(ascentsProvider).value ?? const [];
    if (n == null) return const SizedBox(height: 32);
    return SizedBox(
      height: 32,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: Palette.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Palette.gold.withValues(alpha: 0.6)),
              ),
              child: Text(
                t.discipleN(n),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Palette.gold,
                ),
              ),
            ),
            if (ascents.isNotEmpty) ...[
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Haptics.selectionClick();
                  context.go('/registry');
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '名册 ',
                        style: TextStyle(fontSize: 13, color: Palette.lacquer),
                      ),
                      Text(
                        t.registryTitle,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Palette.lacquer,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: Palette.lacquer,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// La primera subida empieza con el prólogo: un pergamino y "Subir".
Future<bool?> _prologue(BuildContext context) => showModalBottomSheet<bool>(
  context: context,
  backgroundColor: Palette.bg,
  isScrollControlled: true,
  builder: (ctx) {
    final t = AppLocalizations.of(ctx);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // El maestro de la escuela despide al novicio.
            NpcPortrait(
              asset: 'assets/art/npc/master.webp',
              color: Palette.gold,
              height: 180,
              badge: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Palette.lacquer.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '师',
                  style: TextStyle(
                    fontSize: 30, fontFamily: Fonts.display,
                    color: Palette.onColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => LoreScroll(id: 'prologue', open: v),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(t.prologueClimb),
              ),
            ),
          ],
        ),
      ),
    );
  },
);

