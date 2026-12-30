"""Render two original drum strikes. Run with Python 3, then import in Godot."""
from math import exp, sin, tau, tanh
from pathlib import Path
from random import Random
import struct
import wave

RATE = 24000
OUT = Path(__file__).resolve().parents[2] / "game" / "byti"


def strike(edge):
    rng = Random(53 + int(edge))
    out = bytearray()
    bass = 142 if edge else 94
    modes = [(1, 0.80, 8), (1.58, 0.42, 13), (2.16, 0.31, 16),
             (2.65, 0.16, 22), (3.53, 0.13, 27), (4.11, 0.09, 47)]
    phase = [rng.random() * 0.74 for _ in modes]
    low = high = 0
    for i in range(16800):
        t = i / RATE
        slope = bass*t + 1.06*(1-exp(-65*t))
        skin = sum(amp * sin(tau * ratio * slope + phi) * exp(-decay*t)
                   for (ratio, amp, decay), phi in zip(modes, phase))
        noise = rng.uniform(-1, 1)
        low += .24*(noise-low)
        high += .76*(noise-high)
        stick = (high-low) * (.78 if edge else .45) * exp(-90*t)
        ring = .21*sin(tau*710*t)*exp(-50*t) if edge else 0
        env = min(1., i/22., (16799-i)/1250.)
        out.extend(struct.pack("<h", round(23200*env*tanh(skin+stick+ring))))
    return out


if __name__ == "__main__":
    for edge, name in enumerate(("drum_center", "drum_edge")):
        with wave.open(str(OUT / (name + ".wav")), "wb") as channel:
            channel.setparams((1, 2, RATE, 0, "NONE", ""))
            channel.writeframes(strike(edge))
