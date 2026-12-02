# The Kingdom Door (F1129, owner Dec 2): the huge sealed round door in the start hall, the way into the dwarf kingdom.
# Owner's picks: round stone door + copper bands, a king's crest with a keyhole, about 7 m tall, wide carved steps up to
# it, two dwarf-king statues and broken pillars round it. Cut stone (greystone), copper; carvings CUT INTO the stone.
#   blender --background --factory-startup --python builds/kingdom_door.py -- [id ...]   (none = all)
# Output: assets/models/decor/<id>.glb. Front faces -Y in Blender (= +Z in Godot).
#  kd_kingdom_door   round 2 (owner: "too blocky, make it grand"): the gateway of the concept picture, its knotwork,
#                    faces and emblems pushed out of the stone from ChatGPT sheets, glowing runes, a gold crown on top,
#                    seven steps with rails and braziers. Origin: the floor, under the
#                    door's middle, on the wall's front face (the wall goes back +Y into the rock, the steps come out -Y).
#  kd_door_wheel    the round door alone (a full wheel), so the game can push it back and roll it away to the right.
#  kd_king_statue    a dwarf king in stone (the game's dwarf, armoured, crowned) with a great hammer and a crowned shield,
#                    on a tall carved plinth. Origin bottom centre.
#  kd_pillar_broken  a fluted column standing on its base, snapped off part way up, chips round its foot.
import math
import sys
from pathlib import Path

import bmesh
import bpy
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from night_stations import B, GAME, J, kit, log, rng  # noqa: E402
from night_materials import C, sphere, _cm  # noqa: E402
from decor_nov21_a import circ, mesh, prism  # noqa: E402
from decor_nov21_th import (ARMOUR, GLYPHS, GROOVE, HEADLESS, S, STONE_DWARF, carve, curl, drum, foot, gline, group,  # noqa: E402
	palm, plinth, real_dwarf, runes, rough_chips)

CU = lambda v="b": kit.tex_mat("copper", v)  # noqa: E731
GOLD = lambda s=0.0: C((0.80 + s, 0.58 + s, 0.20), 0.38, metal=0.35)  # noqa: E731
KEYGLOW = lambda: C((1.0, 0.72, 0.3), 0.4, glow=2.2)  # noqa: E731  (a warm glow deep in the keyhole)
RUNE = lambda: C((0.30, 0.90, 0.95), 0.4, glow=2.2)  # noqa: E731  (the old words, glowing cyan)
TEAL = lambda: C((0.10, 0.72, 0.66), 0.2, glow=0.8)  # noqa: E731
VELVET = lambda: C((0.42, 0.06, 0.05), 0.9)  # noqa: E731

# Round 2 (owner Dec 2: "too blocky, make it grand"): the gateway follows the concept picture the owner OK'd
# (journey/3d/v2_hand_built/decor/kd_concept_gate.jpg). Its carvings are the ChatGPT sheets in tools/art/sheets/kingdom
# (cut by tools/art/cut_kingdom_sheets.py), pushed out of the stone as real shapes from their height pictures.
SHEETS = GAME / "tools" / "art" / "sheets" / "kingdom"

# The gateway's measures (m). Z0 = the landing the door stands on (7 steps up); R, CZ = the round door (a real circle
# cut flat at the landing, rule 5). The front of the wall is y = 0; everything carved stands out toward -Y.
Z0 = 1.4
R = 3.65
CZ = 3.3  # door centre above the landing
ZC = Z0 + CZ
RING = 1.1  # how far the arch stones reach out from the door
WALL_W, WALL_H, WALL_D = 15.6, 11.5, 1.4
LAND_Y = -2.6  # the landing's front edge
STEPS, RISE, TREAD = 7, 0.2, 0.45
STAIR_W = 7.3
PIL_IN, PIL_OUT = 5.35, 6.85
ROLL = 2 * R + 0.1  # how far the door rolls to the right to open  # x of the rune pillars and of the outer banner pillars


