"""Render the Dec 14 combat mix from the existing CC0 recordings, never from a previous mix.

python tools/art/mix_combat.py OUTPUT_DIRECTORY
Requires numpy, scipy, soundfile and Git history containing 08e52e0d.
Use a scratch output directory to audition before copying into assets/sfx.
"""
import argparse
import io
import subprocess
import zipfile
from pathlib import Path

import numpy as np
import soundfile as sf
from scipy.signal import butter, resample_poly, sosfilt, fftconvolve

ROOT = Path(__file__).resolve().parents[2]
RATE = 44100
ORIGINAL = "08e52e0d"
SOURCES = {}


def read_sources():
    data = subprocess.check_output(
        ["git", "archive", "--format=zip", ORIGINAL, "assets/sfx"], cwd=ROOT)
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        for name in archive.namelist():
            if name.endswith(".ogg"):
                x, rate = sf.read(io.BytesIO(archive.read(name)), always_2d=True)
                SOURCES[Path(name).stem] = resample_poly(x.mean(axis=1), RATE, rate)


def window_level(x):
    n = min(len(x), int(RATE * .08))
    energy = np.cumsum(np.r_[0., x * x])
    return np.sqrt(np.max(energy[n:] - energy[:-n]) / n)


def layer(name, db, start=0, length=250, pitch=1., delay=0, low=45, high=8000, fade=35):
    """Times in ms. Shape each real recording before setting its relative level."""
    x = SOURCES[name][round(start * RATE / 1000):]
    x = resample_poly(x, 100, round(100 * pitch))[:round(length * RATE / 1000)]
    x = sosfilt(butter(2, [low, high], fs=RATE, btype="bandpass", output="sos"), x)
    attack = round(.0015 * RATE)
    release = min(len(x) // 2, round(fade * RATE / 1000))
    x[:attack] *= np.sin(np.linspace(0, np.pi/2, attack)) ** 2
    x[-release:] *= np.cos(np.linspace(0, np.pi/2, release)) ** 2
    # A lone crack should never set the level of the entire mix.
    x *= 10 ** (db / 20) / max(window_level(x), np.max(abs(x)) / 6)
    return np.pad(x, (round(delay * RATE / 1000), 0))


def reflections():
    # Short filtered reflections of the recording. No new tone, no runtime reverb.
    taps = np.zeros(round(RATE * .28))
    for ms, amount in [(28, .12), (43, -.095), (61, .075), (79, .052), (105, -.032)]:
        taps[round(ms * RATE / 1000)] = amount
    # Scatter each return into smaller echoes between the rock faces.
    for ms in (3.7, 5.3, 7.7, 11.9, 13.7, 17.9):
        delay = round(RATE * ms / 1000)
        taps[delay:] += .67 * taps[:-delay]
        taps /= np.sqrt(1 + .67**2)
    return sosfilt(butter(2, [160, 3900], fs=RATE, btype="bandpass", output="sos"), taps)


ROOM = reflections()


def render(out, name, target, *layers):
    mix = np.zeros(max(map(len, layers)))
    for part in layers:
        mix[:len(part)] += part
    # Softly round isolated spikes, leaving headroom for a creature cry at contact.
    mix *= 10 ** (target / 20) / window_level(mix)
    mix = .56 * np.tanh(mix / .56)
    echo = fftconvolve(mix, ROOM)
    echo[:len(mix)] += mix
    mix = echo[:np.flatnonzero(abs(echo) > .00018)[-1]+1]
    mix *= min(1., .62 / np.max(abs(mix)))
    sf.write(out / (name + ".ogg"), mix, RATE, subtype="VORBIS", compression_level=.25)


def build(out):
    read_sources()
    out.mkdir(exist_ok=True, parents=True)
    for i, speed in enumerate((1., 1.09, .92)):
        # Keep movement separate from contact so a miss cannot sound like a hit.
        air = layer("swing_light_0", -2, 68 + 13*i, 265, speed, low=180, high=1450, fade=125)
        cuff = layer("bat_flap_0", -13, 4, 95, 1.1*speed, 5, 370, 2700)
        sweep = layer("swing_1", -4, 5, 175, .96*speed, 32 + i*8, 250, 1900)
        render(out, f"swing_light_{i}", -14, air, cuff, sweep,
               layer("swing_0", -8, 110, 195, .92*speed, 34, 620, 3000, 92))
        render(out, f"swing_heavy_{i}", -14,
               layer("swing_heavy_0", 0, 132 + i*6, 320, speed, low=60, fade=125),
               layer("swing_light_0", -6, 108, 235, .78*speed, 12, 145, 1300, 90),
               layer("swing_1", -10, 4, 155, .65*speed, 25 + i*10, 360, 1700))

        # A short contact, body weight and a quieter textured tail.
        body = layer("hit_mace_0", -3, pitch=speed, delay=3, low=46)
        weight = layer("hit_heavy_2", -4, pitch=.9*speed, delay=9)
        edge = layer("hit_axe_0", -5, 67 + i*5, 154, speed, 2, 380, 4150, 65)
        haft = layer("build_wood_0", -10, 0, 93, .82*speed, 16+i*4, 210, 1850)
        if i == 0:  # Keep the approved single sword take. Never recreate the cut hit_1.
            render(out, "hit_0", -16, body,
                   layer("hit_0", -2, 28, 275, .98, 1, 125, 4450, 114),
                   layer("hit_axe_0", -10, 65, 194, 1.02, 21, 610, 2900, 86))
        render(out, f"hit_heavy_{i}", -14, weight, edge,
               layer("hit_heavy_0", -5, 117, 253, speed, 10, 52, 1200, 100),
               layer("hit_heavy_1", -6, 12, 135, .83*speed, 0, 370, 3100))
        chop = layer(f"chop_{[3,0,1][i]}", -2, [0,45,62][i], 230, .8*speed, high=3500)
        render(out, f"hit_axe_{i}", -15, body, haft, chop,
               layer("hit_axe_0", -8, 69, 280, .79*speed, 16, 160, 2650, 129))
        render(out, f"hit_axe_2h_{i}", -14, weight, haft, chop,
               layer("hit_axe_2h_0", -5, 13+i*4, 280, .73*speed, 8, 170, 2700, 130))
        render(out, f"hit_mace_{i}", -15, body, haft,
               layer("build_wood_0", -7, 1, 164, .55*speed, 11, 160, 2400),
               layer("hit_heavy_2", -6, 0, 140, 1.35*speed, 6),
               layer("chop_2", -6, 0, 88, .7*speed, 0, 230, 2000))
        render(out, f"hit_warhammer_{i}", -14, haft,
               layer("hit_warhammer_0", 0, 0, 350, speed, low=42, high=1750, fade=140),
               layer("build_wood_0", -4, 0, 130, .66*speed, high=2550),
               layer("shell_clank_2", -7, 0, 114, .57*speed, 4, 230, 2600),
               layer("hit_heavy_0", -8, 122, 245, .82*speed, 28, 115, 1250, 98),
               layer("hit_heavy_2", -7, 0, 168, 1.25*speed, 16+i*5))
        render(out, f"hit_spear_{i}", -15, haft,
               layer("hit_spear_0", 0, 15, 205, speed, low=105, high=4200),
               layer("snail_hurt_0", -9, 0, 173, 1.21*speed, 30, 380, 3300),
               layer("hit_axe_0", -8, 83, 87, 1.28*speed, high=3450),
               layer("hit_mace_0", -6, pitch=1.28*speed, delay=5))
        # Enemy reactions sit below the main weapon in the game.
        render(out, f"bones_hurt_{i}", -16,
               layer("bones_hurt_0", 0, [90,148,70][i], 225, .8*speed, 38, 380, 5300),
               layer("bones_hurt_1", -2, 180, 120, .7*speed, 104+13*i, 470, 6200),
               layer("build_wood_0", -9, length=100, pitch=1.3*speed, high=1900))
        render(out, f"block_thud_{i}", -14,
               layer("block_thud_0", 0, 395, 290, speed, 6, 65, 1700),
               layer("build_wood_0", -4, length=154, pitch=.8*speed, high=2800),
               layer("shell_clank_2", -12, length=93, pitch=.74*speed, delay=25, high=2550))
        render(out, f"parry_clash_{i}", -15,
               layer("parry_clash_0", 0, 0, 305, speed, 0, 145, 6800, 130),
               layer("hit_heavy_2", -6, pitch=1.15*speed, delay=5))
        # Keep each creature's recognizable voice. Its reaction shares the weapon's headroom.
        crack = layer("beetle_hurt_0", -6, 37, 100, speed, 9, 300, 5200)
        render(out, f"beetle_hurt_{i}", -16, crack,
               layer("chop_2", -9, 0, 100, .7*speed, 0, 210, 2400),
               layer("beetle_hurt_0", -8, 30, 190, .56*speed, 89, 300, 3700))
        render(out, f"snail_hurt_{i}", -17,
               layer("snail_hurt_0", 0, 0, 440, .85*speed, 53, 100, 4800, 90),
               layer("beetle_hurt_0", -12, 38, 105, .65*speed, 15))
        render(out, f"spider_hurt_{i}", -19,
               layer("spider_hurt_0", 0, 8*i, 400, speed, 16, 230, 5400, 120), crack)
        render(out, f"bat_hurt_{i}", -20,
               layer("bat_hurt_0", 0, 25, 340, speed, 5, 200, 5100, 105),
               layer("bat_flap_0", -10, 8, 105, speed, 0, 250, 2600))
        render(out, f"bat_hit_{i}", -17,
               layer(f"bat_hit_{i}", 0, length=225, low=145, high=5500),
               layer("bat_hurt_0", -5, 59, 214, 1.22*speed, 81, 580, 5400, 86),
               layer("bat_flap_0", -8, 7, 105, speed, 10, 200, 2700))
        render(out, f"shell_clank_{i}", -16,
               layer(f"shell_clank_{i}", 0, 0, 275, 1, 3, 170, 4900, 120),
               layer("shell_clank_2", -6, 0, 95, .68*speed, 14, 250, 3400),
               layer("hit_heavy_2", -5, pitch=speed))
        render(out, f"ghost_hit_{i}", -15,
               layer(f"ghost_hit_{i}", 0, 0, 470, 1, 12, 115, 4900, 160),
               layer("bones_hurt_0", -5, 94, 130, speed, 0, 390, 4700),
               layer("hit_mace_0", -6, pitch=.94*speed))
    # The fourth ghost reaction is the owner's occasional cloth take. Leave it intact.
    for i in range(2):
        render(out, f"ghost_strike_{i}", -17,
               layer(f"ghost_strike_{i}", 0, 0, 490, 1, 4, 115, 4200, 175),
               layer("warn_ghost_0", -4, 825, 490, 1.12+.11*i, 40, 380, 5500, 214),
               layer("bat_flap_0", -8, 8, 125, .85, 2, 290, 2400))
    # Preserve each grunt. The low contact and gear movement are baked in once.
    for i in range(4):
        render(out, f"hurt_{i}", -16,
               layer(f"hurt_{i}", 0, 0, 430, 1, 15+i*3, 85, 6600),
               layer("hit_mace_0", -6, pitch=1.12-.06*i, low=62),
               layer("bat_flap_0", -10, 6, 108, .78+.09*i, 3, 240, 2600),
               layer("block_0", -18, 5, 66, .72+.04*i, 39+i*5, 450, 2050))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    build(parser.parse_args().output)
