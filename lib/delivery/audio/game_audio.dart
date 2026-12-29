/// Efectos de sonido. El id es el nombre del archivo en `assets/audio/sfx/`
/// (sin extensión); con variantes se buscan `<id>_1`, `<id>_2`, ...
/// Ver `docs/arte/sonido.md`.
enum Sfx {
  cardDeal('card_deal', variants: 3, volume: 0.5),
  cardSelect('card_select', volume: 0.5),
  cardDeny('card_deny', volume: 0.6),
  cardPlay('card_play', volume: 0.6),
  hitLight('hit_light', variants: 3),
  hitHeavy('hit_heavy', variants: 2),
  block('block'),
  playerHurt('player_hurt', variants: 2),
  deflect('deflect'),
  guardUp('guard_up', volume: 0.8),
  enemyWindup('enemy_windup', volume: 0.7),
  turnStart('turn_start', volume: 0.8),
  victoryStamp('victory_stamp'),
  defeatStamp('defeat_stamp'),
  fightStart('fight_start', volume: 0.8),
  enemyDrop('enemy_drop', volume: 0.7),
  broken('break'),
  enemyGuard('enemy_guard', volume: 0.8),
  enemyCharge('enemy_charge', volume: 0.8),
  enemySkip('enemy_skip', volume: 0.8),
  enemyDeath('enemy_death'),
  heroVictory('hero_victory', volume: 0.8),
  heroFall('hero_fall'),
  stanceChange('stance_change', volume: 0.7),
  formStep('form_step', variants: 5, volume: 0.8),
  formComplete('form_complete'),
  formBroken('form_broken', volume: 0.8),
  breathGain('breath_gain', volume: 0.7),
  breathSpend('breath_spend', volume: 0.6),
  phaseTwo('phase_two'),
  endRays('end_rays', volume: 0.6),
  uiButton('ui_button', volume: 0.5),
  screenTransition('screen_transition', volume: 0.4),
  mapNode('map_node', volume: 0.6),
  rewardFlip('reward_flip', variants: 3, volume: 0.6),
  rewardTake('reward_take', volume: 0.8),
  fountainHeal('fountain_heal'),
  shrineOath('shrine_oath'),
  legacySeal('legacy_seal', volume: 0.8),
  offering('offering', volume: 0.8),
  runResult('run_result'),
  tap('tap', volume: 0.3),
  scrollOpen('scroll_open', volume: 0.7),
  realmUp('realm_up'),
  achievement('achievement', volume: 0.9),
  heal('heal', volume: 0.7),
  talismanTrigger('talisman_trigger', volume: 0.6),
  weaponTrigger('weapon_trigger', volume: 0.7),
  bellToll('bell_toll', volume: 0.8),
  challengeMet('challenge_met', volume: 0.8),
  parry('parry'),
  enemyReact('enemy_react', volume: 0.7),
  enemyHeal('enemy_heal', volume: 0.6),
  enemyRage('enemy_rage', volume: 0.55),
  calm('calm', volume: 0.7),
  breathDrain('breath_drain', volume: 0.7),
  handFreeze('hand_freeze', volume: 0.7),
  chain('chain', volume: 0.8),
  circle('circle'),
  counter('counter', volume: 0.9),

  /// Remate del camino: la variante es el índice del estilo.
  technique('technique', variants: 3),
  flowMax('flow_max', volume: 0.9),
  scaleShed('scale_shed', volume: 0.8),
  scalesRegrow('scales_regrow', volume: 0.8),
  jadeStolen('jade_stolen', volume: 0.6),
  jadeSpend('jade_spend', volume: 0.7),
  thorns('thorns', volume: 0.8),
  playerBroken('player_broken'),
  trialFailed('trial_failed', volume: 0.6),
  guardBypass('guard_bypass', volume: 0.7),
  enemyFlee('enemy_flee', volume: 0.8),
  chestOpen('chest_open', volume: 0.9);

  const Sfx(this.id, {this.variants = 1, this.volume = 1});

  final String id;
  final int variants;

  /// Volumen relativo de la mezcla (golpes 100 %, cartas y UI 50 %).
  final double volume;
}

