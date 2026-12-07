"""Gives every cave material 4 different looks (owner F213: "many paintings, not one").

What it does, in plain words:
  1. Starts from the base look of each of the 16 materials (assets/textures/terrain/base/,
     made by bake_terrain_textures.py).
  2. For materials that have a hand-painted ChatGPT sheet in assets/concepts/terrain/
     (<name>_sheet.png, 2x2 tiles with dark gaps), cuts the 4 tiles, makes each one repeat
     without a seam, nudges its colour toward the material's usual colour, and makes a bump
     (normal) map from the painting's light and dark.
  3. Materials without a sheet get their base look mirrored 4 ways (still 4 looks).
     Copper and tin ore (3, 6; owner F1151, Dec 5: "flat camouflage blotches") have their own bold ChatGPT sheets
     (copper_sheet.png, tin_sheet.png): the metal keeps its painted colours, only the rock part is tinted to the
     cave stone; the metal goes in the alpha channel (shiny, faint glow) and is carved up as a raised bump (ore_looks).
  4. Writes assets/textures/terrain/terrain_albedo.png / terrain_normal.png: 64 slices,
     slice = material number * 4 + look. The terrain shader picks the look per spot.

Usage:  python3 tools/art/bake_terrain_looks.py [preview.png]
Needs:  Python 3 with numpy and pillow.
"""
import math
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
TEX = os.path.join(ROOT, "assets", "textures", "terrain")
SHEETS = os.path.join(ROOT, "assets", "concepts", "terrain")
SIZE = 512
MATS = 16
LOOKS = 4
SHEET_FOR = {0: "moss", 1: "stone", 2: "dirt", 5: "clay"}  # Mat number -> sheet name
ORE_SHEET = {3: "copper", 6: "tin"}  # Mat number -> ore sheet (F1151); its rock is tinted like this material's:
ORE_ROCK = 1  # stone
ORE_LIFT = 0.35  # how much higher the metal stands than the rock in the bump map
COLOUR_MATCH = 0.8  # how far each painted tile's average colour moves to the material's usual colour
BUMP = 5.0


def spans(dark, n):
    """Runs of rows/columns that are not dark gap, longer than a fifth of the picture."""
    out, start = [], None
    for i, d in enumerate(list(dark) + [True]):
        if not d and start is None:
            start = i
        elif d and start is not None:
            if i - start > n // 5:
                out.append((start, i))
            start = None
    return out


