# Soot Moth, a flying enemy for the last dungeons (F1305, owner Dec 8). Hand-built by script (MODEL-RULES rule 1)
# after the ChatGPT sheet assets/concepts/creatures/new_enemies/soot_moth_v2.png (owner OK'd Dec 8: dwarf size, fur
# greyer/blacker like v1): a fuzzy grey-black body with ember speckles, 4 rust/charcoal wings with glowing orange
# eye-spots, feathery antennae, two hooked mouth claws. About a dwarf's size: ~1.5 m wingspan, ~0.85 m long.
#
# Built in its flying pose like the cave bat: body level, head first, wings spread level; front = -Y, up = +Z.
# Moving parts (src/combat/monster_model.gd, moved by code like the bat): body; on each side the wing in three pieces
# like the bat's "bones" (owner, Dec 9): wing_l (inner, flaps at the shoulder), web_mid_l (hangs on it), web_tip_l (hangs
# on the middle), cut straight through fore + hind wing so the beat runs out along the wing like a wave;
# antenna_l + antenna_tip_l (the feathery "horns": they bob with each beat and bend back in the dive);
# grab_l + talon_l (the front legs: tucked in flight, they swing forward and open their claws at you in the dive).
# Material "eye" = the eyes (they turn red in the dive), "glow_ember" = the wing eye-spots and the ember speckles
# (they blaze while it winds up its dive).
#
# No shimmer (rule 2): the wing eye-spots and veins are thicker than the wing skin, so they pass through it (joined,
# never lying on it); the fore and hind wings stay 1.3 cm apart where they overlap.
#
#   blender --background --factory-startup --python tools/asset_forge/builds/monster_soot_moth.py -- [out.glb] [preview.png]
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import bpy  # noqa: E402
import creature_kit as ck  # noqa: E402
import kit  # noqa: E402
import numpy as np  # noqa: E402
from mathutils import Vector  # noqa: E402

MODELS = ["soot_moth_v0"]
R = random.Random(1305)
CTEX = Path(__file__).resolve().parents[3] / "assets" / "textures" / "creatures"
BODY_Z = 0.62  ## the body's middle line
WING_Z = 0.672  ## the forewings' middle (the hind wings sit 2.5 cm lower)


# ---------------------------------------------------------------- paint: our hand-painted tiles, recoloured
def _tile(name):
	img = bpy.data.images.load(str(CTEX / name), check_existing=True)
	w, h = img.size
	px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
	lum = px[..., 0] * 0.3 + px[..., 1] * 0.59 + px[..., 2] * 0.11
	return (lum - lum.min()) / max(1e-4, lum.max() - lum.min())


def _image(name, rgb):
	h, w = rgb.shape[:2]
	img = bpy.data.images.new(name, w, h)
	px = np.ones((h, w, 4), dtype=np.float32)
	px[..., :3] = np.clip(rgb, 0, 1)
	img.pixels[:] = px.ravel()
	img.pack()
	return img


def _tex_material(name, img, tile=None, rough=0.9):
	m = bpy.data.materials.new(name)
	m.use_nodes = True
	nt = m.node_tree
	b = nt.nodes["Principled BSDF"]
	b.inputs["Roughness"].default_value = rough
	t = nt.nodes.new("ShaderNodeTexImage")
	t.image = img
	nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
	if tile:
		m["tile"] = tile  # (the kit wraps it round each part like paper on a box)
	return m


def _lin(c):
	return np.array([((v + 0.055) / 1.055) ** 2.4 if v > 0.04045 else v / 12.92 for v in c], dtype=np.float32)


