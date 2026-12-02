import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../audio/game_audio.dart';
import '../feel.dart';
import '../providers.dart';
import '../theme.dart';
import 'lotus.dart';
import 'npc_portrait.dart';
import 'paper_panel.dart';

/// Quién acompaña cada etapa: Ming en el bosque, Tie en el monasterio y
/// Shuang en la cumbre.
({String asset, Color color, String hanzi}) companionOf(int stage) =>
    switch (stage) {
      0 => (asset: 'assets/art/npc/ming.webp', color: Palette.sky, hanzi: '醫'),
      1 => (
        asset: 'assets/art/npc/tie.webp',
        color: Palette.lacquer,
        hanzi: '鐵',
      ),
      _ => (
        asset: 'assets/art/npc/shuang.webp',
        color: Palette.sky,
        hanzi: '霜',
      ),
    };

/// Un momento de la historia de la etapa: el acompañante entra desde abajo
/// sobre un velo de papel y dice lo suyo. Se toca para seguir.
class StoryScene extends ConsumerStatefulWidget {
  const StoryScene({
    super.key,
    required this.stage,
    required this.who,
    required this.text,
    required this.onDone,
    this.title,
  });

  final int stage;
  final String who;
  final String text;

  /// El lugar donde pasa (el nombre del tramo), arriba del texto.
  final String? title;
  final VoidCallback onDone;

  @override
  ConsumerState<StoryScene> createState() => _StorySceneState();
}

class _StorySceneState extends ConsumerState<StoryScene> {
  // Un toque apurado (el mismo que eligió la puerta) no la cierra.
  bool _ready = false;
  bool _done = false;
  Timer? _wait;

  @override
  void initState() {
    super.initState();
    Haptics.lightImpact();
    ref.read(audioProvider).play(Sfx.scrollOpen);
    _wait = Timer(const Duration(milliseconds: 450), () => _ready = true);
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _tap() {
    if (_done || !_ready) return;
    _done = true;
    Haptics.selectionClick();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final face = companionOf(widget.stage);
    final media = MediaQuery.sizeOf(context);
    final small = media.height < 740;
    final body = SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            NpcPortrait(
              asset: face.asset,
              color: face.color,
              height: small ? 150 : 210,
              badge: InkSeal(hanzi: face.hanzi, color: face.color, size: 44),
            ),
            const SizedBox(height: 8),
            PaperPanel(
              accent: face.color,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    [widget.who, if (widget.title != null) widget.title!].join(' · ').toUpperCase(),
                    style: TextStyle(
                      fontSize: 11.5,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w800,
                      color: face.color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.text,
                    style: const TextStyle(
                      fontSize: 15.5,
                      height: 1.35,
                      color: Palette.text,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              t.tapToSkip,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Palette.textDim,
              ),
            ),
          ],
        ),
      ),
    );
    final scene = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Palette.bg.withValues(alpha: 0.35),
              Palette.bg.withValues(alpha: 0.9),
            ],
          ),
        ),
        child: body,
      ),
    );
    if (calm(context)) return scene;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: scene,
    );
  }
}