def _img_mat(name, tile=None, metal=0.0, rough=0.85, nstr=0.8):
	"""A material painted with a cut sheet picture (<name>_col.png) and its chisel marks (<name>_n.png)."""
	key = ("kd", name, tile)
	if key in _cm:
		return _cm[key]
	m = bpy.data.materials.new(f"kd_{name}")
	m.use_nodes = True
	nt = m.node_tree
	b = nt.nodes["Principled BSDF"]
	b.inputs["Roughness"].default_value = rough
	b.inputs["Metallic"].default_value = metal
	t = nt.nodes.new("ShaderNodeTexImage")
	t.image = bpy.data.images.load(str(SHEETS / f"{name}_col.png"), check_existing=True)
	nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
	tn = nt.nodes.new("ShaderNodeTexImage")
	tn.image = bpy.data.images.load(str(SHEETS / f"{name}_n.png"), check_existing=True)
	tn.image.colorspace_settings.name = "Non-Color"
	nm = nt.nodes.new("ShaderNodeNormalMap")
	nm.inputs["Strength"].default_value = nstr
	nt.links.new(tn.outputs["Color"], nm.inputs["Color"])
	nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
	if tile:
		m["tile"] = tile  # wrapped round boxes like the kit's textures
	_cm[key] = m
	return m


MS = lambda v="a": _img_mat(f"stone_{v}", tile=1.7)  # noqa: E731  (the kingdom's warm mauve cut stone)
CUB = lambda: _img_mat("copper_bright", tile=0.9, metal=0.3, rough=0.5)  # noqa: E731
CUO = lambda: _img_mat("copper_old", tile=0.9, metal=0.25, rough=0.6)  # noqa: E731


def _height(name):
	img = bpy.data.images.load(str(SHEETS / f"{name}_h.png"), check_existing=False)
	img.colorspace_settings.name = "Non-Color"
	w, h = img.size
	a = np.empty(w * h * 4, np.float32)
	img.pixels.foreach_get(a)
	bpy.data.images.remove(img)
	return a.reshape(h, w, 4)[..., 0]  # row 0 = the picture's bottom


def relief(name, cx, cz, w, h, yb, depth, cut=False, disc=None, rot=0.0, m=None, per_m=46, cap=140, ratio=0.4):
	"""A carved panel: the sheet picture <name> pushed out of a flat back at y = yb, up to `depth` toward -Y where its
	height picture is white. cut=True: only the shape itself (emblems, the face, the banner), its edges folded back
	into what it stands on. disc=0.48: cut round (that fraction of the width). rot: turned in its own plane (radians)."""
	H = _height(name)
	ih, iw = H.shape
	nx, nz = max(12, min(cap, int(w * per_m))), max(12, min(cap, int(h * per_m)))
	us, vs = np.linspace(0, 1, nx), np.linspace(0, 1, nz)
	hv = H[np.rint(vs * (ih - 1)).astype(int)][:, np.rint(us * (iw - 1)).astype(int)]  # [j, i]
	if disc:
		U, V = np.meshgrid((us - 0.5) * w, (vs - 0.5) * h)
		hv = np.where(np.hypot(U, V) <= disc * w, hv, 0.0)
	keep = lambda q: (not (cut or disc)) or min(q) > 0.02  # noqa: E731
	bm = bmesh.new()
	vt = [[bm.verts.new(((u - 0.5) * w, -depth * hv[j, i], (v - 0.5) * h)) for i, u in enumerate(us)] for j, v in enumerate(vs)]
	for j in range(nz - 1):
		for i in range(nx - 1):
			if keep((hv[j, i], hv[j, i + 1], hv[j + 1, i], hv[j + 1, i + 1])):
				bm.faces.new((vt[j][i], vt[j][i + 1], vt[j + 1][i + 1], vt[j + 1][i]))
	for v in [v for v in bm.verts if not v.link_faces]:
		bm.verts.remove(v)
	edge = [e for e in bm.edges if e.is_boundary]
	ret = bmesh.ops.extrude_edge_only(bm, edges=edge)
	for v in [g for g in ret["geom"] if isinstance(g, bmesh.types.BMVert)]:
		v.co.y = 0.03  # the rim folds back into the stone behind (every part touching, no gap)
	uv = bm.loops.layers.uv.new("UVMap")
	for f in bm.faces:
		for lp in f.loops:
			lp[uv].uv = (lp.vert.co.x / w + 0.5, lp.vert.co.z / h + 0.5)
	me = bpy.data.meshes.new(name)
	bm.to_mesh(me)
	bm.free()
	o = bpy.data.objects.new(name, me)
	bpy.context.scene.collection.objects.link(o)
	o.data.materials.append(m or _img_mat(name, metal=0.3 if name.startswith("emb_") else 0.0, rough=0.55 if name.startswith("emb_") else 0.85))
	for p in o.data.polygons:
		p.use_smooth = True
	o.location = (cx, yb, cz)
	o.rotation_euler = (0, rot, 0)
	if ratio < 1:
		d = o.modifiers.new("dec", "DECIMATE")
		d.ratio = ratio
	return o


