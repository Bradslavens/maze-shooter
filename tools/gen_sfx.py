#!/usr/bin/env python3
"""Generate low-fi sound effects for Maze Shooter (stdlib only, no downloads).

Writes 16-bit mono WAVs into ../audio/. Re-run to regenerate.
"""
import wave
import struct
import math
import random
import os

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "audio")


def _write(name, samples):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name)
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        frames = bytearray()
        for s in samples:
            s = max(-1.0, min(1.0, s))
            frames += struct.pack("<h", int(s * 32767))
        w.writeframes(bytes(frames))
    print("wrote", os.path.relpath(path))


def _env(i, n, attack=0.01):
    """Simple attack/decay envelope, 0..1."""
    t = i / n
    a = min(1.0, t / attack) if attack > 0 else 1.0
    return a * (1.0 - t)


def square(freq, i):
    return 1.0 if math.sin(2 * math.pi * freq * i / RATE) >= 0 else -1.0


def tone_sweep(f0, f1, dur, kind="square", amp=0.5, noise=0.0):
    n = int(RATE * dur)
    out = []
    for i in range(n):
        f = f0 + (f1 - f0) * (i / n)
        if kind == "square":
            v = square(f, i)
        else:
            v = math.sin(2 * math.pi * f * i / RATE)
        v += noise * (random.random() * 2 - 1)
        out.append(v * amp * _env(i, n))
    return out


def arpeggio(freqs, note_dur, amp=0.45):
    out = []
    for f in freqs:
        n = int(RATE * note_dur)
        for i in range(n):
            out.append(math.sin(2 * math.pi * f * i / RATE) * amp * _env(i, n, 0.02))
    return out


def noise_burst(dur, amp=0.5, low=False):
    n = int(RATE * dur)
    out = []
    prev = 0.0
    for i in range(n):
        v = random.random() * 2 - 1
        if low:  # crude low-pass for a duller thud
            v = prev * 0.85 + v * 0.15
            prev = v
        out.append(v * amp * _env(i, n))
    return out


# shoot: short bright zap + a little noise
_write("shoot.wav", tone_sweep(640, 180, 0.12, "square", amp=0.45, noise=0.25))
# enemy hit marker: tiny high blip
_write("enemy_hit.wav", tone_sweep(950, 700, 0.07, "square", amp=0.4))
# enemy death: descending tone
_write("enemy_die.wav", tone_sweep(520, 110, 0.30, "sine", amp=0.5, noise=0.05))
# player hurt: low thud
_write("player_hurt.wav", noise_burst(0.18, amp=0.55, low=True))
# footstep: very short soft thud
_write("footstep.wav", noise_burst(0.06, amp=0.35, low=True))
# win: rising arpeggio
_write("win.wav", arpeggio([523, 659, 784, 1046], 0.14))
# lose: falling arpeggio
_write("lose.wav", arpeggio([440, 349, 262, 196], 0.18))

print("done")