def fur_material():
	"""Grey-black soot fur: the bat's painted fur strokes, recoloured charcoal to ash grey, with ember speckles."""
	lum = _tile("batv2_fur_tile.png")
	dark, light = _lin((0.11, 0.1, 0.1)), _lin((0.5, 0.47, 0.45))
	rgb = dark + (light - dark) * lum[..., None] ** 1.5
	r = np.random.default_rng(13)
	h, w = lum.shape
	yy, xx = np.mgrid[0:h, 0:w]
	ember = _lin((1.0, 0.42, 0.08))
	for _ in range(38):  # small glowing-orange flecks in the fur (painted; the bigger embers are glowing lumps)
		cx, cy, rad = r.uniform(0, w), r.uniform(0, h), r.uniform(1.5, 3.5) * w / 512
		d = np.hypot((xx - cx + w / 2) % w - w / 2, (yy - cy + h / 2) % h - h / 2)
		k = np.clip(1.0 - d / rad, 0, 1)[..., None]
		rgb = rgb * (1 - k) + ember * k
	return _tex_material("soot_fur", _image("soot_fur_paint", rgb), tile=0.28)


def wing_material():
	"""Charcoal near the body, rusty toward the edges, a darker worn rim; painted with the bat wing's strokes.
	Mapped flat over the whole wing (see wing_uv): u = out from the body, v = front to back."""
	lum = _tile("batv2_membrane_tile.png")
	h, w = lum.shape
	v, u = np.mgrid[0:h, 0:w] / np.array([h, w], dtype=np.float32)[:, None, None]
	charcoal, rust, rim = _lin((0.2, 0.13, 0.1)), _lin((0.78, 0.36, 0.14)), _lin((0.14, 0.08, 0.05))
	out = np.clip((u - 0.1) / 0.6, 0, 1)[..., None]
	rgb = charcoal + (rust - charcoal) * out ** 0.6
	rgb = rgb * (0.72 + 0.5 * lum[..., None])  # the painted strokes
	# rust bands across the wing (moth scale rows), a bit irregular
	band = 0.5 + 0.5 * np.sin(u * 38.0 + np.sin(v * 9.0) * 1.4)
	rgb *= (0.9 + 0.12 * band)[..., None]
	edge = np.clip((np.hypot(u - 0.08, (v - 0.5) * 1.1) - 0.78) / 0.12, 0, 1)[..., None]
	rgb = rgb * (1 - edge) + rim * edge
	return _tex_material("soot_wing", _image("soot_wing_paint", rgb), rough=0.85)


def plain(name, srgb, rough=0.85, glow=0.0):
	return ck.color(name, tuple(_lin(srgb)), rough=rough, glow=glow)


# ---------------------------------------------------------------- body
def body_shape(t):
	"""(y, half-width, half-height, z) along the body, t = 0 (neck) .. 1 (tail tip)."""
	y = -0.25 + 0.67 * t
	if t < 0.38:  # the thorax: a round fuzzy chest
		k = t / 0.38
		wdt = 0.1 + 0.06 * math.sin(math.pi * min(1.0, k * 1.1))
		hgt = 0.095 + 0.055 * math.sin(math.pi * min(1.0, k * 1.1))
	else:  # the abdomen: banded, tapering, drooping a little
		k = (t - 0.38) / 0.62
		wdt = 0.125 * (1 - k ** 1.6) + 0.025
		hgt = 0.11 * (1 - k ** 1.6) + 0.022
	z = BODY_Z - 0.06 * max(0.0, t - 0.4) ** 1.3
	return y, wdt, hgt, z


