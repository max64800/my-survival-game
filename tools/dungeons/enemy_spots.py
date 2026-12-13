"""Keep every dungeon's enemies away from the doorways (owner, Dec 13, F1383).

"Enemies stand too close to the doorway: you can shoot them from the next room. Put them across the room and in the
corners ... whenever there are enemies." (Goes with F896: Hald and his shades stood by the door.)

A doorway here is any opening of a room: where its box meets another space on (about) the same floor. An enemy that
stands on a room's floor (rooms 6 m and wider: not corridors, bridges or alcoves) must be at least MIN_GAP from every
opening. Enemies up on walls and ceilings (spiders, bats, moths) are left where they are: they wait for you there.

  python tools/dungeons/enemy_spots.py          list the enemies too close to a doorway
  python tools/dungeons/enemy_spots.py --fix    move them (into the plans' JSON, in place)

A moved enemy goes to the nearest good spot: at least AIM from every opening, out of the straight line of sight
through each doorway where it can be (the corners and the far side), clear of walls, every model it would stand in
(sizes read from the models themselves), traps, crushers, deadly spaces and the other enemies. A pack (the same kind,
close together) moves as one, keeping its shape. The check is tests/test_dungeon_enemy_spots.gd (same rule).
Run it again after a dungeon's builder writes its JSON again.
"""
import json
import math
import os
import re
import struct
import sys

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MIN_GAP = 3.0      # the test's rule: metres from every opening
AIM = 3.6          # where a moved enemy goes (a little more, so it isn't on the line)
MIN_ROOM = 6.0     # rooms narrower than this (both ways) are corridors: no "across the room" there
ON_FLOOR = 1.0     # an enemy higher than this over its room's floor is on a wall or ceiling: left alone
WALL = 1.0         # a moved enemy keeps this far from its room's walls
BODY = 0.6         # ... and this far (plus its own size) from what stands in the room
APART = 1.6        # ... and this far from other enemies
BIG = {"vault_captain": 1.1, "hald_ironbrow": 1.0, "forge_golem": 1.1, "chain_warden": 0.9, "shield_guard": 0.9,
	"vault_guard": 0.9, "forge_guard": 0.9}


def read_gd():
	src = open(os.path.join(ROOT, "src/world/dungeon_map.gd"), encoding="utf-8").read()
	consts = {m.group(1): float(m.group(2)) for m in re.finditer(r"^const ([A-Z_]+) := (-?[0-9.]+)$", src, re.M)}
	maps = {}
	for m in re.finditer(r"^const ([A-Z_]+) := \{", src, re.M):
		body = src[m.end(): src.index("\n}", m.end())]
		mid = re.search(r'id = "(\w+)"', body)
		if not mid:
			continue
		spaces = []
		for row in re.findall(r'\["(\w+)",([^\]]*)\]', body[body.index("spaces"):]):
			spaces.append([row[0]] + [float(eval(v.strip(), {}, consts)) for v in row[1].split(",")[:6]])
		deadly = re.search(r"deadly = \[([^\]]*)\]", body)
		maps[mid.group(1)] = {"spaces": spaces, "deadly": re.findall(r'"(\w+)"', deadly.group(1)) if deadly else []}
	bs = open(os.path.join(ROOT, "src/world/dungeon_build.gd"), encoding="utf-8").read()
	plans = dict(re.findall(r'"(\w+)": "res://(blueprints/dungeons/\w+\.json)"', bs))
	boxes = {}
	block = bs[bs.index("const BOXES := {"): bs.index("\n}", bs.index("const BOXES := {"))]
	v3 = r"Vector3\(([^)]*)\)"
	for model, rest in re.findall(r'"([\w/]+\.glb)": \[(.*?)\]\],', block):
		bl = []
		for c, s in re.findall(v3 + r", " + v3, rest):
			bl.append(([float(eval(t)) for t in c.split(",")], [float(eval(t)) for t in s.split(",")]))
		boxes[model] = bl
	nb = bs[bs.index("const NO_BODY := ["): bs.index("]\n", bs.index("const NO_BODY := ["))]
	return maps, plans, boxes, set(re.findall(r'"([\w/]+\.glb)"', nb))


