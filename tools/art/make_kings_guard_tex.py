# Pictures for the King's Guard (F985, Claude, Nov 29, 2026): the Iron King's own pictures, aged thousands of years.
#
#   python3 tools/art/make_kings_guard_tex.py
#
# Writes assets/textures/kings_guard/ (used by tools/asset_forge/builds/kings_guard.py and src/combat/kings_guard.gd):
#   guard_iron_col.png    the king's hammered iron, gone rusty orange-brown (same dents, so one family with his)
#   guard_rust_col.png    flaking rust for the worst patches (round holes, broken edges)
#   guard_knot_col.png / guard_medal_col.png   the bronze trim, gone dull green-brown
#   guard_cloak_col.png / guard_banner_col.png / guard_apron_col.png   the red cloth, faded, dirty, mould spots
#   dried_head_col.jpg / dried_torso_col.jpg / dried_hand_l_col.jpg / dried_hand_r_col.jpg   our dwarf's own skin
#       pictures, dried out: grey-brown leather, dark creases, fine cracks (same layout, so they fit his body)
#   dried_skin_tile_col.png   a repeating patch of the same dry skin (for parts with no fitting picture)
#   captain_red_cloak_col.png / captain_red_banner_col.png    the Crucible Captain's cloth (F988 step 4, Dec 4): the
#       king's red kept deep and royal (less faded than a guard's), a little dirt
#   captain_blue_cloak_col.png / captain_blue_banner_col.png  the Watch Captain's: the same weave dyed blue-black
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
ARM = ROOT / "assets" / "textures" / "armor"
DW = ROOT / "assets" / "characters" / "dwarf"
OUT = ROOT / "assets" / "textures" / "kings_guard"
OUT.mkdir(parents=True, exist_ok=True)
rng = np.random.default_rng(985)


def noise(h, w, cells):
	"""Smooth noise (repeats across the picture's edges, so tiling pictures stay seamless)."""
	cy, cx = max(1, round(cells * h / max(h, w))), max(1, round(cells * w / max(h, w)))
	g = rng.random((cy, cx))
	def axis(n, c):
		x = np.arange(n) * c / n
		i0 = np.floor(x).astype(int)
		f = x - i0
		return i0, (i0 + 1) % c, f * f * (3 - 2 * f)
	y0, y1, fy = axis(h, cy)
	x0, x1, fx = axis(w, cx)
	a = g[y0][:, x0] * (1 - fx)[None] + g[y0][:, x1] * fx[None]
	b = g[y1][:, x0] * (1 - fx)[None] + g[y1][:, x1] * fx[None]
	return a * (1 - fy)[:, None] + b * fy[:, None]


def load(p):
	return np.asarray(Image.open(p).convert("RGB"), np.float32) / 255


def save(a, name, q=None):
	im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
	if name.endswith(".jpg"):
		im.save(OUT / name, quality=q or 90)
	else:
		im.save(OUT / name)


def ramp(t, stops):
	"""Colour along a list of (t, (r, g, b)) stops."""
	t = np.clip(t, 0, 1)
	out = np.zeros(t.shape + (3,), np.float32)
	ts = [s[0] for s in stops]
	cs = np.array([s[1] for s in stops], np.float32)
	for ch in range(3):
		out[..., ch] = np.interp(t, ts, cs[:, ch])
	return out


# ---------------------------------------------------------------- iron, gone rusty
col = load(ARM / "iron_hammered_col.png")
N = col.shape[0]
lum = col.mean(2)
lum = (lum - lum.min()) / (lum.max() - lum.min())
grain = noise(N, N, 180) * 0.5 + rng.random((N, N)) * 0.5  # (rust is grainy)
bloom = 0.6 * noise(N, N, 5) + 0.4 * noise(N, N, 14)
# (round 1, Nov 29: in the game the first ramp glowed bright orange; darker and browner now)
base = ramp(lum * 0.8 + grain * 0.25, [(0, (0.10, 0.065, 0.045)), (0.45, (0.27, 0.15, 0.08)), (0.8, (0.38, 0.22, 0.11)),
	(1, (0.48, 0.33, 0.2))])
dark_iron = np.array([0.15, 0.13, 0.12])[None, None] * (0.5 + 0.8 * lum[..., None])
keep_iron = np.clip((bloom - 0.62) / 0.12, 0, 1) * np.clip(lum * 1.4, 0, 1)  # (a few dark-iron islands left)
iron = base * (1 - keep_iron[..., None]) + dark_iron * keep_iron[..., None]
pits = (noise(N, N, 90) > 0.72) * (rng.random((N, N)) < 0.35)  # (little dark pits eaten into the metal)
iron = iron * (1 - 0.55 * pits[..., None])
save(iron, "guard_iron_col.png")

