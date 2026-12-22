"""Render the original Route 12/16 wake-up call for Kanto's sustained DS instrument."""
from math import exp, sin, tau
from pathlib import Path
from random import Random
from struct import pack

OUT = Path(__file__).resolve().parents[2] / "mods/kanto/wb_sound_data.sdat"
RATE = 32768
rng = Random(143)

# A rising call, a breath, then a soft answer. Durations are in seconds.
score = [
    (0.00, 74, .22), (.22, 78, .23), (.45, 81, .38), (.84, 83, .11), (.95, 81, .45),
    (1.55, 78, .21), (1.76, 76, .23), (1.99, 81, .29), (2.28, 78, .12), (2.40, 74, .69),
]
pcm = [0.] * (RATE * 4)
for onset, key, duration in score:
    hz = 440 * 2 ** ((key - 69) / 12)
    phase = 0.
    wind = 0.
    for i in range(round(RATE * duration)):
        t = i / RATE
        vibrato = .0038 * min(1., t * 5) * sin(tau * 5.2 * t)
        phase += tau * hz * (1 + vibrato - .016 * exp(-95*t)) / RATE
        pressure = min(1., t * 40, (duration - t) * 22)
        wind = .70 * wind + .30 * rng.uniform(-1, 1)
        breath = wind * (.042 + .13 * exp(-30*t))
        pipe = .75 * sin(phase) + .09 * sin(2 * phase) + .044 * sin(3 * phase)
        value = (pipe + breath) * pressure * (1 - .16 * t / duration)
        j = round(onset * RATE) + i
        pcm[j] += value
        for delay, gain in ((.071, .12), (.138, .075), (.246, .036)):
            pcm[j+round(delay*RATE)] += gain * value

# The field music controller owns the sequence until the battle begins.
# Loop only the final silent word so the flute never repeats under the cry.
wave = pack("<BBHHHI", 1, 1, RATE, 16756991 // RATE, len(pcm)//2-1, 1)
wave += pack(f"<{len(pcm)}h", *(round(v * 29000) for v in pcm))
archive = bytes(32) + pack("<II", 1, 64) + wave
header = pack("<4sHHIHH4sI", b"SWAR", 0xFEFF, 0x100, len(archive)+24,
              16, 1, b"DATA", len(archive)+8)
(OUT / "poke-flute.swar").write_bytes(header + archive)
