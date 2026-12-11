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
#  kd_king_statue    round 2: the concept's stone king (robe with gold inlay, fists on a head-down hammer, carved face,
#                    braids, crown) on a knot-panel plinth. Origin bottom centre.
#  kd_pillar_broken  round 2: squared drums with gold bands, snapped off, the top piece lying beside it.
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
WALL_W, WALL_H, WALL_D = 15.6, 11.5, 2.3
DOOR_T = 1.1  # the door wheel's thickness (owner Dec 2: 0.36 m 'looks like a pancake')
PUSH = 0.56  # how far the wheel pushes back before it rolls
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
	cuts = [prism(hole, -0.05, 0.75, GROOVE())]  # deep: the wheel's thick edge shows in the opening
	# F1131: the way through to the Great Hall behind (the same circle, cut flat at the landing: no groove to trip on)
	a0 = math.asin((Z0 - ZC) / (R + 0.03))
	way = [(math.cos(a0 + (math.pi - 2 * a0) * k / 48) * (R + 0.03), ZC + math.sin(a0 + (math.pi - 2 * a0) * k / 48) * (R + 0.03)) for k in range(49)]
	cuts.append(prism(way, 0.7, WALL_D + 0.06, GROOVE()))
	# the slot is deep enough for the whole wheel with its carvings (they stand 0.16 m proud: it pushes back PUSH first).
	# Past the gate's right edge the slot goes on inside the cave rock (the game keeps rock there), no block of its own.
	# it stops 15 cm short of the wall's end, so the end stays solid stone (owner Dec 2: the cut showed from the side)
	slot = [(min(x, hw - 0.15), z) for x, z in slot]
	cuts.append(prism(slot, 0.38, 0.14 + DOOR_T + PUSH + 0.08, GROOVE()))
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


def kd_door_wheel():
	"""The round door itself, its own model so the game can move it: a full stone wheel (its bottom stands in a groove
	under the landing). Opening (owner, Dec 2): the key goes in, the wheel pushes back 0.56 m, then rolls 7.4 m to the
	right into the slot in the wall. Built where it sits in the gate (save keeps the gate's origin); its middle is at
	x 0, z ZC, its front face y 0.14."""
	dy = 0.14
	disc = kit.cylinder(R - 0.02, DOOR_T, (0, dy + DOOR_T / 2, ZC), MS("c"), rot=(90, 0, 0), verts=72, bevel=0.0)
	cuts = []
	for k in range(8):  # the door is laid of great wedge stones
		a = 2 * math.pi * k / 8
		cuts += gline([(math.cos(a) * 1.85, ZC + math.sin(a) * 1.85), (math.cos(a) * (R - 0.45), ZC + math.sin(a) * (R - 0.45))], 0.035, dy, 0.03)
	carve(disc, cuts)
	for t in (0.3, 0.72):  # two copper tyres round its thick edge, riveted (they stay inside the opening's 3 cm gap)
		kit.cylinder(R + 0.01, 0.13, (0, dy + DOOR_T * t, ZC), CUB(), rot=(90, 0, 0), verts=72, bevel=0.01)
		for k in range(24):
			a = 2 * math.pi * k / 24
			kit.rivet((math.cos(a) * (R + 0.015), dy + DOOR_T * t, ZC + math.sin(a) * (R + 0.015)), CUO(), r=0.035)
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


def loft(rings, m, caps=True):
	"""A solid through rings of points (each ring the same count, going round the same way): robes, bodies, drums.
	The ends are closed with a fan to a middle point, so an uneven (broken) end still shades right."""
	n, v, f = len(rings[0]), [p for r in rings for p in r], []
	for k in range(len(rings) - 1):
		f += [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for i in range(n)]
	if caps:
		for k, rev in ((0, True), (len(rings) - 1, False)):
			r = rings[k]
			v.append(tuple(sum(p[a] for p in r) / n for a in range(3)))
			c = len(v) - 1
			f += [((k * n + (i + 1) % n, k * n + i, c) if rev else (k * n + i, k * n + (i + 1) % n, c)) for i in range(n)]
	return mesh(v, f, m)


def oval(cx, cy, z, rx, ry, n=24, wob=0.0, lobes=0, amp=0.0, ph=0.0):
	"""One ring round (cx, cy) at height z; lobes/amp give it the soft folds of cloth."""
	out = []
	for i in range(n):
		a = 2 * math.pi * i / n
		k = 1 + amp * math.cos(lobes * a + ph) + J(wob)
		out.append((cx + math.cos(a) * rx * k, cy + math.sin(a) * ry * k, z))
	return out


def blob(c, r, m, n=10, sq=(1.0, 1.0, 1.0)):
	"""A rough round lump (an elbow, a braid knot): never a perfect ball."""
	cx, cy, cz = c
	rings = []
	for j in range(1, 6):
		t = math.pi * j / 6
		rings.append(oval(cx, cy, cz - math.cos(t) * r * sq[2], math.sin(t) * r * sq[0], math.sin(t) * r * sq[1], n=n, wob=0.05))
	return loft(rings, m)


