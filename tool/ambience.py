"""Ambiente de cada etapa: lo que se oye detrás de la música.

Loops de 48 s sin corte: el viento es ruido filtrado en el dominio de la
frecuencia (ya es circular) y los eventos se pliegan sobre el inicio. Claro y
al aire libre: nada de zumbidos graves ni noche.

  amb_forest  bosque de pinos y bambú: hojas, arroyo, pájaros
  amb_temple  monasterio colgado: viento contra la roca, campanillas del alero
  amb_summit  cumbre: ráfagas altas, cristales de hielo, un halcón lejos
"""

import numpy as np

from make_audio import SR, bell, chirp, gong, lp
from music_synth import loudness

SEC = 48
N = SEC * SR
F = np.fft.rfftfreq(N, 1 / SR)


def noise(r, shape):
    """Ruido circular con el espectro que diga [shape] (función de Hz)."""
    x = np.fft.irfft(np.fft.rfft(r.standard_normal(N)) * shape(np.maximum(F, 1)), N)
    return x / np.sqrt(np.mean(x ** 2))


def band(lo, hi, slope=2):
    return lambda f: 1 / (1 + (lo / f) ** (2 * slope)) / (1 + (f / hi) ** (2 * slope))


def gusts(r, floor, rate=9):
    """Ola lenta y circular entre [floor] y 1: suma de senos de vuelta entera."""
    t = np.arange(N) / N
    x = sum(np.sin(2 * np.pi * (k * t + r.random())) / k ** .5 for k in range(1, rate))
    x = (x - x.min()) / (x.max() - x.min())
    return floor + (1 - floor) * x ** 1.6


def wind(r, lo, hi, floor, rate=9):
    """Estéreo: dos ruidos parecidos con la misma ráfaga apenas corrida."""
    g = gusts(r, floor, rate)
    mid = noise(r, band(lo, hi))
    return np.stack([(mid * .7 + noise(r, band(lo, hi)) * .7) * g,
                     (mid * .7 + noise(r, band(lo, hi)) * .7) * np.roll(g, int(.35 * SR))], 1)


def put(out, x, at, pan, gain, far=9000):
    x = lp(x, far) * gain
    # Eco del valle: dos rebotes tenues, así queda lejos.
    n = len(x)
    y = np.zeros(n + int(.62 * SR))
    for d, g in ((0, 1), (.21, .3), (.47, .16)):
        k = int(d * SR)
        y[k:k + n] += x * g
    idx = (int(at * SR) + np.arange(len(y))) % N
    a = (pan + 1) * np.pi / 4
    out[idx, 0] += y * np.cos(a)
    out[idx, 1] += y * np.sin(a)


def finish(x, target=-26):
    x = x * 10 ** ((target - loudness(x)) / 20)
    pk = np.max(np.abs(x))
    return x * min(1, .7 / pk)


def times(r, n, spread=.35):
    """n momentos repartidos por el loop, sin caer parejos."""
    step = SEC / n
    return [(i + .5 + spread * (r.random() * 2 - 1)) * step for i in range(n)]


def forest():
    r = np.random.default_rng(1201)
    out = wind(r, 500, 3800, .25) * .55
    # Arroyo: banda fina con burbujeo rápido.
    bub = 1 + .35 * noise(r, band(3, 14))
    out += (noise(r, band(900, 2600)) * bub * .22)[:, None] * [.85, .5]
    birds = [
        lambda: [(chirp(2900, 3700, .07), 0), (chirp(3700, 3100, .09), .1), (chirp(3000, 4000, .07), .24)],
        lambda: [(chirp(4300, 4100, .045), .085 * i) for i in range(6)],
        lambda: [(chirp(2200, 2300, .22), 0), (chirp(1950, 1850, .34), .3)],
    ]
    for i, at in enumerate(times(r, 13)):
        pan, gain = r.uniform(-.8, .8), r.uniform(.35, .9)
        for x, d in birds[i % 3]():
            put(out, x, at + d, pan, gain, 6500)
    return finish(out)


def temple():
    r = np.random.default_rng(1202)
    out = wind(r, 180, 1100, .2, 7) * .6 + wind(r, 1500, 4500, .1, 11) * .16
    # Campanillas del alero: suenan de a racimos, con la ráfaga.
    tones = [1174.7, 1318.5, 1480, 1760, 1975.5]
    for at in times(r, 8):
        pan = r.choice([-.6, .55])
        for k in range(r.integers(2, 6)):
            put(out, bell(tones[r.integers(5)], 1.6, 1, .5, 2.76, .7), at + k * r.uniform(.12, .4), pan, r.uniform(.2, .5), 5500)
    for at in (11.0, 35.5):  # la campana grande, del otro lado del precipicio
        put(out, gong(196, 3.5, 1, 1.6), at, .2, .55, 1500)
    return finish(out)


def summit():
    r = np.random.default_rng(1203)
    out = wind(r, 260, 1500, .12, 12) * .7 + wind(r, 2200, 7000, .05, 14) * .22
    for at in times(r, 10):
        pan = r.uniform(-.7, .7)
        for k in range(r.integers(2, 5)):
            put(out, bell(r.uniform(2900, 4600), .5, 1, .14, 3.7, .6), at + k * r.uniform(.05, .16), pan, r.uniform(.12, .3))
    for at, pan in ((8.5, -.5), (30.0, .6)):
        t = np.arange(int(1.1 * SR)) / SR
        f = 2700 - 900 * (t / 1.1) ** 1.4 + 45 * np.sin(2 * np.pi * 23 * t)
        cry = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.minimum(1, t / .06) * np.minimum(1, (1.1 - t) / .5)
        put(out, cry, at, pan, .5, 4200)
    return finish(out)


AMBIENCES = {'amb_forest': forest, 'amb_temple': temple, 'amb_summit': summit}
