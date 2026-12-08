"""The Soot Moth's own sounds (F1305, owner Dec 8): a soft wing flutter, and the warning before it dives.

Real recordings only (owner's sound rule: no synth beeps or whooshes), all already in the game (CC0, CREDITS.md):
- moth_flap: our bat_flap (Kenney cloth) played slower and duller: a soft, fluffy wing beat, not the bat's leather snap.
- moth_warn: its wings beat faster and faster as it folds them back, under a rising crackle of embers (our cook
  sizzle, freesound CC0, made dull and short), ending in one hard flap as it drops into the dive.
- moth_death: a soft thump and a last slow wing beat under a burst of crackling embers (it falls apart into ash).
Same helpers as make_creature_sounds.py.

Usage:  python tools/art/make_moth_sounds.py
Writes: assets/sfx/moth_flap_0..3.ogg, assets/sfx/moth_warn_0..1.ogg, assets/sfx/moth_death_0..1.ogg
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_creature_sounds import RATE, ours, speed, trim, mix, lowpass, fade, write  # noqa: E402


def moth_flap(v, rng):
    src = trim(ours("bat_flap_%d" % v))
    soft = speed(src, rng.uniform(0.68, 0.78))[: int(0.24 * RATE)]  # slower: lower and fluffier
    soft = lowpass(soft, 9)  # dull: dusty fur, not leather
    soft = soft * np.sin(np.linspace(0.0, np.pi, len(soft))) ** 0.6  # swells in and out (no sharp start)
    return fade(soft, 0.05)


def moth_warn(v, rng):
    parts = []
    t = 0.0
    gap = 0.16
    for k in range(7):  # the beats come faster and faster
        f = trim(ours("bat_flap_%d" % ((k + v) % 4)))
        f = lowpass(speed(f, 0.8 + 0.05 * k)[: int(0.2 * RATE)], 7)
        parts.append((fade(f, 0.04), t, 0.45 + 0.08 * k))
        t += gap
        gap *= 0.8
    sizzle = trim(ours("cook_%d" % v))[: int((t + 0.25) * RATE)]
    sizzle = lowpass(sizzle, 3) * np.linspace(0.0, 1.0, len(sizzle)) ** 1.5  # embers flaring up
    parts.append((fade(sizzle, 0.12), 0.0, 0.5))
    last = trim(ours("bat_flap_%d" % (v + 2)))
    last = lowpass(speed(last, 0.7)[: int(0.25 * RATE)], 5)  # one big beat as it drops
    parts.append((fade(last, 0.08), t + 0.04, 1.0))
    return fade(mix(*parts), 0.1)


def moth_death(v, rng):
    puff = trim(ours("cook_%d" % v))[: int(0.7 * RATE)]
    puff = lowpass(puff, 4) * np.linspace(1.0, 0.0, len(puff)) ** 1.8  # a burst of crackling embers, dying away
    flap = lowpass(speed(trim(ours("bat_flap_%d" % (v + 1))), 0.6)[: int(0.3 * RATE)], 8)  # a last, slow wing beat
    thud = fade(lowpass(speed(trim(ours("hit_%d" % v)), 0.8), 10)[: int(0.2 * RATE)], 0.08)  # soft: it falls apart
    return fade(mix((thud, 0.0, 0.5), (flap, 0.0, 0.7), (puff, 0.03, 0.9)), 0.15)


def main():
    rng = np.random.default_rng(1305)
    for v in range(4):
        write("moth_flap_%d" % v, moth_flap(v, rng))
        print("moth_flap_%d" % v)
    for v in range(2):
        write("moth_warn_%d" % v, moth_warn(v, rng))
        print("moth_warn_%d" % v)
        write("moth_death_%d" % v, moth_death(v, rng))
        print("moth_death_%d" % v)


if __name__ == "__main__":
    main()
