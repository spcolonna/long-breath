"""Las melodías del juego, escritas a mano.

Notación: compases separados por `|`; cada nota es `<grado><duración>`.
  grado: escalón de la pentatónica (0 = tónica, 5 = una octava arriba, `-` = silencio)
  duración: s ¼ · e ½ · q 1 · d 1½ · h 2 · t 3 · w 4 (en pulsos)
Cada compás suma 4 pulsos y cada tema tiene 8 compases (lo controla `parse`).
"""

DUR = dict(s=.25, e=.5, q=1, d=1.5, h=2, t=3, w=4)


def parse(text):
    """→ [(pulso, grado|None, duración)]"""
    out, bars = [], text.split('|')
    assert len(bars) == 8, (len(bars), text)
    for i, bar in enumerate(bars):
        at = 0.0
        for tok in bar.split():
            d = DUR[tok[-1]]
            out.append((i * 4 + at, None if tok[:-1] == '-' else int(tok[:-1]), d))
            at += d
        assert at == 4, (i + 1, bar)
    return out


THEMES = {
    # El tema del juego: sube y baja como una respiración.
    'aliento': '3d 4e 5h | 7d 6e 5q 4q | 3q 4e 5e 3q 2q | 1t -q | 2d 3e 4h | 5q 4e 3e 4q 6q | 5q 4e 3e 2q 1q | 0t -q',
    'aliento_b': '7d 8e 9q 8q | 7q 6e 5e 7h | 8d 7e 6q 5q | 6t -q | 7q 8q 10h | 9q 8e 7e 8q 6q | 5q 6e 7e 6q 4q | 5t -q',
    # Bosque: juguetón, de paso liviano.
    'bosque': '5q 5e 6e 7q 5q | 8e 7e 6e 5e 6h | 5q 3e 4e 5q 7q | 6t -q | 7q 7e 8e 10q 8q | 7e 8e 7e 5e 6q 4q | 5e 6e 5e 4e 3q 4q | 5t -q',
    'bosque_b': '8q 10e 8e 7h | 8e 7e 5e 7e 6h | 5q 6e 7e 8q 7e 5e | 6t -q | 10d 8e 7q 8q | 9e 8e 7e 6e 7h | 5q 7e 6e 4q 6q | 5t -q',
    # Monasterio: ancho y ceremonioso.
    'monasterio': '3h 5q 4q | 3t -q | 2q 3q 5h | 4t -q | 5d 6e 5q 4q | 3q 2q 3h | 1q 2q 4q 2q | 3t -q',
    'monasterio_b': '5h 7h | 6q 5q 3h | 4q 5q 7q 6q | 5t -q | 8h 7q 5q | 6q 7q 5h | 4q 5e 4e 2q 4q | 3t -q',
    # Cumbre: saltos abiertos, aire.
    'cumbre': '5h 8h | 7d 8e 10h | 9q 8q 7q 5q | 7t -q | 8h 10h | 12d 10e 8h | 7q 8e 7e 5q 4q | 5t -q',
    'cumbre_b': '10h 8q 7q | 8t 5q | 7h 9q 8q | 7t -q | 10h 12h | 11q 10q 8h | 7q 8q 6q 4q | 5t -q',
    # Peleas: frase con motor de semicorcheas y respuesta cantada.
    'pelea1': '5e 5s 6s 7e 5e 8e 7e 6e 5e | 7e 7s 8s 7e 5e 6q -q | 5e 5s 6s 7e 5e 8e 10e 8e 7e | 8t -q | 10e 10s 9s 8e 7e 8e 7e 5e 4e | 6e 6s 7s 6e 4e 5q -e 5e | 7e 6e 5e 4e 3e 4e 5e 6e | 5t -q',
    'pelea1_b': '8h 7q 8q | 10t 8q | 7h 5q 7q | 6t -q | 8h 10q 11q | 12t 10q | 8q 7q 6q 4q | 5t -q',
    'pelea2': '3q 3e 5e 4q 3q | 2e 3e 5e 3e 2h | 3q 3e 5e 7q 6q | 5t -q | 7q 7e 8e 7q 5q | 4e 5e 7e 5e 4h | 3q 5e 4e 3e 2e 1e 2e | 3t -q',
    'pelea2_b': '5h 7q 6q | 5q 4q 3h | 4h 6q 7q | 5t -q | 7h 8q 10q | 8q 7q 5h | 6q 5q 4q 2q | 3t -q',
    'pelea3': '8q 10q 8e 7e 5q | 7e 8e 7e 5e 4h | 5q 7q 8e 10e 12q | 10t -q | 12q 10e 12e 10q 8q | 7e 8e 10e 8e 7h | 8e 7e 5e 4e 5e 7e 8e 7e | 8t -q',
    'pelea3_b': '10h 12h | 13q 12q 10h | 8d 10e 12q 10q | 11t -q | 12h 10q 8q | 10t 7q | 8q 7q 5q 7q | 8t -q',
    'elite': '4e 4s 4s 5e 7e 6e 5e 4q | 4e 4s 4s 7e 8e 9q -q | 9e 8e 7e 5e 7e 5e 4e 2e | 4t -q | 9e 9s 9s 10e 12e 11e 10e 9q | 7e 8e 9e 7e 5h | 4e 5e 7e 8e 7e 5e 4e 2e | 4t -q',
    'elite_b': '9h 10q 12q | 11q 10q 9h | 8h 7q 5q | 7t -q | 9h 12h | 14t 12q | 10q 9q 8q 7q | 9t -q',
    'jefe': '4q 4e 5e 7q 9q | 8e 7e 5e 7e 4h | 2e 4e 5e 4e 7q 5q | 4t -q | 9q 9e 10e 12q 10q | 9e 8e 7e 8e 5h | 7e 8e 9e 7e 5e 4e 2e 5e | 4t -q',
    'jefe_b': '9h 7q 8q | 9t 12q | 11q 10q 9q 7q | 8t -q | 9d 10e 12h | 14d 12e 10h | 9q 10e 9e 7q 5q | 4t -q',
}