def build_body(fur, rust, ember, eye, claw_m):
	rings = []
	for i in range(15):
		t = i / 14
		y, wdt, hgt, z = body_shape(t)
		bump = 1.0 + (0.07 if (t > 0.42 and i % 2 == 0) else 0.0)  # the abdomen's segment rings
		rings.append(((0, y, z), wdt * bump, hgt * bump))
	ck.loft("body_core", rings, fur, sides=14, subsurf=1, wobble=0.04, seed=3)
	# fur tufts all over, lying back along the body (like the sheet's fluffy chest and banded belly)
	for i in range(430):  # (owner, Dec 9: "a lot more fluffiness around the body")
		t = R.uniform(0.0, 0.95)
		y, wdt, hgt, z = body_shape(t)
		a = R.uniform(-0.15, 1.15) * math.pi if t < 0.38 else R.uniform(-0.05, 1.05) * math.pi
		a = a if R.random() < 0.85 else R.uniform(0, 2 * math.pi)  # (most on the top and sides, a few underneath)
		out = Vector((math.cos(a), 0, math.sin(a)))
		root = Vector((out.x * wdt * 0.8, y, z + out.z * hgt * 0.8))
		ln = R.uniform(0.06, 0.12) * (1.4 if t < 0.38 else 1.0)  # long shaggy fur, longest on the chest
		tip = root + out * ln * 0.8 + Vector((0, ln * 0.75, 0))
		mid = root.lerp(tip, 0.5) + out * ln * 0.15
		ck.limb(f"tuft{i}", [root, mid, tip], R.uniform(0.018, 0.028), 0.002, fur, sides=5, subsurf=0)
	# the neck ruff: a collar of long tufts sweeping back over the shoulders
	for ring, (yy, ln) in enumerate(((-0.27, 0.13), (-0.22, 0.11))):  # two rows: a big fluffy mane
		for i in range(40):
			a = ((i + 0.5 * ring) / 40) * 2 * math.pi
			out = Vector((math.cos(a), 0, math.sin(a) * 0.9))
			root = Vector((out.x * 0.09, yy, BODY_Z + out.z * 0.085))
			l = ln * R.uniform(0.8, 1.15)
			tip = root + out * l * 0.75 + Vector((0, l * 0.6, 0))
			ck.limb(f"ruff{ring}_{i}", [root, root.lerp(tip, 0.5) + out * 0.02, tip], 0.03, 0.003, fur, sides=5, subsurf=0)
	# glowing embers caught in the fur: small lumps half sunk into the body (they glow, and blaze on the wind-up)
	for i in range(16):
		t = R.uniform(0.05, 0.8)
		y, wdt, hgt, z = body_shape(t)
		a = R.uniform(0.1, 0.9) * math.pi
		p = (math.cos(a) * wdt * 0.98, y, z + math.sin(a) * hgt * 0.98)
		s = R.uniform(0.008, 0.014)
		ck.blob(p, (s, s, s * 0.8), ember, seed=40 + i, subsurf=0, jitter=0.2, detail=1)

	# ---- the head: a fuzzy round face, big glowing eyes, brow tufts, two hooked mouth claws
	head = Vector((0, -0.335, BODY_Z + 0.01))
	ck.blob(tuple(head), (0.095, 0.085, 0.085), fur, seed=7, subsurf=1, jitter=0.06, detail=2)
	for i in range(30):  # face fluff, pointing out and back
		a, b = R.uniform(0, 2 * math.pi), R.uniform(-0.2, 0.9)
		out = Vector((math.cos(a) * math.cos(b), -math.sin(b) * 0.6 - 0.2, math.sin(a) * math.cos(b))).normalized()
		root = head + Vector((out.x * 0.085, out.y * 0.075, out.z * 0.075))
		if root.y < head.y - 0.06 and abs(root.z - head.z - 0.015) < 0.04:
			continue  # (keep the eyes clear)
		tip = root + out * 0.04 + Vector((0, 0.035, 0))
		ck.limb(f"face{i}", [root, tip], 0.015, 0.002, fur, sides=5, subsurf=0)
	for sx in (-1, 1):
		ck.blob((sx * 0.052, -0.405, BODY_Z + 0.03), (0.034, 0.028, 0.032), eye, seed=20 + sx, subsurf=1, jitter=0.03, detail=2)
		brow = [Vector((sx * 0.022, -0.41, BODY_Z + 0.068)), Vector((sx * 0.06, -0.405, BODY_Z + 0.074)), Vector((sx * 0.092, -0.38, BODY_Z + 0.062))]
		ck.limb(f"brow{sx}", brow, 0.014, 0.008, fur, sides=6, subsurf=0)
		# the mouth claws: two hooks under the face curling in (the dive pose's bite)
		pts = ck.bezier((sx * 0.025, -0.4, BODY_Z - 0.045), (sx * 0.04, -0.47, BODY_Z - 0.085), (sx * 0.008, -0.49, BODY_Z - 0.135), n=6)
		ck.limb(f"mouthclaw{sx}", pts, 0.013, 0.002, claw_m, sides=6, subsurf=0)

	# ---- the feathery antennae: a curved stalk with barbs either side, longest in the middle (a leaf shape)
	# Two pieces each (owner, Dec 9: "her little horns have to bend"): the base, and the tip hanging on it at a knuckle.
	for sx, side in ((-1, "l"), (1, "r")):
		stalk = ck.bezier((sx * 0.03, -0.39, BODY_Z + 0.07), (sx * 0.08, -0.47, BODY_Z + 0.25), (sx * 0.2, -0.43, BODY_Z + 0.36), n=14)
		K = 7  # the knuckle
		dk = (stalk[K + 1] - stalk[K - 1]).normalized()

		def barbs(ks):
			for k in ks:
				p = stalk[k]
				d = (stalk[k + 1] - stalk[k - 1]).normalized()
				across = d.cross(Vector((0, -1, 0.15))).normalized()  # across the stalk, in the leaf's plane
				ln = 0.06 * math.sin(math.pi * (k / 13) ** 0.8) + 0.012
				for sgn in (-1, 1):
					q = p + across * sgn * ln + d * ln * 0.45
					ck.limb(f"barb{sx}_{k}_{sgn}", [p, p.lerp(q, 0.5) + d * 0.005, q], 0.0045, 0.0012, rust, sides=4, subsurf=0)
		with ck.part(f"antenna_{side}", tuple(stalk[0])):
			ck.limb(f"antenna{sx}", stalk[:K + 1], 0.009, 0.0065, rust, sides=6, subsurf=0)
			ck.blob(tuple(stalk[K]), (0.011, 0.011, 0.011), rust, seed=90 + sx, subsurf=1, jitter=0.05, detail=1)  # the knuckle
			barbs(range(1, K + 1))
		with ck.part(f"antenna_tip_{side}", tuple(stalk[K]), parent=f"antenna_{side}"):
			ck.limb(f"antennatip{sx}", [stalk[K] + dk * 0.008] + stalk[K + 1:], 0.0062, 0.003, rust, sides=6, subsurf=0)
			barbs(range(K + 1, 13))

	# The front legs grab (owner, Dec 9): longer, tucked back under the chest in flight; in the dive they swing forward
	# at you and the hooked claws open out (grab_* turns at the hip, talon_* at the foot: monster_model.gd).
	# Owner, Dec 9 round 2: "a lot deadlier": built like a mantis's grabbing arms: armoured joint caps, two rows of black
	# hooked spikes along thigh and shin (they face you when the leg swings forward), a big spur at the knee, and long
	# sickle claws with ember tips (glow_ember: they blaze with the wing spots in the dive).
	def spikes(tag, a, b, r_a, r_b, sx, n, length, seed):
		d = (b - a).normalized()
		rows = []
		for want in (Vector((0, 1, 0)), Vector((-sx, 0.4, 0))):  # the back edge and the inner edge
			v = want - d * d.dot(want)
			rows.append(v.normalized())
		for i in range(n):
			t = 0.15 + 0.75 * i / max(1, n - 1)
			for k, side in enumerate(rows):
				if (i + k) % 2:  # the two rows take turns, like teeth on a saw
					continue
				r = r_a + (r_b - r_a) * t
				base = a.lerp(b, t) + side * r * 0.55
				ln = length * (0.75 + 0.5 * ((i * 7 + seed) % 5) / 4)
				tip = base + side * ln + d * ln * 0.45
				ck.limb(f"{tag}{i}{k}", ck.bezier(base, base + side * ln * 0.7, tip, n=4), 0.0075, 0.0008, claw_m, sides=5, subsurf=0)
	chitin = plain("moth_chitin", (0.22, 0.09, 0.06), rough=0.5)  # dark, shiny leg armour
	fang_m = plain("moth_fang", (0.86, 0.78, 0.62), rough=0.35)
	for sx, side in ((-1, "l"), (1, "r")):
		hip = Vector((sx * 0.06, -0.22, BODY_Z - 0.08))
		knee = Vector((sx * 0.15, -0.2, BODY_Z - 0.18))
		foot = Vector((sx * 0.1, -0.07, BODY_Z - 0.26))
		with ck.part(f"grab_{side}", tuple(hip)):
			ck.blob(tuple(hip + Vector((sx * 0.012, 0, -0.01))), (0.03, 0.03, 0.028), claw_m, seed=91 + sx, subsurf=1, jitter=0.08, detail=1)  # hip armour
			mid = hip.lerp(knee, 0.5) + Vector((sx * 0.008, 0, 0.012))
			ck.limb(f"gthigh{sx}", [hip, mid, knee], 0.027, 0.02, chitin, sides=7, knobs=(1,), subsurf=0)
			ck.limb(f"gshin{sx}", [knee, knee.lerp(foot, 0.5) + Vector((0, 0, -0.006)), foot], 0.02, 0.013, chitin, sides=7, subsurf=0)
			ck.blob(tuple(knee), (0.027, 0.025, 0.025), claw_m, seed=93 + sx, subsurf=1, jitter=0.1, detail=1)  # knee cap
			for t, rr in ((0.35, 0.027), (0.7, 0.024)):  # dark armour bands round the thigh, like plates
				c = hip.lerp(knee, t)
				ck.blob(tuple(c), (rr * 1.05, rr * 1.05, rr * 0.55), claw_m, seed=int(97 + t * 10 + sx), subsurf=1, jitter=0.05, detail=1)
			spikes(f"tspike{sx}", hip, knee, 0.027, 0.02, sx, 6, 0.042, 3 + sx)
			spikes(f"sspike{sx}", knee, foot, 0.02, 0.013, sx, 7, 0.036, 5 + sx)
			# the knee spur: one big hook sticking out past the knee
			dk = (knee - hip).normalized()
			a = knee + dk * 0.012 + Vector((0, 0.01, 0))
			ck.limb(f"spur{sx}", ck.bezier(a, a + dk * 0.05 + Vector((0, 0.015, 0)), a + dk * 0.065 + Vector((0, 0.065, 0.02)), n=7),
				0.014, 0.0012, claw_m, sides=6, subsurf=0)
			ck.blob(tuple(foot), (0.02, 0.02, 0.018), claw_m, seed=95 + sx, subsurf=1, jitter=0.06, detail=1)  # the wrist
			# Two fangs (owner, Dec 9 round 3), one each side of the hand, pointing forward past the claws: bone-pale so
			# you see them coming. They start inside the wrist cap and splay out, then hook back in at the tips.
			dw = (foot - knee).normalized()
			sw = dw.cross(Vector((0, 0, 1))).normalized()
			for f, fs in enumerate((-1, 1)):
				base = foot - dw * 0.006 + sw * fs * 0.01
				curve = ck.bezier(base, base + dw * 0.05 + sw * fs * 0.03, base + dw * 0.095 + sw * fs * 0.006 + Vector((0, 0, 0.012)), n=9)
				ck.limb(f"fang{sx}{f}", curve, 0.0125, 0.0012, fang_m, sides=7, subsurf=0)
		d = (foot - knee).normalized()
		with ck.part(f"talon_{side}", tuple(foot), parent=f"grab_{side}"):
			across_v = d.cross(Vector((0, 0, 1))).normalized()
			for k, (spread, size) in enumerate(((-0.7, 0.85), (0.0, 1.0), (0.7, 0.85), (0.0, 0.5))):
				# three long sickle claws curled in while it flies, and a short thumb hook behind them
				back = k == 3
				dd = -d if back else d
				a = foot + dd * 0.01
				b = a + (dd + across_v * spread * 0.5) * 0.06 * size
				c = b + Vector((0, 0, -0.06 * size)) - dd * 0.022 * size
				curve = ck.bezier(a, b, c, n=8)
				ck.limb(f"talon{sx}{k}", curve, 0.012 * (0.8 + 0.2 * size), 0.0012, claw_m, sides=6, subsurf=0)
				if not back:  # the ember tip: a glowing sheath over the last third of the claw (a bit wider, so no shimmer)
					tip = curve[-4:]
					ck.limb(f"embertip{sx}{k}", tip, 0.0062 * size, 0.0016, ember, sides=6, subsurf=0)


	# The four back legs (owner, Dec 9 round 3: "the same on the back legs"): the same dark armour, spikes, knee spur and
	# ember-tipped claws as the front ones, a little smaller, hanging back in flight (no fangs: those are front only).
	for sx in (-1, 1):
		for j, y in enumerate((-0.13, -0.06)):
			j += 1
			hip = Vector((sx * 0.06, y, BODY_Z - 0.08))
			knee = Vector((sx * 0.155, y + 0.02, BODY_Z - 0.15))
			foot = Vector((sx * 0.12, y + 0.1 + 0.02 * j, BODY_Z - 0.22))
			ck.blob(tuple(hip + Vector((sx * 0.01, 0, -0.008))), (0.024, 0.024, 0.022), claw_m, seed=60 + j * 3 + sx, subsurf=1, jitter=0.08, detail=1)
			ck.limb(f"thigh{sx}{j}", [hip, hip.lerp(knee, 0.5) + Vector((0, 0, 0.01)), knee], 0.021, 0.017, chitin, sides=7, knobs=(1,), subsurf=0)
			ck.limb(f"shin{sx}{j}", [knee, knee.lerp(foot, 0.5), foot], 0.017, 0.011, chitin, sides=7, subsurf=0)
			ck.blob(tuple(knee), (0.022, 0.021, 0.021), claw_m, seed=70 + j * 3 + sx, subsurf=1, jitter=0.1, detail=1)
			c = hip.lerp(knee, 0.5)
			ck.blob(tuple(c), (0.022, 0.022, 0.012), claw_m, seed=75 + j * 3 + sx, subsurf=1, jitter=0.05, detail=1)
			spikes(f"btspike{sx}{j}", hip, knee, 0.021, 0.017, sx, 4, 0.032, j + sx)
			spikes(f"bsspike{sx}{j}", knee, foot, 0.017, 0.011, sx, 5, 0.028, 2 * j + sx)
			dk = (knee - hip).normalized()
			a = knee + dk * 0.01 + Vector((0, 0.008, 0))
			ck.limb(f"bspur{sx}{j}", ck.bezier(a, a + dk * 0.035 + Vector((0, 0.01, 0)), a + dk * 0.045 + Vector((0, 0.045, 0.014)), n=6),
				0.01, 0.001, claw_m, sides=6, subsurf=0)
			ck.blob(tuple(foot), (0.016, 0.016, 0.014), claw_m, seed=80 + j * 3 + sx, subsurf=1, jitter=0.06, detail=1)
			for k, spread in enumerate((-0.04, 0.04)):  # two sickle claws, ember-tipped
				a = foot + Vector((sx * spread * 0.2, 0.006, -0.004))
				curve = ck.bezier(a, a + Vector((sx * spread, 0.035, -0.03)), a + Vector((sx * spread * 0.6, 0.012, -0.07)), n=7)
				ck.limb(f"footclaw{sx}{j}{k}", curve, 0.0095, 0.0012, claw_m, sides=6, subsurf=0)
				ck.limb(f"bember{sx}{j}{k}", curve[-3:], 0.0052, 0.0015, ember, sides=6, subsurf=0)


