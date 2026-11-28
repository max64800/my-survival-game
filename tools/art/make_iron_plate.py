# Iron pictures for the Iron King's hand-built plate armour (F981 step 2, Claude, Nov 28, 2026).
#
#   python3 tools/art/make_iron_plate.py
#
# Writes assets/textures/armor/iron_hammered_col.png / _nrm.png (tile 2048 px, repeats seamlessly), used by
# tools/asset_forge/builds/copper_plate_armor.py metal=iron. Made from the copper plate's pictures (same dents, so the
# look stays one family): dark cold iron, rust blooms that follow the dents, bright scratches from old blows, and
# a few big battle dents pressed into the normal map on top of the hammer dents.
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
TEX = ROOT / "assets" / "textures" / "armor"
rng = np.random.default_rng(981)


def tile_noise(n, cells):
	"""Smooth noise that repeats seamlessly (bilinear blend of a random grid, then a soft blur)."""
	g = rng.random((cells, cells))
	x = np.arange(n) * cells / n
	i0 = np.floor(x).astype(int)
	f = x - i0
	f = f * f * (3 - 2 * f)
	i1 = (i0 + 1) % cells
	a = g[i0][:, i0] * (1 - f)[None, :] + g[i0][:, i1] * f[None, :]
	b = g[i1][:, i0] * (1 - f)[None, :] + g[i1][:, i1] * f[None, :]
	return a * (1 - f)[:, None] + b * f[:, None]


col = np.asarray(Image.open(TEX / "copper_hammered_col.png").convert("RGB"), np.float32) / 255
nrm = np.asarray(Image.open(TEX / "copper_hammered_nrm.png").convert("RGB"), np.float32) / 255
N = col.shape[0]
lum = col.mean(2)
lum = (lum - lum.min()) / (lum.max() - lum.min())
# cold dark iron: the copper's light/dark pattern (dent rims light, hollows dark) on a blue-grey
iron = np.array([0.175, 0.17, 0.165])[None, None] * (0.45 + 0.9 * lum[..., None])  # (dark, a little warm: old iron)
# rust: big soft blooms (two sizes) that gather in the hollows
rust_m = 0.6 * tile_noise(N, 6) + 0.4 * tile_noise(N, 17)
rust_m = np.clip((rust_m - 0.52) / 0.2, 0, 1) * np.clip(1.25 - lum, 0, 1)
rust_m = np.clip(rust_m + (rng.random((N, N)) < 0.01) * (lum < 0.35) * 0.8, 0, 1)
speck = tile_noise(N, 160) * 0.6 + rng.random((N, N)) * 0.4  # (rust is grainy, never a smooth smear)
rust_m = rust_m * (0.55 + 0.6 * speck)
rust = np.array([0.24, 0.12, 0.055])[None, None] * (0.6 + 0.7 * tile_noise(N, 40)[..., None] * speck[..., None])
rust_m = np.clip(rust_m, 0, 1)
out = iron * (1 - rust_m[..., None] * 0.8) + rust * rust_m[..., None] * 0.8
# scratches: short bright straight lines (old blows), wrapped round the tile
scr = np.zeros((N, N), np.float32)
for _ in range(160):
	x0, y0 = rng.random(2) * N
	a = rng.random() * np.pi
	L = rng.uniform(40, 220)
	t = np.linspace(0, L, int(L))
	xs = ((x0 + np.cos(a) * t) % N).astype(int)
	ys = ((y0 + np.sin(a) * t) % N).astype(int)
	w = rng.uniform(0.3, 0.7) * np.clip(np.sin(np.pi * t / L), 0, 1) ** 0.5
	for o in (0, 1):  # (2 px wide)
		scr[(ys + o) % N, xs] = np.maximum(scr[(ys + o) % N, xs], w)
