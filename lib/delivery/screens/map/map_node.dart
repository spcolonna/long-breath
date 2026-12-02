import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/model/enums.dart';
import '../../../domain/model/game_balance.dart';
import '../../../domain/model/game_data.dart';
import '../../../domain/model/room.dart';
import '../../../domain/run/threads.dart';
import '../../../l10n/app_localizations.dart';
import '../../controllers/run_controller.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/trial_widgets.dart';

/// Ancho y alto de un lugar (sello + nombre); el centro del sello queda en
/// [sealCenter].
const nodeBox = Size(124, 108);
const sealCenter = Offset(62, 38);

/// Cómo se ve cada tipo de lugar: el carácter tallado en la piedra y su
/// color. El combate muestra el rango (común, élite o jefe), no quién es.
({String hanzi, Color color, double size}) nodeLook(
  MapNodeDef n,
  GameData data,
) => switch (n.sign) {
  // La pista del mundo: no dice qué es, deja intuirlo.
  DoorSign.tracks => (hanzi: '迹', color: Palette.lacquer, size: 60.0),
  DoorSign.voices => (hanzi: '声', color: Palette.sky, size: 60.0),
  DoorSign.smoke => (hanzi: '烟', color: Palette.structure, size: 60.0),
  DoorSign.bells => (hanzi: '铃', color: Palette.jade, size: 60.0),
  DoorSign.banner => (hanzi: '旗', color: Palette.gold, size: 64.0),
  DoorSign.seal => (hanzi: '锁', color: Palette.gold, size: 60.0),
  null => _typeLook(n, data),
};

({String hanzi, Color color, double size}) _typeLook(
  MapNodeDef n,
  GameData data,
) => switch (n.type) {
  NodeType.combat => switch (data.enemy(n.enemy!).rank) {
    EnemyRank.common => (hanzi: '武', color: Palette.lacquer, size: 60.0),
    EnemyRank.elite => (hanzi: '精', color: Palette.gold, size: 64.0),
    EnemyRank.boss => (hanzi: '龙', color: Palette.lacquer, size: 72.0),
  },
  NodeType.fountain => (hanzi: '泉', color: Palette.sky, size: 60.0),
  NodeType.shrine => (hanzi: '庙', color: Palette.gold, size: 64.0),
  NodeType.event => (hanzi: '缘', color: Palette.blossom, size: 60.0),
  NodeType.merchant => (hanzi: '商', color: Palette.jade, size: 60.0),
  NodeType.master => (hanzi: '师', color: Palette.structure, size: 60.0),
};

/// Si ya se conoce a Tío Bao: su campanilla se reconoce de lejos.
bool baoKnown(Set<String>? threads) =>
    threads?.contains('${threadBao}_1') ?? false;

/// Lo que se ve de lejos entre las puertas de arriba ([beyond]): el
/// estandarte del élite, la puerta sellada del cofre y, si ya se lo
/// conoce, el puesto de Tío Bao.
List<DoorSign> farSigns(List<MapNodeDef> beyond, {required bool bao}) => [
  for (final s in [DoorSign.banner, DoorSign.seal, if (bao) DoorSign.bells])
    if (beyond.any((n) => n.sign == s)) s,
];

/// Élite que se puede esquivar: comparte piso con otro lugar (el élite de
/// arriba de la etapa no deja elegir).
bool isOptionalElite(MapNodeDef n, List<MapNodeDef> map, GameData data) {
  bool elite(MapNodeDef m) =>
      m.type == NodeType.combat && data.enemy(m.enemy!).rank == EnemyRank.elite;
  if (!elite(n)) return false;
  final floor = n.id.substring(0, n.id.length - 1);
  return map.any(
    (m) => m.id.length == n.id.length && m.id.startsWith(floor) && !elite(m),
  );
}

String nodeLabel(
  MapNodeDef n,
  AppLocalizations t,
  String Function(String scene, String light) path, {
  bool bao = false,
}) => switch (n.sign) {
  DoorSign.tracks => t.signTracks,
  DoorSign.voices => t.signVoices,
  DoorSign.smoke => t.signSmoke,
  DoorSign.bells => bao ? t.baoStall : t.signBells,
  DoorSign.banner => t.signBanner,
  DoorSign.seal => t.signSeal,
  null => _typeLabel(n, t, path),
};

