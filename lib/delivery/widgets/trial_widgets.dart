import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/model/game_balance.dart';
import '../../domain/model/room.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../theme.dart';

/// Color de las condiciones de sala y de los retos.
const roomColor = Palette.sky;
const challengeColor = Palette.gold;

/// Color y carácter de las reglas de los Picos que se ven en el combate.
const picoRuleColor = Palette.structure;
const thinAirHanzi = '薄';

/// Color, carácter y textos de la regla propia de cada etapa.
const stageRuleColor = Palette.jade;
String stageRuleHanzi(StageRule r) => switch (r) {
  StageRule.bamboo => '竹',
  StageRule.bells => '钟',
  StageRule.thinAir => thinAirHanzi,
};

/// Nombre y explicación de la regla de la etapa.
(String, String) stageRuleTexts(
  StageRuleDef rule,
  AppLocalizations t,
  String bellName,
  int bellEvery,
) => switch (rule.kind) {
  StageRule.bamboo => (t.bambooName, t.stageRuleBamboo(rule.value)),
  StageRule.bells => (bellName, t.stageRuleBells(bellEvery)),
  StageRule.thinAir => (t.thinAirName, t.stageRuleThinAir(rule.value)),
};

/// La regla de la etapa con su sello: título y explicación (etapa superada,
/// hoja del mapa).
class StageRuleNote extends ConsumerWidget {
  const StageRuleNote({super.key, required this.rule});

  final StageRuleDef rule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = ref.watch(textProvider);
    final (name, body) = stageRuleTexts(
      rule,
      t,
      text.room(RoomRule.bell, 'name'),
      ref.watch(dataProvider).balance.rooms.bellEvery,
    );
    return Semantics(
      container: true,
      label: '${t.stageRuleTitle(name)}. $body',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RuleSeal(rule: rule.kind, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    t.stageRuleTitle(name),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: stageRuleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: Palette.text,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sello chico de la regla de la etapa (barra del mapa); tocarlo la
/// explica.
class StageRuleSeal extends ConsumerWidget {
  const StageRuleSeal({super.key, required this.rule, this.dominion});

  final StageRuleDef rule;

  /// Puntos de dominio de la etapa: se dibujan como un anillo alrededor
  /// del sello que se llena hacia el umbral siguiente.
  final int? dominion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final (name, _) = stageRuleTexts(
      rule,
      t,
      ref.watch(textProvider).room(RoomRule.bell, 'name'),
      0,
    );
    final dom = ref.watch(dataProvider).balance.dominion;
    final points = dominion;
    final seal = _RuleSeal(rule: rule.kind, size: 22);
    return Semantics(
      button: true,
      label: points == null
          ? t.stageRuleTitle(name)
          : '${t.stageRuleTitle(name)}. ${dominionText(t, dom, points)}',
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showModalBottomSheet<void>(
            context: context,
            backgroundColor: Palette.surface,
            builder: (_) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StageRuleNote(rule: rule),
                    if (points != null && dom.thresholds.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      DominionNote(points: points),
                    ],
                  ],
                ),
              ),
            ),
          ),
          child: points == null || dom.thresholds.isEmpty
              ? Padding(padding: const EdgeInsets.all(4), child: seal)
              : _DominionRing(
                  progress: dominionProgress(dom, points),
                  child: seal,
                ),
        ),
      ),
    );
  }
}

class _RuleSeal extends StatelessWidget {
  const _RuleSeal({required this.rule, required this.size});

