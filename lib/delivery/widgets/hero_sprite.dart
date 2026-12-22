import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/model/enums.dart';
import '../theme.dart';
import 'juice.dart';
import 'weapon_art.dart';
import '../feel.dart';

String heroAsset(Style? s) => 'assets/art/player/hero_${s?.name ?? 'novice'}.webp';

/// El héroe de espaldas, con la ropa y el aura de su camino (o de lino crudo
/// si todavía es novicio).
///
/// Respira en reposo, avanza al golpear ([strikeKey]), se sacude con un
/// destello rojo al recibir daño ([hurtKey]), brilla al ganar Guardia
/// ([guardKey]), festeja al ganar ([victory]) y cae al perder ([defeated]).
/// Con [weapon], la lleva en la mano adelantada y la blande al golpear.
class HeroSprite extends StatefulWidget {
  const HeroSprite({
    super.key,
    required this.style,
    required this.height,
    this.strikeKey = 0,
    this.hurtKey = 0,
    this.guardKey = 0,
    this.parryKey = 0,
    this.victory = false,
    this.defeated = false,
    this.glyph,
    this.aura = 0,
    this.weapon,
    this.weaponLevel = 0,
  });

  final Style? style;
  final double height;
  final int strikeKey;
  final int hurtKey;
  final int guardKey;

  /// Desvió un golpe: gira el cuerpo y barre con el arma.
  final int parryKey;
  final bool victory;
  final bool defeated;

  /// Carácter del animal detrás del héroe (solo en la pantalla de inicio).
  final String? glyph;

  /// Cuánto creció el aura con el cultivo (0 = recién llegado, 1 = el
  /// reino más alto). Solo en la pantalla de inicio.
  final double aura;

  /// Arma en la mano y su nivel (la borla y el brillo).
  final String? weapon;
  final int weaponLevel;

  /// Desde que arranca el golpe hasta que llega: el daño se muestra acá.
  static const impactDelay = Duration(milliseconds: 240);

  @override
  State<HeroSprite> createState() => _HeroSpriteState();
}