def fist(c, m, grip=True):
	"""A big stone fist: a rounded block with four finger ridges across the front and a thumb on top."""
	x, y, z = c
	B((0.44, 0.34, 0.3), (x, y, z), m, bevel=0.07)
	for i in range(4):
		B((0.1, 0.06, 0.24), (x - 0.15 + 0.1 * i, y - 0.17, z - 0.01 + J(0.01)), m, bevel=0.03)
	B((0.2, 0.12, 0.09), (x + (0.1 if grip else -0.1), y - 0.08, z + 0.15), m, bevel=0.035)


def _pixels(name, kind):
	"""A cut sheet picture as an array (row 0 = the picture's bottom): kind 'col' gives RGB 0..1, 'h' the height."""
	img = bpy.data.images.load(str(SHEETS / f"{name}_{kind}.png"), check_existing=False)
	img.colorspace_settings.name = "Non-Color"
	w, h = img.size
	a = np.empty(w * h * 4, np.float32)
	img.pixels.foreach_get(a)
	bpy.data.images.remove(img)
	a = a.reshape(h, w, 4)
	return a[..., :3] if kind == "col" else a[..., 0]


def _smooth(a, k):
	return np.convolve(np.pad(a, k, mode="edge"), np.ones(2 * k + 1) / (2 * k + 1), "valid")


def _runs(row):
	"""The (start, end) of every solid stretch in one row of an outline."""
	d = np.diff(np.concatenate([[0], row.astype(np.int8), [0]]))
	return list(zip(np.where(d == 1)[0], np.where(d == -1)[0]))


def _save_img(name, arr):
	h, w = arr.shape[:2]
	img = bpy.data.images.new(name, w, h, alpha=False)
	img.colorspace_settings.name = "Non-Color"
	img.pixels.foreach_set(np.dstack([arr, np.ones((h, w, 1))]).astype(np.float32).ravel())
	img.filepath_raw = str(SHEETS / f"{name}.png")
	img.file_format = "PNG"
	img.save()
	bpy.data.images.remove(img)