/// El nombre de una pista.
String signName(DoorSign s, AppLocalizations t) => switch (s) {
  DoorSign.tracks => t.signTracks,
  DoorSign.voices => t.signVoices,
  DoorSign.smoke => t.signSmoke,
  DoorSign.bells => t.signBells,
  DoorSign.banner => t.signBanner,
  DoorSign.seal => t.signSeal,
};

/// Lo que se intuye de la pista, en una línea.
String signHint(DoorSign s, AppLocalizations t, {bool bao = false}) =>
    switch (s) {
  DoorSign.tracks => t.signTracksHint,
  DoorSign.voices => t.signVoicesHint,
  DoorSign.smoke => t.signSmokeHint,
  DoorSign.bells => bao ? t.baoStallHint : t.signBellsHint,
  DoorSign.banner => t.signBannerHint,
  DoorSign.seal => t.signSealHint,
};

/// El nombre del tramo y lo que cuesta.
(String name, String cost) tollLabel(MapNodeDef n, AppLocalizations t) =>
    switch (n.toll) {
      PathToll.free => (t.tollFree, t.tollFreeCost),
      PathToll.jade => (t.tollJade, '${n.tollCost}'),
      PathToll.breath => (t.tollBreath, t.tollBreathCost(n.tollCost)),
      PathToll.key => (t.tollKey, t.tollKeyCost(n.tollCost)),
    };

/// Color del tramo: el del recurso que pide.
Color tollColor(PathToll toll) => switch (toll) {
  PathToll.free => Palette.textDim,
  PathToll.jade => Palette.jade,
  PathToll.breath => Palette.sky,
  PathToll.key => Palette.gold,
};

String _typeLabel(
  MapNodeDef n,
  AppLocalizations t,
  String Function(String scene, String light) path,
) => switch (n.type) {
  // El camino tiene nombre de lugar: quién espera se ve al llegar.
  NodeType.combat =>
    n.scene == null ? t.combatNode : path(n.scene!, n.light ?? 'alba'),
  NodeType.fountain => t.fountainNode,
  NodeType.shrine => t.shrineNode,
  NodeType.event => t.eventNode,
  NodeType.merchant => t.merchantNode,
  NodeType.master => t.masterNode,
};

/// Un lugar del mapa: un sello de piedra con su carácter tallado. El que se
/// puede tomar flota y late; el ya andado lleva el sello rojo 印; los que
/// faltan esperan apagados.
class MapNode extends ConsumerStatefulWidget {
  const MapNode({
    super.key,
    required this.node,
    required this.visited,
    required this.available,
    required this.onTap,
    this.optional = false,
    this.selected = false,
  });

  final MapNodeDef node;

  /// Élite opcional: anillo punteado que gira y la placa «Desvío».
  final bool optional;
  final bool visited;
  final bool available;

  /// Elegido para mirar antes de ir: se agranda y deja de flotar.
  final bool selected;
  final VoidCallback? onTap;

  @override
  ConsumerState<MapNode> createState() => _MapNodeState();
}

