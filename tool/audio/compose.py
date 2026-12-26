"""Composes the music of the kinds of play, and the sounds of the tiles.

  blender -b --factory-startup --python-exit-code 1 -P tool/audio/compose.py [-- mahjong ...]

Everything is computed here: plucked strings (oud, kanun), a breathy flute
(ney) and a frame drum (bendir), playing tunes of our own in four Turkish
makams. So there is nothing to license. Writes assets/audio/music_*.mp3,
match.wav and tile.wav. Blender is only needed for its MP3 encoder.
"""
import os
import sys
import wave

import aud
import numpy as np

RATE = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "audio")
rng = np.random.default_rng(7)

# Steps of the scales, in cents above the tonic.
HICAZ = [0, 114, 384, 498, 702, 814, 996]
NIHAVEND = [0, 204, 294, 498, 702, 792, 1088]
RAST = [0, 204, 384, 498, 702, 906, 1086]
HUSEYNI = [0, 181, 294, 498, 702, 883, 996]


def pitch(tonic, scale, step):
    return tonic * 2 ** ((scale[step % 7] + 1200 * (step // 7)) / 1200)


def pluck(f, seconds, ring=1.6, bright=1.0, courses=(-2.5, 2.5)):
    """A plucked string, doubled a hair out of tune like a real course."""
    t = np.arange(int(seconds * RATE)) / RATE
    out = np.zeros_like(t)
    for cents in courses:
        g = f * 2 ** (cents / 1200)
        for k in range(1, 15):
            h = g * k * np.sqrt(1 + 0.00012 * k * k)
            if h > 9000:
                break
            loud = abs(np.sin(np.pi * k * 0.17)) / k ** (1.9 - 0.6 * bright)
            fall = np.exp(-t / ring * (1 + 0.55 * k ** 1.15))
            out += loud * fall * np.sin(2 * np.pi * h * t + rng.uniform(0, 6.28))
    pick = rng.standard_normal(len(t)) * np.exp(-t * 420) * 0.12 * bright
    out = (out / len(courses) + pick) * np.minimum(1, t * 500)
    return out * np.minimum(1, (seconds - t) * 25)


def smooth_noise(n, low, high):
    spectrum = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / RATE)
    spectrum *= np.exp(-(((f - (low + high) / 2) / (high - low)) ** 2) * 2)
    out = np.fft.irfft(spectrum, n)
    return out / (np.abs(out).max() + 1e-9)


def flute(f, seconds, before=None):
    """A soft flute with breath, sliding in from the note [before]."""
    n = int((seconds + 0.18) * RATE)
    t = np.arange(n) / RATE
    slide = 0 if before is None else 1200 * np.log2(before / f) * 0.35
    cents = slide * np.exp(-t * 22) + 11 * np.sin(2 * np.pi * 4.9 * t) * np.clip((t - 0.35) * 2, 0, 1)
    phase = 2 * np.pi * np.cumsum(f * 2 ** (cents / 1200)) / RATE
    tone = np.sin(phase) + 0.22 * np.sin(2 * phase) + 0.12 * np.sin(3 * phase) + 0.04 * np.sin(4 * phase)
    breath = smooth_noise(n, f * 0.9, f * 3) * 0.10
    shape = (1 - np.exp(-t * 14)) * np.clip((seconds + 0.18 - t) / 0.22, 0, 1) ** 1.5
    return (tone + breath) * shape * 0.6


def drum(strong):
    t = np.arange(int(0.55 * RATE)) / RATE
    if strong:
        phase = 2 * np.pi * np.cumsum(74 + 40 * np.exp(-t * 30)) / RATE
        return np.sin(phase) * np.exp(-t * 9) * np.minimum(1, t * 300)
    return (smooth_noise(len(t), 700, 2600) * 0.35 + 0.3 * np.sin(2 * np.pi * 210 * t)) * np.exp(-t * 34) * np.minimum(1, t * 500)


class Loop:
    """A stereo loop: what rings past its end goes on at its beginning."""

    def __init__(self, bpm, beats):
        self.beat = 60 / bpm
        self.n = int(beats * self.beat * RATE)
        self.dry = np.zeros((self.n, 2))
        self.wet = np.zeros((self.n, 2))

    def add(self, at, sound, loud, pan=0.0, room=0.35):
        start = int((at * self.beat + rng.uniform(0, 0.008)) * RATE)
        where = (start + np.arange(len(sound))) % self.n
        both = np.stack([sound * np.cos((pan + 1) * np.pi / 4), sound * np.sin((pan + 1) * np.pi / 4)], 1) * loud
        np.add.at(self.dry, where, both)
        np.add.at(self.wet, where, both * room)

    def mix(self, seconds=2.4):
        t = np.arange(int(seconds * RATE)) / RATE
        out = self.dry.copy()
        for side in (0, 1):
            hall = smooth_noise(len(t), 200, 4200) * np.exp(-t * 6.9 / seconds) * np.minimum(1, t * 60)
            hall /= np.sqrt((hall ** 2).sum())
            hall = np.pad(hall, (0, max(0, self.n - len(hall))))[: self.n]
            out[:, side] += np.fft.irfft(np.fft.rfft(self.wet[:, side]) * np.fft.rfft(hall), self.n)
        # As loud as each other, and never harsh.
        out *= 0.13 / np.sqrt((out ** 2).mean())
        return np.tanh(out * 1.1) / 1.1


def notes(line):
    """'0:1 -:.5 4:2' is step 0 for a beat, a rest, then step 4 for two."""
    at = 0.0
    for word in line.split():
        step, beats = word.split(":")
        yield at, None if step == "-" else int(step), float(beats)
        at += float(beats)


def tune(phrases, bars):
    line = " ".join(phrases)
    total = sum(beats for _, _, beats in notes(line))
    assert total == bars * 4, (total, bars * 4)
    return list(notes(line))


def play_flute(loop, tonic, scale, line, loud, shift=0.0, pan=0.15):
    before = None
    for at, step, beats in line:
        if step is None:
            before = None
            continue
        f = pitch(tonic, scale, step)
        loop.add(at + shift, flute(f, beats * loop.beat * 0.96, before), loud, pan, 0.6)
        before = f


def play_strings(loop, tonic, scale, line, loud, ring, bright, pan, octave=1.0):
    for at, step, beats in line:
        if step is None:
            continue
        soft = 1.0 if at % 4 == 0 else 0.88 if at % 2 == 0 else 0.78
        f = pitch(tonic, scale, step) * octave
        loop.add(at, pluck(f, max(1.2, beats * loop.beat + 1.0), ring, bright), loud * soft, pan, 0.4)


def search():
    """Looking for things: calm, a little mysterious. Nihavend."""
    loop, d = Loop(72, 64), 293.66
    chords = [0, 3, 6, 0, 5, 3, 4, 4, 0, 5, 3, 0, 3, 4, 0, 0]
    for bar, root in enumerate(chords):
        for i, up in enumerate([0, 2, 4, 7, 4, 2, 4, 2]):
            loop.add(bar * 4 + i / 2, pluck(pitch(d, NIHAVEND, root + up) / (2 if root > 3 else 1), 2.4, 1.7, 0.7), 0.17 if i else 0.23, -0.35, 0.5)
        loop.add(bar * 4, pluck(pitch(d / 4, NIHAVEND, root), 3.2, 2.6, 0.3), 0.42, 0, 0.2)
    line = tune([
        "-:16",
        "4:2 5:.5 4:.5 3:1 2:3 -:1 3:1.5 2:.5 1:1 2:1 0:3 -:1",
        "7:2 6:1 5:1 4:3 -:1 5:1 4:1 3:1 2:1 1:3 -:1",
        "2:1 3:1 4:2 3:1 2:1 1:1 -1:1 0:4 -:4",
    ], 16)
    play_flute(loop, d, NIHAVEND, line, 0.26)
    return loop.mix(3.0)


def differences():
    """Comparing: light and curious. Huseyni."""
    loop, a = Loop(100, 64), 220.0
    line = tune([
        "4:.5 5:.5 4:.5 3:.5 2:1 -:1 3:.5 4:.5 3:.5 2:.5 1:1 -:1 2:.5 3:.5 2:.5 1:.5 0:1 1:1 2:1 1:.5 -1:.5 0:1 -:1",
        "4:.5 5:.5 4:.5 3:.5 2:1 -:1 3:.5 4:.5 3:.5 2:.5 1:1 -:1 4:.5 3:.5 2:.5 1:.5 2:1 1:1 0:1 -:.5 0:.5 0:1 -:1",
        "7:1 6:.5 5:.5 4:1 -:1 5:.5 6:.5 5:.5 4:.5 3:1 -:1 4:.5 5:.5 4:.5 3:.5 2:1 4:1 3:1 2:.5 3:.5 4:1 -:1",
        "4:.5 3:.5 2:.5 3:.5 4:1 -:1 3:.5 2:.5 1:.5 2:.5 3:1 -:1 2:.5 1:.5 0:.5 1:.5 2:.5 1:.5 -1:1 0:2 -:2",
    ], 16)
    play_strings(loop, a, HUSEYNI, line, 0.5, 0.8, 0.8, 0.12)
    for bar in range(16):
        root = [0, 3, 2, 0][bar % 4]
        for at, step in ((0, root), (1.5, root + 4), (2.5, root + 4)):
            loop.add(bar * 4 + at, pluck(pitch(a / 2, HUSEYNI, step), 1.2, 0.7, 0.35), 0.36, -0.25, 0.25)
        for at in (0, 2.5):
            loop.add(bar * 4 + at, drum(True), 0.30, 0, 0.15)
        for at in (1, 1.5, 3, 3.5):
            loop.add(bar * 4 + at, drum(False), 0.13, 0.2, 0.3)
        if bar >= 8:
            loop.add(bar * 4 + 2, pluck(pitch(a * 2, HUSEYNI, [4, 2, 1, 0][bar % 4]), 1.5, 0.9, 1.0), 0.13, 0.5, 0.6)
    return loop.mix(1.6)


def puzzle():
    """Putting a picture together: slow and warm. Rast."""
    loop, g = Loop(63, 48), 196.0
    chords = [0, 3, 4, 0, 5, 3, 4, 0, 3, 1, 4, 0]
    for bar, root in enumerate(chords):
        low = root - 7 if root > 3 else root
        for at, up in ((0, 0), (0.5, 4), (1, 7), (1.5, 9), (2, 11), (2.5, 9), (3, 7), (3.5, 4)):
            loop.add(bar * 4 + at, pluck(pitch(g, RAST, low + up), 2.8, 2.2, 0.45), 0.17, -0.3 + at * 0.15, 0.6)
        loop.add(bar * 4, pluck(pitch(g / 2, RAST, low), 3.6, 3.0, 0.25), 0.40, 0, 0.25)
    line = tune([
        "7:3 8:1 9:2 8:1 7:1 8:3 6:1 7:4",
        "9:2 11:1 10:1 9:3 8:1 8:1 9:1 8:1 6:1 7:4",
        "10:2 9:1 8:1 9:2 8:1 5:1 6:2 8:1 6:1 7:3 -:1",
    ], 12)
    play_strings(loop, g, RAST, line, 0.32, 2.4, 0.8, 0.2)
    return loop.mix(3.4)


def mahjong():
    """Old things from a bazaar chest: Hicaz, oud and ney by turns."""
    loop, d = Loop(80, 64), 146.83
    oud = tune([
        "0:1 1:.5 2:.5 3:1 2:1 1:.5 2:.5 1:.5 0:.5 0:1 -:1 4:1 3:.5 2:.5 3:1 2:1 1:.5 2:.5 1:.5 -1:.5 0:1 -:1",
        "4:1 5:.5 4:.5 3:1 4:1 3:.5 4:.5 3:.5 2:.5 2:1 -:1 3:.5 2:.5 1:.5 2:.5 3:.5 2:.5 1:1 0:2 -:2",
        "0:1.5 4:.5 0:1 4:1 0:1.5 3:.5 0:1 3:1 0:1.5 2:.5 0:1 2:1 0:1.5 1:.5 0:1 -:1",
        "0:1.5 4:.5 0:1 4:1 0:1.5 5:.5 0:1 5:1 3:1 2:.5 1:.5 2:1 1:1 0:2 -:2",
    ], 16)
    play_strings(loop, d, HICAZ, oud, 0.55, 1.1, 0.6, -0.12)
    ney = tune([
        "7:3 8:.5 7:.5 6:1 5:1 4:2 5:1 4:1 3:1 2:1 3:.5 2:.5 1:2 -:1",
        "4:2 5:1 6:1 7:3 -:1 6:1 5:1 4:1 3:1 2:.5 1:.5 0:2 -:1",
    ], 8)
    play_flute(loop, d * 2, HICAZ, ney, 0.27, shift=32)
    for bar in range(16):
        # Duyek: dum tek - tek dum - tek -.
        for at, strong in ((0, 1), (0.5, 0), (1.5, 0), (2, 1), (3, 0)):
            loop.add(bar * 4 + at, drum(bool(strong)), 0.32 if strong else 0.12, 0.1, 0.25)
        if bar % 2 == 0:
            loop.add(bar * 4, pluck(pitch(d / 2, HICAZ, 0), 4.5, 3.4, 0.25), 0.34, 0.1, 0.3)
            loop.add(bar * 4, pluck(pitch(d / 2, HICAZ, 4), 4.5, 3.4, 0.25), 0.18, 0.1, 0.3)
    return loop.mix(2.2)


def clack(f, seconds=0.09):
    """One ivory tile on another."""
    t = np.arange(int(seconds * RATE)) / RATE
    body = np.sin(2 * np.pi * f * t) + 0.6 * np.sin(2 * np.pi * f * 2.31 * t) + 0.3 * np.sin(2 * np.pi * f * 3.9 * t)
    return (body * np.exp(-t * 75) + rng.standard_normal(len(t)) * np.exp(-t * 500) * 0.5) * np.minimum(1, t * 3000)


def match():
    """The two tiles meet, and a small run on the kanun rises."""
    out = np.zeros(int(0.95 * RATE))

    def put(at, sound, loud):
        i = int(at * RATE)
        n = min(len(sound), len(out) - i)
        out[i : i + n] += sound[:n] * loud

    put(0, clack(1250), 0.45)
    put(0.035, clack(1480), 0.3)
    for i, step in enumerate((0, 2, 4, 7)):
        put(0.05 + i * 0.055, pluck(pitch(587.33, RAST, step), 0.85 - i * 0.05, 0.5, 0.9), 0.42)
    return out * np.minimum(1, (0.95 - np.arange(len(out)) / RATE) * 12)


def write_wav(name, samples):
    # Half the rate is plenty for a short sound, after a gentle low pass.
    low = np.convolve(samples, np.hanning(7) / np.hanning(7).sum(), "same")[::2]
    low = low / np.abs(low).max() * 0.55
    with wave.open(os.path.join(OUT, name), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE // 2)
        f.writeframes((low * 32767).astype("<i2").tobytes())


def main():
    global rng
    pieces = (search, differences, puzzle, mahjong)
    chosen = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else [p.__name__ for p in pieces]
    write_wav("tile.wav", clack(1050))
    write_wav("match.wav", match())
    for piece in pieces:
        if piece.__name__ not in chosen:
            continue
        rng = np.random.default_rng(7)
        samples = piece().astype(np.float32)
        path = os.path.join(OUT, f"music_{piece.__name__}.mp3")
        aud.Sound.buffer(samples.copy(order="C"), RATE).write(
            path, RATE, 2, aud.FORMAT_S16, aud.CONTAINER_MP3, aud.CODEC_MP3, 112000)
        print(f"  {piece.__name__}: {len(samples) / RATE:.0f} s, {os.path.getsize(path) // 1024} KB, "
              f"peak {np.abs(samples).max():.2f}, joint {np.abs(samples[0] - samples[-1]).max():.3f}")


main()