class _HeroSpriteState extends State<HeroSprite> with TickerProviderStateMixin {
  late final _idle = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2800));
  // Tramos del golpe: agache, llegada (240 de 560 ms) y sostén del contacto.
  static const _crouch = 0.18, _contact = 240 / 560, _hold = 0.5;

  // Mantiene el cuerpo (y su imagen) al poner o quitar los filtros.
  final _body = GlobalKey();
  late final _strike = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 560));
  late final _parry = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 420));
  late final _hurt = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 480));
  late final _guard = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600));
  late final _end = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1000));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loopUnlessCalm(context, _idle, reverse: true);
  }

  @override
  void didUpdateWidget(HeroSprite old) {
    super.didUpdateWidget(old);
    if (widget.strikeKey != old.strikeKey) _strike.forward(from: 0);
    if (widget.hurtKey != old.hurtKey) _hurt.forward(from: 0);
    if (widget.parryKey != old.parryKey) _parry.forward(from: 0);
    if (widget.guardKey != old.guardKey) _guard.forward(from: 0);
    if ((widget.victory && !old.victory) || (widget.defeated && !old.defeated)) {
      _end.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _strike.dispose();
    _parry.dispose();
    _hurt.dispose();
    _guard.dispose();
    _end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    final w = h * 2 / 3;
    final accent = styleColor(widget.style);
    final image = Image.asset(
      heroAsset(widget.style),
      height: h,
      width: w,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => SizedBox(width: w, height: h),
    );
    return AnimatedBuilder(
      animation: Listenable.merge([_idle, _strike, _parry, _hurt, _guard, _end]),
      builder: (context, child) {
        final idle = Curves.easeInOut.transform(_idle.value);
        final st = _strike.value;
        // Un solo empuje: se agacha en el lugar, sale y llega justo cuando se
        // muestra el daño (_contact); vuelve despacio. Sin amague hacia
        // atrás, que con la vuelta se leía como dos idas y venidas.
        final still = calm(context);
        final reach = !_strike.isAnimating || still
            ? 0.0
            : st < _crouch
            ? 0.0
            : st < _contact
            ? Curves.easeInQuad.transform((st - _crouch) / (_contact - _crouch))
            : st < _hold
            ? 1.0
            : 1 - Curves.easeInOutSine.transform((st - _hold) / (1 - _hold));
        final s = 0.65 * reach;
        // Agache: junta fuerza hundiéndose, sin moverse del lugar.
        final crouch = _strike.isAnimating && !still && st < _contact
            ? math.sin(math.pi * math.min(1, st / (_crouch * 1.6)))
            : 0.0;
        // Estiramiento mientras sale y aplaste al chocar.
        final stretch = reach > 0 && st < _contact ? reach : 0.0;
        final squash = reach > 0 && st >= _contact && st < 0.7
            ? math.sin(math.pi * (st - _contact) / (0.7 - _contact))
            : 0.0;
        // Desvío: un giro seco que se frena, con el arma barriendo.
        final pv = _parry.value;
        final parry = !_parry.isAnimating || still
            ? 0.0
            : pv < 0.22
            ? Curves.easeOutCubic.transform(pv / 0.22)
            : 1 - Curves.easeInOutCubic.transform((pv - 0.22) / 0.78);
        final hv = _hurt.value;
        final hurting = _hurt.isAnimating;
        const stop = 0.15;
        final after = hv < stop ? 0.0 : (hv - stop) / (1 - stop);
        final shake = hurting && hv >= stop ? math.sin(after * math.pi * 4) * 5 * (1 - after) : 0.0;
        final knock = hurting ? (hv < stop ? 1.0 : 1 - Curves.easeOut.transform(after)) : 0.0;
        final flash = hurting ? (hv < stop ? 0.6 : 0.6 * (1 - after)) : 0.0;
        final g = _guard.isAnimating ? math.sin(math.pi * _guard.value) : 0.0;
        final e = Curves.easeInOut.transform(_end.value);
        // Victoria: un salto corto. Derrota: se hunde y pierde el color.
        final hop = widget.victory ? -math.sin(math.pi * math.min(1, _end.value * 1.6)) * 12 : 0.0;
        final fall = widget.defeated ? e : 0.0;
        // El arma va dentro del cuerpo: hereda el paso, el retroceso y los
        // filtros, y además se blande al golpear.
        Widget body = KeyedSubtree(key: _body, child: child!);
        final weapon = widget.weapon;
        if (weapon != null) {
          final shape = weaponShapeOf(weapon);
          final len = h * shape.length;
          body = Stack(
            clipBehavior: Clip.none,
            children: [
              // Detrás del cuerpo: el héroe la sostiene delante suyo.
              Positioned(
                left: w * heroHand.dx - len / 6,
                top: h * heroHand.dy - len * shape.grip,
                child: Transform.rotate(
                  // Se alza al agacharse y cae con el golpe; al desviar, barre.
                  angle: shape.angle - 0.35 * crouch + 0.95 * reach -
                      0.8 * parry + 0.04 * (idle - 0.5),
                  alignment: Alignment(0, shape.grip * 2 - 1),
                  child: WeaponArt(
                    id: weapon,
                    level: widget.weaponLevel,
                    height: len,
                    sway: ((idle - 0.5) * 2 - s).clamp(-1.0, 1.0),
                  ),
                ),
              ),
              body,
            ],
          );
        }
        return SizedBox(
          width: w,
          height: h,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Halo dorado del cultivo: crece con cada reino.
              if (widget.aura > 0)
                Container(
                  width: w * (1.3 + 0.45 * widget.aura + 0.04 * idle),
                  height: w * (1.3 + 0.45 * widget.aura + 0.04 * idle),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      Palette.gold.withValues(alpha: 0),
                      Palette.gold.withValues(
                          alpha: (0.1 + 0.08 * idle) * widget.aura),
                      Palette.gold.withValues(alpha: 0),
                    ], stops: const [0.55, 0.8, 1]),
                  ),
                ),
              // Aura del camino.
              Opacity(
                opacity: 1 - fall * 0.8,
                child: Container(
                  width: w * (1.25 + 0.2 * g + (widget.victory ? 0.25 * e : 0)),
                  height: w * (1.25 + 0.2 * g + (widget.victory ? 0.25 * e : 0)),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      accent.withValues(
                          alpha: 0.32 + 0.12 * idle + (widget.victory ? 0.3 * e : 0)),
                      accent.withValues(alpha: 0),
                    ]),
                  ),
                ),
              ),
              // Escudo de Guardia que se enciende y se apaga.
              if (g > 0)
                Container(
                  width: w * 1.05,
                  height: w * 1.05,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Palette.sky.withValues(alpha: 0.85 * g), width: 4 + 4 * g),
                    gradient: RadialGradient(colors: [
                      Palette.sky.withValues(alpha: 0),
                      Palette.sky.withValues(alpha: 0.3 * g),
                    ]),
                  ),
                ),
              if (widget.glyph != null)
                Text(widget.glyph!,
                    style: TextStyle(
                        fontSize: h * 0.55,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        color: accent.withValues(alpha: 0.22))),
              // Estela de tinta del camino al embestir.
              if (reach > 0)
                Transform.translate(
                  offset: Offset(26 * s, -16 * s - h * 0.05),
                  child: InkTrail(
                    progress: ((st - _crouch) / 0.6).clamp(0.0, 1.0),
                    color: accent,
                    direction: const Offset(0.85, -1),
                    length: h * 0.32,
                    thickness: w * 0.16,
                  ),
                ),
              Transform.translate(
                offset: Offset((still ? 0 : shake) + 26 * s + 7 * parry - 14 * knock - 10 * fall,
                    -16 * s + 6 * knock + hop + h * 0.08 * fall),
                child: Transform.rotate(
                  angle: -0.18 * fall + 0.09 * parry + 0.035 * reach,
                  alignment: Alignment.bottomCenter,
                  child: Transform.scale(
                    // Squash & stretch: se estira al salir y se aplasta al
                    // llegar al contacto.
                    scaleX: 1 + 0.015 * idle + 0.07 * s.clamp(0, 1) -
                        0.05 * stretch + 0.07 * squash + 0.05 * crouch,
                    scaleY: 1 + 0.015 * idle + 0.07 * s.clamp(0, 1) +
                        0.08 * stretch - 0.06 * squash - 0.08 * crouch,
                    alignment: Alignment.bottomCenter,
                    // Los filtros cuestan una capa por cuadro: solo cuando
                    // hacen algo (al caer o al recibir un golpe).
                    child: _filtered(
                      fall > 0 ? saturationMatrix(1 - 0.8 * fall) : null,
                      flash > 0
                          ? Palette.lacquer.withValues(alpha: flash)
                          : null,
                      body,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: image,
    );
  }
}

/// [child] con desaturación y tinte solo si hacen falta.
Widget _filtered(List<double>? matrix, Color? tint, Widget child) {
  var w = child;
  if (tint != null) {
    w = ColorFiltered(
      colorFilter: ColorFilter.mode(tint, BlendMode.srcATop),
      child: w,
    );
  }
  if (matrix != null) {
    w = ColorFiltered(colorFilter: ColorFilter.matrix(matrix), child: w);
  }
  return w;
}
