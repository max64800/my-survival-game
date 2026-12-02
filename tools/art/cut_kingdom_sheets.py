"""Cut the Kingdom Door's ChatGPT sheets (F1129, Dec 2) into the pictures the Blender build uses.

python tools/art/cut_kingdom_sheets.py      (needs Pillow, numpy, scipy)
Reads tools/art/sheets/kingdom/src/sheet_knots.png, sheet_stones.png, sheet_face.png.
Writes tools/art/sheets/kingdom/<name>_col.png (the painting), <name>_h.png (how high each spot stands: white = proud,
black = deep, for carving the shape) and <name>_n.png (a normal map of the fine chisel marks, so small detail shows
without millions of triangles). Things with their own outline (emblems, crown, face) get black height outside it,
so the build can cut them out.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = Path(__file__).resolve().parent / "sheets" / "kingdom"
SRC = HERE / "src"


def items(img):
	"""Every picture on the sheet (separated by the flat grey background), top row first, left to right."""
	a = np.asarray(img.convert("RGB")).astype(float)
	bg = np.median(a[:8, :8].reshape(-1, 3), axis=0)
	mask = np.abs(a - bg).sum(axis=2) > 30
	mask = nd.binary_closing(mask, iterations=4)
	mask = nd.binary_fill_holes(mask)
	lab, n = nd.label(mask)
	boxes = []
	for i, sl in enumerate(nd.find_objects(lab)):
		h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
		if h * w > 6000:
			boxes.append((sl[0].start, sl[0].stop, sl[1].start, sl[1].stop, lab[sl] == i + 1))
	rows = sorted(boxes, key=lambda b: b[0])
	out, cur = [], []
	for b in rows:  # group into rows by their top edge
		if cur and b[0] > cur[0][1] - 20:
			out += sorted(cur, key=lambda b: b[2])
			cur = []
		cur.append(b)
	out += sorted(cur, key=lambda b: b[2])
	return a, out


def norm(h):
	h = h - h.min()
	return h / max(1e-6, h.max())


def normal_map(h, strength):
	gy, gx = np.gradient(h)
	nx, ny, nz = -gx * strength, gy * strength, np.ones_like(h)
	ln = np.sqrt(nx * nx + ny * ny + nz * nz)
	return np.dstack([(nx / ln + 1) / 2, (ny / ln + 1) / 2, (nz / ln + 1) / 2])


def save(name, col, h, inside=None, strength=6.0):
	"""col: RGB float 0..255, h: height 0..1."""
	lum = col.mean(axis=2) / 255.0
	fine = lum - nd.gaussian_filter(lum, 3)  # chisel marks and worn edges, for the normal map only
	n = normal_map(nd.gaussian_filter(h, 1.0) * 0.6 + fine * 0.8, strength)
	if inside is not None:
		h = h * inside
	Image.fromarray(col.clip(0, 255).astype(np.uint8)).save(HERE / f"{name}_col.png")
	Image.fromarray((norm(h) * 255 if h.max() > 0 else h).astype(np.uint8)).save(HERE / f"{name}_h.png")
	Image.fromarray((n * 255).astype(np.uint8)).save(HERE / f"{name}_n.png")
	print("wrote", name, col.shape[1], "x", col.shape[0])


def gold(c):
	"""How much each pixel is the gold/bronze inlay (the stone is mauve: its blue is above its green)."""
	r, g, b = c[..., 0], c[..., 1], c[..., 2]
	return np.clip(((g - b) - 12) / 30.0, 0, 1) * np.clip((r - 90) / 60.0, 0, 1)


def knots():
	a, its = items(Image.open(SRC / "sheet_knots.png"))
	names = ["knot_square", "knot_ring", "knot_tall", "knot_border", "banner"]
	for name, (y0, y1, x0, x1, m) in zip(names, its):
		c = a[y0:y1, x0:x1]
		if name == "banner":
			inside = nd.binary_erosion(m, iterations=1).astype(float)
			save(name, c, inside * 0.5, inside)
			continue
		gd = nd.gaussian_filter(gold(c), 1.2)
		lum = c.mean(axis=2) / 255.0
		h = 0.35 + 0.55 * np.clip(gd * 1.6, 0, 1) + 0.25 * (lum - nd.gaussian_filter(lum, 8))
		save(name, c, np.clip(h, 0, 1))


def stones():
	a, its = items(Image.open(SRC / "sheet_stones.png"))
	names = ["stone_a", "stone_b", "stone_c", "stone_moss", "copper_bright", "copper_old", "rock_a", "rock_b",
		"emb_hammerpick", "emb_crown", "emb_keyhole", "emb_bracket"]
	for name, (y0, y1, x0, x1, m) in zip(names, its):
		c = a[y0:y1, x0:x1]
		lum = c.mean(axis=2) / 255.0
		if name.startswith("emb_"):
			inside = m.astype(float)
			if name == "emb_keyhole":  # the hole itself is a real hole
				inside *= (lum > 0.12)
			d = np.clip(nd.distance_transform_edt(inside) / 10.0, 0, 1)  # rounded, chunky edges
			h = 0.15 + 0.6 * d + 0.25 * nd.gaussian_filter(lum, 1.5)
			save(name, c, np.clip(h, 0, 1), inside, strength=4.0)
		else:
			# crop the bevelled edge off: the build makes its own block edges
			k = int(min(c.shape[:2]) * 0.08)
			c = c[k:-k, k:-k]
			lum = c.mean(axis=2) / 255.0
			save(name, c, nd.gaussian_filter(lum, 2.0), strength=5.0)


def face():
	src = SRC / "sheet_face.png"
	if not src.exists():
		return
	img = np.asarray(Image.open(src).convert("RGB")).astype(float)
	w = img.shape[1] // 2
	col, dep = img[:, :w], img[:, w:2 * w].mean(axis=2) / 255.0
	bgd = np.median(dep[:10, :10])  # the background is dark grey, not black
	inside = nd.binary_fill_holes(nd.binary_closing(dep > bgd + 0.06, iterations=3))
	dep = np.clip((dep - bgd) / max(1e-6, 1 - bgd), 0, 1)
	lab, n = nd.label(inside)
	if n > 1:  # keep only the face, not specks
		sizes = nd.sum(inside, lab, range(1, n + 1))
		inside = lab == (1 + int(np.argmax(sizes)))
	ys, xs = np.where(inside)
	y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
	pad = 6
	y0, x0 = max(0, y0 - pad), max(0, x0 - pad)
	y1, x1 = min(img.shape[0], y1 + pad), min(w, x1 + pad)
	save("face", col[y0:y1, x0:x1], nd.gaussian_filter(dep[y0:y1, x0:x1], 1.2), inside[y0:y1, x0:x1].astype(float), strength=4.0)
	# the king statues' head: the same face without its stone niche (an oval inside the frame: helm band, ears, beard)
	c, d = col[y0:y1, x0:x1], nd.gaussian_filter(dep[y0:y1, x0:x1], 1.2)
	ky0, ky1, kx0, kx1 = 118, 802, 108, 714
	c, d = c[ky0:ky1, kx0:kx1], d[ky0:ky1, kx0:kx1]
	hh, ww = d.shape
	Y, X = np.mgrid[0:hh, 0:ww]
	oval = (((X - ww / 2) / (ww / 2)) ** 2 + ((Y - hh / 2) / (hh / 2)) ** 2) <= 1.0
	save("kingface", c, d, oval.astype(float), strength=4.0)


def king_views():
	"""The king statue, front, side (facing left) and back (owner Dec 2: carve the whole statue the way the face was
	carved). Each sheet: the painting | its grey picture. Cropped to the statue (feet = bottom row), height = the grey
	picture. Outside the outline the painting is filled with the nearest statue colour, so no background shows where
	the build's views blend."""
	for view in ("front", "side", "back"):
		src = SRC / f"sheet_king_{view}.png"
		if not src.exists():
			continue
		img = np.asarray(Image.open(src).convert("RGB")).astype(float)
		w = img.shape[1] // 2
		col, grey = img[:, :w], img[:, w:2 * w].mean(axis=2)
		bg = np.median(col[:12, :12].reshape(-1, 3), axis=0)
		m = (np.abs(col - bg).sum(axis=2) > 28) | (np.abs(grey - np.median(grey[:12, :12])) > 10)
		m = nd.binary_fill_holes(nd.binary_opening(nd.binary_closing(m, iterations=3), iterations=2))
		lab, n = nd.label(m)
		if n > 1:
			m = lab == (1 + int(np.argmax(nd.sum(m, lab, range(1, n + 1)))))
		ys, xs = np.where(m)
		y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
		c, g, mm = col[y0:y1, x0:x1], grey[y0:y1, x0:x1], m[y0:y1, x0:x1]
		g = nd.gaussian_filter(g, 1.3)
		lo, hi = np.percentile(g[mm], 3), np.percentile(g[mm], 99)
		h = np.clip((g - lo) / max(1e-6, hi - lo), 0, 1)
		# the edge of the outline rounds down to nothing (the rim folds into the body, no step)
		edge = np.clip(nd.distance_transform_edt(mm) / 14.0, 0, 1)
		near = nd.distance_transform_edt(~mm, return_distances=False, return_indices=True)
		c = c[near[0], near[1]]
		# the same stone and gold all round (owner Dec 2: the back's colours differed): each view gets the front's
		# average colour and contrast, channel by channel
		mu, sd = c[mm].mean(axis=0), c[mm].std(axis=0)
		if view == "front":
			ref = (mu, sd)
		else:
			c = (c - mu) / np.maximum(sd, 1e-3) * ref[1] + ref[0]
		save(f"king_{view}", c, np.clip(0.08 + 0.92 * h * edge, 0, 1), mm.astype(float), strength=4.0)


if __name__ == "__main__":
	knots()
	stones()
	face()
	king_views()