class _MapNodeState extends ConsumerState<MapNode>
    with SingleTickerProviderStateMixin {
  late final _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _down = false;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(MapNode old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.available && !_float.isAnimating) _float.repeat();
    if (!widget.available && _float.isAnimating) _float.stop();
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final data = ref.watch(dataProvider);
    final text = ref.watch(textProvider);
    final look = nodeLook(widget.node, data);
    final label = nodeLabel(
      widget.node,
      t,
      text.path,
      bao: baoKnown(ref.watch(runControllerProvider)?.threads),
    );
    final available = widget.available;
    // Con pista, la sala se ve al llegar (la marca de la memoria, sí).
    final hidden = widget.node.sign != null;
    final tap = available ? widget.onTap : null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: tap == null ? null : (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: tap == null ? null : (_) => setState(() => _down = false),
      onTap: tap,
      child: SizedBox.fromSize(
        size: nodeBox,
        child: AnimatedBuilder(
          animation: _float,
          builder: (_, child) {
            final phase = _float.value * 2 * math.pi;
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                // Sombra en el suelo: se achica cuando el sello sube.
                Positioned(
                  top: sealCenter.dy + look.size / 2 - 3,
                  child: Container(
                    width: look.size * (0.8 - 0.08 * math.sin(phase)),
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(
                        0xFF8C7B5E,
                      ).withValues(alpha: available ? 0.22 : 0.14),
                    ),
                  ),
                ),
                Positioned(
                  top:
                      sealCenter.dy -
                      look.size / 2 +
                      (available ? -3 - 3 * math.sin(phase) : 0),
                  child: AnimatedScale(
                    scale: _down ? 0.9 : (widget.selected ? 1.14 : 1),
                    duration: Duration(milliseconds: _down ? 110 : 260),
                    curve: Curves.easeOutBack,
                    child: _Seal(
                      look: look,
                      available: available,
                      visited: widget.visited,
                      pulse: available ? _float.value : null,
                      orbit: widget.optional ? _float.value : null,
                    ),
                  ),
                ),
                if (widget.optional)
                  Positioned(
                    top:
                        sealCenter.dy -
                        look.size / 2 -
                        10 +
                        (available ? -3 - 3 * math.sin(phase) : 0),
                    right: sealCenter.dx + look.size / 2 - 22,
                    child: _DetourTag(
                      label: t.optionalEliteTag,
                      dim: !available,
                    ),
                  ),
                // Grupo: un punto por enemigo, colgado del sello (unidos por
                // un trazo si pelean a la vez).
                if (widget.node.waves.isNotEmpty && widget.node.sign == null)
                  Positioned(
                    top:
                        sealCenter.dy -
                        look.size / 2 -
                        6 +
                        (available ? -3 - 3 * math.sin(phase) : 0),
                    left: sealCenter.dx + look.size / 2 - 12,
                    child: _PackPips(
                      count: 1 + widget.node.waves.length,
                      together: widget.node.together,
                      color: look.color,
                      dim: !available,
                    ),
                  ),
                // Condición de la sala y reto: del otro lado del sello.
                if (hidden
                    ? widget.node.mark != null
                    : widget.node.rule != null ||
                          widget.node.challenge != null ||
                          widget.node.mark != null)
                  Positioned(
                    top:
                        sealCenter.dy -
                        look.size / 2 -
                        4 +
                        (available ? -3 - 3 * math.sin(phase) : 0),
                    left: sealCenter.dx - look.size / 2 - 10,
                    child: TrialBadges(
                      rule: hidden ? null : widget.node.rule,
                      challenge: hidden ? null : widget.node.challenge,
                      mark: widget.node.mark,
                      dim: !available,
                    ),
                  ),
                Positioned(
                  top: sealCenter.dy + look.size / 2 + 6,
                  child: child!,
                ),
              ],
            );
          },
          child: _Ribbon(label: label, strong: available, color: look.color),
        ),
      ),
    );
  }
}

/// Placa del élite opcional: un desvío con talismán.
class _DetourTag extends StatelessWidget {
  const _DetourTag({required this.label, required this.dim});

  final String label;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final c = dim ? Palette.gold.withValues(alpha: 0.55) : Palette.gold;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 2, 6, 2),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.call_split_rounded, size: 11, color: c),
          const SizedBox(width: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              height: 1.1,
              fontWeight: FontWeight.w800,
              color: dim ? Palette.textDim : Palette.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Anillo de trazos cortos alrededor del sello que gira despacio.
class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.turn, this.color);

  final double turn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - 1;
    final c = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dashes = 14;
    const gap = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      final a = turn * 2 * math.pi / 4 + i * gap;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        a,
        gap * 0.55,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.turn != turn || old.color != color;
}

/// Cuántos enemigos trae el combate: puntos de tinta en una plaquita. Si
/// pelean a la vez, los puntos van unidos por un trazo.
class _PackPips extends StatelessWidget {
  const _PackPips({
    required this.count,
    required this.color,
    required this.dim,
    this.together = false,
  });

  final int count;
  final bool together;
  final Color color;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final c = dim ? color.withValues(alpha: 0.5) : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c, width: 1.4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0)
              together
                  ? Container(width: 5, height: 2, color: c)
                  : const SizedBox(width: 3),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c),
            ),
          ],
        ],
      ),
    );
  }
}