# ---------------------------------------------------------------- wings
# Right wing outlines in (out from the middle, front-back), drawn after the sheet's front view; the left is mirrored.
FORE = [(0.09, -0.17), (0.22, -0.23), (0.4, -0.27), (0.58, -0.28), (0.72, -0.24), (0.78, -0.17), (0.77, -0.09),
	(0.7, -0.02), (0.6, 0.03), (0.47, 0.06), (0.33, 0.06), (0.2, 0.03), (0.1, -0.03)]
HIND = [(0.09, -0.04), (0.22, 0.0), (0.38, 0.05), (0.52, 0.12), (0.58, 0.21), (0.55, 0.3), (0.46, 0.37), (0.34, 0.4),
	(0.22, 0.37), (0.13, 0.29), (0.09, 0.17), (0.08, 0.06)]
FORE_SPOT, HIND_SPOT = ((0.46, -0.12), 0.07), ((0.39, 0.23), 0.058)  # (each inside the middle piece, clear of the cuts)
CUTS = (0.3, 0.58)  ## where the wing is cut into its three pieces (out from the middle, m); the pieces turn there


def wing_z(x, z0):
	return z0 + 0.09 * max(0.0, x - 0.09)  # the wings tilt up a little toward the tips (like the sheet's front view)


def dense(outline, scallop):
	"""Add points between the outline's corners; the outer and back edges get small scallops (a moth's soft edge)."""
	out = []
	n = len(outline)
	for i in range(n):
		a, b = Vector(outline[i]), Vector(outline[(i + 1) % n])
		for k in range(3):
			t = k / 3
			p = a.lerp(b, t)
			if k == 1 and scallop and p.x > 0.3:
				c = sum((Vector(q) for q in outline), Vector((0, 0))) / n
				p = p + (c - p).normalized() * 0.012  # a little dip between scallops
			out.append(p)
	return out