def glow_cuts(cuts):
	"""Turn groove cutters into glowing ones: the cut's walls and floor take the rune glow."""
	g = RUNE()
	for c in cuts:
		c.data.materials.clear()
		c.data.materials.append(g)
	return cuts


def glyph(cx, cz, ang, s, yf, k, w=0.055, depth=0.035):
	"""One big dwarf rune standing along direction `ang` (pi/2 = upright): a stem and its branches, cut glowing."""
	nx, nz = math.cos(ang), math.sin(ang)  # along the stem
	tx, tz = nz, -nx  # across it
	P = lambda a, b: (cx + tx * a * s + nx * (b - 0.25) * s, cz + tz * a * s + nz * (b - 0.25) * s)  # noqa: E731
	cuts = gline([P(0, -0.25), P(0, 0.75)], w, yf, depth)
	cuts += gline([P(a, b) for a, b in GLYPHS[k % len(GLYPHS)]], w * 0.9, yf, depth)
	if k % 3 == 1:  # some runes have a second branch, mirrored
		cuts += gline([P(-a, b) for a, b in GLYPHS[(k * 5 + 2) % len(GLYPHS)]], w * 0.9, yf, depth)
	return glow_cuts(cuts)


def _ring_pts(r0, r1, a0, a1, zmin, n=4):
	pts = [(math.cos(a0 + (a1 - a0) * i / n) * r1, ZC + math.sin(a0 + (a1 - a0) * i / n) * r1) for i in range(n + 1)]
	pts += [(math.cos(a1 - (a1 - a0) * i / n) * r0, ZC + math.sin(a1 - (a1 - a0) * i / n) * r0) for i in range(n + 1)]
	return [(x, max(z, zmin)) for x, z in pts]


def _round_outline(r, n=64):
	return [(math.cos(2 * math.pi * k / n) * r, max(ZC + math.sin(2 * math.pi * k / n) * r, Z0)) for k in range(n)]


def _blocks(top, y0, y1, x0, x1, seed, z0=-0.02):
	"""A row of big cut-stone blocks (different stones, dark joints between), full height, on a dark core."""
	B((x1 - x0 - 0.08, (y1 - y0) - 0.06, top - z0 - 0.05), ((x0 + x1) / 2, (y0 + y1) / 2, (top + z0) / 2 - 0.01), GROOVE(), bevel=0)
	x, k = x0, seed
	while x < x1 - 0.05:
		bw = min(1.1 + 0.5 * ((k * 7) % 5) / 4.0, x1 - x)
		if x1 - (x + bw) < 0.55:
			bw = x1 - x
		B((bw - 0.02, (y1 - y0) - 0.015, top - z0), (x + bw / 2, (y0 + y1) / 2, (top + z0) / 2), MS("moss" if k % 6 == 5 else "abc"[k % 3]), bevel=0.03)
		x += bw
		k += 1


def _gable(cx, z0, w, zs, zp, y0, y1, m):
	"""A five-sided stone backing: square below zs, a pointed gable up to zp."""
	return prism([(cx - w / 2, z0), (cx + w / 2, z0), (cx + w / 2, zs), (cx, zp), (cx - w / 2, zs)], y0, y1, m)


