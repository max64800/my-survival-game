"""Sounds from the Quiet Graves play test (owner, Dec 13): F1371, F1373, F1374, F1375.

Real recordings only (owner's sound rule): every layer is one of our CC0 sounds already in the game (see CREDITS.md),
cut, pitched and layered. Same helpers as make_creature_sounds.py.

  parry_clash_0    F1371: the parry's metal clash back. Dec 11 the owner cut the long ring after a parry ("just normal,
                   not a ring"), and then the parry sounded like wood. This keeps the clash of two real swords
                   (parry_ring's first half second) on top of the parry knock, and lets the ring die fast.
  ghost_hit_0..2   F1373 (F874 came back): hitting a ghost "sounds like a blanket". Not cloth any more: the ghost
                   cries out (a short bit of the horror shriek, ghost_notice) and its old bones crack inside the mist.
  ghost_hit_3      the Nov 25 cloth whump kept as one of four takes (owner: "OK now and then, not every hit").
  trap_snap_0..1   F1374: bear jaws snap shut: iron on iron (sword clash pitched low + the metal impact) and a chain rattle.
  ghost_strike_0..1  F1375: a ghost's blow lands on you: a cold breath (the spectral whisper, fast) and a dull body blow.

Usage:  python tools/art/make_dec13_sounds.py
"""
import os
import subprocess
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_creature_sounds import RATE, OUT, ours, load, speed, trim, mix, lowpass, fade, rasp, write  # noqa: E402


def cut(x, start_s, length_s):
    return x[int(start_s * RATE): int((start_s + length_s) * RATE)]


def decay(x, power=1.5):
    return x * np.linspace(1.0, 0.0, len(x)) ** power


def attack(x, in_s=0.01):
    n = min(len(x), int(in_s * RATE))
    x = x.copy()
    x[:n] *= np.linspace(0, 1, n)
    return x


def parry_clash():
    knock = ours("parry_0")
    clash = trim(ours("parry_ring_0"))[: int(0.55 * RATE)]
    clash = clash * np.concatenate([np.ones(int(0.12 * RATE)), np.linspace(1, 0, len(clash) - int(0.12 * RATE)) ** 2])
    return fade(mix((knock, 0.0, 0.8), (clash, 0.0, 0.9)), 0.05)


def old_ghost_hit_cloth():
    """The Nov 25 cloth take, straight from git, so running this twice never loses it."""
    raw = subprocess.run(["git", "show", "e89aef5d:assets/sfx/ghost_hit_0.ogg"], capture_output=True, check=True,
                         cwd=os.path.dirname(os.path.abspath(__file__))).stdout
    tmp = os.path.join(OUT, "_ghost_hit_old.ogg")
    with open(tmp, "wb") as f:
        f.write(raw)
    try:
        return load(tmp)
    finally:
        os.remove(tmp)


def ghost_hit(v, rng):
    shriek = ours("ghost_notice_0")
    cry = cut(shriek, 0.45 + 0.35 * v, 0.42)
    cry = decay(attack(speed(cry, 1.15 + 0.1 * v), 0.008), 1.3)   # higher and shorter: a pained yelp, not a scream
    bone = trim(ours("bones_hurt_%d" % (v % 2)))
    bone = speed(bone, 0.85)                                      # its old bones crack inside the mist
    thump = trim(ours("hit_heavy_%d" % (v % 3)))
    thump = fade(lowpass(speed(thump, 0.75), 30), 0.1)            # a small dull landing, no ring
    return fade(mix((bone, 0.0, 0.7), (thump, 0.0, 0.35), (cry, 0.02, 1.0)), 0.06)


def trap_snap(v, rng):
    clash = trim(ours("parry_ring_0"))[: int(0.4 * RATE)]
    clash = decay(speed(clash, 0.72 - 0.06 * v), 2.5)             # heavy iron jaws, not a blade
    impact = speed(ours("block_0"), 0.8 - 0.05 * v)
    chain = speed(trim(ours("clink_%d" % (v + 1))), 0.9)
    return fade(mix((impact, 0.0, 0.9), (clash, 0.0, 0.8), (chain, 0.07, 0.45)), 0.08)


def ghost_strike(v, rng):
    breath = trim(ours("warn_ghost_0"))
    breath = cut(breath, max(0.0, len(breath) / RATE - 0.75), 0.6)
    breath = decay(attack(speed(breath, 1.6 + 0.2 * v), 0.01), 1.2)   # an icy breath rushing past you
    blow = trim(ours("hit_heavy_%d" % ((v + 1) % 3)))
    blow = fade(lowpass(speed(blow, 0.62), 22), 0.12)                 # a dull blow, cold, no metal
    cry = decay(cut(ours("ghost_notice_0"), 1.0 + 0.3 * v, 0.25), 2.0)
    return fade(mix((blow, 0.0, 0.8), (breath, 0.0, 0.7), (cry, 0.03, 0.25)), 0.08)


def main():
    rng = np.random.default_rng(1373)
    write("parry_clash_0", parry_clash())
    for v in range(3):
        write("ghost_hit_%d" % v, ghost_hit(v, rng))
    write("ghost_hit_3", old_ghost_hit_cloth())
    for v in range(2):
        write("trap_snap_%d" % v, trap_snap(v, rng))
        write("ghost_strike_%d" % v, ghost_strike(v, rng))
    print("parry_clash_0, ghost_hit_0..3, trap_snap_0..1, ghost_strike_0..1")


if __name__ == "__main__":
    main()