def _node_matrix(n):
	if "matrix" in n:
		return np.array(n["matrix"], dtype=float).reshape(4, 4).T
	t = np.eye(4)
	if "translation" in n:
		t[:3, 3] = n["translation"]
	r = np.eye(4)
	if "rotation" in n:
		x, y, z, w = n["rotation"]
		r[:3, :3] = [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
			[2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
			[2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]
	s = np.eye(4)
	if "scale" in n:
		s[0, 0], s[1, 1], s[2, 2] = n["scale"]
	return t @ r @ s


_aabb = {}
def model_box(model):
	"""The box round the whole model, in its own metres: (min, max)."""
	if model in _aabb:
		return _aabb[model]
	path = os.path.join(ROOT, "assets/models", model)
	box = None
	if os.path.exists(path):
		f = open(path, "rb").read()
		j = json.loads(f[20:20 + struct.unpack("<I", f[12:16])[0]])
		lo, hi = np.full(3, 1e9), np.full(3, -1e9)
		def walk(i, m):
			nonlocal lo, hi
			n = j["nodes"][i]
			m = m @ _node_matrix(n)
			if "mesh" in n:
				for p in j["meshes"][n["mesh"]]["primitives"]:
					a = j["accessors"][p["attributes"]["POSITION"]]
					mn, mx = a["min"], a["max"]
					for cx in (mn[0], mx[0]):
						for cy in (mn[1], mx[1]):
							for cz in (mn[2], mx[2]):
								w = m @ np.array([cx, cy, cz, 1.0])
								lo, hi = np.minimum(lo, w[:3]), np.maximum(hi, w[:3])
			for c in n.get("children", []):
				walk(c, m)
		for i in j["scenes"][j.get("scene", 0)]["nodes"]:
			walk(i, np.eye(4))
		if lo[0] < 1e8:
			box = (lo, hi)
	_aabb[model] = box
	return box


def prop_blocks(plan, boxes, no_body):
	"""Every standing thing an enemy must keep clear of: (centre x, z, half x, half z, yaw radians, bottom y, top y)."""
	out = []
	for p in plan["props"]:
		m = p["model"]
		if m in no_body or m.startswith("creatures/"):
			continue
		sc = float(p.get("scale", 1.0))
		parts = boxes.get(m)
		if parts is None:
			b = model_box(m)
			if b is None:
				continue
			parts = [((b[0] + b[1]) / 2.0).tolist(), (b[1] - b[0]).tolist()]
			parts = [parts]
		yaw = math.radians(float(p.get("yaw", 0.0)))
		for c, s in parts:
			cx, cz = c[0] * sc, c[2] * sc
			wx = p["pos"][0] + cx * math.cos(yaw) + cz * math.sin(yaw)
			wz = p["pos"][2] - cx * math.sin(yaw) + cz * math.cos(yaw)
			out.append((wx, wz, s[0] * sc / 2.0, s[2] * sc / 2.0, yaw, p["pos"][1] + (c[1] - s[1] / 2.0) * sc,
				p["pos"][1] + (c[1] + s[1] / 2.0) * sc, p.get("role", ""), m))
	for c in plan.get("chests", []):
		out.append((c["pos"][0], c["pos"][2], 0.6, 0.45, math.radians(float(c.get("yaw", 0.0))), c["pos"][1],
			c["pos"][1] + 0.8, "chest", "chest"))
	return out


def openings(s, spaces):
	"""The openings of room `s`: (other space, end a, end b, inward normal)."""
	out = []
	n, x0, z0, x1, z1, y = s[:6]
	for t in spaces:
		if t is s or abs(t[5] - y) > 2.1:
			continue
		m, a0, b0, a1, b1 = t[:5]
		if a1 == x0 or a0 == x1:
			ex = x0 if a1 == x0 else x1
			lo, hi = max(z0, b0), min(z1, b1)
			if hi > lo:
				out.append((m, (ex, lo), (ex, hi), (1.0 if ex == x0 else -1.0, 0.0)))
		if b1 == z0 or b0 == z1:
			ez = z0 if b1 == z0 else z1
			lo, hi = max(x0, a0), min(x1, a1)
			if hi > lo:
				out.append((m, (lo, ez), (hi, ez), (0.0, 1.0 if ez == z0 else -1.0)))
	return out


def seg_dist(p, a, b):
	dx, dz = b[0] - a[0], b[1] - a[1]
	L = dx * dx + dz * dz
	t = 0.0 if L == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / L))
	return math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz)


def in_view(p, ops):
	"""Can someone standing outside a doorway see `p` straight through it (a cone widening into the room)?"""
	for _, a, b, nrm in ops:
		depth = (p[0] - a[0]) * nrm[0] + (p[1] - a[1]) * nrm[1]
		along = (abs(nrm[1]) > 0.5)
		lo, hi = (min(a[0], b[0]), max(a[0], b[0])) if along else (min(a[1], b[1]), max(a[1], b[1]))
		v = p[0] if along else p[1]
		off = max(lo - v, v - hi, 0.0)
		if depth > 0 and off < 0.6 * depth:
			return True
	return False