def wing_uv(o, sx):
	"""Flat mapping over the whole wing: u = out from the body (0..0.8 m), v = front to back."""
	uv = o.data.uv_layers.new(name="UV")
	for loop in o.data.loops:
		co = o.data.vertices[loop.vertex_index].co
		uv.data[loop.index].uv = (abs(co.x) / 0.82, (co.y + 0.32) / 0.75)
	return o


def one_wing(name, sx, outline, z0, spot, skin, ember, core, rust):
	pts3 = [Vector((sx * p.x, p.y, wing_z(p.x, z0))) for p in dense(outline, True)]
	c2 = sum((Vector(q) for q in outline), Vector((0, 0))) / len(outline)
	o = ck.membrane(name, pts3, skin, thick=0.012, center=(sx * c2.x, c2.y, wing_z(c2.x, z0)))
	wing_uv(o, sx)
	# the eye-spot: a glowing orange ring (a flat lump thicker than the skin: it passes through, glowing on both
	# faces) and a dark middle that sticks out further still
	(cx, cy), r = spot
	p = (sx * cx, cy, wing_z(cx, z0))
	ck.blob(p, (r, r * 0.9, 0.011), ember, seed=60 + int(cy * 100), subsurf=1, jitter=0.05, detail=2)
	ck.blob(p, (r * 0.45, r * 0.4, 0.015), core, seed=70 + int(cy * 100), subsurf=1, jitter=0.08, detail=2)
	# a few dark veins from the shoulder out across the wing (round, thicker than the skin)
	base = Vector(outline[0]).lerp(Vector(outline[-1]), 0.5)
	for k, q in enumerate(outline[1:-1]):  # (owner, Dec 9: more bones; one to every corner of the outline)
		tip = base.lerp(Vector(q), 0.9)
		pts = []
		for i in range(6):
			t = i / 5
			xy = base.lerp(tip, t) + Vector((0, 0.02 * math.sin(t * math.pi)))
			pts.append(Vector((sx * xy.x, xy.y, wing_z(xy.x, z0))))
		ck.limb(f"{name}_vein{k}", pts, 0.0085, 0.0065, rust, sides=6, subsurf=0)


