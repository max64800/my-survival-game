"""Moss for the old brick walls (F1269, owner Dec 8: "brick dungeons need more variety ... windows and moss on some").
Writes into assets/textures/kit/:
  hbmoss_a/b/c.png        hand-painted moss (many small round clumps, lit from the top left, like the cave moss colours
                          in builds/cave_cover.py MOSS), for the moss cushions in the holes and the moss in the joints
  hbbrick_moss_a/b/c.png  the Hearthbrick bricks (b, d, f) with bold moss patches and a dark damp rim round them
  hbbrick_moss_d/e.png    heavy: mostly moss (bricks deep in the moss)
  hblime_moss_a/b.png     the same on the pale limestone (base row, corner stones), light and heavy
Every painting tiles (anything drawn over an edge comes back on the other side).

	python3 tools/asset_forge/derive_tex_brick_moss.py
"""
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

KIT = Path(__file__).resolve().parents[2] / "assets" / "textures" / "kit"
S = 512
DEEP, MID, LIGHT = (24, 32, 12), (62, 76, 30), (116, 126, 58)   # (cave_cover.MOSS, olive and darker: sooty, calm colours)


def lerp(a, b, t):
	return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def dab(d, x, y, r, col):
	"""One round clump, drawn 9 times so it tiles."""
	for ox in (-S, 0, S):
		for oy in (-S, 0, S):
			d.ellipse((x + ox - r, y + oy - r * 0.85, x + ox + r, y + oy + r * 0.85), fill=col)


def moss(seed):
	"""Moss: dark gaps between lumpy clumps, each clump lit on its top-left like the beetle's plates."""
	rng = random.Random(seed)
	img = Image.new("RGB", (S, S), DEEP)
	d = ImageDraw.Draw(img)
	for layer, (n, r0, r1) in enumerate(((260, 18, 34), (900, 8, 16), (1600, 3, 7))):
		for _ in range(n):
			x, y, r = rng.uniform(0, S), rng.uniform(0, S), rng.uniform(r0, r1)
			t = rng.uniform(0.25, 0.75) + layer * 0.08
			dab(d, x, y, r, lerp(DEEP, MID, min(1.0, t + 0.15)))
			dab(d, x - r * 0.25, y - r * 0.3, r * 0.55, lerp(MID, LIGHT, rng.uniform(0.2, 0.7)))   # lit top-left
	img = img.filter(ImageFilter.GaussianBlur(0.9))
	# a few yellow-green tips and dark seed heads (bold, readable from the game camera)
	d = ImageDraw.Draw(img)
	for _ in range(220):
		x, y = rng.uniform(0, S), rng.uniform(0, S)
		dab(d, x, y, rng.uniform(1.5, 3.0), (136, 136, 62) if rng.random() < 0.5 else (20, 24, 8))
	return img


def blotches(seed, cells=10, cut=118, gain=5):
	"""A soft tiling map of moss patches (white = moss)."""
	rng = np.random.default_rng(seed)
	g = rng.random((cells, cells))
	g = np.tile(g, (3, 3))   # tile, blow up, take the middle: the edges match
	big = Image.fromarray((g * 255).astype(np.uint8)).resize((S * 3, S * 3), Image.BICUBIC).crop((S, S, 2 * S, 2 * S))
	big = big.filter(ImageFilter.GaussianBlur(S / 60))
	return big.point(lambda v: max(0, min(255, (v - cut) * gain)))


def mossy(src_name, out_name, seed, cut):
	src = Image.open(KIT / src_name).convert("RGB").resize((S, S))
	mask = blotches(seed, cut=cut)
	rim = mask.filter(ImageFilter.MaxFilter(17)).filter(ImageFilter.GaussianBlur(6))   # damp, darker brick round each patch
	damp = ImageChops.multiply(src, Image.new("RGB", (S, S), (120, 118, 100)))
	out = Image.composite(damp, src, rim)
	out = Image.composite(moss(seed + 7), out, mask)
	out.save(KIT / out_name)
	print("wrote", out_name)


def main():
	for v, seed in (("a", 11), ("b", 23), ("c", 37)):
		moss(seed).save(KIT / f"hbmoss_{v}.png")
		print("wrote", f"hbmoss_{v}.png")
	for v, src, seed, cut in (("a", "hbbrick_b.png", 41, 134), ("b", "hbbrick_d.png", 53, 142), ("c", "hbbrick_f.png", 67, 128)):
		mossy(src, f"hbbrick_moss_{v}.png", seed, cut)
	for v, src, seed in (("d", "hbbrick_a.png", 83), ("e", "hbbrick_e.png", 97)):   # heavy: mostly moss, a little brick
		mossy(src, f"hbbrick_moss_{v}.png", seed, 96)
	mossy("hblime_a.png", "hblime_moss_a.png", 79, 134)
	mossy("hblime_c.png", "hblime_moss_b.png", 89, 100)


if __name__ == "__main__":
	main()
