import 'dart:async';
import 'dart:math' as math;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../delivery/audio/game_audio.dart';

/// Audio real con SoLoud (baja latencia, varias voces a la vez, loops sin corte).
///
/// Busca cada id en `assets/audio/` con cualquiera de las extensiones
/// soportadas; lo que no está en el bundle simplemente no suena.
class SoloudAudio implements GameAudio {
  SoloudAudio._(this._prefs, this._sfxPaths, this._musicPaths)
      : _volumes = savedVolumes(_prefs);

  static String _volumeKey(AudioBus b) => 'long_breath.volume.${b.name}';

  /// Los volúmenes guardados. Antes solo se podía prender o apagar: lo que
  /// estaba apagado arranca en 0.
  static Map<AudioBus, double> savedVolumes(SharedPreferences prefs) => {
        for (final b in AudioBus.values)
          b: prefs.getDouble(_volumeKey(b)) ??
              ((prefs.getBool(b == AudioBus.sfx
                          ? 'long_breath.sfxOn'
                          : 'long_breath.musicOn') ??
                      true)
                  ? 1.0
                  : 0.0),
      };

  static const _exts = ['.wav', '.ogg', '.mp3', '.flac'];
  static const _musicVolume = 0.35;
  static const _duckedVolume = 0.12;
  static const _ambienceVolume = 0.5;
  static const _softAmbience = 0.22;
  static const _fade = Duration(milliseconds: 600);

  /// Golpes que hacen lugar en la música.
  static const _heavy = {
    Sfx.hitHeavy,
    Sfx.broken,
    Sfx.enemyDeath,
    Sfx.phaseTwo,
    Sfx.bellToll,
    Sfx.parry,
    Sfx.technique,
    Sfx.playerBroken,
  };

  /// Un solo archivo pero suenan seguido: cambian apenas de tono.
  static const _repeated = {
    Sfx.block,
    Sfx.deflect,
    Sfx.cardPlay,
    Sfx.cardSelect,
    Sfx.guardUp,
    Sfx.enemyWindup,
    Sfx.enemyGuard,
    Sfx.stanceChange,
    Sfx.tap,
    Sfx.uiButton,
    Sfx.chain,
    Sfx.counter,
    Sfx.enemyReact,
    Sfx.thorns,
  };

  final SharedPreferences _prefs;
  final Map<String, String> _sfxPaths;
  final Map<String, String> _musicPaths;
  final _sfx = <String, AudioSource>{};
  final _rnd = math.Random();
  final _soloud = SoLoud.instance;

  Music? _track;
  List<AudioSource> _trackSources = [];
  SoundHandle? _trackHandle;
  SoundHandle? _flowHandle;
  double _level = 0;
  int _request = 0;
  Timer? _dipBack;
  // Escucha el paso al fondo; vive lo que la app.
  // ignore: unused_field
  AppLifecycleListener? _life;
  bool _asleep = false;
  SoundHandle? _jingleHandle;

  Ambience? _ambience;
  bool _ambienceSoft = false;
  AudioSource? _ambienceSource;
  SoundHandle? _ambienceHandle;
  int _ambienceRequest = 0;

  final Map<AudioBus, double> _volumes;

  @override
  double volumeOf(AudioBus bus) => _volumes[bus]!;

  /// El oído no es lineal: al cuadrado, la mitad de la barra suena a la mitad.
  double _gain(AudioBus bus) => _volumes[bus]! * _volumes[bus]!;