/// Música y jingles. El id es el nombre del archivo en `assets/audio/music/`.
enum Music {
  menu('music_menu'),
  training('music_training'),
  map('music_map'),
  map2('music_map_2'),
  map3('music_map_3'),
  combat('music_combat'),
  combat2('music_combat_2'),
  combat3('music_combat_3'),
  elite('music_elite'),
  elite2('music_elite_2'),
  elite3('music_elite_3'),
  boss('music_boss'),
  boss2('music_boss_2'),
  boss3('music_boss_3'),
  victory('jingle_victory', loop: false),
  defeat('jingle_defeat', loop: false),
  runWon('jingle_run_won', loop: false);

  const Music(this.id, {this.loop = true});

  final String id;
  final bool loop;

  /// La del mapa de cada etapa: bosque, monasterio y cumbre.
  static Music mapOf(int stage) => switch (stage) {
    0 => map,
    1 => map2,
    _ => map3,
  };

  /// La de las peleas comunes de cada etapa.
  static Music combatOf(int stage) => switch (stage) {
    0 => combat,
    1 => combat2,
    _ => combat3,
  };

  /// La de las élites de cada etapa.
  static Music eliteOf(int stage) => switch (stage) {
    0 => elite,
    1 => elite2,
    _ => elite3,
  };

  /// La del jefe de cada etapa.
  static Music bossOf(int stage) => switch (stage) {
    0 => boss,
    1 => boss2,
    _ => boss3,
  };
}

/// Lo que se oye detrás de la música en cada etapa. El id es el nombre del
/// archivo en `assets/audio/music/`.
enum Ambience {
  forest('amb_forest'),
  temple('amb_temple'),
  summit('amb_summit');

  const Ambience(this.id);

  final String id;

  static Ambience of(int stage) => switch (stage) {
    0 => forest,
    1 => temple,
    _ => summit,
  };
}

/// Lo que se regula por separado en Opciones.
enum AudioBus { music, ambience, sfx }

/// Audio del juego. Los archivos que falten se ignoran en silencio, así el
/// juego funciona igual mientras el arte sonoro se va sumando.
abstract class GameAudio {
  /// Volumen elegido, de 0 (apagado) a 1.
  double volumeOf(AudioBus bus);

  /// Dispara un efecto. Con variantes elige una al azar y le varía el tono.
  /// [variant] fuerza una (0-based), p. ej. la nota de cada paso de forma.
  void play(Sfx sfx, {int? variant});

  /// Voz propia de cada enemigo: `enemy_<id>` en `assets/audio/sfx/`.
  void voice(String enemyId);

  /// Cambia la música de fondo con fundido. La misma pista no se reinicia.
  void music(Music track);

  /// Cuánto suena la capa extra de la pista (`<id>_flow`), de 0 a 1: suma
  /// tambores y contracanto sin cortar la música. Sigue al Flujo.
  void intensity(double level);

  /// Toca un jingle sin loop y baja la música de fondo mientras suena.
  void jingle(Music track);

  void stopMusic();

  /// Fondo de la etapa, con fundido; null lo apaga. [soft] lo baja para que en
  /// la pelea no tape los golpes. El mismo ambiente no se reinicia.
  void ambience(Ambience? ambience, {bool soft = false});

  /// Se aplica al instante y se recuerda.
  Future<void> setVolume(AudioBus bus, double volume);
}

/// Sin audio: tests y arranque, hasta que el motor real está listo.
class SilentAudio implements GameAudio {
  final _volumes = {for (final b in AudioBus.values) b: 1.0};
  @override
  double volumeOf(AudioBus bus) => _volumes[bus]!;
  @override
  void play(Sfx sfx, {int? variant}) {}
  @override
  void voice(String enemyId) {}
  @override
  void music(Music track) {}
  @override
  void intensity(double level) {}
  @override
  void jingle(Music track) {}
  @override
  void stopMusic() {}
  @override
  void ambience(Ambience? ambience, {bool soft = false}) {}
  @override
  Future<void> setVolume(AudioBus bus, double volume) async =>
      _volumes[bus] = volume;
}
