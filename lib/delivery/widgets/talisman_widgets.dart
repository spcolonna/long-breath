import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/model/talisman_def.dart';
import '../../l10n/app_localizations.dart';
import '../labels.dart';
import '../providers.dart';
import '../theme.dart';
import 'juice.dart';
import '../feel.dart';

/// Color del borde de un talismán: laca los de jefe, oro los raros y jade
/// los comunes.
Color talismanColor(TalismanDef def) => switch (def.tier) {
  TalismanTier.boss => Palette.lacquer,
  TalismanTier.rare => Palette.gold,
  TalismanTier.common => Palette.jade,
  TalismanTier.vow => Palette.sky,
  TalismanTier.blessing => Palette.blossom,
};

/// Talismán dibujado con su carácter: no hace falta arte.
class TalismanBadge extends ConsumerWidget {
  const TalismanBadge({
    super.key,
    required this.id,
    this.size = 34,
    this.trigger,
  });

  final String id;
  final double size;

  /// Rebota cada vez que cambia (cuando el talismán actúa).
  final Object? trigger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final def = ref.watch(dataProvider).talisman(id);
    final color = talismanColor(def);
    final special = def.tier != TalismanTier.common;
    return Bounce(
      trigger: trigger,
      scale: 1.4,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Palette.surface,
          border: Border.all(color: color, width: size > 40 ? 3 : 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: special ? 0.55 : 0.25),
              blurRadius: special ? 10 : 4,
            ),
          ],
        ),
        child: Text(
          def.hanzi,
          style: TextStyle(
            fontSize: size * 0.5,
            height: 1,
            fontWeight: FontWeight.w700,
            color: special ? color : Palette.text,
          ),
        ),
      ),
    );
  }
}

/// Fila de talismanes; al tocarla se abre la lista con lo que hace cada uno.
class TalismanRow extends StatelessWidget {
  const TalismanRow({
    super.key,
    required this.ids,
    this.size = 28,
    this.triggers = const {},
    this.wrap = true,
  });

  final List<String> ids;
  final double size;

  /// Sin [wrap] van en una sola fila, alineados a la derecha y achicándose
  /// si no entran (encabezados).
  final bool wrap;

  /// Cuántas veces actuó cada talismán (para el rebote).
  final Map<String, int> triggers;

  @override
  Widget build(BuildContext context) {
    if (ids.isEmpty) return const SizedBox.shrink();
    final badges = [
      for (final id in ids)
        TalismanBadge(id: id, size: size, trigger: triggers[id]),
      // Avisa que se puede tocar para leer qué hace cada uno.
      SizedBox(
        height: size,
        child: Icon(
          Icons.info_outline_rounded,
          size: size * 0.6,
          color: Palette.textDim,
        ),
      ),
    ];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Haptics.tap();
        showTalismansSheet(context, ids);
      },
      child: wrap
          ? Wrap(spacing: 4, runSpacing: 4, children: badges)
          : Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, b) in badges.indexed) ...[
                      if (i > 0) const SizedBox(width: 4),
                      b,
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

/// Lista de talismanes con su nombre y su efecto.
void showTalismansSheet(BuildContext context, List<String> ids) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Palette.surface,
    showDragHandle: true,
    builder: (_) => _TalismansSheet(ids: ids),
  );
}

class _TalismansSheet extends ConsumerWidget {
  const _TalismansSheet({required this.ids});

  final List<String> ids;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.talismansTitle,
              style: const TextStyle(fontSize: 20, fontFamily: Fonts.display, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              ids.isEmpty ? t.talismansNone : t.talismansHint,
              style: const TextStyle(color: Palette.textDim),
            ),
            const SizedBox(height: 12),
            for (final id in ids) ...[
              TalismanTile(id: id),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

/// Talismán con nombre, rareza y efecto (lista y pantalla de elección).
class TalismanTile extends ConsumerWidget {
  const TalismanTile({super.key, required this.id, this.badgeSize = 44});

  final String id;
  final double badgeSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = ref.watch(textProvider);
    final def = ref.watch(dataProvider).talisman(id);
    return Row(
      children: [
        TalismanBadge(id: id, size: badgeSize),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      text.talisman(id),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (def.tier != TalismanTier.common) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: talismanColor(def).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        def.vow
                            ? t.talismanVow
                            : def.blessing
                            ? t.talismanBlessing
                            : def.boss
                            ? t.talismanBoss
                            : t.talismanRare,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: talismanColor(def),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                t.talismanEffect(def.effect, text, costs: false),
                style: const TextStyle(fontSize: 13, color: Palette.textDim),
              ),
              // Lo que cobra, aparte y en laca: se lee de un vistazo.
              if (t.talismanCost(def.effect) case final cost
                  when cost.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1, right: 4),
                        child: Icon(
                          Icons.change_history_rounded,
                          size: 13,
                          color: Palette.lacquer,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          cost,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Palette.lacquer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