def king_carved(P, Hm=4.0, depth=0.3, nt=360, nz=320):
	"""The king, carved the way the face was (owner Dec 2), from ChatGPT's front, side and back pictures
	(tools/art/cut_kingdom_sheets.py king_views). Each slice of him is an oval: as wide as the front picture and as deep
	as the side picture at that height. Every spot round the oval is carved by the pictures that look most straight at
	it (front, left side, back, right side), fading smoothly from one to the next, so there is no line where two
	pictures meet (round 6 had one down each side). His colour is painted the same way into one wrap-round picture
	(king_wrap_col.png, made here). The hammer is not carved from the pictures: it is built for real, straight, in front."""
	V = {}
	for v in ("front", "side", "back"):
		Hh = _pixels(f"king_{v}", "h")
		V[v] = (Hh, _pixels(f"king_{v}", "col"), Hh.shape[0] / Hm)  # height, colour, pixels per metre
	zs = np.linspace(0, Hm, nz)

	def rowof(v, z):
		n = V[v][0].shape[0]
		return np.clip(np.rint(z / Hm * (n - 1)), 0, n - 1).astype(int)

	# how wide (front picture) and how deep (side picture: only his body, the biggest stretch, not the hammer)
	Hf, _, pf = V["front"]
	cols = np.arange(Hf.shape[1])
	a = np.array([np.abs(cols[r > 0.02] - Hf.shape[1] / 2).max() if (r > 0.02).any() else 2.0 for r in Hf[rowof("front", zs)]]) / pf
	Hs, _, ps = V["side"]
	body, ham = [], []
	for r in Hs:
		rs = _runs(r > 0.02) or [(0, 1)]
		big = max(rs, key=lambda q: q[1] - q[0])
		body.append(big)
		ham.append([q for q in rs if q[1] <= big[0] and q[1] - q[0] > 3])  # stretches in front of him: the hammer
	body = np.array(body, float)
	cs = float(np.median((body[:, 0] + body[:, 1]) / 2))  # the side picture's column that is his middle (y 0)
	yf = (body[rowof("side", zs), 0] - cs) / ps
	yb = (body[rowof("side", zs), 1] - cs) / ps
	k = max(2, nz // 45)
	a = np.maximum(_smooth(a, k), 0.04)
	cy = _smooth((yf + yb) / 2, k)
	b = np.maximum(_smooth((yb - yf) / 2, k), 0.04)

	TH = {"front": 0.0, "sideL": math.pi / 2, "back": math.pi, "sideR": -math.pi / 2}

	def look(th, z, x, y, what):
		"""Blend the four pictures at these spots (arrays): what 0 = height, 1 = colour."""
		tot, acc = 0.0, 0.0
		# F1346 (owner Dec 11: "the statues have two faces, AI slop"): the side picture is his face in profile (eye,
		# nose, moustache), and it carved a second face onto his cheek. Over the head and beard (upper half) the side
		# picture now only carves the back half of him; the front picture alone carves the whole front, round to the ears.
		head = np.clip((z / Hm - 0.45) / 0.05, 0.0, 1.0) * np.clip((0.875 - z / Hm) / 0.03, 0.0, 1.0)  # face + beard, not the helm
		front_half = np.clip((0.1 - np.cos(th)) / 0.3, 0.0, 1.0)  # 0 on the front half, 1 from just behind the ears
		for key, tv in TH.items():
			w = np.maximum(0.0, np.cos(th - tv)) ** 10  # a narrow blend: wide ones showed both pictures' features (ghosts)
			if key == "front":
				w = (1 - head) * w + head * np.maximum(0.0, np.cos(th - tv))  # wide over the head: it reaches the ears
			elif key.startswith("side"):
				w = w * (1 - head + head * front_half)
			v = "side" if key.startswith("side") else key
			Hh, Cc, p = V[v]
			c = Hf.shape[1] / 2 + x * p if v == "front" else (Hh.shape[1] / 2 - x * p if v == "back" else cs + y * p)
			c = np.clip(np.rint(c), 0, Hh.shape[1] - 1).astype(int)
			r = rowof(v, z)
			s = Hh[r, c] if what == 0 else Cc[r, c]
			tot = tot + w
			acc = acc + (w[..., None] * s if what else w * s)
		return acc / (tot[..., None] if what else tot)

	# --- the carved body ---
	th = np.linspace(-math.pi, math.pi, nt, endpoint=False)
	TT, ZZ = np.meshgrid(th, zs)
	A, Bb, CY = a[:, None], b[:, None], cy[:, None]
	X, Y = A * np.sin(TT), CY - Bb * np.cos(TT)
	nx_, ny_ = np.sin(TT) / A, -np.cos(TT) / Bb
	ln = np.hypot(nx_, ny_)
	sink = np.minimum(depth * (1 - look(TT, ZZ, X, Y, 0)), 0.7 * np.minimum(A, Bb))  # never through the middle (thin helm top)
	X, Y = X - nx_ / ln * sink, Y - ny_ / ln * sink
	Zv = np.where(ZZ == 0, -0.03, ZZ)  # sunk 3 cm into the plinth's moss (no two faces in one place)
	verts = [(float(X[j, i]), float(Y[j, i]), float(P + Zv[j, i])) for j in range(nz) for i in range(nt)]
	faces, uvs = [], []
	for j in range(nz - 1):
		for i in range(nt):
			i2 = (i + 1) % nt
			faces.append((j * nt + i, j * nt + i2, (j + 1) * nt + i2, (j + 1) * nt + i))
			u0, u1 = i / nt, (i + 1) / nt
			v0, v1 = j / (nz - 1), (j + 1) / (nz - 1)
			uvs += [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
	for j, rev in ((0, True), (nz - 1, False)):  # the top of the helm and the foot, closed with a fan
		verts.append((float(X[j].mean()), float(Y[j].mean()), float(P + Zv[j, 0] + (0.02 if j else 0))))
		c = len(verts) - 1
		vv = j / (nz - 1)
		for i in range(nt):
			i2 = (i + 1) % nt
			faces.append((j * nt + i2, j * nt + i, c) if rev else (j * nt + i, j * nt + i2, c))
			uvs += [((i + 0.5) / nt, vv)] * 3
	me = bpy.data.meshes.new("king")
	me.from_pydata(verts, [], faces)
	uvl = me.uv_layers.new(name="UVMap")
	uvl.data.foreach_set("uv", np.array(uvs, np.float32).ravel())
	# --- his paint, wrapped round in one picture (u round him, v up), and its chisel marks ---
	TU, ZU = np.meshgrid(np.linspace(-math.pi, math.pi, 2048, endpoint=False), np.linspace(0, Hm, 1024))
	au, bu, cu = np.interp(ZU, zs, a), np.interp(ZU, zs, b), np.interp(ZU, zs, cy)
	col = look(TU, ZU, au * np.sin(TU), cu - bu * np.cos(TU), 1)
	_save_img("king_wrap_col", col)
	lum = col.mean(axis=2)
	blur = lum.copy()
	for ax in (0, 1):  # a soft copy (three box blurs) to take away: what is left is the fine chisel work
		for _ in range(3):
			blur = (np.roll(blur, 2, ax) + np.roll(blur, 1, ax) + blur + np.roll(blur, -1, ax) + np.roll(blur, -2, ax)) / 5
	fine = lum - blur
	gy, gx = np.gradient(fine)
	nxm, nym = -gx * 7.0, -gy * 7.0
	l2 = np.sqrt(nxm ** 2 + nym ** 2 + 1)
	_save_img("king_wrap_n", np.dstack([(nxm / l2 + 1) / 2, (nym / l2 + 1) / 2, (1 / l2 + 1) / 2]))
	o = bpy.data.objects.new("king", me)
	bpy.context.scene.collection.objects.link(o)
	o.data.materials.append(_img_mat("king_wrap", nstr=1.0))
	for p_ in o.data.polygons:
		p_.use_smooth = True
	d = o.modifiers.new("dec", "DECIMATE")
	d.ratio = 0.33
	# --- the hammer, built for real: where the side picture shows it, standing head-down in front of him ---
	zr = lambda j: j / (Hs.shape[0] - 1) * Hm  # noqa: E731
	haft = [((q[0] + q[1]) / 2, q[1] - q[0], zr(j)) for j, qs in enumerate(ham) for q in qs]
	mid = [h for h in haft if 0.18 * Hm < h[2] < 0.5 * Hm]
	hy = (float(np.median([h[0] for h in mid])) - cs) / ps if mid else float(cy[nz // 3] - b[nz // 3] - 0.15)
	hr = float(np.clip(np.median([h[1] for h in mid]) / ps / 2, 0.08, 0.13)) if mid else 0.1
	top = max([h[2] for h in haft if h[2] < 0.75 * Hm] or [0.58 * Hm])  # where his fists close round it
	low = [h for h in haft if h[2] < 0.22 * Hm and h[1] / ps > 4 * hr]
	hh = max([h[2] for h in low] or [0.55])
	hd = float(np.clip(np.median([h[1] for h in low]) / ps, 0.4, 0.7)) if low else 0.52
	hw = 2.1 * hd
	print(f"king hammer (before the fist fit): haft y {hy:.2f} r {hr:.2f} up to {top:.2f}, head {hw:.2f} x {hd:.2f} x {hh:.2f}")
	hz = P + hh / 2 - 0.02
	B((hw, hd, hh), (0, hy, hz), MS("a"), bevel=0.06)
	relief("knot_square", 0, hz, hh * 0.78, hh * 0.78, hy - hd / 2 - 0.004, 0.05)
	for s_ in (-1, 1):  # copper bands round both ends of the head
		B((0.13, hd + 0.05, hh + 0.05), (s_ * (hw / 2 - 0.12), hy, hz), CUB(), bevel=0.02)
		for zz in (hz - hh * 0.28, hz + hh * 0.28):
			kit.rivet((s_ * (hw / 2 - 0.12), hy - hd / 2 - 0.03, zz), CUO(), r=0.03)
	# the haft runs up INTO his fists (they are the front of his body at that height), and ends inside them
	jt = int(np.argmin(np.abs(zs - (top - 0.15))))
	hy = max(hy, float(cy[jt] - b[jt]) + hr + 0.08)
	top -= 0.12
	L = top - (hh - 0.05)
	kit.cylinder(hr, L, (0, hy, P + hh - 0.05 + L / 2), MS("c"), verts=10, bevel=0.01)
	for f_ in (0.08, 0.5, 0.9):  # copper rings up the haft
		kit.cylinder(hr + 0.03, 0.1, (0, hy, P + hh + f_ * (top - hh)), CUB(), verts=12, bevel=0.01)


def kd_king_statue():
	"""Round 2 (owner Dec 2: 'statues blocky and not correct'): the concept's stone king. A long robe with gold-inlaid
	folds, a belt with a knot buckle, broad shoulder plates, both fists stacked on a great hammer standing head-down on
	the plinth, the carved guardian face (helm band, braided beard) and a broad gold crown."""
	P = 1.45  # plinth top
	B((3.0, 2.8, 0.3), (0, 0, 0.15), MS("c"), bevel=0.04)
	B((2.6, 2.4, 0.97), (0, 0, 0.78), MS("a"), bevel=0.04)
	relief("knot_square", 0, 0.79, 0.86, 0.85, -1.2, 0.06)
	for s_ in (-1, 1):
		relief("knot_tall", s_ * 0.85, 0.79, 0.34, 0.75, -1.2, 0.05)
	B((2.8, 2.6, 0.2), (0, 0, P - 0.1), MS("moss"), bevel=0.04)
	if (SHEETS / "king_front_h.png").exists():
		# Round 7 (owner Dec 2: "use the same thing we used for the face for the entire statue"; then "two sides, the
		# hammer looks slapped on"): the whole king is carved from ChatGPT's front, side and back pictures, blended
		# round him; a real hammer. (A full picture-to-3D carving was tried first: Play-Doh, as the model rules warn.)
		king_carved(P)
		return
	yc = 0.15

	def rr(z):
		t = (z - P) / 1.75
		return 1.02 - 0.18 * t, 0.84 - 0.2 * t

	# the robe: soft folds, gold hem, gold lines down the front and a zig-zag band across
	zs = [P + 0.01, P + 0.12, P + 0.6, P + 1.2, P + 1.75]
	loft([oval(0, yc, z, *rr(z), n=36, lobes=7, amp=0.05, ph=0.3) for z in zs], MS("b"))
	loft([oval(0, yc, z, rr(z)[0] + 0.07, rr(z)[1] + 0.07, n=36) for z in (P + 0.03, P + 0.17)], CUB())

	def on_robe(a, z, off=0.035):
		rx, ry = rr(z)
		k = 1 + 0.05 * math.cos(7 * a + 0.3)
		return (math.cos(a) * (rx * k + off), yc + math.sin(a) * (ry * k + off), z)

	# a carved knot panel hangs down the robe front, leaning back with the robe
	tab = relief("knot_tall", 0, P + 0.95, 0.62, 1.45, -0.625, 0.06)
	bend(tab, shear=0.2 / 1.75)
	# the cloak: a heavy stone cape from the shoulders down the back to the plinth, in folds
	def cape(z, rx, ry):
		out = [(math.cos(a_) * rx * (1 + 0.04 * math.cos(9 * a_)), yc + math.sin(a_) * ry * (1 + 0.04 * math.cos(9 * a_)), z)
			for a_ in [-0.3 + (math.pi + 0.6) * i / 30 for i in range(31)]]
		return out + [(x * (rx - 0.09) / rx, yc + (y - yc) * (ry - 0.09) / ry, z) for x, y, z in reversed(out)]
	loft([cape(z, rx, ry) for z, rx, ry in ((P + 0.05, 1.15, 0.98), (P + 1.0, 1.1, 0.92), (P + 2.2, 1.06, 0.84), (P + 3.08, 0.98, 0.78))], MS("c"))
	# belt and buckle
	loft([oval(0, yc, z, 0.9, 0.71, n=28, wob=0.01) for z in (P + 1.7, P + 2.0)], MS("c"))
	relief("knot_square", 0, P + 1.85, 0.42, 0.42, yc - 0.69, 0.06)
	for k in range(9):
		a_ = -math.pi / 2 + (k - 4) * 0.27
		if k != 4:
			kit.rivet((math.cos(a_) * 0.91, yc + math.sin(a_) * 0.72, P + 1.85), CUB(), r=0.035)
	for s_ in (-1, 1):  # a pouch on each hip, with a copper flap
		B((0.3, 0.2, 0.32), (s_ * 0.78, yc - 0.42, P + 1.52), MS("b"), bevel=0.05, rot=(0, 0, s_ * 38))
		B((0.32, 0.22, 0.1), (s_ * 0.79, yc - 0.43, P + 1.66), CUB(), bevel=0.03, rot=(0, 0, s_ * 38))
	# the body up to the shoulders
	T = [(P + 1.98, 0.86, 0.66), (P + 2.5, 0.98, 0.74), (P + 2.95, 0.95, 0.72), (P + 3.2, 0.62, 0.52)]
	loft([oval(0, yc, z, rx, ry, n=28, wob=0.01) for z, rx, ry in T], MS("a"))
	# broad shoulder plates with a gold rim and rivets
	for s_ in (-1, 1):
		sx = s_ * 0.86
		rings = [oval(sx + s_ * 0.03, yc, P + 2.72, 0.42, 0.5, n=20),
			oval(sx + s_ * 0.02, yc, P + 2.98, 0.4, 0.48, n=20),
			oval(sx, yc, P + 3.14, 0.28, 0.36, n=20), oval(sx - s_ * 0.02, yc, P + 3.21, 0.1, 0.14, n=20)]
		loft(rings, MS("c"))
		loft([oval(sx + s_ * 0.03, yc, z, 0.45, 0.53, n=20) for z in (P + 2.7, P + 2.8)], CUB())
		for k in range(5):
			a = -math.pi / 2 + s_ * (k - 2) * 0.35
			kit.rivet((sx + math.cos(a) * 0.39, yc + math.sin(a) * 0.46, P + 3.02), CUB(), r=0.035)
	# the great hammer, head down on the plinth, both fists on top of the haft
	hy = -0.9
	B((1.0, 0.6, 0.62), (0, hy, P + 0.31), MS("c"), bevel=0.05)
	relief("knot_square", 0, P + 0.31, 0.5, 0.5, hy - 0.3, 0.05)
	for s_ in (-1, 1):
		B((0.14, 0.72, 0.74), (s_ * 0.55, hy, P + 0.32), MS("a"), bevel=0.04)
		B((0.07, 0.64, 0.66), (s_ * 0.41, hy, P + 0.31), CUB(), bevel=0.015)
	zf1, zf2 = P + 2.07, P + 2.43  # the lower fist round the haft, the upper one on the pommel
	log((0, hy, P + 0.6), (0, hy, zf2 - 0.12), 0.095, MS("b"), seg=8, rings=3, bend=0.0, ends=False)
	for z in (P + 0.72, P + 1.1, P + 1.55):
		kit.cylinder(0.12, 0.08, (0, hy, z), CUB(), verts=10, bevel=0.01)
	kit.cylinder(0.16, 0.1, (0, hy, zf2 - 0.17), CUB(), verts=10, bevel=0.015)  # the pommel
	fist((0, hy - 0.02, zf1), MS("b"))
	fist((0, hy - 0.03, zf2), MS("b"), grip=False)
	for s_, zf in ((-1, zf1), (1, zf2)):
		sh, el, wr = (s_ * 0.95, yc - 0.05, P + 2.85), (s_ * 1.0, yc - 0.42, P + 2.1), (s_ * 0.22, hy + 0.02, zf)
		log(sh, el, 0.27, MS("a"), seg=10, rings=3, bend=0.0, ends=False, r1=0.24)
		blob(el, 0.25, MS("a"))
		log(el, wr, 0.23, MS("a"), seg=10, rings=3, bend=0.0, ends=False, r1=0.2)
		w = tuple(wr[i] + (el[i] - wr[i]) * 0.22 for i in range(3))
		w2 = tuple(wr[i] + (el[i] - wr[i]) * 0.42 for i in range(3))
		log(w, w2, 0.25, CUB(), seg=10, rings=1, bend=0.0, ends=True)  # the arm-ring
	# the head: the carved face (brow band, ears, ringed braids) BENT ROUND onto a real round head, so from the side it
	# is a head, not a plate; a stone helm over the top, long hair down the back (owner Dec 2: no crown)
	hz = P + 3.36
	hc = -0.02  # the head's middle sits right behind the face (not far back: no long head)
	face = relief("kingface", 0, hz, 1.4, 1.58, hc - 0.58, 0.32, cut=True, per_m=100, cap=150)
	bend(face, wrap=0.58)
	loft([oval(0, hc, z, rx, ry, n=24, wob=0.015) for z, rx, ry in
		((hz - 0.62, 0.3, 0.3), (hz - 0.4, 0.46, 0.48), (hz - 0.1, 0.56, 0.58), (hz + 0.2, 0.6, 0.62), (hz + 0.5, 0.6, 0.62))], MS("b"))
	loft([oval(0, hc, z, rx, ry, n=24, wob=0.01) for z, rx, ry in
		((hz + 0.47, 0.64, 0.64), (hz + 0.8, 0.58, 0.58), (hz + 1.0, 0.43, 0.43), (hz + 1.12, 0.15, 0.15))], MS("a"))
	loft([oval(0, hc, z, r_, r_, n=24) for z, r_ in ((hz + 0.42, 0.66), (hz + 0.47, 0.73), (hz + 0.58, 0.71), (hz + 0.62, 0.64))], CUB())  # the brim stands out
	for k in range(10):
		a_ = math.pi * 2 * k / 10 + 0.31
		kit.rivet((math.cos(a_) * 0.73, hc + math.sin(a_) * 0.73, hz + 0.52), CUO(), r=0.03)
	for k in range(5):  # a raised comb over the helm, front to back
		t = (k - 2) / 2.4
		blob((0, hc + t * 0.5, hz + 0.96 - 0.2 * t * t), 0.09, CUB(), n=8, sq=(0.7, 1.4, 0.9))
	# the hair: a rounded mane that hugs the back of the head, then flows down and tapers onto the cape (no box)
	loft([oval(0, hc + dy, z, rx, ry, n=36, lobes=13, amp=0.11, ph=0.2) for z, dy, rx, ry in
		((P + 2.55, 0.5, 0.22, 0.14), (P + 2.8, 0.44, 0.36, 0.22), (hz - 0.5, 0.36, 0.48, 0.3), (hz - 0.2, 0.3, 0.56, 0.36),
		 (hz + 0.15, 0.24, 0.6, 0.4), (hz + 0.45, 0.18, 0.56, 0.38), (hz + 0.6, 0.14, 0.42, 0.28))], MS("b"))
	kit.cylinder(0.14, 0.12, (0, hc + 0.58, P + 2.72), CUB(), rot=(90, 0, 0), verts=10, bevel=0.01)  # the hair clasp


def bend(o, wrap=None, shear=0.0):
	"""Bend a flat carved panel: wrap=r rolls it round an upright post of radius r (a face onto a head); shear leans it
	back as it goes up (a panel lying on a sloping robe)."""
	for v in o.data.vertices:
		x, y, z = v.co
		if wrap:
			t, r = x / wrap, wrap - y
			x, y = r * math.sin(t), wrap - r * math.cos(t)
		v.co = (x, y + z * shear, z)



def oct_ring(z, hw, ch, cx=0.0, cy=0.0, wob=0.0, dz=None):
	"""A squared ring with cut corners (eight sides): the kingdom's pillars. dz: an uneven (broken) height per corner."""
	pts = [(hw, -hw + ch), (hw, hw - ch), (hw - ch, hw), (-hw + ch, hw), (-hw, hw - ch), (-hw, -hw + ch), (-hw + ch, -hw), (hw - ch, -hw)]
	return [(cx + x * (1 + J(wob)), cy + y * (1 + J(wob)), z + (dz[i] if dz else 0.0)) for i, (x, y) in enumerate(pts)]


def kd_pillar_broken():
	"""Round 2 (owner Dec 2): like the concept's broken pillars: squared cut-stone drums with gold bands, snapped off,
	the broken top piece lying beside it, chips round the foot."""
	B((1.55, 1.55, 0.24), (0, 0, 0.12), MS("c"), bevel=0.04)
	B((1.28, 1.28, 0.36), (0, 0, 0.42), MS("a"), bevel=0.04)
	loft([oct_ring(z, 0.62, 0.14) for z in (0.52, 0.64)], CUB())
	z = 0.6
	for i, L in enumerate((1.0, 0.9, 0.62)):
		top = None if i < 2 else [0.0, 0.12, 0.05, -0.06, 0.16, 0.07, -0.03, 0.1]
		loft([oct_ring(z, 0.5, 0.13, wob=0.015), oct_ring(z + L, 0.49, 0.13, wob=0.015, dz=top)], MS("moss" if i == 1 else "abc"[i]))
		if i < 2:
			loft([oct_ring(z + L - 0.06 + 0.006, 0.53, 0.14), oct_ring(z + L + 0.06 + 0.006, 0.53, 0.14)], CUB())
		z += L + 0.012  # a thin seam between drums (no shared face)
	# the snapped-off top drum lying on the floor, its gold band still on
	d = loft([oct_ring(-0.7, 0.48, 0.13, wob=0.015), oct_ring(0.7, 0.48, 0.13, wob=0.015, dz=[0.0, -0.08, 0.1, 0.0, -0.1, 0.05, 0.08, -0.04])], MS("b"))
	g = loft([oct_ring(-0.42, 0.51, 0.14), oct_ring(-0.3, 0.51, 0.14)], CUB())
	for o in (d, g):
		o.rotation_euler = (0, math.radians(90), math.radians(-25))
		o.location = (1.75, -0.6, 0.47)
	rough_chips([(0.9, -0.3, 0.04), (-0.8, 0.5, 0.035), (0.4, 0.85, 0.03), (-0.6, -0.8, 0.03), (2.3, -1.0, 0.04), (2.0, 0.1, 0.03)])


def kd_kings_key():
	"""F1131: the King's Key, which the Iron King's calm ghost gives you. KingdomDoor slides it into the keyhole and
	turns it. Its origin is where it stops, 0.39 m in front of the wheel's face (KEY_AT, z 0.25): everything past
	y +0.39 (the bit) is then inside the door. Shaft along +Y (into the door), bow toward -Y, bit hanging down."""
	g, cu = GOLD(), CUB()
	kit.cylinder(0.05, 1.08, (0, 0.06, 0), g, rot=(90, 0, 0), verts=10, bevel=0.008)  # shaft, y -0.48..0.6
	kit.cylinder(0.075, 0.08, (0, -0.4, 0), cu, rot=(90, 0, 0), verts=12, bevel=0.01)  # copper collar
	kit.cylinder(0.068, 0.05, (0, 0.2, 0), cu, rot=(90, 0, 0), verts=12, bevel=0.01)  # the stop ring
	kit.ring(0.22, 0.05, (0, -0.72, 0), g, rot=(0, 90, 0), seg=20)  # the bow, upright (touches the shaft at -0.48)
	kit.gem((0, -0.72, 0), (0.07, 0.13, 0.13), KEYGLOW(), seed=7)  # a warm gem in the bow, like the keyhole's glow
	for a in (0.0, math.pi / 2, math.pi, -math.pi / 2):  # 4 little copper studs where the gem meets the bow
		kit.rivet((0, -0.72 + math.cos(a) * 0.155, math.sin(a) * 0.155), CUO(), r=0.03)
	B((0.06, 0.2, 0.18), (0, 0.5, -0.11), g, bevel=0.01)  # the bit
	for y in (0.44, 0.56):  # its teeth (narrower than the bit: no shared side faces)
		B((0.045, 0.05, 0.06), (0, y, -0.22), g, bevel=0.006)


def kd_stairs_sealed():
	"""F1131: the stairs down to zone 2 at the Great Hall's far wall, sealed for now. A round stone arch stands in
	front of the wall (origin: the hall floor at the middle of the arch's foot), 8 steps go down behind it (+Y, deeper
	into the rock; the world carves a pit for them) and a copper grate with a glowing rune lock closes the mouth."""
	AR, AW, AC = 2.0, 1.0, 2.8  # the arch's inner radius, stone width, centre height
	y0, y1 = -0.55, 0.45
	# the posts: three stacked stones each side (1 cm seams)
	for sx in (-1, 1):
		z = 0.0
		for k, h in enumerate((1.0, 0.95, AC - 1.95)):
			B((AW - 0.04, y1 - y0 - 0.04 * (k % 2), h - 0.01), (sx * (AR + AW / 2), (y0 + y1) / 2, z + h / 2), MS("abc"[k]), bevel=0.04)
			z += h + 0.01
	# the arch: 9 wedge stones over the top, the middle one copper-crowned
	n = 9
	for k in range(n):
		a0 = math.pi * k / n + 0.004
		a1 = math.pi * (k + 1) / n - 0.004
		pts = [(math.cos(a0 + (a1 - a0) * i / 3) * (AR + AW), AC + math.sin(a0 + (a1 - a0) * i / 3) * (AR + AW)) for i in range(4)]
		pts += [(math.cos(a1 - (a1 - a0) * i / 3) * AR, AC + math.sin(a1 - (a1 - a0) * i / 3) * AR) for i in range(4)]
		st = prism(pts, y0 - (0.12 if k == n // 2 else 0.0), y1, MS("moss" if k == 2 else "abc"[k % 3]))
		bv = st.modifiers.new("bevel", "BEVEL")
		bv.width, bv.segments = 0.03, 2
	kit.gem((0, y0 - 0.16, AC + AR + AW * 0.5), (0.16, 0.12, 0.22), RUNE(), seed=11)  # a cyan stone in the keystone
	# the threshold, then 8 steps down into the dark (1 cm seams between them)
	B((2 * AR + 0.3, 0.6, 0.3), (0, 0.15, -0.14), MS("b"), bevel=0.03)
	for k in range(8):
		top = -0.45 * (k + 1)
		yy = 0.46 + 0.5 * k
		B((2 * AR - 0.5 + 0.02 * (k % 2), 0.52, 0.45), (0, yy + 0.245, top - 0.225), MS("abc"[k % 3]), bevel=0.03)
		if top + 3.64 > 0.05:
			B((2 * AR - 0.6, 0.47, top + 3.64), (0, yy + 0.245, (top - 0.46 - 4.1) / 2), GROOVE(), bevel=0)  # its dark core, down to the pit floor
	for sx in (-1, 1):  # the pit's side walls, inside the arch
		B((0.2, 4.5, 4.2), (sx * (AR - 0.15), 2.65, -1.75), MS("c"), bevel=0.03)
	# the grate: copper bars from the threshold up into the arch, two cross bands, a rail at the foot
	g = 0.12
	for i in range(-4, 5):
		x = i * 0.42
		h = AC + math.sqrt(AR * AR - x * x) + 0.08
		kit.cylinder(0.055, h - 0.05, (x, g, 0.04 + (h - 0.05) / 2), CUO(), verts=8, bevel=0.01)
	for z, w in ((1.0, 2 * AR + 0.1), (2.3, 2 * AR + 0.1)):
		kit.cylinder(0.07, w, (0, g - 0.1, z), CUB(), rot=(0, 90, 0), verts=8, bevel=0.01)
	B((2 * AR + 0.1, 0.18, 0.14), (0, g, 0.08), CUO(), bevel=0.02)
	# the lock: a round copper plate with a glowing rune eye; it opens in zone 2's update
	kit.cylinder(0.46, 0.12, (0, g - 0.1, 1.65), CUB(), rot=(90, 0, 0), verts=24, bevel=0.02)
	kit.ring(0.46, 0.05, (0, g - 0.17, 1.65), GOLD(), rot=(90, 0, 0), seg=24)
	kit.gem((0, g - 0.2, 1.65), (0.14, 0.08, 0.2), RUNE(), seed=3)
	for a in range(6):
		ang = 2 * math.pi * a / 6
		kit.rivet((math.cos(ang) * 0.34, g - 0.17, 1.65 + math.sin(ang) * 0.34), CUO(), r=0.035)
	# two crystal braziers either side of the arch, cyan like the sealed lock
	for sx in (-1, 1):
		B((1.4, 1.1, 0.2), (sx * (AR + AW + 0.65), -0.95, 0.05), MS("b"), bevel=0.03)  # a low plinth against the post
		brazier(sx * (AR + AW + 0.75), -0.95, 0.15, True)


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
				recenter=(name not in ("kd_kingdom_door", "kd_door_wheel", "kd_kings_key", "kd_stairs_sealed")))
			print(f"MODEL_OK {name}")
		except Exception as e:
			import traceback
			traceback.print_exc()
			print(f"MODEL_FAILED {name}: {e!r}")