def _apply_and_join(objs, name):
	for o in objs:
		bpy.context.view_layer.objects.active = o
		for m in list(o.modifiers):
			bpy.ops.object.modifier_apply(modifier=m.name)
	bpy.ops.object.select_all(action="DESELECT")
	for o in objs:
		o.select_set(True)
	bpy.context.view_layer.objects.active = objs[0]
	bpy.ops.object.join()
	o = bpy.context.object
	o.name = name
	return o


def _cut_in_three(whole, sx, names):
	"""Slice the whole wing straight across at CUTS and split it there into three pieces (each face goes to the piece
	its middle is in). The pieces share the cut edge: no caps, nothing doubled up (rule 2), no gap."""
	import bmesh
	bm = bmesh.new()
	bm.from_mesh(whole.data)
	for c in CUTS:
		geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
		bmesh.ops.bisect_plane(bm, geom=geom, dist=1e-5, plane_co=(sx * c, 0, 0), plane_no=(1, 0, 0))
	bm.to_mesh(whole.data)
	bm.free()
	out = []
	for sec, name in enumerate(names):
		o = whole.copy()
		o.data = whole.data.copy()
		bpy.context.scene.collection.objects.link(o)
		o.name = name
		b = bmesh.new()
		b.from_mesh(o.data)
		drop = [f for f in b.faces if sum(1 for c in CUTS if abs(f.calc_center_median().x) > c) != sec]
		bmesh.ops.delete(b, geom=drop, context="FACES")
		b.to_mesh(o.data)
		b.free()
		o["part"] = name
		out.append(o)
	bpy.data.objects.remove(whole)
	return out