  final StageRule rule;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: stageRuleColor.withValues(alpha: 0.14),
      border: Border.all(color: stageRuleColor.withValues(alpha: 0.75)),
    ),
    child: Text(
      stageRuleHanzi(rule),
      style: TextStyle(
        fontFamily: Fonts.display,
        fontSize: size * 0.58,
        height: 1,
        color: stageRuleColor,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Color y carácter de las marcas de la memoria: la revancha (仇) y el
/// atajo de Shuang (霜, su cinta celeste).
Color markColor(NodeMark m) => switch (m) {
  NodeMark.revenge => Palette.lacquer,
  NodeMark.shuang => Palette.sky,
};
String markHanzi(NodeMark m) => switch (m) {
  NodeMark.revenge => '仇',
  NodeMark.shuang => '霜',
};

/// Las marcas de la puerta en el mapa: el carácter de la condición de la
/// sala (雾 风 桥 钟) y una estrella si trae reto.
class TrialBadges extends ConsumerWidget {
  const TrialBadges({
    super.key,
    required this.rule,
    required this.challenge,
    this.mark,
    this.dim = false,
  });

  final RoomRule? rule;
  final Challenge? challenge;
  final NodeMark? mark;
  final bool dim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (rule == null && challenge == null && mark == null) {
      return const SizedBox.shrink();
    }
    final text = ref.watch(textProvider);
    Widget chip(Color c, Widget child) {
      final color = dim ? c.withValues(alpha: 0.5) : c;
      return Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Palette.surface,
          border: Border.all(color: color, width: 1.4),
        ),
        child: IconTheme(
          data: IconThemeData(color: color, size: 12),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              color: color,
              fontSize: 11,
              height: 1,
              fontFamily: Fonts.display,
              fontWeight: FontWeight.w700,
            ),
            child: child,
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        if (mark != null) chip(markColor(mark!), Text(markHanzi(mark!))),
        if (rule != null) chip(roomColor, Text(text.room(rule!, 'hanzi'))),
        if (challenge != null)
          chip(challengeColor, const Icon(Icons.star_rounded)),
      ],
    );
  }
}

/// Lo que dice el panel de la puerta elegida: la condición y el reto, con
/// su premio.
class TrialLines extends ConsumerWidget {
  const TrialLines({
    super.key,
    required this.rule,
    required this.challenge,
    required this.jade,
    this.mark,
    this.markLine,
    this.thinAir = 0,
    this.cover = 0,
  });

  /// Aire fino de los Picos (Aliento de menos por turno hasta respirar).
  final int thinAir;

  /// Bambú del bosque: Guardia con la que arrancás.
  final int cover;

  final RoomRule? rule;
  final Challenge? challenge;
  final int jade;

  /// La marca de la memoria y lo que dice (revancha, atajo de Shuang).
  final NodeMark? mark;
  final String? markLine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (rule == null &&
        challenge == null &&
        markLine == null &&
        thinAir <= 0 &&
        cover <= 0) {
      return const SizedBox.shrink();
    }
    final t = AppLocalizations.of(context);
    final text = ref.watch(textProvider);
    const style = TextStyle(fontSize: 13, height: 1.25, color: Palette.text);
    Widget line(Color c, Widget lead, String s) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 18,
            child: IconTheme(
              data: IconThemeData(color: c, size: 15),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: c,
                  fontSize: 14,
                  height: 1.1,
                  fontFamily: Fonts.display,
                  fontWeight: FontWeight.w700,
                ),
                child: lead,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(child: Text(s, style: style)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mark != null && markLine != null)
          line(markColor(mark!), Text(markHanzi(mark!)), markLine!),
        if (rule != null)
          line(
            roomColor,
            Text(text.room(rule!, 'hanzi')),
            '${text.room(rule!, 'name')}: ${text.room(rule!, 'text')}',
          ),
        if (cover > 0)
          line(
            stageRuleColor,
            Text(stageRuleHanzi(StageRule.bamboo)),
            t.bambooLine(cover),
          ),
        if (thinAir > 0)
          line(picoRuleColor, const Text(thinAirHanzi), t.thinAirLine(thinAir)),
        if (challenge != null)
          line(
            challengeColor,
            const Icon(Icons.star_rounded),
            t.trialChallenge(text.challenge(challenge!, 'text'), jade),
          ),
      ],
    );
  }
}

/// Ficha del combate: la condición de la sala (con la cuenta de la
/// campana) y cómo va el reto. Tocarla explica las dos cosas.
class TrialChip extends ConsumerWidget {
  const TrialChip({super.key, required this.trial, this.bellIn});

  final Trial trial;

