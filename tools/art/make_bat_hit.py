"""The sound when a Cave Bat's dive hits YOU (owner, Dec 5, F1160: "getting hit by bats has no good hit sound").

History: F925 (Nov 27) a bat hit rang like a sword ('ding'); sound rounds 12-14 found no bite the owner liked, so on
Nov 28 a beast's hit played only the dwarf's "oof". The owner now wants a real hit. A different try: no bite at all,
but what a bat diving through you is: a fast leathery wing slap across you, a soft body hit under it, and a tiny
angry squeak as it tears past. Real recordings only (owner's sound rule), all already in the game (CC0, CREDITS.md):
bat_flap, hit_0 (body hit), bat_screech. Same helpers as make_creature_sounds.py.

Usage:  python tools/art/make_bat_hit.py
Writes: assets/sfx/bat_hit_0..2.ogg
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_creature_sounds import RATE, ours, speed, trim, mix, lowpass, fade, rasp, write  # noqa: E402


def bat_hit(v, rng):
    slap = trim(ours("bat_flap_%d" % (v % 4)))
    slap = speed(slap, 1.5 + 0.12 * v)[: int(0.18 * RATE)]       # one fast, sharp wing slap (not a flutter)
    slap = slap * np.linspace(1.0, 0.0, len(slap)) ** 0.7
    body = trim(ours("hit_%d" % (v % 2)))
    body = fade(lowpass(speed(body, 1.1), 6)[: int(0.22 * RATE)], 0.08)  # a soft thump, its edge taken off
    squeak = trim(ours("bat_screech_%d" % (v % 2)))
    squeak = speed(squeak, 1.25 + 0.1 * v)[: int(0.16 * RATE)]   # just a short, high bit of its cry
    squeak = rasp(squeak, rng, 0.3) * np.linspace(1.0, 0.0, len(squeak)) ** 1.2
    return fade(mix((slap, 0.0, 1.0), (body, 0.012, 0.6), (squeak, 0.05, 0.28)), 0.06)


def main():
    rng = np.random.default_rng(1160)
    for v in range(3):
        write("bat_hit_%d" % v, bat_hit(v, rng))
        print("bat_hit_%d" % v)


if __name__ == "__main__":
    main()