def big_crown(cx, cy, z, r):
	"""The great crown on top of the gate: a gold band all round with eight points and ball tips, teal gems, a
	velvet cap inside."""
	n = 32
	r0 = r - 0.09
	hb = 0.42
	v, f = [], []
	for k in range(n):
		a = 2 * math.pi * k / n
		for rr, zz in ((r, z), (r, z + hb), (r0, z + hb), (r0, z)):
			v.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr, zz))
	for k in range(n):
		a, b = 4 * k, 4 * ((k + 1) % n)
		for i in range(4):
			f.append((a + i, b + i, b + (i + 1) % 4, a + (i + 1) % 4))
	band = mesh(v, f, GOLD())
	m = band.modifiers.new("bevel", "BEVEL")
	m.width, m.segments = 0.02, 2
	for zz in (z + 0.03, z + hb - 0.03):
		kit.ring(r + 0.01, 0.045, (cx, cy, zz), GOLD(0.05), seg=40)
	ph = 0.75
	for k in range(8):
		a = 2 * math.pi * k / 8 - math.pi / 2
		tall = ph * (1.1 if k % 2 == 0 else 0.7)
		hw = 0.36 if k % 2 == 0 else 0.3
		# a broad leaf-shaped point: wide shoulders, curving in to a short tip
		pt = prism([(-hw, 0), (hw, 0), (hw * 0.95, tall * 0.35), (hw * 0.55, tall * 0.62), (hw * 0.18, tall * 0.82), (0.0, tall),
			(-hw * 0.18, tall * 0.82), (-hw * 0.55, tall * 0.62), (-hw * 0.95, tall * 0.35)], -0.05, 0.05, GOLD())
		bv = pt.modifiers.new("bevel", "BEVEL")
		bv.width, bv.segments = 0.02, 2
		pt.location = (cx + math.cos(a) * (r - 0.045), cy + math.sin(a) * (r - 0.045), z + hb - 0.06)
		pt.rotation_euler = (0, 0, a + math.pi / 2)
		sphere((cx + math.cos(a) * (r - 0.045), cy + math.sin(a) * (r - 0.045), z + hb - 0.06 + tall + 0.05), 0.075 if k % 2 == 0 else 0.06, GOLD(0.06), seg=10, rings=6)
		kit.gem((cx + math.cos(a) * (r + 0.02), cy + math.sin(a) * (r + 0.02), z + hb / 2), (0.1, 0.1, 0.12) if k else (0.2, 0.14, 0.22), TEAL(), seed=k + 4)
	sphere((cx, cy, z + 0.3), 0.6, VELVET(), seg=20, rings=10)  # the cap (its lower half is inside the seat)


def brazier(x, y, z, crystal_fire):
	"""A copper bowl on three short legs: fire, or a bunch of glowing cyan crystals."""
	kit.cone(0.22, 0.46, 0.3, (x, y, z + 0.2), CUO(), verts=14)
	kit.ring(0.46, 0.04, (x, y, z + 0.35), CUB(), seg=24)
	kit.cylinder(0.25, 0.08, (x, y, z + 0.04), CUO(), verts=12)
	if crystal_fire:
		for k, (dx, dy, h, t) in enumerate(((0, 0, 0.75, (0, 0, 0)), (0.16, 0.05, 0.5, (0, 22, 0)), (-0.15, 0.06, 0.55, (0, -20, 0)),
				(0.03, -0.15, 0.45, (20, 0, 0)), (0.02, 0.17, 0.42, (-22, 0, 0)))):
			kit.crystal((x + dx, y + dy, z + 0.26), 0.085 if k else 0.12, h, RUNE(), tilt=t)
	else:
		kit.cylinder(0.4, 0.06, (x, y, z + 0.31), C((0.12, 0.07, 0.05), 0.95), verts=14)  # coals
		kit.fire_spot((x, y, z + 0.34), 0.8)  # the game burns its animated fire here (src/art/fire.gd)