# Acordes: (bajo en semitonos desde la tónica, voces de arriba, siempre pentatónicas).
CHORDS = {
    'I': (0, (0, 4, 7, 12)),
    'vi': (-3, (0, 4, 9, 12)),
    'IV': (-7, (0, 7, 9, 12)),
    'V': (-5, (2, 7, 9, 14)),
    'ii': (2, (2, 7, 9, 14)),
    'iii': (4, (4, 7, 9, 16)),
}

CLARA = 'I vi IV V IV I V I'.split()
CANTO = 'I vi IV V vi IV V I'.split()
MOTOR = 'I I IV V vi IV V I'.split()
YU = 'vi vi IV V vi IV V vi'.split()  # modo 羽: firme, no oscuro
YU_CANTO = 'vi IV I V vi I V vi'.split()


def S(theme, chords, lead, energy, *layers, octave=0):
    """Una sección de 8 compases."""
    return dict(theme=theme, chords=chords, lead=lead, energy=energy,
                layers=set(layers), octave=octave)


# energy: 0 sin tambores · 1 marcha suave · 2 pelea · 3 pelea a pleno
SCORES = {
    'music_menu': dict(bpm=72, key=62, swing=.012, sections=[
        S('aliento', CLARA, 'guzheng', 0, 'sheng'),
        S('aliento_b', CANTO, 'xiao', 0, 'arp', 'sheng', 'bass'),
        S('aliento', CLARA, 'erhu', 0, 'arp', 'sheng', 'bass', 'bells', 'contra'),
    ]),
    'music_map': dict(bpm=96, key=62, swing=.012, sections=[
        S('bosque', CLARA, 'guzheng', 0, 'arp', 'bass', 'wood'),
        S('bosque', CLARA, 'dizi', 1, 'arp', 'bass', 'wood', 'sheng'),
        S('bosque_b', CANTO, 'dizi', 1, 'arp', 'bass', 'wood', 'sheng', 'contra'),
        S('aliento', CLARA, 'xiao', 0, 'arp', 'bass', 'sheng', 'bells', octave=0),
    ]),
    'music_map_2': dict(bpm=80, key=60, swing=.012, sections=[
        S('monasterio', CLARA, 'xiao', 0, 'sheng', 'bells', 'wood'),
        S('monasterio_b', CANTO, 'erhu', 0, 'sheng', 'arp', 'bass', 'wood'),
        S('monasterio', CLARA, 'guzheng', 1, 'sheng', 'arp', 'bass', 'bells', 'contra', octave=1),
    ]),
    'music_map_3': dict(bpm=88, key=57, swing=.012, sections=[
        S('cumbre', CANTO, 'dizi', 0, 'arp', 'sheng'),
        S('cumbre_b', YU_CANTO, 'erhu', 0, 'arp', 'sheng', 'bass', 'bells'),
        S('cumbre', CANTO, 'dizi', 1, 'arp', 'sheng', 'bass', 'bells', 'contra'),
    ]),
    'music_training': dict(bpm=100, key=64, swing=.01, sections=[
        S('aliento', CLARA, 'guzheng', 0, 'arp', 'wood', octave=1),
        S('bosque', CLARA, 'pipa', 1, 'arp', 'bass', 'wood'),
        S('aliento_b', CANTO, 'dizi', 1, 'arp', 'bass', 'wood', 'sheng'),
    ]),
    'music_combat': dict(bpm=120, key=62, flow=True, sections=[
        S('pelea1', MOTOR, 'pipa', 1, 'bass', 'wood'),
        S('pelea1', MOTOR, 'pipa', 2, 'bass', 'wood', 'arp', 'octava'),
        S('pelea1_b', CANTO, 'dizi', 2, 'bass', 'wood', 'arp', 'sheng'),
        S('aliento_b', YU_CANTO, 'erhu', 1, 'bass', 'arp', 'sheng'),
        S('pelea1', MOTOR, 'dizi', 3, 'bass', 'wood', 'arp', 'octava', 'sheng'),
    ]),
    'music_combat_2': dict(bpm=112, key=60, flow=True, sections=[
        S('pelea2', MOTOR, 'guzheng', 1, 'bass', 'wood', 'bells', octave=1),
        S('pelea2', MOTOR, 'pipa', 2, 'bass', 'wood', 'arp', 'octava', octave=1),
        S('pelea2_b', CANTO, 'erhu', 2, 'bass', 'arp', 'sheng', 'bells'),
        S('pelea2', MOTOR, 'erhu', 3, 'bass', 'wood', 'arp', 'sheng', octave=1),
    ]),
    'music_combat_3': dict(bpm=128, key=57, flow=True, sections=[
        S('pelea3', MOTOR, 'pipa', 1, 'bass', 'wood', 'arp'),
        S('pelea3', MOTOR, 'dizi', 2, 'bass', 'wood', 'arp'),
        S('pelea3_b', YU_CANTO, 'erhu', 2, 'bass', 'arp', 'sheng'),
        S('cumbre', CANTO, 'dizi', 1, 'arp', 'sheng', 'bells'),
        S('pelea3', MOTOR, 'erhu', 3, 'bass', 'wood', 'arp', 'sheng', 'octava'),
    ]),
    'music_elite': dict(bpm=132, key=60, flow=True, sections=[
        S('elite', YU, 'pipa', 2, 'bass', 'wood'),
        S('elite', YU, 'pipa', 2, 'bass', 'wood', 'arp', 'octava'),
        S('elite_b', YU_CANTO, 'dizi', 2, 'bass', 'arp', 'sheng'),
        S('elite', YU, 'guzheng', 1, 'bass', 'wood', 'sheng', octave=1),
        S('elite_b', YU_CANTO, 'erhu', 3, 'bass', 'wood', 'arp', 'sheng'),
    ]),
    'music_boss': dict(bpm=138, key=59, flow=True, sections=[
        S('jefe', YU, 'pipa', 2, 'bass', 'sheng'),
        S('jefe', YU, 'erhu', 3, 'bass', 'wood', 'arp', 'octava'),
        S('jefe_b', YU_CANTO, 'dizi', 3, 'bass', 'arp', 'sheng'),
        S('aliento', YU_CANTO, 'guzheng', 1, 'bass', 'arp', 'sheng', 'bells', octave=1),
        S('jefe_b', YU_CANTO, 'erhu', 3, 'bass', 'wood', 'arp', 'sheng', 'octava'),
    ]),
}