  /// Turnos que faltan para la campana (0: repica al terminar este turno).
  final int? bellIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rule = trial.room;
    final challenge = trial.challenge;
    final thin = trial.thinAir;
    if (!trial.shown) return const SizedBox.shrink();
    final t = AppLocalizations.of(context);
    final text = ref.watch(textProvider);
    final cColor = trial.failed
        ? Palette.textDim
        : trial.met
        ? Palette.jade
        : challengeColor;
    final bell = bellIn == null
        ? null
        : bellIn == 0
        ? t.bellNow
        : t.bellIn(bellIn!);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: Palette.surface,
        builder: (_) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: TrialLines(
              rule: rule,
              challenge: challenge,
              jade: 0,
              thinAir: thin,
              cover: trial.cover,
            ),
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Palette.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: (rule != null
                    ? roomColor
                    : challenge != null
                    ? cColor
                    : trial.cover > 0
                    ? stageRuleColor
                    : picoRuleColor)
                .withValues(alpha: 0.7),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (rule != null) ...[
              Text(
                text.room(rule, 'hanzi'),
                style: const TextStyle(
                  fontFamily: Fonts.display,
                  fontSize: 15,
                  height: 1,
                  color: roomColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                bell ?? text.room(rule, 'name'),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: bellIn == 0 ? Palette.lacquer : Palette.text,
                ),
              ),
            ],
            if (trial.cover > 0) ...[
              if (rule != null) const SizedBox(width: 8),
              Text(
                stageRuleHanzi(StageRule.bamboo),
                style: const TextStyle(
                  fontFamily: Fonts.display,
                  fontSize: 15,
                  height: 1,
                  color: stageRuleColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                t.bambooName,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Palette.text,
                ),
              ),
            ],
            if (thin > 0) ...[
              if (rule != null || trial.cover > 0) const SizedBox(width: 8),
              const Text(
                thinAirHanzi,
                style: TextStyle(
                  fontFamily: Fonts.display,
                  fontSize: 15,
                  height: 1,
                  color: picoRuleColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                t.thinAirName,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Palette.text,
                ),
              ),
            ],
            if ((rule != null || thin > 0 || trial.cover > 0) &&
                challenge != null)
              const SizedBox(width: 8),
            if (challenge != null) ...[
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Icon(
                  trial.met
                      ? Icons.check_circle_rounded
                      : trial.failed
                      ? Icons.cancel_outlined
                      : Icons.star_rounded,
                  key: ValueKey((trial.met, trial.failed)),
                  size: 14,
                  color: cColor,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                text.challenge(challenge, 'name'),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: trial.failed ? Palette.textDim : Palette.text,
                  decoration: trial.failed ? TextDecoration.lineThrough : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Color del dominio de la etapa y de sus bendiciones.
const dominionColor = Palette.blossom;

/// Avance hacia el umbral siguiente del dominio (1 = todos alcanzados).
double dominionProgress(DominionDef d, int points) {
  final next = d.next(points);
  if (next == null) return 1;
  final reached = d.reached(points);
  final from = reached == 0 ? 0 : d.thresholds[reached - 1];
  return ((points - from) / (next - from)).clamp(0.0, 1.0);
}

/// Una línea con el estado del dominio.
String dominionText(AppLocalizations t, DominionDef d, int points) {
  final next = d.next(points);
  return next == null ? t.dominionFull : t.dominionLine(points, next);
}

/// Anillo que se llena alrededor del sello de la etapa.
class _DominionRing extends StatelessWidget {
  const _DominionRing({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 30,
    height: 30,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => CircularProgressIndicator(
              value: v,
              strokeWidth: 2.5,
              color: dominionColor,
              backgroundColor: dominionColor.withValues(alpha: 0.15),
            ),
          ),
        ),
        child,
      ],
    ),
  );
}

/// Ficha del dominio de la etapa: cuánto falta para la próxima bendición.
class DominionNote extends ConsumerWidget {
  const DominionNote({super.key, required this.points});

  final int points;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final dom = ref.watch(dataProvider).balance.dominion;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dominionColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dominionColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            t.dominionTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: dominionColor,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: dominionProgress(dom, points),
              minHeight: 6,
              color: dominionColor,
              backgroundColor: dominionColor.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${dominionText(t, dom, points)} ${t.dominionHow}',
            style: const TextStyle(
              fontSize: 13,
              height: 1.35,
              color: Palette.text,
            ),
          ),
        ],
      ),
    );
  }
}