# ================= models =================
def kd_kingdom_door():
	hw = WALL_W / 2
	# --- the stair: a wide landing the door stands on, seven steps down to the hall floor ---
	_blocks(Z0, LAND_Y, -0.01, -hw, hw, 1)
	for k in range(STEPS):
		y0 = LAND_Y - (STEPS - k) * TREAD
		_blocks(RISE * (k + 1), y0, y0 + TREAD - 0.01, -STAIR_W / 2, STAIR_W / 2, k * 3 + 2)
	for s_ in (-1, 1):
		for x in (5.0, 6.65):  # knot panels on the landing's front, beside the stair
			relief("knot_square", s_ * x, Z0 * 0.5, 1.15, 1.13, LAND_Y - 0.012, 0.07)
		# the stair rails: a solid stone wall up the stair's side, a coping on top
		x = s_ * (STAIR_W / 2 + 0.3)
		yb, yt = LAND_Y - STEPS * TREAD - 0.35, LAND_Y - 0.01
		slope = lambda y: RISE + (y - (LAND_Y - STEPS * TREAD)) * RISE / TREAD + 0.85  # noqa: E731
		prism([(yb, -0.02), (yt, -0.02), (yt, slope(yt)), (yb, slope(yb))], x - 0.26, x + 0.26, MS("c"), axis="x")
		L = math.hypot(yt - yb, slope(yt) - slope(yb))
		ang = math.atan2(slope(yt) - slope(yb), yt - yb)
		B((0.66, L, 0.16), (x, (yb + yt) / 2, (slope(yb) + slope(yt)) / 2 + 0.07), MS("b"), bevel=0.03, rot=(math.degrees(ang), 0, 0))
		# a post at the bottom (fire) and one on the landing (crystals), each with a knot panel
		py = LAND_Y - STEPS * TREAD - 0.6
		B((0.9, 0.9, 1.6), (x, py, 0.78), MS("a"), bevel=0.04)
		B((1.05, 1.05, 0.16), (x, py, 1.62), MS("c"), bevel=0.04)
		relief("knot_square", x, 0.85, 0.66, 0.65, py - 0.46, 0.05)
		brazier(x, py, 1.7, False)
		B((0.9, 0.9, 1.1), (x, LAND_Y + 0.55, Z0 + 0.53), MS("a"), bevel=0.04)
		B((1.05, 1.05, 0.16), (x, LAND_Y + 0.55, Z0 + 1.12), MS("c"), bevel=0.04)
		brazier(x, LAND_Y + 0.55, Z0 + 1.2, True)
	# --- the great wall the gate is carved in (big blocks: deep joints), the round opening through it ---
	wall = B((WALL_W, WALL_D, WALL_H), (0, WALL_D / 2 + 0.005, WALL_H / 2), MS("b"), bevel=0.03)
	# the round opening (a full circle: the wheel's foot stands in a groove), and the slot it rolls away into
	hole = [(math.cos(2 * math.pi * k / 64) * (R + 0.03), ZC + math.sin(2 * math.pi * k / 64) * (R + 0.03)) for k in range(64)]
	slot = [(ROLL + math.cos(math.pi * (k / 24 - 0.5)) * (R + 0.08), ZC + math.sin(math.pi * (k / 24 - 0.5)) * (R + 0.08)) for k in range(25)]
	slot += [(math.cos(math.pi * (k / 24 + 0.5)) * (R + 0.08), ZC + math.sin(math.pi * (k / 24 + 0.5)) * (R + 0.08)) for k in range(25)]
	cuts = [prism(hole, -0.05, 0.42, GROOVE())]
	# the slot is deep enough for the whole wheel with its carvings (they stand 0.16 m proud: it pushes back 0.56 m first).
	# Past the gate's right edge the slot goes on inside the cave rock (the game keeps rock there), no block of its own.
	cuts.append(prism(slot, 0.38, 1.12, GROOVE()))
	for c, z in enumerate([Z0 + 1.15 * i for i in range(1, 8)]):
		dz = z - ZC
		xa = math.sqrt(max(0.0, (R + RING + 0.1) ** 2 - dz * dz)) + 0.05 if abs(dz) < R + RING + 0.1 else 0.0
		for s_ in (-1, 1):
			cuts += gline([(s_ * max(xa, 0.05), z), (s_ * (hw - 0.02), z)], 0.03, 0, 0.035)
		for x in [1.2 + 1.55 * i + (0.7 if c % 2 else 0) for i in range(5)]:
			if x < hw - 0.3 and abs(x) > xa + 0.2:
				for s_ in (-1, 1):
					cuts += gline([(s_ * x, z + 0.03), (s_ * x, z + 1.12)], 0.03, 0, 0.035)
	carve(wall, cuts)
	# --- the arch: 17 great stones round the door, each with one glowing rune; a tall keystone ---
	n = 17
	a_lo, a_hi = math.radians(-62), math.radians(242)
	for k in range(n):
		a0 = a_lo + (a_hi - a_lo) * k / n + 0.005
		a1 = a_lo + (a_hi - a_lo) * (k + 1) / n - 0.005
		key = k == n // 2
		out = RING + (0.45 if key else 0.05 * (k % 2))
		yf = -0.55 if key else -0.38
		st = prism(_ring_pts(R + 0.06, R + out, a0 - (0.03 if key else 0), a1 + (0.03 if key else 0), Z0), 0.02, yf, MS("a" if k % 2 else "c"))
		am = (a0 + a1) / 2
		rm = R + 0.06 + out * 0.5
		if key:
			carve(st, glow_cuts(gline([(-0.45, ZC + R + 1.25), (0.45, ZC + R + 1.25)], 0.05, yf, 0.03)))
		elif ZC + math.sin(am) * rm - 0.45 > Z0:  # (none on the bottom stones: the landing would cut them off)
			carve(st, glyph(math.cos(am) * rm, ZC + math.sin(am) * rm, am, 0.5, yf, k * 7 + 3))
	# --- the rune pillars beside the arch: glowing words running up them; a guardian's face above each ---
	for s_ in (-1, 1):
		x = s_ * PIL_IN
		B((1.15, 0.6, 0.3), (x, -0.28, Z0 + 0.15), MS("c"), bevel=0.03)
		p = B((0.95, 0.46, 6.0), (x, -0.22, Z0 + 0.3 + 3.0), MS("a"), bevel=0.03)
		cuts = gline([(x - 0.33, Z0 + 0.55), (x + 0.33, Z0 + 0.55), (x + 0.33, Z0 + 6.05), (x - 0.33, Z0 + 6.05), (x - 0.33, Z0 + 0.55)], 0.03, -0.45, 0.025)
		for i in range(8):
			cuts += glyph(x, Z0 + 0.95 + i * 0.66, math.pi / 2, 0.44, -0.45, i * 5 + (s_ > 0) * 3)
		carve(p, cuts)
		B((1.15, 0.6, 0.28), (x, -0.28, Z0 + 6.44), MS("c"), bevel=0.03)
		_gable(x, Z0 + 6.6, 1.95, Z0 + 8.05, Z0 + 8.75, 0.02, -0.5, MS("b"))
		relief("face", x, Z0 + 7.58, 1.86, 1.97, -0.51, 0.34, cut=True)
	# --- the outer pillars: a tall knot panel, a red banner, a capital ---
	for s_ in (-1, 1):
		x = s_ * PIL_OUT
		B((1.7, 0.75, 0.35), (x, -0.36, Z0 + 0.175), MS("c"), bevel=0.03)
		B((1.45, 0.62, WALL_H - Z0 - 1.25), (x, -0.3, Z0 + 0.35 + (WALL_H - Z0 - 1.25) / 2), MS("a" if s_ < 0 else "b"), bevel=0.03)
		relief("knot_tall", x, Z0 + 2.4, 1.04, 3.6, -0.62, 0.08)
		relief("banner", x, Z0 + 5.7, 1.35, 2.2, -0.64, 0.05, cut=True, per_m=30)
		relief("knot_square", x, Z0 + 7.9, 1.1, 1.08, -0.62, 0.07)
		B((1.7, 0.75, 0.32), (x, -0.36, WALL_H - 0.75), MS("c"), bevel=0.03)
	# --- the frieze of knotwork across the top, the cornice, the crown on its seat ---
	B((WALL_W - 0.1, 0.5, 0.8), (0, -0.24, WALL_H - 0.55 - 0.42), MS("b"), bevel=0.03)
	for s_ in (-1, 1):
		for x in (2.5, 4.95):
			relief("knot_border", s_ * x * 0.995, WALL_H - 0.97, 2.4, 0.69, -0.5, 0.07)
	B((WALL_W + 0.4, 0.8, 0.32), (0, -0.39, WALL_H - 0.14), MS("c"), bevel=0.04)
	for s_ in (-1, 1):  # moss creeping on the cornice ends
		B((1.4, 0.82, 0.08), (s_ * 7.2, -0.39, WALL_H + 0.03), MS("moss"), bevel=0.03)
	_gable(0, WALL_H - 1.5, 2.5, WALL_H + 0.9, WALL_H + 1.35, 0.02, -0.82, MS("a"))
	relief("knot_square", 0, WALL_H + 0.1, 1.55, 1.52, -0.83, 0.08)
	rough_chips([(-6.3, -6.6, 0.03), (5.8, -6.9, 0.025), (-1.6, -6.9, 0.02), (2.4, -6.4, 0.02)])


