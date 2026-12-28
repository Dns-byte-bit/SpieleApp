"""Erzeugt alle Töne von Panto. Aufruf: python3 tools/make_sounds.py (braucht numpy)."""
import wave
from pathlib import Path

import numpy as np

SR = 44100
OUT = Path(__file__).parent.parent / 'assets/sounds'


def time(sec):
    return np.arange(int(SR * sec)) / SR


def sweep(freqs):
    """Phase zu einer Tonhöhe, die sich über die Zeit ändert."""
    return 2 * np.pi * np.cumsum(freqs) / SR


def mix(length, *parts):
    out = np.zeros(int(SR * length))
    for at, sound in parts:
        i = int(at * SR)
        n = min(len(sound), len(out) - i)
        out[i:i + n] += sound[:n]
    return out


def plop(low, high, sec=.16):
    t = time(sec)
    return np.sin(sweep(low + (high - low) * (t / sec) ** .55)) * np.exp(-t * 24)


def marimba(f, sec=.5, decay=9):
    t = time(sec)
    return (np.sin(2 * np.pi * f * t) + .32 * np.sin(2 * np.pi * 4 * f * t) * np.exp(-t * 28)) * np.exp(-t * decay)


def brass(freqs, sec, wah=0):
    """Weiches Cartoon-Horn aus wenigen Obertönen."""
    t = time(sec)
    ph = sweep(np.broadcast_to(freqs, t.shape) * (1 + .012 * np.sin(2 * np.pi * 6 * t)))
    bright = .55 + (.4 * np.sin(2 * np.pi * wah * t) if wah else 0)
    tone = sum(np.sin(k * ph) * np.clip(bright, .1, 1) ** (k - 1) / k for k in range(1, 7))
    return tone * np.minimum(1, t / .02) * np.minimum(1, (sec - t) / .06)


def noise(sec, seed=1):
    n = np.random.default_rng(seed).standard_normal(int(SR * sec))
    return np.convolve(n, np.ones(6) / 6, 'same')


def note(n):
    return 440 * 2 ** ((n - 69) / 12)


def right():
    return mix(.42, (0, plop(320, 1150)), (.07, .75 * marimba(note(84), .35, 12)), (.13, .6 * marimba(note(88), .29, 12)))


def foul():
    t = time(.5)
    boing = np.sin(sweep((210 - 170 * t) * (1 + .22 * np.sin(2 * np.pi * 17 * t) * np.exp(-3 * t))))
    return (boing + .35 * np.sign(boing) * np.abs(boing) ** .5) * np.exp(-t * 6)


def skip():
    t = time(.2)
    return .5 * noise(.2) * np.sin(np.pi * t / .2) ** 2 + .35 * np.sin(sweep(500 + 2200 * t)) * np.sin(np.pi * t / .2) ** 2


def start():
    t = time(.3)
    slide = np.sin(sweep(420 * 2 ** (1.6 * t / .3))) * np.sin(np.pi * t / .3) ** .6
    return mix(.75, (0, .55 * slide), (.27, marimba(note(84), .45, 8)), (.27, .7 * marimba(note(88), .45, 8)))


def tick():
    t = time(.09)
    return np.sin(2 * np.pi * 1180 * t) * np.exp(-t * 70) + .4 * np.sin(2 * np.pi * 2630 * t) * np.exp(-t * 110)


def timeup():
    down = [(0, brass(note(67), .2)), (.22, brass(note(66), .2)), (.44, brass(note(65), .2))]
    t = time(.75)
    return mix(1.45, *down, (.66, brass(note(64) * 2 ** (-.18 * t / .75), .75, wah=5)))


def hop(n):
    return mix(.26, (0, .7 * plop(note(n) * .6, note(n) * 1.25, .1)), (.015, marimba(note(n), .24, 16)))


def goal():
    return mix(.95, *[(i * .075, marimba(note(n), .55, 7)) for i, n in enumerate([72, 76, 79, 84, 88])])


def win():
    tune = [(0, 67, .13), (.15, 72, .13), (.30, 76, .13), (.45, 79, .28), (.78, 76, .13), (.93, 79, .95)]
    parts = [(at, .55 * brass(note(n), d)) for at, n, d in tune]
    parts += [(.93, .3 * brass(note(n), .95)) for n in (72, 76)]
    parts += [(at, .5 * marimba(note(n + 12), .5, 7)) for at, n, _ in tune]
    parts += [(1.0 + i * .06, .28 * marimba(note(n), .6, 6)) for i, n in enumerate([84, 88, 91, 96, 100, 103])]
    return mix(2.2, *parts)


def save(name, sound, peak):
    sound = sound * peak / np.abs(sound).max()
    fade = min(len(sound), int(SR * .012))
    sound[-fade:] *= np.linspace(1, 0, fade)
    sound[:44] *= np.linspace(0, 1, 44)
    with wave.open(str(OUT / f'{name}.wav'), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes((sound * 32767).astype('<i2').tobytes())


if __name__ == '__main__':
    save('right', right(), .8)
    save('foul', foul(), .75)
    save('skip', skip(), .4)
    save('start', start(), .75)
    save('tick', tick(), .6)
    save('timeup', timeup(), .85)
    for i, n in enumerate([72, 74, 76, 79, 81]):
        save(f'hop{i + 1}', hop(n), .55)
    save('goal', goal(), .75)
    save('win', win(), .85)
