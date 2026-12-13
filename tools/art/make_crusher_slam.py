"""The crusher's slam (owner, Dec 13, F1381: "the crushers make no sound any more").

Dec 11 (F1329) the owner cut "thud", the recorded rock drop, everywhere: it was the "rock falling" sound. The crushers
used it too, so they went silent. A crusher is an iron weight (in the Brass Vault: a coin press) slamming onto its
bed, so it gets its own sound with no falling rock in it: a deep heavy-metal impact, a short low iron ring, and a
little chain rattle as the weight bounces in its rig.

Real recordings only (owner's sound rule): every layer is one of our CC0 sounds already in the game (see CREDITS.md).

Usage:  python tools/art/make_crusher_slam.py
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_creature_sounds import RATE, ours, speed, trim, mix, lowpass, fade, write  # noqa: E402


def decay(x, power=1.5):
    return x * np.linspace(1.0, 0.0, len(x)) ** power


def crusher_slam(v):
    impact = speed(ours("block_0"), 0.5 - 0.04 * v)                     # the iron weight hits iron: slow and heavy
    clank = speed(trim(ours("shell_clank_%d" % (v % 2))), 0.6)          # the bed under it takes the blow
    body = fade(lowpass(speed(trim(ours("hit_heavy_%d" % (v % 3))), 0.55), 18), 0.15)  # the deep weight of it
    ring = trim(ours("parry_ring_0"))[: int(0.7 * RATE)]
    ring = decay(speed(ring, 0.45 + 0.04 * v), 2.2)                     # a short, low iron ring (not a blade's)
    chain = speed(trim(ours("clink_%d" % (v + 1))), 0.75)               # its chains rattle as it bounces
    return fade(mix((impact, 0.0, 1.0), (clank, 0.0, 0.7), (body, 0.0, 0.8), (ring, 0.01, 0.45),
                    (chain, 0.12, 0.35)), 0.1)


def main():
    for v in range(2):
        write("crusher_slam_%d" % v, crusher_slam(v))
    print("crusher_slam_0..1")


if __name__ == "__main__":
    main()