def king_figure():
	"""A stone king: the game's dwarf in his armour, a great hammer upright in the right fist, the crowned shield on the
	left arm, a crown on his helm."""
	m, ma = S("b"), S("a")
	ms, j = real_dwarf([("upperarm_r", "Y", -74), ("lowerarm_r", "X", -82), ("upperarm_l", "Y", 70), ("lowerarm_l", "X", -78)] + curl("r") + curl("l"),
		m=STONE_DWARF, files=(HEADLESS, ARMOUR), ratio=0.12, min_verts=1200)
	g = palm(j, "r")
	x, y = g.x, g.y
	hd0 = j["Head"][0]
	top = max((o.matrix_world @ v.co).z for o in ms for v in o.data.vertices
		if abs((o.matrix_world @ v.co).x - hd0.x) < 0.12 and abs((o.matrix_world @ v.co).y - hd0.y) < 0.12)
	log((x, y, 0.0), (x, y, 1.3), 0.026, ma, seg=8, rings=3, bend=0.0, ends=False)  # the great hammer's haft
	B((0.34, 0.16, 0.16), (x, y, 1.38), ma, bevel=0.02)  # its head
	for s_ in (-1, 1):
		B((0.04, 0.18, 0.18), (x + s_ * 0.18, y, 1.38), m, bevel=0.012)  # the faces
	kit.ring(0.032, 0.009, (x, y, 1.27), m, seg=10)
	kit.cylinder(0.045, 0.03, (x, y, 0.015), m, verts=8)
	for k in (-1, 1):
		kit.ring(0.03, 0.008, (x, y, g.z + k * 0.07), m, seg=10)
	# round shield on the left forearm, a crown cut into it
	c = (j["lowerarm_l"][0] + j["hand_l"][0]) / 2
	sx, sy, sz = c.x + 0.03, c.y - 0.12, c.z - 0.02
	sh = kit.cylinder(0.27, 0.045, (sx, sy, sz), m, rot=(90, 0, 0), verts=28, bevel=0.008)
	cz = sz - 0.06
	carve(sh, gline([(sx - 0.12, cz), (sx + 0.12, cz), (sx + 0.13, cz + 0.13), (sx + 0.06, cz + 0.06), (sx, cz + 0.16),
		(sx - 0.06, cz + 0.06), (sx - 0.13, cz + 0.13), (sx - 0.12, cz)], 0.012, sy - 0.0225, 0.008))
	kit.ring(0.265, 0.016, (sx, sy - 0.02, sz), ma, rot=(90, 0, 0), seg=28)
	for k in range(8):
		a = 2 * math.pi * k / 8 + 0.2
		kit.rivet((sx + math.cos(a) * 0.22, sy - 0.022, sz + math.sin(a) * 0.22), ma, r=0.012)
	B((0.06, 0.12, 0.05), (sx - 0.02, (sy + c.y) / 2 + 0.01, sz + 0.02), ma, bevel=0.01)
	# the crown on his helm: a band and five points all round
	cx, cy_, cr = hd0.x, hd0.y - 0.01, 0.15
	kit.cylinder(cr, 0.07, (cx, cy_, top - 0.03), ma, verts=16, bevel=0.008)  # sits down over the helm top
	for k in range(5):
		a = 2 * math.pi * k / 5 - math.pi / 2
		px, py = cx + math.cos(a) * cr * 0.92, cy_ + math.sin(a) * cr * 0.92
		kit.cone(0.045, 0.008, 0.13, (px, py, top + 0.06), ma, verts=6)