def room_of(c, spaces):
	x, _, z = c["pos"]
	fl = float(c.get("floor", 0.0))
	for s in spaces:
		if s[1] <= x < s[3] and s[2] <= z < s[4] and abs(s[5] - fl) < 2.6:
			return s
	return None


def judged(c, s):
	"""Does the doorway rule apply to this enemy (on the floor of a real room)?"""
	return s is not None and min(s[3] - s[1], s[4] - s[2]) >= MIN_ROOM and c["pos"][1] <= float(c.get("floor", 0.0)) + ON_FLOOR


def point_in_poly(p, poly):
	inside = False
	for i in range(len(poly)):
		a, b = poly[i], poly[i - 1]
		if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < a[0] + (p[1] - a[1]) * (b[0] - a[0]) / (b[1] - a[1]):
			inside = not inside
	return inside


def poly_edge_dist(p, poly):
	return min(seg_dist(p, poly[i - 1], poly[i]) for i in range(len(poly)))


def layout(text):
	"""The way this JSON file is written (each builder writes its own), so a fix changes only the moved numbers."""
	data = json.loads(text)
	for ind in (0, 1, 2):
		for sep in ((",", ":"), (",", ": ")):
			kw = {"indent": ind, "separators": sep, "ensure_ascii": False}
			if json.dumps(data, **kw) in (text, text.rstrip("\n")):
				return kw
	raise SystemExit("unknown JSON layout")


def scan(fix):
	maps, plans, boxes, no_body = read_gd()
	total = 0
	for did, path in plans.items():
		full = os.path.join(ROOT, path)
		text = open(full, encoding="utf-8").read()
		plan = json.loads(text)
		spaces = maps[did]["spaces"]
		deadly = [s for s in spaces if s[0] in maps[did]["deadly"]]
		blocks = prop_blocks(plan, boxes, no_body)
		crushers = [p for p in plan["props"] if p["model"] == "dungeon/trap_crusher.glb"]
		shapes = {sh["room"]: sh for sh in plan.get("shapes", [])}
		creatures = plan["creatures"]
		bad = []
		for i, c in enumerate(creatures):
			s = room_of(c, spaces)
			if not judged(c, s):
				continue
			ops = openings(s, spaces)
			if ops and min(seg_dist((c["pos"][0], c["pos"][2]), a, b) for _, a, b, _ in ops) < MIN_GAP:
				bad.append(i)
		if not bad:
			continue
		# Packs: an enemy too near the door brings along every one of its kind next to it, in its room.
		done = set()
		groups = []
		for i in bad:
			if i in done:
				continue
			s = room_of(creatures[i], spaces)
			g, todo = [], [i]
			while todo:
				k = todo.pop()
				if k in g:
					continue
				g.append(k)
				for j, o in enumerate(creatures):
					if j not in g and o["kind"] == creatures[k]["kind"] and room_of(o, spaces) is s and \
							math.dist((o["pos"][0], o["pos"][2]), (creatures[k]["pos"][0], creatures[k]["pos"][2])) < 2.6:
						todo.append(j)
			done.update(g)
			groups.append((s, g))
		for s, g in groups:
			names = ", ".join("%s %s" % (creatures[k]["kind"], creatures[k]["pos"]) for k in g)
			total += len([k for k in g if k in bad])
			if not fix:
				print("%-13s %-18s %s" % (did, s[0], names))
				continue
			ok, why = move_group(did, s, g, creatures, spaces, deadly, blocks, crushers, shapes)
			print("%-13s %-18s %s -> %s" % (did, s[0], names, why if not ok else ", ".join(str(creatures[k]["pos"]) for k in g)))
		if fix:
			out = json.dumps(plan, **layout(text))
			if text.endswith("\n"):
				out += "\n"
			open(full, "w", encoding="utf-8", newline="").write(out)
	print("%d enemies %s" % (total, "moved (see above)" if fix else "too close to a doorway"))
	return total


def move_group(did, s, g, creatures, spaces, deadly, blocks, crushers, shapes):
	"""Find the group a good spot; if none is AIM from every doorway, take one just past the rule."""
	# Tries, best first: the pack as it stands, far off; then just past the rule; then the pack squeezed
	# closer together; then each enemy on its own; last, each on its own as far off as the room allows.
	for aim, squeeze in ((AIM, 1.0), (MIN_GAP + 0.15, 1.0), (MIN_GAP + 0.15, 0.6)):
		ok, why = _move_group(s, g, creatures, spaces, deadly, blocks, crushers, shapes, aim, squeeze)
		if ok:
			return ok, why
	for aim in (MIN_GAP + 0.15, 0.0):
		left = []
		for k in g:
			ok, why = _move_group(s, [k], creatures, spaces, deadly, blocks, crushers, shapes, aim, 1.0)
			if not ok:
				left.append(k)
		if not left:
			return True, "" if aim > 0 else "(as far as the room allows)"
		g = left
	return False, why