class _Seal extends StatelessWidget {
  const _Seal({
    required this.look,
    required this.available,
    required this.visited,
    required this.pulse,
    this.orbit,
  });

  final ({String hanzi, Color color, double size}) look;

  /// Giro del anillo punteado (0..1) del élite opcional.
  final double? orbit;
  final bool available;
  final bool visited;

  /// Fase del latido (0..1) si se puede tomar.
  final double? pulse;

  @override
  Widget build(BuildContext context) {
    final s = look.size;
    final dim = !available && !visited;
    final carve = visited
        ? Palette.textDim.withValues(alpha: 0.55)
        : dim
        ? look.color.withValues(alpha: 0.55)
        : look.color;
    final rim = available
        ? look.color
        : look.color.withValues(alpha: visited ? 0.25 : 0.45);
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (pulse != null) ...[
            // Aura del color del lugar y un anillo que se expande.
            Container(
              width: s + 18,
              height: s + 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: look.color.withValues(alpha: 0.35),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            IgnorePointer(
              child: OverflowBox(
                maxWidth: s + 40,
                maxHeight: s + 40,
                child: Container(
                  width: s + 34 * ((pulse! * 1.6) % 1),
                  height: s + 34 * ((pulse! * 1.6) % 1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: look.color.withValues(
                        alpha: 0.6 * (1 - (pulse! * 1.6) % 1),
                      ),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (orbit != null)
            IgnorePointer(
              child: OverflowBox(
                maxWidth: s + 16,
                maxHeight: s + 16,
                child: CustomPaint(
                  size: Size.square(s + 14),
                  painter: _OrbitPainter(
                    available ? orbit! : 0,
                    look.color.withValues(
                      alpha: available ? 0.9 : (visited ? 0.25 : 0.5),
                    ),
                  ),
                ),
              ),
            ),
          // La piedra: luz arriba a la izquierda, sombra abajo.
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.35, -0.45),
                radius: 0.95,
                colors: dim || visited
                    ? const [Color(0xFFF4EEE2), Color(0xFFD6CCBA)]
                    : const [Color(0xFFFFFBF1), Color(0xFFE2D3B6)],
              ),
              border: Border.all(color: rim, width: available ? 3 : 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40806A45),
                  offset: Offset(0, 3),
                  blurRadius: 3,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/art/stages/qianyunshan/map_node_stone.webp',
                fit: BoxFit.cover,
                opacity: const AlwaysStoppedAnimation(0.9),
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
          ),
          // Surco tallado por dentro del borde.
          Container(
            width: s - 12,
            height: s - 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF8C7B5E).withValues(alpha: 0.22),
              ),
            ),
          ),
          // El carácter tallado: oscuro arriba, luz abajo (bajorrelieve).
          Text(
            look.hanzi,
            style: TextStyle(
              fontSize: s * 0.46,
              height: 1,
              fontWeight: FontWeight.w800,
              color: carve,
              shadows: const [
                Shadow(color: Color(0xCCFFFFFF), offset: Offset(0, 1.2)),
              ],
            ),
          ),
          if (visited)
            Positioned(
              right: -4,
              bottom: -2,
              child: Transform.rotate(
                angle: -0.18,
                child: Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Palette.lacquer.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '印',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1,
                      color: Palette.onColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// El nombre del lugar en una cinta de papel con las puntas cortadas.
class _Ribbon extends StatelessWidget {
  const _Ribbon({
    required this.label,
    required this.strong,
    required this.color,
  });

  final String label;
  final bool strong;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 118),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: Palette.surface.withValues(alpha: strong ? 0.97 : 0.82),
          shape: BeveledRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: BorderSide(
              color: strong ? color.withValues(alpha: 0.7) : Palette.line,
              width: strong ? 1.4 : 1,
            ),
          ),
          shadows: strong
              ? const [
                  BoxShadow(
                    color: Color(0x22806A45),
                    offset: Offset(0, 2),
                    blurRadius: 3,
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 3, 9, 4),
          child: Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.1,
              fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
              color: strong ? Palette.text : Palette.textDim,
            ),
          ),
        ),
      ),
    );
  }
}