def kd_door_wheel():
	"""The round door itself, its own model so the game can move it: a full stone wheel (its bottom stands in a groove
	under the landing). Opening (owner, Dec 2): the key goes in, the wheel pushes back 0.56 m, then rolls 7.4 m to the
	right into the slot in the wall. Built where it sits in the gate (save keeps the gate's origin); its middle is at
	x 0, z ZC, its front face y 0.14."""
	dy = 0.14
	disc = kit.cylinder(R - 0.02, 0.36, (0, dy + 0.18, ZC), MS("c"), rot=(90, 0, 0), verts=72, bevel=0.0)
	cuts = []
	for k in range(8):  # the door is laid of great wedge stones
		a = 2 * math.pi * k / 8
		cuts += gline([(math.cos(a) * 1.85, ZC + math.sin(a) * 1.85), (math.cos(a) * (R - 0.45), ZC + math.sin(a) * (R - 0.45))], 0.035, dy, 0.03)
	carve(disc, cuts)
	# the copper rim with square brackets round it
	for k in range(40):
		a0, a1 = 2 * math.pi * k / 40, 2 * math.pi * (k + 1) / 40
		prism(_ring_pts(R - 0.5, R - 0.06, a0 + 0.003, a1 - 0.003, -99, n=1), dy + 0.01, dy - 0.08, CUO())
	for k in range(12):
		a = math.pi / 2 + 2 * math.pi * k / 12
		x, z = math.cos(a) * (R - 0.28), ZC + math.sin(a) * (R - 0.28)
		relief("emb_bracket", x, z, 0.56, 0.56, dy - 0.09, 0.07, cut=True, rot=-(a - math.pi / 2))
	# copper bands from the knot ring out to the rim, riveted
	for k in range(8):
		a = math.pi / 8 + 2 * math.pi * k / 8
		r0, r1 = 1.95, R - 0.5
		rm = (r0 + r1) / 2
		B((r1 - r0, 0.07, 0.26), (math.cos(a) * rm, dy - 0.03, ZC + math.sin(a) * rm), CUB(), bevel=0.02, rot=(0, -math.degrees(a), 0))
		for t in (0.2, 0.5, 0.8):
			rr = r0 + (r1 - r0) * t
			kit.rivet((math.cos(a) * rr, dy - 0.07, ZC + math.sin(a) * rr), CUO(), r=0.05)
	# the king's crest: the knot ring, the crown over the crossed hammer and pick, the lock plate below
	relief("knot_ring", 0, ZC, 4.1, 3.86, dy - 0.012, 0.14, disc=0.47)
	relief("emb_crown", 0, ZC + 1.05, 1.5, 1.06, dy - 0.1, 0.2, cut=True)
	relief("emb_hammerpick", 0, ZC - 0.35, 1.75, 1.59, dy - 0.1, 0.2, cut=True)
	relief("emb_keyhole", 0, ZC - 2.55, 0.84, 0.87, dy - 0.012, 0.13, cut=True)
	B((0.2, 0.03, 0.42), (0, dy - 0.005, ZC - 2.57), KEYGLOW(), bevel=0)  # the glow behind the keyhole