out = out + scr[..., None] * np.array([0.16, 0.16, 0.165]) * (1 - rust_m[..., None])
Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).save(TEX / "iron_hammered_col.png")
# normals: the copper dents plus ~26 big battle dents (soft round hollows, 60-160 px), wrapped round the tile
d = nrm * 2 - 1
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
for _ in range(26):
	cx, cy = rng.random(2) * N
	r = rng.uniform(60, 160)
	dx = (xx - cx + N / 2) % N - N / 2
	dy = (yy - cy + N / 2) % N - N / 2
	q = np.clip(1 - (dx * dx + dy * dy) / (r * r), 0, 1)
	k = 0.55 * q * (1 - q) * 4 / r * 60  # (slope: steepest half-way out, toward the middle = a hollow)
	d[..., 0] -= k * dx / r
	d[..., 1] += k * dy / r  # (OpenGL normal map: green = up the picture)
d /= np.linalg.norm(d, axis=2, keepdims=True)
Image.fromarray((np.clip(d * 0.5 + 0.5, 0, 1) * 255).astype(np.uint8)).save(TEX / "iron_hammered_nrm.png")
print("iron pictures", N, "rust", round(float(rust_m.mean()), 3))
# the king's cloak + front banner (Nov 28, owner: "the cloak needs MUCH more texture": the first one was a blotchy
# repeating red). Now one picture over each whole sheet (iron_king_parts.py cloth(): u across, v down), bold enough to
# read from across a cave: old red wool in a coarse twill, a dark border band down both sides and a dark collar, a
# wide dark band above the ragged hem with a gold zigzag and a row of gold diamonds, the King's sign on the back (a
# spiked crown over an anvil, faded gold, rubbed away in places), soft dark folds painted where the cloth folds, two
# sewn-on patches with big stitches, grime and scorch marks rising from the hem, worn pale threads at the edges.
# Out: assets/textures/armor/kingcloak_col.png (2048) and kingbanner_col.png (512 x 1024).
import math  # noqa: E402

from PIL import ImageDraw, ImageFilter  # noqa: E402

RED = np.array([0.38, 0.075, 0.06])
DARK = np.array([0.12, 0.035, 0.03])
GOLD = np.array([0.66, 0.5, 0.2])
THREAD = np.array([0.55, 0.45, 0.3])


def soft_noise(h, w, cells):
	"""Smooth noise (not repeating), h x w."""
	g = rng.random((cells + 2, cells + 2))
	ys, xs = np.linspace(0, cells, h), np.linspace(0, cells, w)
	y0, x0 = np.floor(ys).astype(int), np.floor(xs).astype(int)
	fy, fx = (ys - y0)[:, None], (xs - x0)[None, :]
	fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
	a = g[y0][:, x0] * (1 - fx) + g[y0][:, x0 + 1] * fx
	b = g[y0 + 1][:, x0] * (1 - fx) + g[y0 + 1][:, x0 + 1] * fx
	return a * (1 - fy) + b * fy


def mask(h, w, draw_fn):
	m = Image.new("L", (w, h), 0)
	draw_fn(ImageDraw.Draw(m))
	return np.asarray(m, np.float32) / 255.0


def wool(h, w, period=12):
	"""A coarse twill: diagonal ribs, with the threads' own crossing."""
	yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
	rib = 0.5 + 0.5 * np.sin((xx + yy) * 2 * np.pi / period)
	cross = 0.5 + 0.5 * np.sin(xx * 2 * np.pi / (period / 2)) * np.sin(yy * 2 * np.pi / (period / 2))
	return 0.72 + 0.2 * rib + 0.1 * cross


def zigzag(d, x0, x1, ymid, amp, step, width, fill=255):
	pts, x, up = [], x0, True
	while x <= x1:
		pts.append((x, ymid - amp if up else ymid + amp))
		x += step
		up = not up
	d.line(pts, fill=fill, width=width, joint="curve")


