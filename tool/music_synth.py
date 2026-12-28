"""Instrumentos, arreglo y mezcla de la música (la partitura: music_score.py).

Todo se escribe sobre un búfer circular (lo que pasa del final cae al
principio, reverb y compresión incluidas), así el loop no tiene costura.
"""

import functools

import numpy as np
from scipy import signal

from music_score import CHORDS, SCORES, parse

SR = 44100
PENTA = (0, 2, 4, 7, 9)


def hz(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def deg(step, key):
    o, d = divmod(step, 5)
    return key + 12 * o + PENTA[d]


def _sos(x, kind, f, order=2):
    return signal.sosfilt(signal.butter(order, f, kind, fs=SR, output='sos'), x)


def _peak(x, f, gain_db, q):
    """Campana de ecualizador (biquad RBJ)."""
    a = 10 ** (gain_db / 40)
    w = 2 * np.pi * f / SR
    al = np.sin(w) / (2 * q)
    b = [1 + al * a, -2 * np.cos(w), 1 - al * a]
    d = [1 + al / a, -2 * np.cos(w), 1 - al / a]
    return signal.lfilter(np.array(b) / d[0], np.array(d) / d[0], x)


def _unit(x):
    return x / (np.max(np.abs(x)) + 1e-9)


# ------------------------------------------------------------------- cuerdas

@functools.lru_cache(maxsize=4000)
def string(midi, dur, vel, kind, ornament, take):
    """Cuerda pulsada (Karplus-Strong) con púa, caja y dedo.

    ornament: '' · 'up' (presiona la cuerda y sube a la nota) · 'vib' (yin).
    take cambia el ruido de la púa: la misma nota nunca suena calcada."""
    f = hz(midi)
    t60, damp, pos = {
        'guzheng': (3.2, .30, .13), 'pipa': (.95, .22, .09), 'bass': (2.4, .5, .2),
    }[kind]
    t60 *= np.clip((330 / f) ** .45, .35, 1.6)
    period = SR / f
    n = int(period - damp)
    frac = period - damp - n
    total = int((dur + .25) * SR)
    r = np.random.default_rng(int(midi * 97 + take * 13 + len(kind)))
    burst = r.uniform(-1, 1, n + 2)
    burst = _sos(np.concatenate([burst, np.zeros(64)]), 'lowpass', min(1800 + 9000 * vel, 16000), 1)
    exc = np.zeros(total)
    exc[:len(burst)] = burst[:total]
    d = max(1, int(period * pos))  # punto de la púa
    exc[d:] -= .8 * exc[:-d].copy()
    g = 10 ** (-3 * period / SR / t60)
    taps = g * np.convolve([1 - frac, frac], [1 - damp, damp])
    a = np.zeros(n + 3)
    a[0] = 1
    a[n:n + 3] -= taps
    y = signal.lfilter([1], a, exc)
    body = {
        'guzheng': ((210, 4, 1.2), (430, 3, 1.5), (2600, 3, 1)),
        'pipa': ((480, 5, 1.4), (1100, 4, 1.4), (3400, 4, 1.2)),
        'bass': ((120, 4, 1), (260, 3, 1.2)),
    }[kind]
    for fr, db, q in body:
        y = _peak(y, fr, db, q)
    y = _sos(y, 'highpass', 60)
    if ornament:
        t = np.arange(total) / SR
        if ornament == 'up':
            cents = -200 * (1 - np.clip((t - .03) / .09, 0, 1)) ** 2
        else:
            cents = 28 * np.sin(2 * np.pi * 5.2 * (t - .22)) * np.clip((t - .22) / .25, 0, 1)
        where = np.cumsum(2 ** (cents / 1200))
        y = np.interp(where, np.arange(total), y, right=0)
    rel = int(.22 * SR)
    y[-rel:] *= np.linspace(1, 0, rel) ** 2
    return _unit(y) * (.35 + .65 * vel)


# ----------------------------------------------------------- voces sostenidas

VOICES = {
    # armónicos, vibrato (Hz, cents), ataque, soplo/arco, portamento
    'dizi': dict(h=(1, .42, .22, .16, .1, .06, .03), vib=(5.6, 16), att=.035, noise=.05, port=.03,
                 eq=((1500, 3, 1), (4200, 4, 1.2))),
    'xiao': dict(h=(1, .2, .1, .03, .015), vib=(4.6, 18), att=.08, noise=.08, port=.05,
                 eq=((500, 2, 1),)),
    'erhu': dict(h=tuple(1 / k ** 1.05 for k in range(1, 17)), vib=(5.9, 24), att=.055, noise=.022, port=.075,
                 eq=((420, 4, 1.4), (900, 5, 1.6), (2300, -5, .9), (3400, 3, 1.6))),
}


def sing(notes, beat, key, kind, r):
    """Una frase entera de un solo aliento (o arco): la fase es continua, las
    notas se ligan con portamento y el vibrato entra tarde en las largas."""
    v = VOICES[kind]
    t0 = notes[0][0]
    total = (notes[-1][0] + notes[-1][2] - t0) * beat
    n = int((total + .25) * SR)
    t = np.arange(n) / SR
    pitch = np.zeros(n)
    amp = np.zeros(n)
    vib = np.zeros(n)
    for i, (at, st, d) in enumerate(notes):
        a = int((at - t0) * beat * SR)
        b = n if i == len(notes) - 1 else int((at + d - t0) * beat * SR)
        m = deg(st, key)
        pitch[a:b] = m
        tt = np.arange(b - a) / SR
        ln = d * beat
        peak = .78 + .22 * (at % 4 == 0) + .1 * min(ln, 1.2) + r.uniform(-.05, .05)
        swell = 1 + .16 * np.sin(np.pi * np.clip(tt / max(ln, .1), 0, 1)) * (ln > .4)
        dip = 1 - .4 * np.exp(-tt / .022)
        amp[a:b] = peak * swell * dip
        if ln > .45:
            vib[a:b] = np.clip((tt - .2) / .3, 0, 1)
        # mordente: roza la nota de arriba al empezar algunas largas
        if ln > .7 and kind != 'xiao' and r.random() < .55:
            g = slice(a + int(.0 * SR), min(b, a + int(.065 * SR)))
            pitch[g] = deg(st + 1, key)
    # portamento
    k = max(3, int(v['port'] * SR))
    win = np.hanning(k)
    win /= win.sum()
    pad = np.pad(pitch, (k, k), mode='edge')
    pitch = np.convolve(pad, win, 'same')[k:-k]
    rate, cents = v['vib']
    pitch = pitch + vib * cents / 100 * np.sin(2 * np.pi * rate * t + r.uniform(0, 6))
    drift = np.interp(t, np.arange(0, t[-1] + 1, .3), r.normal(0, .03, len(np.arange(0, t[-1] + 1, .3))))
    f = hz(pitch + drift)
    ph = 2 * np.pi * np.cumsum(f) / SR
    y = np.zeros(n)
    for j, h in enumerate(v['h'], 1):
        # cada armónico se apaga antes de llegar al límite: sin aliasing
        y += h * np.sin(j * ph + j * .7) * np.clip((17000 - j * f) / 3000, 0, 1)
    air = _sos(r.standard_normal(n), 'bandpass', [900, 7000]) * v['noise'] * 3
    y = y / 1.6 + air
    for fr, db, q in v['eq']:
        y = _peak(y, fr, db, q)
    env = np.ones(n)
    na, nr = int(v['att'] * SR), int(.2 * SR)
    env[:na] = np.linspace(0, 1, na) ** .8
    end = int(total * SR)
    env[end - int(.04 * SR):] = 0
    tail = np.linspace(1, 0, nr) ** 2
    s = end - int(.04 * SR)
    m = min(nr, n - s)
    env[s:s + m] = tail[:m]
    amp = signal.sosfiltfilt(signal.butter(1, 45, 'lowpass', fs=SR, output='sos'), amp)
    return _unit(y) * env * amp


def sheng(midis, dur, r):
    """Órgano de boca: el colchón cálido."""
    t = np.arange(int((dur + .5) * SR)) / SR
    out = np.zeros((len(t), 2))
    for i, m in enumerate(midis):
        for ch in range(2):
            f = hz(m + r.uniform(-.05, .05))
            ph = 2 * np.pi * f * t + r.uniform(0, 6)
            out[:, ch] += sum(h * np.sin(j * ph) for j, h in enumerate((1, .45, .3, .1, .06), 1)) / (1 + .25 * i)
    env = np.clip(t / .45, 0, 1) * np.clip((dur + .5 - t) / .6, 0, 1)
    env *= 1 + .08 * np.sin(2 * np.pi * .9 * t)
    out = np.stack([_sos(out[:, c], 'lowpass', 2600) for c in range(2)], 1)
    return out * env[:, None] / 4


# ---------------------------------------------------------------- percusión

@functools.lru_cache(maxsize=600)
def drum(kind, vel, take):
    r = np.random.default_rng(take * 31 + len(kind))
    if kind in ('dagu', 'tanggu', 'paigu'):
        f0, dec, dur = dict(dagu=(78, .30, 1.0), tanggu=(138, .16, .6), paigu=(215, .10, .4))[kind]
        t = np.arange(int(dur * SR)) / SR
        f = f0 * (1 + (.35 + .45 * vel) * np.exp(-t / .028))
        ph = 2 * np.pi * np.cumsum(f) / SR
        y = np.zeros(len(t))
        # modos de un parche circular
        for ratio, a, d in ((1, 1, 1), (1.59, .5, .55), (2.14, .32, .4), (2.65, .2, .3), (3.5, .1, .2)):
            y += a * np.sin(ratio * ph + ratio) * np.exp(-t / (dec * d))
        skin = _sos(r.standard_normal(len(t)), 'bandpass', [500, 5500]) * np.exp(-t / .012)
        stick = _sos(r.standard_normal(len(t)), 'highpass', 2500) * np.exp(-t / .003)
        y = np.tanh(1.3 * (y + skin * (.5 + 1.2 * vel) + stick * .5 * vel))
    elif kind in ('wood', 'wood2', 'muyu'):
        f0, dec = dict(wood=(1180, .018), wood2=(1620, .014), muyu=(520, .045))[kind]
        t = np.arange(int(.22 * SR)) / SR
        y = sum(a * np.sin(2 * np.pi * f0 * k * t) * np.exp(-t / (dec * d))
                for k, a, d in ((1, 1, 1), (2.42, .45, .6), (4.3, .2, .4)))
        y += _sos(r.standard_normal(len(t)), 'highpass', 2000) * np.exp(-t / .0015) * .5
    elif kind in ('bo', 'bo_cerrado'):
        dec = .55 if kind == 'bo' else .05
        t = np.arange(int(dec * 4 * SR)) / SR
        metal = sum(np.sin(2 * np.pi * f * t + r.uniform(0, 6)) * np.exp(-t / (dec * r.uniform(.5, 1.1)))
                    for f in np.geomspace(1900, 11500, 38) * r.uniform(.96, 1.04, 38)) / 9
        hiss = _sos(r.standard_normal(len(t)), 'highpass', 5000) * np.exp(-t / (dec * .6))
        y = metal + hiss * .5
    elif kind == 'luo':
        t = np.arange(int(2.2 * SR)) / SR
        bend = 1 + .05 * (1 - np.exp(-t / .18))
        ph = 2 * np.pi * np.cumsum(415 * bend) / SR
        y = sum(a * np.sin(k * ph + k) * np.exp(-t / d) for k, a, d in
                ((1, 1, .7), (1.48, .6, .5), (2.05, .5, .4), (2.74, .4, .28), (3.76, .3, .2), (5.1, .2, .12)))
        y += _sos(r.standard_normal(len(t)), 'bandpass', [800, 5000]) * np.exp(-t / .02) * .5
    else:
        raise KeyError(kind)
    k = int(.01 * SR)
    y[-k:] *= np.linspace(1, 0, k)
    return _unit(y) * vel


@functools.lru_cache(maxsize=200)
def chime(midi):
    """Campana chica de templo (bianzhong): parciales de campana."""
    t = np.arange(int(2.6 * SR)) / SR
    f = hz(midi)
    y = sum(a * np.sin(2 * np.pi * f * k * t) * np.exp(-t / d) for k, a, d in
            ((1, 1, .9), (2.0, .5, .6), (2.76, .35, .35), (5.4, .16, .15)))
    y[:40] *= np.linspace(0, 1, 40)
    return _unit(y) * np.clip((2.6 - t) / .3, 0, 1)


# -------------------------------------------------------------------- mezcla

class Bus:
    """Mezcla circular con envío a la sala."""

    def __init__(self, seconds):
        self.n = int(round(seconds * SR))
        self.dry = np.zeros((self.n, 2))
        self.send = np.zeros((self.n, 2))

    def add(self, x, at, pan=0., gain=1., send=.2):
        if x.ndim == 1:
            a = (pan + 1) * np.pi / 4
            x = np.stack([x * np.cos(a), x * np.sin(a)], 1)
        i = int(round(at * SR)) % self.n
        x = x * gain
        while len(x):
            m = min(len(x), self.n - i)
            self.dry[i:i + m] += x[:m]
            self.send[i:i + m] += x[:m] * send
            x, i = x[m:], 0

    def out(self):
        """Patio de madera: primeras reflexiones y una cola clara de 1,3 s."""
        r = np.random.default_rng(7)
        m = int(1.5 * SR)
        t = np.arange(m) / SR
        wet = np.zeros_like(self.dry)
        for ch in range(2):
            ir = r.standard_normal(m)
            ir = _sos(ir, 'lowpass', 7000, 1) * np.exp(-t * 6.9 / 1.3) * np.clip((t - .018) / .02, 0, 1)
            ir /= np.sqrt(np.sum(ir ** 2))
            for d in r.uniform(.009, .055, 7):
                ir[int(d * SR)] += r.choice([-1, 1]) * .32
            ir = _sos(ir, 'highpass', 220)
            wet[:, ch] = np.fft.irfft(np.fft.rfft(self.send[:, ch]) * np.fft.rfft(ir, self.n), self.n)
        return self.dry + wet


def _circ_smooth(x, sec):
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.maximum(np.fft.irfft(np.fft.rfft(x) * np.exp(-(f * sec * 2.2) ** 2), len(x)), 1e-12)


def loudness(x):
    """LUFS integrada (BS.1770, sin compuerta relativa fina)."""
    y = _peak_shelf(x)
    p = np.mean(y ** 2, 0).sum()
    return -.691 + 10 * np.log10(p + 1e-12)


def _peak_shelf(x):
    y = signal.sosfilt(signal.butter(2, 38, 'highpass', fs=SR, output='sos'), x, axis=0)
    a, w = 10 ** (4 / 40), 2 * np.pi * 1500 / SR
    al, c = np.sin(w) / 2 * np.sqrt(2), np.cos(w)
    s = 2 * np.sqrt(a) * al
    b = [a * ((a + 1) + (a - 1) * c + s), -2 * a * ((a - 1) + (a + 1) * c), a * ((a + 1) + (a - 1) * c - s)]
    d = [(a + 1) - (a - 1) * c + s, 2 * ((a - 1) - (a + 1) * c), (a + 1) - (a - 1) * c - s]
    return signal.lfilter(np.array(b) / d[0], np.array(d) / d[0], y, axis=0)


def master(x, target):
    """Pega la mezcla: compresión suave, sonoridad pareja y techo a −1,5 dB."""
    # corte de subgraves de fase cero, circular
    X = np.fft.rfft(x, axis=0)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    x = np.fft.irfft(X * (1 / (1 + (35 / np.maximum(f, 1)) ** 4))[:, None], len(x), axis=0)
    env = 10 * np.log10(_circ_smooth(np.mean(x ** 2, 1), .06))
    over = np.maximum(env - (np.percentile(env, 60)), 0)
    x = x * (10 ** (-over * .35 / 20))[:, None]
    # Nivela de a frases: las secciones tranquilas siguen siéndolo, pero se oyen
    # en el parlante del teléfono.
    slow = 10 * np.log10(_circ_smooth(np.mean(x ** 2, 1), 2.5))
    x = x * (10 ** (-.5 * np.clip(slow - np.median(slow), -14, 6) / 20))[:, None]
    ceil = 10 ** (-1.5 / 20)
    for _ in range(3):
        x = x * 10 ** ((target - loudness(x)) / 20)
        pk = np.max(np.abs(x), 1)
        need = np.minimum(1, ceil / np.maximum(pk, 1e-9))
        w = int(.006 * SR)
        idx = np.lib.stride_tricks.sliding_window_view(np.pad(need, (w, w), 'wrap'), 2 * w + 1).min(1)
        g = np.convolve(np.pad(idx, (w, w), 'wrap'), np.ones(2 * w + 1) / (2 * w + 1), 'valid')
        x = x * g[:, None]
    return np.clip(x, -ceil, ceil)


# ------------------------------------------------------------------- arreglo

LEAD_GAIN = dict(dizi=.36, xiao=.42, erhu=.36, guzheng=.62, pipa=.56)
LEAD_PAN = dict(dizi=-.18, xiao=-.12, erhu=.16, guzheng=-.2, pipa=-.22)


def _phrases(notes):
    """Corta en silencios y cada cuatro compases, para respirar."""
    out, cur = [], []
    for at, st, d in notes:
        if st is None or (cur and at % 16 == 0):
            if cur:
                out.append(cur)
            cur = []
        if st is not None:
            cur.append((at, st, d))
    if cur:
        out.append(cur)
    return out


def compose(mid):
    """→ (base, capa de Flujo o None), estéreo, misma cantidad de muestras."""
    sc = SCORES[mid]
    key, beat = sc['key'], 60 / sc['bpm']
    sway = sc.get('swing', .006)
    r = np.random.default_rng(sum(map(ord, mid)))
    secs = sc['sections']
    total = len(secs) * 32 * beat
    base, flow = Bus(total), Bus(total)

    def t(b):  # nadie toca clavado en la grilla
        return b * beat + r.normal(0, sway)

    def hit(bus, kind, b, vel, pan, gain, send=.16):
        vel = float(np.clip(round(vel + r.normal(0, .06), 1), .1, 1))
        bus.add(drum(kind, vel, int(r.integers(4))), t(b), pan, gain, send)

    def pluck(bus, m, b, d, vel, pan, gain, kind='guzheng', orn='', send=.22, off=0.):
        vel = float(np.clip(round(vel + r.normal(0, .07), 1), .1, 1))
        bus.add(string(m, round(d, 1), vel, kind, orn, int(r.integers(3))), t(b) + off, pan, gain, send)

    for si, s in enumerate(secs):
        s0 = si * 32
        lay, en = s['layers'], s['energy']
        notes = parse(_theme(s))
        up = s['octave'] * 5
        last = si == len(secs) - 1
        # ---- melodía
        lead = s['lead']
        g, p = LEAD_GAIN[lead], LEAD_PAN[lead]
        if lead in VOICES:
            for ph in _phrases([(a, None if st is None else st + up, d) for a, st, d in notes]):
                base.add(sing(ph, beat, key, lead, r), (s0 + ph[0][0]) * beat, p, g, .38)
        else:
            for a, st, d in notes:
                if st is None:
                    continue
                m = deg(st + up, key)
                acc = .85 if a % 4 == 0 else .7 if a % 1 == 0 else .55
                ln = d * beat
                orn = 'up' if d >= 1.5 and r.random() < .5 else 'vib' if ln > .55 else ''
                if lead == 'pipa' and ln > .8:  # lunzhi: trémolo que crece
                    k = int(ln / (beat / 4 if beat > .5 else beat / 3))
                    for j in range(k):
                        pluck(base, m, s0 + a + j * d / k, .3, .45 + .35 * j / k, p, g * .8, 'pipa')
                else:
                    pluck(base, m, s0 + a, max(ln, .3) + (.5 if lead == 'guzheng' else .1), acc, p, g, lead, orn, .3)
        if 'octava' in lay:
            for a, st, d in notes:
                if st is not None:
                    pluck(base, deg(st + up - 5, key), s0 + a, d * beat + .2, .55, .3, .3, 'guzheng')
        for bar in range(8):
            b = s0 + bar * 4
            root, voic = CHORDS[s['chords'][bar]]
            turn = bar == 7
            # ---- colchón
            if 'sheng' in lay:
                base.add(sheng([key - 12 + v for v in voic[:3]] + [key + voic[1]], 4 * beat, r), b * beat, 0, .15, .4)
            # ---- bajo
            if 'bass' in lay:
                m = key - 12 + root
                pat = {0: ((0, 1), (2.5, .6)), 1: ((0, 1), (1.5, .6), (2, .8)),
                       2: ((0, 1), (1.5, .7), (2, .8), (3.5, .7)),
                       3: ((0, 1), (.75, .6), (1.5, .8), (2, .8), (2.75, .6), (3.5, .8))}[en]
                for j, (k, v) in enumerate(pat):
                    mm = m if j % 3 != 1 or en == 0 else m + (12 if j == 1 else 0)
                    pluck(base, mm, b + k, 1.1, v * .8, -.05, .5, 'bass', send=.08)
            # ---- arpegio: olas en las tranquilas, motor en las peleas
            if 'arp' in lay:
                tones = [v + o for o in (-12, 0) for v in voic[:3]] + [voic[3]]
                if en <= 1 and sc['bpm'] < 110:
                    order = [0, 2, 3, 4, 5, 6, 4, 3] if bar % 2 == 0 else [0, 3, 5, 6, 5, 4, 3, 2]
                    step = .5
                elif en == 1:
                    order, step = [0, 3, 4, 5, 3, 4, 5, 6], .5
                else:
                    order = [0, 3, 4, 3, 5, 3, 4, 3, 1, 3, 4, 3, 6, 4, 5, 3]
                    step = .25
                for j, o in enumerate(order):
                    acc = .55 if j * step % 1 == 0 else .35
                    pluck(base, key + tones[o], b + j * step, .5, acc, .42, .26, 'guzheng', send=.28)
            # glissando de guzheng que abre la sección siguiente
            if turn and ('arp' in lay or lead == 'guzheng'):
                for j in range(9):
                    pluck(base, deg(j - 1 + 3, key), b + 3 + j / 9, .6, .3 + .04 * j, -.3 + .07 * j, .3, 'guzheng', send=.4)
            if 'bells' in lay and bar % 2 == 0:
                base.add(chime(key + 12 + voic[1]), t(b), .5, .1, .5)
                if bar % 4 == 2:
                    base.add(chime(key + 12 + voic[3]), t(b + 2), .55, .07, .5)
            if 'campana' in lay and bar % 2 == 0:  # la campana grande del monasterio
                base.add(chime(key - 12 + root % 12), t(b), -.1, .22, .5)
            if 'contra' in lay and bar % 4 == 3:  # responde donde la melodía calla
                for j, st in enumerate((5, 7, 8, 10)):
                    pluck(base, deg(st, key), b + 2 + j * .5, .8, .5, .45, .36, 'guzheng', send=.4)
            if 'wood' in lay:
                if en == 0 or sc['bpm'] < 90:
                    hit(base, 'muyu', b, .6, .28, .15, .3)
                    hit(base, 'muyu', b + 2.5, .4, .28, .12, .3)
                else:
                    for j in range(8):
                        if j in (0, 3, 6, 4) or r.random() < .3:
                            hit(base, 'wood' if j % 4 else 'wood2', b + j / 2, .7 if j in (0, 3, 6) else .35, .38, .13)
            # ---- tambores
            if en >= 1:
                hit(base, 'dagu', b, .9, -.04, .42 + .05 * en, .14)
                hit(base, 'tanggu', b + 2, .7, .12, .3, .16)
                if en == 1:
                    hit(base, 'tanggu', b + 3.5, .35, .12, .22)
                else:
                    hit(base, 'dagu', b + 2.5, .65, -.04, .36, .14)
                    for k, v in ((.75, .35), (1, .6), (1.5, .4), (3, .7), (3.25, .35), (3.5, .5)):
                        hit(base, 'tanggu' if k in (1, 3) else 'paigu', b + k, v, .12 if k in (1, 3) else -.35, .27)
                if en == 3:
                    for k in range(4):
                        hit(base, 'bo_cerrado', b + k + .5, .55, .3, .11)
                if bar == 0:
                    hit(base, 'bo', b, .8, .25, .14 + .03 * en, .3)
                if bar == 4 and en >= 2:
                    hit(base, 'luo', b, .7, -.3, .12, .3)
                if turn and en >= 2 or (turn and not last and secs[si + 1]['energy'] >= 2):
                    for j in range(8):  # redoble que empuja
                        hit(base, 'tanggu' if j % 2 else 'paigu', b + 2 + j / 4, .35 + .07 * j, -.3 + .08 * j, .32)
            # ---- capa de Flujo: lo que se suma cuando la pelea fluye
            if sc.get('flow'):
                for j in range(16):
                    acc = .75 if j % 8 in (0, 3, 6) else .35
                    hit(flow, 'paigu' if j % 8 in (3, 6) else 'tanggu', b + j / 4, acc, -.4 if j % 2 else .4, .2)
                for k in (1, 3):
                    hit(flow, 'bo_cerrado', b + k, .7, .3, .16)
                if bar % 4 == 0:
                    hit(flow, 'bo', b, .7, -.25, .15, .3)
                tone = key + 12 + voic[(1, 2, 3, 2)[bar % 4]]
                for j in range(16):  # trémolo de pipa arriba, en olas
                    pluck(flow, tone, b + j / 4, .3, .35 + .3 * np.sin(np.pi * j / 15), .35, .24, 'pipa')
        if sc.get('flow'):
            # contracanto agudo: notas largas del acorde, con otra voz
            other = 'erhu' if lead != 'erhu' else 'dizi'
            line = []
            prev = 7
            for bar in range(8):
                _, voic = CHORDS[s['chords'][bar]]
                opts = [st for st in range(4, 11) if (PENTA[st % 5]) in {v % 12 for v in voic}]
                prev = min(opts, key=lambda st: (abs(st - prev - (1 if bar < 5 else -1)), st))
                line.append((bar * 4., prev, 4.))
            for ph in (line[:4], line[4:]):
                flow.add(sing(ph, beat, key, other, r), (s0 + ph[0][0]) * beat, -LEAD_PAN[lead], .24, .45)

    x = base.out()
    if not sc.get('flow'):
        return master(x, -17.5), None
    return master(x, -17.0), master(flow.out(), -20.5)


def _theme(s):
    from music_score import THEMES
    return THEMES[s['theme']]
