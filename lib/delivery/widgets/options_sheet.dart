import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../audio/game_audio.dart';
import '../feel.dart';
import '../providers.dart';
import '../theme.dart';
import 'press.dart';

/// Botón de Opciones (engranaje) para el inicio y la escuela.
class OptionsButton extends StatelessWidget {
  const OptionsButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).options,
    visualDensity: VisualDensity.compact,
    color: Palette.text,
    icon: const Icon(Icons.tune_rounded, size: 24),
    onPressed: () => showOptions(context),
  );
}

/// Abre Opciones: desde el inicio, la escuela, el mapa y la pausa del combate.
Future<void> showOptions(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Palette.bg,
  isScrollControlled: true,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (_) => const _OptionsSheet(),
);

/// Volúmenes, movimiento y vibración. Todo se recuerda entre sesiones y
/// vale para las tres partidas.
class _OptionsSheet extends ConsumerStatefulWidget {
  const _OptionsSheet();

  @override
  ConsumerState<_OptionsSheet> createState() => _OptionsSheetState();
}

class _OptionsSheetState extends ConsumerState<_OptionsSheet> {
  void _tick() {
    Haptics.selectionClick();
    ref.read(audioProvider).play(Sfx.uiButton);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final audio = ref.watch(audioProvider);
    final feel = ref.watch(feelProvider);
    final notifier = ref.read(feelProvider.notifier);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Palette.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              t.options,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontFamily: Fonts.display,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            for (final (bus, icon, off, label) in [
              (
                AudioBus.music,
                Icons.music_note_rounded,
                Icons.music_off_rounded,
                t.music,
              ),
              (
                AudioBus.ambience,
                Icons.forest_rounded,
                Icons.forest_outlined,
                t.ambience,
              ),
              (
                AudioBus.sfx,
                Icons.volume_up_rounded,
                Icons.volume_off_rounded,
                t.soundEffects,
              ),
            ])
              _Volume(
                icon: icon,
                offIcon: off,
                label: label,
                value: audio.volumeOf(bus),
                onChanged: (v) {
                  audio.setVolume(bus, v);
                  _tick();
                  setState(() {});
                },
              ),
            _Switch(
              icon: Icons.vibration_rounded,
              label: t.vibration,
              on: feel.haptics,
              onChanged: (v) {
                notifier.set(feel.copyWith(haptics: v));
                _tick();
              },
            ),
            const SizedBox(height: 14),
            Text(
              t.motionTitle,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final m in MotionPref.values) ...[
                  if (m != MotionPref.values.first) const SizedBox(width: 8),
                  Expanded(
                    child: _Segment(
                      label: switch (m) {
                        MotionPref.system => t.motionSystem,
                        MotionPref.full => t.motionFull,
                        MotionPref.reduced => t.motionReduced,
                      },
                      selected: feel.motion == m,
                      onTap: () {
                        notifier.set(feel.copyWith(motion: m));
                        _tick();
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              t.motionHint,
              style: const TextStyle(fontSize: 12.5, color: Palette.textDim),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una barra de volumen. Tocar el ícono silencia y vuelve a donde estaba.
class _Volume extends StatefulWidget {
  const _Volume({
    required this.icon,
    required this.offIcon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon, offIcon;
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<_Volume> createState() => _VolumeState();
}

class _VolumeState extends State<_Volume> {
  double _before = 1;

  @override
  Widget build(BuildContext context) {
    final v = widget.value;
    final on = v > 0;
    return Row(
      children: [
        Transform.translate(
          offset: const Offset(-12, 0),
          child: IconButton(
            tooltip: widget.label,
            icon: Icon(
              on ? widget.icon : widget.offIcon,
              color: on ? Palette.lacquer : Palette.textDim,
              size: 24,
            ),
            onPressed: () {
              if (on) _before = v;
              widget.onChanged(on ? 0 : _before);
            },
          ),
        ),
        // Alineada con las filas de abajo pese al área de toque del ícono.
        Transform.translate(
          offset: const Offset(-12, 0),
          child: SizedBox(
            width: 104,
            child: Text(
              widget.label,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(
              context,
            ).copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
            child: Slider(
              value: v,
              divisions: 10,
              activeColor: Palette.lacquer,
              inactiveColor: Palette.line,
              semanticFormatterCallback: (x) =>
                  '${widget.label} ${(x * 100).round()} %',
              onChanged: (x) {
                if (x != v) widget.onChanged(x);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.icon,
    required this.label,
    required this.on,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Icon(icon, color: on ? Palette.lacquer : Palette.textDim, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
          ),
        ),
        Switch(
          value: on,
          activeTrackColor: Palette.lacquer,
          onChanged: onChanged,
        ),
      ],
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Press(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? Palette.lacquer : Palette.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Palette.lacquer : Palette.line,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? Palette.onColor : Palette.text,
          ),
        ),
      ),
    ),
  );
}