def cloth_picture(h, w, m_w, m_h, folds, sign, patches, out):
	"""m_w / m_h: the sheet's size in metres (so round things stay round)."""
	px_x, px_y = w / m_w, h / m_h  # (pixels per metre across / down)
	yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
	s = yy / h  # (0 top, 1 hem)
	X = xx / w
	c = np.ones((h, w, 3)) * RED
	fade = soft_noise(h, w, 6)
	c = c * (1 - 0.18 * fade[..., None]) + np.array([0.42, 0.22, 0.16]) * 0.18 * fade[..., None]
	c = c * wool(h, w)[..., None]
	# the dark bands: collar, both sides, and above the hem
	side = int(0.055 * w)
	band = mask(h, w, lambda d: (d.rectangle((0, 0, w, int(0.055 * h)), fill=255), d.rectangle((0, 0, side, h), fill=255),
		d.rectangle((w - side, 0, w, h), fill=255), d.rectangle((0, int(0.76 * h), w, int(0.85 * h)), fill=255)))
	c = c * (1 - band[..., None]) + DARK * wool(h, w, 10)[..., None] * band[..., None]
	# gold: thin lines along the bands, a zigzag down each side, a zigzag and diamonds in the hem band, the collar line

	def gold_fn(d):
		lw = max(3, w // 300)
		d.line((side + lw, int(0.055 * h), side + lw, int(0.76 * h)), fill=255, width=lw)
		d.line((w - side - lw, int(0.055 * h), w - side - lw, int(0.76 * h)), fill=255, width=lw)
		d.line((0, int(0.06 * h), w, int(0.06 * h)), fill=255, width=lw)
		for y in (int(0.755 * h), int(0.855 * h)):
			d.line((0, y, w, y), fill=255, width=lw)
		for x in (side // 2,):
			pts = []
			for k, y in enumerate(range(int(0.07 * h), int(0.75 * h), max(8, side // 2))):
				pts.append((x + (side * 0.28 if k % 2 else -side * 0.28), y))
			d.line(pts, fill=255, width=lw + 1, joint="curve")
			d.line([(w - px, py) for px, py in pts], fill=255, width=lw + 1, joint="curve")
		zigzag(d, 0, w, int(0.785 * h), int(0.012 * h), max(10, w // 40), lw + 2)
		dy = int(0.028 * h)
		for k in range(14):
			cx, cy = (k + 0.5) * w / 14, int(0.82 * h)
			rx = dy * px_x / px_y * 0.9
			d.polygon([(cx - rx, cy), (cx, cy - dy * 0.6), (cx + rx, cy), (cx, cy + dy * 0.6)], fill=255)
	gold = mask(h, w, gold_fn)
	# the King's sign: a spiked crown over an anvil
	if sign:
		cx, cy, size = sign  # (middle in 0..1, its height in metres)

		def sign_fn(d):
			def P(mx, my):  # metres from the sign's middle -> pixels
				return (cx * w + mx * px_x, cy * h + my * px_y)
			sz = size
			# crown: a band with five square spikes (the middle one tallest)
			d.polygon([P(-0.42 * sz, -0.02 * sz), P(0.42 * sz, -0.02 * sz), P(0.38 * sz, -0.13 * sz), P(-0.38 * sz, -0.13 * sz)], fill=255)
			for k, hgt in zip(range(-2, 3), (0.2, 0.27, 0.36, 0.27, 0.2)):
				x = k * 0.17 * sz
				d.polygon([P(x - 0.05 * sz, -0.13 * sz), P(x + 0.05 * sz, -0.13 * sz), P(x + 0.015 * sz, -(0.13 + hgt) * sz),
					P(x - 0.015 * sz, -(0.13 + hgt) * sz)], fill=255)
			# anvil: horn to his left, face, waist, foot
			d.polygon([P(-0.5 * sz, 0.04 * sz), P(0.38 * sz, 0.04 * sz), P(0.38 * sz, 0.14 * sz), P(0.2 * sz, 0.17 * sz),
				P(0.12 * sz, 0.3 * sz), P(0.3 * sz, 0.4 * sz), P(-0.3 * sz, 0.4 * sz), P(-0.12 * sz, 0.3 * sz),
				P(-0.2 * sz, 0.17 * sz), P(-0.3 * sz, 0.12 * sz)], fill=255)
		sg = mask(h, w, sign_fn)
		# a dark outline round the gold (the stitched edge), then the gold rubbed away in places
		big = np.asarray(Image.fromarray((sg * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(9)), np.float32) / 255
		c = c * (1 - 0.6 * (big - sg)[..., None])
		gold = np.maximum(gold, sg * (0.5 + 0.25 * soft_noise(h, w, 70)))  # (faded, worn smooth)
	rub = np.clip(0.6 + 0.5 * soft_noise(h, w, 50), 0.6, 1.0)
	g_col = GOLD * (0.75 + 0.25 * wool(h, w, 8))[..., None]
	c = c * (1 - gold[..., None] * rub[..., None]) + g_col * (gold * rub)[..., None]
	# two sewn-on patches: a browner red, their own weave, big pale stitches round them
	for (px0, py0, pw, ph) in patches:
		x0, y0, x1, y1 = int(px0 * w), int(py0 * h), int((px0 + pw) * w), int((py0 + ph) * h)
		pm = mask(h, w, lambda d: d.polygon([(x0, y0 + 6), (x1, y0), (x1 - 5, y1), (x0 + 4, y1 - 3)], fill=255))
		pc = np.array([0.3, 0.1, 0.07]) * wool(h, w, 9)[..., None] * (0.9 + 0.2 * soft_noise(h, w, 12))[..., None]
		c = c * (1 - pm[..., None]) + pc * pm[..., None]

		def stitches(d):
			sl = max(10, w // 120)
			for (ax, ay), (bx, by) in (((x0, y0 + 6), (x1, y0)), ((x1, y0), (x1 - 5, y1)), ((x1 - 5, y1), (x0 + 4, y1 - 3)), ((x0 + 4, y1 - 3), (x0, y0 + 6))):
				L = max(1.0, math.hypot(bx - ax, by - ay))
				n = int(L / (sl * 1.8))
				for k in range(n):
					t = (k + 0.3) / n
					mx, my = ax + (bx - ax) * t, ay + (by - ay) * t
					nx, ny = -(by - ay) / L * sl * 0.6, (bx - ax) / L * sl * 0.6
					d.line((mx - nx, my - ny, mx + nx, my + ny), fill=255, width=max(3, w // 500))
		st = mask(h, w, stitches)
		c = c * (1 - st[..., None]) + THREAD * st[..., None]
	# folds: dark in the hollows (the cloth's fold shapes), stronger toward the hem
	u = 2 * X - 1
	f1 = 0.5 + 0.5 * np.sin(u * np.pi * folds + 0.7)
	f2 = 0.5 + 0.5 * np.sin(u * np.pi * folds * 2.3 + 2.1)
	shade = 1 - (0.12 + 0.3 * s) * (1 - (f1 + 0.35 * f2) / 1.35)
	c = c * shade[..., None]
	# grime and scorch from the hem up, pale worn threads at the edges
	grime = np.clip(s - 0.45, 0, 1) / 0.55 * (0.5 + 0.5 * soft_noise(h, w, 14))
	c = c * (1 - 0.5 * grime[..., None])
	scorch = np.clip((soft_noise(h, w, 9) - 0.62) / 0.15, 0, 1) * np.clip((s - 0.55) / 0.3, 0, 1)
	c = c * (1 - 0.75 * scorch[..., None]) + np.array([0.05, 0.03, 0.02]) * 0.75 * scorch[..., None]
	edge_d = np.minimum(np.minimum(X, 1 - X) * m_w, 1 - s)
	fray = np.clip(1 - edge_d / 0.015, 0, 1) * (rng.random((h, w)) > 0.6)
	c = c * (1 - 0.35 * fray[..., None]) + THREAD * 0.35 * fray[..., None]
	c = c * (0.93 + 0.14 * rng.random((h, w, 1)))
	Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)).save(TEX / out)
	print("cloth picture", out, w, h)


cloth_picture(2048, 2048, 0.7, 0.85, 5, (0.5, 0.27, 0.3), [(0.17, 0.5, 0.11, 0.09), (0.7, 0.62, 0.09, 0.07)], "kingcloak_col.png")
cloth_picture(1024, 512, 0.16, 0.36, 2, (0.5, 0.33, 0.12), [], "kingbanner_col.png")