def _move_group(s, g, creatures, spaces, deadly, blocks, crushers, shapes, aim, squeeze=1.0):
	ops = openings(s, spaces)
	fl = s[5]
	members = [creatures[k] for k in g]
	cx = sum(c["pos"][0] for c in members) / len(members)
	cz = sum(c["pos"][2] for c in members) / len(members)
	offs = [((c["pos"][0] - cx) * squeeze, (c["pos"][2] - cz) * squeeze) for c in members]
	others = [(o["pos"][0], o["pos"][2]) for j, o in enumerate(creatures) if j not in g and
		abs(float(o.get("floor", 0.0)) - fl) < 2.6]
	shape = shapes.get(s[0])
	poly = shape["poly"] if shape and shape.get("poly") else None
	best, best_score = None, -1e9
	why = {}
	step = 0.25
	for gx in np.arange(s[1] + WALL, s[3] - WALL + 1e-6, step):
		for gz in np.arange(s[2] + WALL, s[4] - WALL + 1e-6, step):
			score, fine = 0.0, True
			near = 1e9
			seen = False
			for (ox, oz), c in zip(offs, members):
				p = (gx + ox, gz + oz)
				r = BIG.get(c["kind"], 0.4)
				if not (s[1] + WALL <= p[0] <= s[3] - WALL and s[2] + WALL <= p[1] <= s[4] - WALL):
					why["walls"] = why.get("walls", 0) + 1
					fine = False
					break
				if poly and (not point_in_poly(p, poly) or poly_edge_dist(p, poly) < WALL):
					why["shape"] = why.get("shape", 0) + 1
					fine = False
					break
				near = min(near, min(seg_dist(p, a, b) for _, a, b, _ in ops))
				if near < aim:
					why["doorway"] = why.get("doorway", 0) + 1
					fine = False
					break
				for d in deadly:
					if d[1] - 1.0 < p[0] < d[3] + 1.0 and d[2] - 1.0 < p[1] < d[4] + 1.0:
						why["deadly"] = why.get("deadly", 0) + 1
						fine = False
				for b in blocks:
					if b[6] < fl + 0.3 or b[5] > fl + 1.8:
						continue   # a floor you walk on, or something hanging overhead
					q0, q1 = p[0] - b[0], p[1] - b[1]
					lx = q0 * math.cos(b[4]) - q1 * math.sin(b[4])
					lz = q0 * math.sin(b[4]) + q1 * math.cos(b[4])
					pad = r if b[7] == "junk" else BODY + r + (0.6 if b[7] in ("trap", "secret") else 0.0)  # (junk: just its own size)
					if abs(lx) < b[2] + pad and abs(lz) < b[3] + pad:
						why["model %s" % b[8]] = why.get("model %s" % b[8], 0) + 1
						fine = False
						break
				for cr in crushers:
					if abs(cr["pos"][1] - 1.25 - fl) < 1.0 and abs(p[0] - cr["pos"][0]) < 2.0 and abs(p[1] - cr["pos"][2]) < 2.0:
						why["crusher"] = why.get("crusher", 0) + 1
						fine = False
				if not fine:
					break
				if any(math.dist(p, o) < APART + r for o in others):
					why["enemy"] = why.get("enemy", 0) + 1
					fine = False
					break
				seen = seen or in_view(p, ops)
			if not fine:
				continue
			moved = math.dist((gx, gz), (cx, cz))
			score = min(near, 7.0) * (4.0 if aim == 0.0 else 1.0) + (0.0 if seen else 3.0) - 0.35 * moved
			if score > best_score:
				best, best_score = (gx, gz), score
	if best is None:
		top = sorted(why.items(), key=lambda kv: -kv[1])[:4]
		return False, "NO GOOD SPOT (left where it was): %s" % top
	for (ox, oz), c in zip(offs, members):
		c["pos"][0] = round(float(best[0] + ox), 3)
		c["pos"][2] = round(float(best[1] + oz), 3)
	return True, ""


if __name__ == "__main__":
	n = scan("--fix" in sys.argv)
	sys.exit(0 if "--fix" in sys.argv or n == 0 else 1)
