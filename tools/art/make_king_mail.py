"""Paints the Iron King's chainmail skirt picture (F981 round 9, Nov 29).

Owner: "under that strap there is a piece of chainmail just missing". The mail hangs under his iron thigh plates,
so the gaps between the plates show rings instead of a dark hole.

Hand-painted look like the rest of his iron: chunky rings in rows, each row half a ring over, lower rows lying on
top of the row above (like fish scales), soft light from the top left, dark gaps, a few rusty rings.
Makes a tiling colour picture + bump (normal) picture:
    assets/textures/armor/kingmail_col.png, kingmail_nrm.png
Run: python3 tools/art/make_king_mail.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "textures" / "armor"
N = 512           # picture size (tiles both ways)
COLS, ROWS = 12, 16  # rings across, rows down (both divide the tile so it repeats without a seam)
R_OUT, R_IN = 0.64, 0.27  # ring size, in ring spacings (bigger than half: neighbours overlap like real mail)

rng = np.random.default_rng(981)
sx, sy = N / COLS, N / ROWS
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32) + 0.5

height = np.full((N, N), -1.0, np.float32)  # tube height of the ring on top (-1 = gap)
shade = np.zeros((N, N), np.float32)
tint = np.zeros((N, N, 3), np.float32)
ring_id = np.full((N, N), -1, np.int32)
wob = rng.normal(0, 0.035, (ROWS, COLS, 2))  # hand-made: rings sit a little off the grid
rust = rng.random((ROWS, COLS)) < 0.012  # (round 10: more read as copper dots)
bright = rng.normal(1.0, 0.08, (ROWS, COLS))

for r in range(ROWS):  # top row first: each lower row is drawn on top of the one above
	for c in range(COLS):
		cx = (c + 0.5 * (r % 2) + 0.5 + wob[r, c, 0]) * sx
		cy = (r + 0.5 + wob[r, c, 1]) * sy
		for ox in (-N, 0, N):
			for oy in (-N, 0, N):
				dx = (xx - cx - ox) / sx
				dy = (yy - cy - oy) / (sx * 0.85)  # (rings a touch squashed: they hang tilted)
				d = np.sqrt(dx * dx + dy * dy)
				on = (d < R_OUT) & (d > R_IN)
				if not on.any():
					continue
				t = (d - R_IN) / (R_OUT - R_IN)  # 0 inner edge .. 1 outer edge
				h = np.sin(t * np.pi)  # round wire
				# light from the top left: the wire's slope facing that way is bright
				ang = np.arctan2(dy, dx)
				face = np.cos(ang + 2.35) * (1 - 2 * t)  # inner and outer halves of the wire face opposite ways
				s = 0.55 + 0.45 * h + 0.35 * face
				height[on] = h[on]
				shade[on] = (s * bright[r, c])[on]
				ring_id[on] = r * COLS + c
				tint[on] = (0.42, 0.34, 0.28) if rust[r, c] else (0.4, 0.41, 0.43)

# ring edges: a dark line where one ring lies over another (reads as separate rings, not a mesh)
edge = np.zeros((N, N), bool)
for ax in (0, 1):
	edge |= ring_id != np.roll(ring_id, 1, axis=ax)
gap = height < 0

col = tint * np.clip(shade, 0.15, 1.4)[..., None]
col[edge & ~gap] *= 0.45
col[gap] = (0.13, 0.08, 0.055)  # between the rings: his brown padded leather underneath
# a soft hand-painted wash so it isn't too even: big blotches a little lighter/darker
blot = rng.normal(0, 1, (8, 8))
blot = np.array(Image.fromarray(((blot - blot.min()) / np.ptp(blot) * 255).astype(np.uint8)).resize((N, N), Image.BICUBIC),
	np.float32) / 255
col *= (0.85 + 0.3 * blot)[..., None]
col = np.clip(col, 0, 1)
Image.fromarray((col ** (1 / 1.0) * 255).astype(np.uint8)).save(OUT / "kingmail_col.png")

# bump picture from the ring heights (gaps sit low)
hgt = np.where(gap, -0.6, height)
gx = (np.roll(hgt, -1, 1) - np.roll(hgt, 1, 1)) * 2.0
gy = (np.roll(hgt, -1, 0) - np.roll(hgt, 1, 0)) * 2.0
nrm = np.stack([-gx, gy, np.ones_like(gx)], -1)  # (OpenGL style, what Blender and Godot read)
nrm /= np.linalg.norm(nrm, axis=-1, keepdims=True)
Image.fromarray(((nrm * 0.5 + 0.5) * 255).astype(np.uint8)).save(OUT / "kingmail_nrm.png")
print("saved", OUT / "kingmail_col.png", OUT / "kingmail_nrm.png")
