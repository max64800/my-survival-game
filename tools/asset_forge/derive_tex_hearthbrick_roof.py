# Cut the Hearthbrick ROOF TILE sheet (ChatGPT, owner's chat "Generate Building Kit Sheet", Nov 20) into kit textures:
#   hbtile_a.._d (four terracotta colours), hbtile_moss (lichen), hbtile_flash (smoky kiln marks), hbtile_dark (burnt),
#   hbtile_ridge (ridge tiles)       (assets/textures/kit/, used by builds/hearthbrick_v2_roofs.py)
# The sheet's 8 tiles are tall (4 across, 2 down): each gives a square cut from its middle (no stretching).
# python -I tools/asset_forge/derive_tex_hearthbrick_roof.py
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SHEET = ROOT / "assets/concepts/building-kit/hearthbrick_roof_tile_sheet.png"
OUT = ROOT / "assets/textures/kit"
NAMES = ["hbtile_a", "hbtile_b", "hbtile_c", "hbtile_d",
	"hbtile_moss", "hbtile_flash", "hbtile_dark", "hbtile_ridge"]


def spans(frac, n):
	"""The n runs of rows/columns that are NOT mostly light-grey gap."""
	out, start = [], None
	for i, f in enumerate(frac):
		if f < 0.5 and start is None:
			start = i
		if f >= 0.5 and start is not None:
			if i - start > 60:
				out.append((start, i))
			start = None
	if start is not None and len(frac) - start > 60:
		out.append((start, len(frac)))
	assert len(out) == n, out
	return out


def seamless(t):
	"""Blend the tile with itself shifted by half, so its edges match when it repeats."""
	x = np.asarray(t).astype(float)
	h, w = x.shape[:2]
	s = np.roll(np.roll(x, h // 2, 0), w // 2, 1)
	yy, xx = np.mgrid[0:h, 0:w]
	m = np.minimum(np.minimum(xx, w - 1 - xx) / (w * 0.25), np.minimum(yy, h - 1 - yy) / (h * 0.25)).clip(0, 1)[..., None]
	return Image.fromarray((x * m + s * (1 - m)).astype(np.uint8))


im = Image.open(SHEET).convert("RGB")
a = np.asarray(im).astype(float)
grey = (np.abs(a[..., 0] - a[..., 1]) < 12) & (np.abs(a[..., 1] - a[..., 2]) < 12) & (a.mean(axis=2) > 170)
cols, rows = spans(grey.mean(axis=0), 4), spans(grey.mean(axis=1), 2)
k = 0
for (y0, y1) in rows:
	for (x0, x1) in cols:
		x0, x1, y0, y1 = x0 + 6, x1 - 6, y0 + 6, y1 - 6
		s = min(x1 - x0, y1 - y0)
		cy = (y0 + y1) // 2
		t = im.crop((x0, cy - s // 2, x0 + s, cy - s // 2 + s)).resize((512, 512), Image.LANCZOS)
		seamless(t).save(OUT / f"{NAMES[k]}.png")
		print("made", NAMES[k])
		k += 1