def build_wings(skin, ember, core, rust):
	for sx, side in ((-1, "l"), (1, "r")):
		before = set(bpy.context.scene.objects)
		one_wing(f"fore_{side}", sx, FORE, WING_Z, FORE_SPOT, skin, ember, core, rust)
		one_wing(f"hind_{side}", sx, HIND, WING_Z - 0.025, HIND_SPOT, skin, ember, core, rust)
		# the wing root: a fuzzy shoulder lump joining both wings to the body (no gap where they meet)
		ck.blob((sx * 0.085, -0.09, WING_Z - 0.012), (0.04, 0.09, 0.035), bpy.data.materials["soot_fur"], seed=80 + sx,
			subsurf=1, jitter=0.1, detail=2)
		whole = _apply_and_join([o for o in bpy.context.scene.objects if o not in before and o.type == "MESH"], f"wholewing_{side}")
		# The three pieces, like the bat's wing "bones" (owner, Dec 9): each hangs on the one before and turns at its cut.
		names = (f"wing_{side}", f"web_mid_{side}", f"web_tip_{side}")
		with ck.part(names[0], (sx * 0.09, -0.1, WING_Z)):
			pass
		with ck.part(names[1], (sx * CUTS[0], -0.1, wing_z(CUTS[0], WING_Z)), parent=names[0]):
			pass
		with ck.part(names[2], (sx * CUTS[1], -0.1, wing_z(CUTS[1], WING_Z)), parent=names[1]):
			pass
		_cut_in_three(whole, sx, names)


def build(out, preview=None):
	ck.reset()
	fur = fur_material()
	skin = wing_material()
	ember = ck.color("glow_ember", tuple(_lin((1.0, 0.36, 0.05))), rough=0.5, glow=1.1)
	core = plain("spot_core", (0.16, 0.05, 0.03), rough=0.6)
	rust = plain("moth_rust", (0.46, 0.24, 0.13))
	claw_m = plain("moth_claw", (0.2, 0.1, 0.07), rough=0.45)
	eye = ck.eye_mat(tuple(_lin((1.0, 0.82, 0.38))))  # (warm gold: the colour MonsterModel.set_angry gives back after the red)
	build_body(fur, rust, ember, eye, claw_m)
	build_wings(skin, ember, core, rust)
	ck.save(out, preview)


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	out = args[0] if args else str(Path(__file__).resolve().parents[3] / "assets" / "models" / "monsters" / (MODELS[0] + ".glb"))
	build(out, args[1] if len(args) > 1 else None)
