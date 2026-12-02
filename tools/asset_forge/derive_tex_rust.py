"""Rusty iron (F1081, Dec 2: the gear teeth "sharp and rusty"): the kit's hand-painted iron tiles tinted rust brown,
with orange blotches where the rust has eaten in. Writes assets/textures/kit/rust_a/b/c/dark.png.

	python3 tools/asset_forge/derive_tex_rust.py
"""
import random
from pathlib import Path

from PIL import Image, ImageChops, ImageFilter

KIT = Path(__file__).resolve().parents[2] / "assets" / "textures" / "kit"
DARK, MID, HOT = (52, 26, 14), (118, 56, 24), (176, 92, 38)   # deep rust, rust, fresh orange rust


def blotches(size, seed):
	"""A soft, tiling map of rust patches (white = rusty)."""
	rng = random.Random(seed)
	w, h = size
	m = Image.new("L", size, 0)
	px = m.load()
	small = Image.new("L", (16, 16))
	sp = small.load()
	for y in range(16):
		for x in range(16):
			sp[x, y] = rng.randint(0, 255)
	big = small.resize(size, Image.BICUBIC)
	# tile it: average with itself shifted half a tile so the edges match
	shifted = ImageChops.offset(big, w // 2, h // 2)
	m = ImageChops.add(big.point(lambda v: v // 2), shifted.point(lambda v: v // 2))
	return m.filter(ImageFilter.GaussianBlur(w / 64)).point(lambda v: max(0, min(255, (v - 110) * 4)))


def main():
	for v, gain in (("a", 1.0), ("b", 1.12), ("c", 0.9), ("dark", 0.68)):
		src = Image.open(KIT / f"iron_{v}.png").convert("RGB")
		lum = src.convert("L")
		# rust ramp from the iron's own light and dark (keeps the painted strokes)
		lo = Image.new("RGB", src.size, DARK)
		hi = Image.new("RGB", src.size, MID)
		rust = Image.composite(hi, lo, lum.point(lambda p: min(255, int(p * 1.6))))
		hot = Image.new("RGB", src.size, HOT)
		patch = blotches(src.size, sum(map(ord, v)) * 7919)
		rust = Image.composite(Image.blend(rust, hot, 0.45), rust, patch)
		out = Image.blend(src, rust, 0.78).point(lambda p: min(255, int(p * gain)))
		out.save(KIT / f"rust_{v}.png")
		print("WROTE rust_%s.png" % v)


if __name__ == "__main__":
	main()