def cut(sheet):
    """The 4 tiles of a 2x2 sheet (reading order), 512 px each."""
    a = np.asarray(sheet.convert("RGB")).astype(np.float32)
    lum = a.mean(axis=2)
    h, w = lum.shape
    rows = spans((lum < 40).mean(axis=1) > 0.5, h)
    cols = spans((lum < 40).mean(axis=0) > 0.5, w)
    if len(rows) != 2 or len(cols) != 2:  # no clear gaps: split in halves
        rows, cols = [(0, h // 2), (h // 2, h)], [(0, w // 2), (w // 2, w)]
    m = max(6, h // 100)  # stay clear of the gap's soft edge
    return [sheet.convert("RGB").crop((x0 + m, y0 + m, x1 - m, y1 - m)).resize((SIZE, SIZE), Image.LANCZOS)
            for (y0, y1) in rows for (x0, x1) in cols]


def seamless(x):
    """Blend the tile with itself shifted by half, so its edges match (same idea as derive_tex_shack.py)."""
    h, w = x.shape[:2]
    s = np.roll(np.roll(x, h // 2, 0), w // 2, 1)
    yy, xx = np.mgrid[0:h, 0:w]
    m = np.minimum(np.minimum(xx, w - 1 - xx) / (w * 0.25), np.minimum(yy, h - 1 - yy) / (h * 0.25)).clip(0, 1)
    return x * m[..., None] + s * (1 - m[..., None])


def blur_wrap(x, r):
    """Gaussian blur that wraps around the edges (the tile repeats)."""
    k = np.exp(-0.5 * (np.arange(-int(3 * r), int(3 * r) + 1) / r) ** 2)
    k /= k.sum()
    for axis in (0, 1):
        x = sum(wt * np.roll(x, i - len(k) // 2, axis) for i, wt in enumerate(k))
    return x


def normal_from(rgb, lift=None):
    """Bumps from the painting: light = raised, dark cracks = low (OpenGL style, green up). `lift` (0-1 per pixel)
    raises those parts on top (the ore's metal)."""
    lum = rgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32) / 255.0
    hgt = blur_wrap(lum - blur_wrap(lum, 24), 1.2)  # keep small and medium bumps only
    if lift is not None:
        hgt = hgt + blur_wrap(lift, 2.0) * ORE_LIFT
    nx = -(np.roll(hgt, -1, 1) - np.roll(hgt, 1, 1)) * BUMP
    ny = (np.roll(hgt, -1, 0) - np.roll(hgt, 1, 0)) * BUMP
    n = np.dstack([nx, ny, np.ones_like(nx)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return Image.fromarray(((n * 0.5 + 0.5) * 255).astype(np.uint8))


def painted_looks(name, base_rgb):
    target = base_rgb.reshape(-1, 3).mean(axis=0)
    out = []
    for t in cut(Image.open(os.path.join(SHEETS, name + "_sheet.png"))):
        x = seamless(np.asarray(t).astype(np.float32))
        gain = target / np.maximum(x.reshape(-1, 3).mean(axis=0), 1.0)
        x = np.clip(x * (1 - COLOUR_MATCH + COLOUR_MATCH * gain), 0, 255)
        alb = Image.fromarray(x.astype(np.uint8)).convert("RGBA")
        alb.putalpha(0)  # no glowing veins
        out.append((alb, normal_from(x)))
    return out


def mirrored_looks(alb, nrm):
    """4 looks from one: as is, mirrored left-right, top-bottom, both (bump directions flipped to match)."""
    out = []
    for fx, fy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        a = np.asarray(alb).copy()
        n = np.asarray(nrm).astype(np.int16)
        if fx:
            a, n = a[:, ::-1], n[:, ::-1]
            n[..., 0] = 255 - n[..., 0]
        if fy:
            a, n = a[::-1], n[::-1]
            n[..., 1] = 255 - n[..., 1]
        out.append((Image.fromarray(np.ascontiguousarray(a)),
                    Image.fromarray(np.ascontiguousarray(n.astype(np.uint8)))))
    return out


def metal_mask(name, rgb):
    """Where the painted sheet shows metal (0-1): copper = bright saturated orange or its turquoise crust; tin = bright
    pale silver-lilac. Small holes in dark facets are closed."""
    from PIL import ImageFilter
    hsv = np.asarray(Image.fromarray(rgb.astype(np.uint8)).convert("HSV")).astype(np.float32)
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    if name == "copper":
        m = np.clip((s - 165) / 30, 0, 1) * np.clip((v - 110) / 30, 0, 1)
        m = np.maximum(m, ((h > 60) & (h < 160)) * np.clip((s - 60) / 30, 0, 1))
    else:
        m = np.clip((v - 140) / 30, 0, 1) * np.maximum(np.clip((70 - s) / 25, 0, 1), ((h > 120) | (h < 2)) * 1.0)
    im = Image.fromarray((m * 255).astype(np.uint8))
    im = im.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))  # close the holes
    return np.asarray(im).astype(np.float32) / 255.0


def seamless_ore(x, m, band=0.2):
    """Like seamless(), but for bold ore: a narrower band at the edges, and in it the copy that shows metal wins (a
    plain 50/50 blend leaves see-through ghost veins). Returns (colour, metal mask)."""
    h, w = m.shape
    xs = np.roll(np.roll(x, h // 2, 0), w // 2, 1)
    ms = np.roll(np.roll(m, h // 2, 0), w // 2, 1)
    yy, xx = np.mgrid[0:h, 0:w]
    k = np.minimum(np.minimum(xx, w - 1 - xx) / (w * band), np.minimum(yy, h - 1 - yy) / (h * band)).clip(0, 1)
    # where only one copy shows metal, that copy wins; where both agree (rock and rock, metal and metal), a soft blend
    t = np.clip(k + blur_wrap(m - ms, 1.5) * 1.6, 0, 1)
    return x * t[..., None] + xs * (1 - t[..., None]), m * t + ms * (1 - t)


def ore_looks(name, rock_rgb):
    """F1151: the 4 tiles of a bold ore sheet. The rock part is tinted toward the cave stone (so ore walls sit in the
    rock round them); the metal keeps its colours, marks the alpha channel and stands up in the bump map."""
    target = rock_rgb.reshape(-1, 3).mean(axis=0)
    out = []
    for t in cut(Image.open(os.path.join(SHEETS, name + "_sheet.png"))):
        raw = np.asarray(t).astype(np.float32)
        x, m = seamless_ore(raw, metal_mask(name, raw))
        rock_w = (1 - m).reshape(-1)[:, None]
        rock_mean = (x.reshape(-1, 3) * rock_w).sum(axis=0) / max(rock_w.sum(), 1.0)
        gain = target / np.maximum(rock_mean, 1.0)
        tinted = np.clip(x * (1 - COLOUR_MATCH + COLOUR_MATCH * gain), 0, 255)
        x = tinted * (1 - m[..., None]) + x * m[..., None]
        alb = Image.fromarray(x.astype(np.uint8)).convert("RGBA")
        alb.putalpha(Image.fromarray((np.clip(m * 0.9, 0, 1) * 255).astype(np.uint8)))
        out.append((alb, normal_from(x, m)))
    return out


def main():
    base_a = Image.open(os.path.join(TEX, "base", "terrain_albedo_16.png")).convert("RGBA")
    base_n = Image.open(os.path.join(TEX, "base", "terrain_normal_16.png")).convert("RGB")
    albedo = Image.new("RGBA", (SIZE, SIZE * MATS * LOOKS))
    normal = Image.new("RGB", (SIZE, SIZE * MATS * LOOKS))
    painted = {}
    all_looks = {}
    for m in range(MATS):
        box = (0, m * SIZE, SIZE, (m + 1) * SIZE)
        a, n = base_a.crop(box), base_n.crop(box)
        name = SHEET_FOR.get(m)
        if name and os.path.exists(os.path.join(SHEETS, name + "_sheet.png")):
            looks = painted[m] = painted_looks(name, np.asarray(a.convert("RGB")).astype(np.float32))
        elif m in ORE_SHEET and os.path.exists(os.path.join(SHEETS, ORE_SHEET[m] + "_sheet.png")):
            rock = np.stack([np.asarray(la.convert("RGB")) for la, _ in all_looks[ORE_ROCK]])  # the painted stone
            looks = painted[m] = ore_looks(ORE_SHEET[m], rock.astype(np.float32))
        else:
            looks = mirrored_looks(a, n)
        all_looks[m] = looks
        for k, (la, ln) in enumerate(looks):
            albedo.paste(la, (0, (m * LOOKS + k) * SIZE))
            normal.paste(ln, (0, (m * LOOKS + k) * SIZE))
    albedo.save(os.path.join(TEX, "terrain_albedo.png"), optimize=True)
    normal.save(os.path.join(TEX, "terrain_normal.png"), optimize=True)
    print("painted:", sorted(SHEET_FOR.get(m) or ORE_SHEET[m] for m in painted) or "none")
    if len(sys.argv) > 1 and painted:  # preview for people: each tile repeated 2x2 so seams would show
        prev = Image.new("RGB", (LOOKS * 512, len(painted) * 512))
        for r, m in enumerate(sorted(painted)):
            for k, (la, _) in enumerate(painted[m]):
                t = la.convert("RGB").resize((256, 256))
                for dx in (0, 256):
                    for dy in (0, 256):
                        prev.paste(t, (k * 512 + dx, r * 512 + dy))
        prev.save(sys.argv[1])
        print("preview:", sys.argv[1])


if __name__ == "__main__":
    main()