  /// Prepara la sesión de audio y precarga los efectos presentes.
  static Future<SoloudAudio> create() async {
    final prefs = await SharedPreferences.getInstance();
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    Map<String, String> index(String dir) => {
          for (final a in manifest.listAssets())
            if (a.startsWith(dir) && _exts.any(a.endsWith))
              a.substring(dir.length, a.lastIndexOf('.')): a,
        };
    final audio = SoloudAudio._(
        prefs, index('assets/audio/sfx/'), index('assets/audio/music/'));

    // Ambient: respeta el modo silencio y convive con la música del usuario.
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.ambient,
      avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
      androidAudioAttributes: AndroidAudioAttributes(
        contentType: AndroidAudioContentType.sonification,
        usage: AndroidAudioUsage.game,
      ),
      androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
      androidWillPauseWhenDucked: false,
    ));
    await session.setActive(true);
    await audio._soloud.init(bufferSize: 512);
    for (final e in audio._sfxPaths.entries) {
      audio._sfx[e.key] = await audio._soloud.loadAsset(e.value);
    }
    // En el fondo la música se detiene y al volver sigue donde estaba.
    audio._life = AppLifecycleListener(
      onHide: () => audio._sleep(true),
      onShow: () => audio._sleep(false),
    );
    debugPrint('audio: ${audio._sfx.length} efectos y '
        '${audio._musicPaths.length} pistas encontradas');
    return audio;
  }

  @override
  void play(Sfx sfx, {int? variant}) {
    final gain = _gain(AudioBus.sfx);
    if (gain == 0) return;
    final n = sfx.variants;
    final name = n == 1 ? sfx.id : '${sfx.id}_${(variant ?? _rnd.nextInt(n)) % n + 1}';
    // Si faltan variantes, cae al archivo sin número.
    final source = _sfx[name] ?? _sfx[sfx.id];
    if (source == null) return;
    _guard(() {
      final h = _soloud.play(source, volume: sfx.volume * gain);
      // Los que se repiten mucho varían un poco el tono para no sonar a máquina.
      // Las notas (forma y cadena) y los de una sola vez van afinados.
      final spread = variant != null
          ? 0.0
          : n > 1
          ? 0.12
          : _repeated.contains(sfx)
          ? 0.07
          : 0.0;
      if (spread > 0) {
        _soloud.setRelativePlaySpeed(
            h, 1 + (_rnd.nextDouble() - 0.5) * spread);
      }
    });
    if (_heavy.contains(sfx)) _dip();
  }

  @override
  void voice(String enemyId) {
    final source = _sfx['enemy_$enemyId'];
    final gain = _gain(AudioBus.sfx);
    if (gain == 0 || source == null) return;
    _guard(() {
      final h = _soloud.play(source, volume: 0.7 * gain);
      _soloud.setRelativePlaySpeed(h, 0.96 + _rnd.nextDouble() * 0.08);
    });
  }

  @override
  void music(Music track) {
    if (_track == track) return;
    _track = track;
    _level = 0;
    if (_gain(AudioBus.music) > 0) _startTrack();
  }

  @override
  void intensity(double level) {
    level = level.clamp(0.0, 1.0);
    if (level == _level) return;
    // Entra rápido, se va de a poco.
    final up = level > _level;
    _level = level;
    final h = _flowHandle;
    if (h == null) return;
    _guard(() => _soloud.fadeVolume(
        h, _flowVolume, Duration(milliseconds: up ? 700 : 1800)));
  }

  double get _baseVolume =>
      (_jingleHandle == null ? _musicVolume : _duckedVolume) *
      _gain(AudioBus.music);
  double get _flowVolume => _baseVolume * _level;

  /// Lleva las dos capas a su volumen.
  void _settle(Duration time) => _guard(() {
        final base = _trackHandle, flow = _flowHandle;
        if (base != null) _soloud.fadeVolume(base, _baseVolume, time);
        if (flow != null) _soloud.fadeVolume(flow, _flowVolume, time);
      });

  /// La música se hace a un lado un instante para que el golpe pese.
  void _dip() {
    if (_jingleHandle != null || _trackHandle == null) return;
    _guard(() {
      const down = Duration(milliseconds: 40);
      _soloud.fadeVolume(_trackHandle!, _baseVolume * 0.5, down);
      if (_flowHandle case final h?) {
        _soloud.fadeVolume(h, _flowVolume * 0.5, down);
      }
    });
    _dipBack?.cancel();
    _dipBack = Timer(const Duration(milliseconds: 160),
        () => _settle(const Duration(milliseconds: 420)));
  }

  Future<void> _startTrack() async {
    // Si llega otro pedido mientras se carga este, este se descarta.
    final request = ++_request;
    final track = _track;
    _dipBack?.cancel();
    final handles = [?_trackHandle, ?_flowHandle];
    final sources = _trackSources;
    _trackHandle = null;
    _flowHandle = null;
    _trackSources = [];
    for (final h in handles) {
      _guard(() {
        _soloud.fadeVolume(h, 0, _fade);
        _soloud.scheduleStop(h, _fade);
      });
    }
    if (sources.isNotEmpty) {
      Future.delayed(_fade + const Duration(milliseconds: 100), () {
        for (final s in sources) {
          _guard(() => _soloud.disposeSource(s));
        }
      });
    }
    final path = track == null ? null : _musicPaths[track.id];
    if (path == null) return;
    final loaded = <AudioSource>[];
    try {
      // Las pistas largas se decodifican de a poco para no ocupar memoria.
      loaded.add(await _soloud.loadAsset(path, mode: LoadMode.disk));
      if (_musicPaths['${track!.id}_flow'] case final layer?) {
        loaded.add(await _soloud.loadAsset(layer, mode: LoadMode.disk));
      }
      if (request != _request || _gain(AudioBus.music) == 0) {
        for (final s in loaded) {
          await _soloud.disposeSource(s);
        }
        return;
      }
      _trackSources = loaded;
      // Las dos capas arrancan en pausa y se sueltan juntas (un grupo): así
      // quedan clavadas a la misma muestra.
      final voices = [
        for (final s in loaded)
          _soloud.play(s, volume: 0, looping: true, paused: true),
      ];
      for (final h in voices) {
        _soloud.setProtectVoice(h, true);
        // En volumen 0 sigue corriendo: si no, la capa se atrasaría.
        _soloud.setInaudibleBehavior(h, true, false);
      }
      _trackHandle = voices.first;
      _flowHandle = voices.length > 1 ? voices[1] : null;
      final group = _soloud.createVoiceGroup();
      _soloud.addVoicesToGroup(group, voices);
      _soloud.setPause(group, false);
      _soloud.destroyVoiceGroup(group);
      _settle(_fade);
    } catch (e) {
      debugPrint('audio: $e');
    }
  }

  @override
  void jingle(Music track) {
    final path = _musicPaths[track.id];
    final gain = _gain(AudioBus.music);
    if (gain == 0 || path == null) return;
    () async {
      try {
        final source = await _soloud.loadAsset(path, mode: LoadMode.disk);
        final h = _soloud.play(source, volume: 0.8 * gain);
        _jingleHandle = h;
        _dipBack?.cancel();
        _settle(const Duration(milliseconds: 300));
        final len = _soloud.getLength(source);
        await Future.delayed(len + const Duration(milliseconds: 200));
        if (_jingleHandle == h) {
          _jingleHandle = null;
          _settle(const Duration(seconds: 2));
        }
        await _soloud.disposeSource(source);
      } catch (e) {
        debugPrint('audio: $e');
      }
    }();
  }

  @override
  void stopMusic() {
    _track = null;
    _startTrack();
  }

  double get _ambienceLevel =>
      (_ambienceSoft ? _softAmbience : _ambienceVolume) *
      _gain(AudioBus.ambience);

  @override
  void ambience(Ambience? ambience, {bool soft = false}) {
    if (_ambience == ambience && _ambienceSoft == soft) return;
    final same = _ambience == ambience;
    _ambience = ambience;
    _ambienceSoft = soft;
    if (!same) {
      _startAmbience();
    } else if (_ambienceHandle case final h?) {
      _guard(() => _soloud.fadeVolume(
          h, _ambienceLevel, const Duration(milliseconds: 1200)));
    }
  }

  Future<void> _startAmbience() async {
    final request = ++_ambienceRequest;
    const fade = Duration(milliseconds: 1500);
    final old = _ambienceHandle, oldSource = _ambienceSource;
    _ambienceHandle = null;
    _ambienceSource = null;
    if (old != null && oldSource != null) {
      _guard(() {
        _soloud.fadeVolume(old, 0, fade);
        _soloud.scheduleStop(old, fade);
      });
      Future.delayed(fade + const Duration(milliseconds: 100),
          () => _guard(() => _soloud.disposeSource(oldSource)));
    }
    final path = _musicPaths[_ambience?.id];
    if (path == null || _gain(AudioBus.ambience) == 0) return;
    try {
      final source = await _soloud.loadAsset(path, mode: LoadMode.disk);
      if (request != _ambienceRequest) {
        await _soloud.disposeSource(source);
        return;
      }
      final h = _soloud.play(source, volume: 0, looping: true, paused: _asleep);
      _soloud.setProtectVoice(h, true);
      _ambienceSource = source;
      _ambienceHandle = h;
      _soloud.fadeVolume(h, _ambienceLevel, fade);
    } catch (e) {
      debugPrint('audio: $e');
    }
  }

  @override
  Future<void> setVolume(AudioBus bus, double volume) async {
    final was = _volumes[bus]!;
    _volumes[bus] = volume.clamp(0.0, 1.0);
    const quick = Duration(milliseconds: 120);
    // En 0 se detiene del todo (no gasta batería) y al subir vuelve a arrancar.
    final flips = (was == 0) != (volume <= 0);
    switch (bus) {
      case AudioBus.music when flips:
        if (volume > 0) {
          _startTrack();
        } else {
          final track = _track;
          _track = null;
          _startTrack();
          _track = track;
        }
      case AudioBus.music:
        _settle(quick);
      case AudioBus.ambience when flips:
        _startAmbience();
      case AudioBus.ambience:
        if (_ambienceHandle case final h?) {
          _guard(() => _soloud.fadeVolume(h, _ambienceLevel, quick));
        }
      case AudioBus.sfx:
        break;
    }
    await _prefs.setDouble(_volumeKey(bus), _volumes[bus]!);
  }

  void _sleep(bool on) {
    if (_asleep == on) return;
    _asleep = on;
    for (final h in [
      ?_trackHandle,
      ?_flowHandle,
      ?_jingleHandle,
      ?_ambienceHandle,
    ]) {
      _guard(() => _soloud.setPause(h, on));
    }
  }

  void _guard(void Function() f) {
    try {
      f();
    } catch (e) {
      debugPrint('audio: $e');
    }
  }
}
