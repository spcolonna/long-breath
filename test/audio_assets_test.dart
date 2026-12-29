import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:long_breath/delivery/audio/game_audio.dart';
import 'package:long_breath/infrastructure/soloud_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Todo el sonido sale de `tool/make_audio.py`: cada efecto (con todas sus
/// variantes), cada pista y la voz de cada enemigo tiene su archivo.
void main() {
  test('cada Sfx tiene su archivo y sus variantes', () {
    for (final s in Sfx.values) {
      final names = s.variants == 1
          ? [s.id]
          : [for (var i = 1; i <= s.variants; i++) '${s.id}_$i'];
      for (final n in names) {
        expect(File('assets/audio/sfx/$n.wav').existsSync(), isTrue,
            reason: 'falta $n.wav');
      }
    }
  });

  test('cada pista de música y jingle existe', () {
    for (final m in Music.values) {
      expect(File('assets/audio/music/${m.id}.ogg').existsSync(), isTrue,
          reason: 'falta ${m.id}.ogg');
    }
  });

  test('cada etapa tiene música propia de mapa, pelea, élite y jefe', () {
    for (final of in [Music.mapOf, Music.combatOf, Music.eliteOf, Music.bossOf]) {
      expect({for (var s = 0; s < 3; s++) of(s)}, hasLength(3));
    }
  });

  test('cada etapa tiene su ambiente', () {
    expect({for (var s = 0; s < 3; s++) Ambience.of(s)}, hasLength(3));
    for (final a in Ambience.values) {
      expect(File('assets/audio/music/${a.id}.ogg').existsSync(), isTrue,
          reason: 'falta ${a.id}.ogg');
    }
  });

  test('quien tenía la música o los efectos apagados los conserva así', () async {
    Future<Map<AudioBus, double>> saved(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      return SoloudAudio.savedVolumes(await SharedPreferences.getInstance());
    }

    expect((await saved({})).values, everyElement(1));
    expect(await saved({'long_breath.musicOn': false}),
        {AudioBus.music: 0, AudioBus.ambience: 0, AudioBus.sfx: 1});
    expect(
        await saved({
          'long_breath.sfxOn': false,
          'long_breath.volume.sfx': 0.4,
        }),
        {AudioBus.music: 1, AudioBus.ambience: 1, AudioBus.sfx: 0.4});
  });

  test('la capa de Flujo dura lo mismo que su pista (si no, se desfasan)', () {
    // Última posición de muestra (granule) del OGG.
    int samples(String id) {
      final b = File('assets/audio/music/$id.ogg').readAsBytesSync();
      for (var i = b.length - 14; i >= 0; i--) {
        if (b[i] == 0x4F && b[i + 1] == 0x67 && b[i + 2] == 0x67 && b[i + 3] == 0x53) {
          return b.buffer.asByteData().getInt64(i + 6, Endian.little);
        }
      }
      return -1;
    }

    for (final m in [
      for (var s = 0; s < 3; s++) ...[
        Music.combatOf(s),
        Music.eliteOf(s),
        Music.bossOf(s),
      ],
    ]) {
      final n = samples(m.id);
      expect(n, greaterThan(44100 * 50), reason: m.id);
      expect(samples('${m.id}_flow'), n, reason: m.id);
    }
  });

  test('cada enemigo tiene voz', () {
    final data = jsonDecode(File('assets/data/enemies.json').readAsStringSync())
        as Map<String, dynamic>;
    for (final e in data['enemies'] as List) {
      final id = (e as Map)['id'];
      expect(File('assets/audio/sfx/enemy_$id.wav').existsSync(), isTrue,
          reason: 'falta la voz de $id');
    }
  });
}
