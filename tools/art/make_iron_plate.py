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
# the king's cloak + front banner: faded old red wool (1024 px, repeats): a coarse weave, blotchy fading (paler,
# browner patches), dark grime. Out: assets/textures/armor/kingcloak_col.png
M = 1024
yy, xx = np.mgrid[0:M, 0:M].astype(np.float32)
weave = (0.5 + 0.25 * np.sin(xx * 2 * np.pi / 8) * np.sign(np.sin(yy * 2 * np.pi / 16))
	+ 0.25 * np.sin(yy * 2 * np.pi / 8) * np.sign(np.sin(xx * 2 * np.pi / 16 + 1)))
fade = 0.6 * tile_noise(M, 5) + 0.4 * tile_noise(M, 13)
grime = np.clip((tile_noise(M, 9) - 0.5) / 0.5, 0, 1)
red = np.array([0.36, 0.075, 0.06])[None, None]
pale = np.array([0.42, 0.2, 0.15])[None, None]  # (faded: paler and browner)
c = red * (1 - fade[..., None] * 0.35) + pale * fade[..., None] * 0.35  # (round 1: 0.7 looked like camouflage)
c = c * (0.78 + 0.32 * weave[..., None]) * (1 - 0.25 * grime[..., None])
c = c * (0.9 + 0.2 * rng.random((M, M, 1)))
Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)).save(TEX / "kingcloak_col.png")
print("cloak picture", M)