# flaking rust: bright orange crust, dark cracks between flakes
fl = noise(N // 2, N // 2, 40)
crack = np.abs(fl - 0.5) < 0.025
r = ramp(noise(N // 2, N // 2, 70) * 0.6 + rng.random((N // 2, N // 2)) * 0.4,
	[(0, (0.18, 0.08, 0.04)), (0.5, (0.40, 0.2, 0.08)), (1, (0.55, 0.31, 0.13))])
r = r * (1 - 0.7 * crack[..., None])
save(r, "guard_rust_col.png")

# ---------------------------------------------------------------- bronze, gone dull green-brown
for src, dst in (("bronze_knot_col.png", "guard_knot_col.png"), ("bronze_medal_col.png", "guard_medal_col.png")):
	b = load(ARM / src)
	h, w = b.shape[:2]
	l = b.mean(2)
	l = (l - l.min()) / (l.max() - l.min() + 1e-6)
	green = np.clip((noise(h, w, 9) - 0.45) / 0.2, 0, 1) * np.clip(1.2 - l, 0, 1)  # (green in the hollows)
	brown = ramp(l, [(0, (0.08, 0.06, 0.04)), (0.6, (0.33, 0.24, 0.12)), (1, (0.55, 0.42, 0.22))])
	verd = ramp(l, [(0, (0.08, 0.12, 0.09)), (1, (0.30, 0.45, 0.36))])
	save(brown * (1 - green[..., None]) + verd * green[..., None], dst)

# ---------------------------------------------------------------- the red cloth, rotted
for src, dst in (("kingcloak_col.png", "guard_cloak_col.png"), ("kingbanner_col.png", "guard_banner_col.png"),
		("kingapron_col.png", "guard_apron_col.png")):
	c = load(ARM / src)
	h, w = c.shape[:2]
	grey = c.mean(2, keepdims=True)
	c = c * 0.55 + grey * 0.45  # (faded: half the colour gone)
	c = c * np.array([0.78, 0.66, 0.6])  # (darker, browner)
	dirt = np.clip((noise(h, w, 7) - 0.4) / 0.4, 0, 1)
	c = c * (1 - 0.45 * dirt[..., None]) + np.array([0.12, 0.09, 0.06]) * 0.45 * dirt[..., None]
	mould = (noise(h, w, 60) > 0.74) * np.clip((noise(h, w, 6) - 0.5) / 0.2, 0, 1)  # (grey-green mould spots)
	c = c * (1 - 0.6 * mould[..., None]) + np.array([0.30, 0.31, 0.24]) * 0.6 * mould[..., None]
	save(c, dst)

# ---------------------------------------------------------------- our dwarf's skin, dried out
for src, dst in (("dwarf_body_head_baked_col.jpg", "dried_head_col.jpg"), ("dwarf_body_torso_baked_col.jpg",
		"dried_torso_col.jpg"), ("dwarf_body_hand_l_baked_col.jpg", "dried_hand_l_col.jpg"),
		("dwarf_body_hand_r_baked_col.jpg", "dried_hand_r_col.jpg")):
	s = load(DW / src)
	h, w = s.shape[:2]
	l = s.mean(2)
	l = (l - np.percentile(l, 2)) / (np.percentile(l, 98) - np.percentile(l, 2) + 1e-6)
	# (the painted creases kept, pushed darker; the colour turned to old grey-brown leather)
	sk = ramp(l * 0.85 + noise(h, w, 25) * 0.15, [(0, (0.09, 0.065, 0.045)), (0.35, (0.26, 0.20, 0.14)),
		(0.7, (0.36, 0.29, 0.21)), (1, (0.44, 0.37, 0.28))])
	blot = np.clip((noise(h, w, 8) - 0.45) / 0.3, 0, 1)  # (darker sunken patches)
	sk = sk * (1 - 0.35 * blot[..., None])
	cr = noise(h, w, max(30, w // 18))
	cracks = (np.abs(cr - 0.5) < 0.012).astype(np.float32)  # (fine cracks in the dry skin)
	cracks = np.asarray(Image.fromarray((cracks * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7)),
		np.float32) / 255
	sk = sk * (1 - 0.6 * cracks[..., None])
	save(sk, dst)
# a repeating dried-skin picture (shirt and pants spots seen through the holes: wrapped on from three sides, no UVs)
T = 512
w1 = noise(T, T, 9) * 0.5 + noise(T, T, 23) * 0.3 + noise(T, T, 64) * 0.2
folds = np.abs(np.sin((noise(T, T, 6) * 9 + w1 * 3) * np.pi))  # (long wrinkles)
sk = ramp(w1 * 0.7 + folds * 0.3, [(0, (0.10, 0.07, 0.05)), (0.5, (0.27, 0.20, 0.14)), (1, (0.45, 0.37, 0.27))])
cr = np.abs(noise(T, T, 40) - 0.5) < 0.014
sk = sk * (1 - 0.6 * cr[..., None]) * (1 - 0.45 * (folds < 0.12)[..., None])
save(sk, "dried_skin_tile_col.png")

# ---------------------------------------------------------------- the two King's Captains' cloth (F988 step 4, owner Dec 4)
# (made last, with their own random numbers, so the guards' pictures above stay exactly as they were)
rng = np.random.default_rng(988)
for src, kind in (("kingcloak_col.png", "cloak"), ("kingbanner_col.png", "banner")):
	c = load(ARM / src)
	h, w = c.shape[:2]
	l = c.mean(2)
	l = (l - np.percentile(l, 2)) / (np.percentile(l, 98) - np.percentile(l, 2) + 1e-6)
	dirt = np.clip((noise(h, w, 7) - 0.45) / 0.4, 0, 1)[..., None] * 0.3
	red = ramp(l, [(0, (0.12, 0.02, 0.02)), (0.55, (0.38, 0.06, 0.05)), (1, (0.62, 0.16, 0.10))])
	save(red * (1 - dirt) + np.array([0.1, 0.06, 0.04]) * dirt, f"captain_red_{kind}_col.png")
	blue = ramp(l, [(0, (0.025, 0.03, 0.05)), (0.55, (0.08, 0.11, 0.2)), (1, (0.2, 0.26, 0.4))])
	save(blue * (1 - dirt) + np.array([0.06, 0.06, 0.06]) * dirt, f"captain_blue_{kind}_col.png")
print("king's guard pictures ->", OUT.relative_to(ROOT))