def kd_king_statue():
	body, top = plinth(2.3, 1.7, 1.0)
	carve(body, runes(-0.9, 0.9, 0.55, -0.85, h=0.14, w=0.025, gap=0.13, depth=0.02))
	group(king_figure, at=(0, 0.05, top - 0.01), scale=2.6)


def kd_pillar_broken():
	foot((1.3, 1.3, 0.14), (0, 0, 0.07), tone=S("c"), bevel=0.03)
	B((1.1, 1.1, 0.22), (0, 0, 0.14 + 0.11), S("a"), bevel=0.025)
	z = 0.36
	for i, L in enumerate((1.3, 1.25, 0.7)):
		d = group(lambda: drum(L, 0.45, S("b" if i % 2 else "c")), at=(0, 0, z + L / 2), rot=(0, 90, i * 13))
		z += L + 0.012  # a thin seam between drums (no shared face)
	# the jagged snapped top of the last drum
	for k in range(7):
		a = 2 * math.pi * k / 7
		kit.gem((math.cos(a) * 0.28, math.sin(a) * 0.28, z - 0.02 + 0.08 * ((k * 3) % 4) / 3), (0.16, 0.14, 0.14 + 0.05 * (k % 3)), S("b"), seed=10 + k)
	rough_chips([(0.9, -0.3, 0.04), (-0.8, 0.5, 0.035), (0.4, 0.85, 0.03), (-0.6, -0.8, 0.03)])


MODELS = {k: v for k, v in globals().items() if k.startswith("kd_") and callable(v)}

if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	outdir = GAME / "assets" / "models" / "decor"
	jdir = GAME / "journey" / "3d" / "v2_hand_built" / "decor"
	outdir.mkdir(parents=True, exist_ok=True)
	jdir.mkdir(parents=True, exist_ok=True)
	for name in args or list(MODELS):
		rng.seed(sum(map(ord, name)))
		kit.reset()
		_cm.clear()
		try:
			MODELS[name]()
			kit.save(str(outdir / f"{name}.glb"), str(jdir / f"{name}.png"), tex_size=1024 if name in ("kd_kingdom_door", "kd_door_wheel") else 256,
				recenter=(name not in ("kd_kingdom_door", "kd_door_wheel")))
			print(f"MODEL_OK {name}")
		except Exception as e:
			import traceback
			traceback.print_exc()
			print(f"MODEL_FAILED {name}: {e!r}")
