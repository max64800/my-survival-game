# Room shapes for the dungeons (F1304, owner Dec 8: "all the rooms are square boxes. Use triangle foundations here and
# there to make round (12-sided) rooms and other shapes"). Owner's picks: round rooms, rounded-corner halls, half-round
# ends, round towers in corners; 2-4 rooms in every dungeon.
#
# How it fits the 2 m grid (the rock, the doorways, the traps and the floor cells all stay where they are):
#   * A rounded corner is two 2 m walls, one turned 30 deg and one 60 deg (like a Conan round tower's ring). It takes
#     2.732 m (1 + sqrt 3) off each side. So a side next to a rounded corner can't sit on the room's old wall line:
#     it sits INSET = 2 - sqrt 3 = 0.268 m inside it, and then every flat side starts and ends on whole metres.
#   * 0.268 m is less than a wall's 0.3 m thickness: the old doorways stay on the old wall line and still touch the
#     inset wall beside them (a 27 cm step, like a thick door frame). A doorway's hole must open onto a flat side.
#   * An 8 x 8 room with all four corners rounded is a true 12-sided round room (7.46 m across). Its floor can be the
#     Conan pattern: a hexagon of 6 triangles in the middle, a square on each of its sides, a triangle between each two
#     squares. The 27 cm under each doorway gets a doorstep slab (1 cm over the corridor floor: no shimmer).
#   * Every other shape keeps the room's square floor and ceiling; they run on under the walls into the hidden corners.
#   * A round corner tower (part 2) stands in a square corner: a quarter of a 12-sided tower of 2 m walls, centred on
#     the corner. It takes 2 + sqrt 3 = 3.73 m of each side: a 1 m stub straight out of each wall, then two 2 m walls
#     turned 30 and 60 deg. The old walls behind it stay (hidden inside the tower), so both its sides keep their line.
#   * A side between two square corners stays on its old line: the maker keeps its old walls there.
# The plan's "shapes" list tells the tests where the walls are (tests/test_dungeon_shapes.gd).
import math
import random

SQ3 = math.sqrt(3.0)
INSET = 2.0 - SQ3          # a side next to a rounded corner stands this far inside the room's old wall line
CUT = 3.0                  # a rounded corner starts this far from the old corner along each side (INSET + 1 + sqrt 3)
CORNERS = ("nw", "ne", "se", "sw")
TOWER = 2.0 + SQ3          # a corner tower takes this much of each side
# (a tower's outline from the corner's first side to its second, as (along the x side's line, along the z side's line))
_TOWER_UV = [(0.0, TOWER), (1.0, TOWER), (1.0 + SQ3, 1.0 + SQ3), (TOWER, 1.0), (TOWER, 0.0)]
SIDE_YAW = {"n": 0.0, "s": 180.0, "w": 90.0, "e": 270.0}   # back against this wall: front (+z) into the room (decor.py's)


def rot_of(yaw):
	"""A piece's rot for a yaw in 30 deg steps: 0-3 = quarter turns, 4-15 = (rot - 4) x 30 deg (DungeonBuild)."""
	y = int(round(yaw)) % 360
	if abs(((yaw - y) + 180.0) % 360.0 - 180.0) > 1e-3 or y % 30:
		raise ValueError("yaw %s is not a 30 deg step" % yaw)
	return y // 90 if y % 90 == 0 else 4 + y // 30


def yaw_of_dir(dx, dz):
	"""The yaw that turns a piece's +x along (dx, dz) (Godot: +yaw turns x toward -z)."""
	return math.degrees(math.atan2(-dz, dx)) % 360.0


def face_yaw(nx, nz):
	"""The yaw that turns a model's front (+z) to face (nx, nz)."""
	return math.degrees(math.atan2(nx, nz)) % 360.0


def turn(vx, vz, yaw):
	"""(vx, vz) turned by `yaw` degrees, Godot's way."""
	a = math.radians(yaw)
	return vx * math.cos(a) + vz * math.sin(a), -vx * math.sin(a) + vz * math.cos(a)


class Shape:
	"""One shaped room: its old box (x0, z0, x1, z1), which corners are rounded, and `poly`: the walls' middle line,
	round the room (north side west to east first)."""

	def __init__(self, room, box, rounded, floor_y, height, level=1, conan=False, towers=()):
		self.room, self.box, self.rounded = room, tuple(float(v) for v in box), set(rounded)
		self.towers = set(towers)
		self.floor_y, self.height, self.level, self.conan = float(floor_y), int(height), level, conan
		x0, z0, x1, z1 = self.box
		if self.rounded - set(CORNERS):
			raise ValueError("%s: unknown corners %s" % (room, self.rounded - set(CORNERS)))
		self.inset = {
			"n": bool({"nw", "ne"} & self.rounded), "s": bool({"sw", "se"} & self.rounded),
			"w": bool({"nw", "sw"} & self.rounded), "e": bool({"ne", "se"} & self.rounded)}
		for c in CORNERS:   # (a square corner between two inset sides would leave walls of 1.73 m: none fit)
			if c not in self.rounded and self.inset[c[0]] and self.inset[c[1]]:
				raise ValueError("%s: corner %s must be rounded too (both its sides are inset)" % (room, c))
		cut = {c: CUT if c in self.rounded else TOWER if c in self.towers else 0.0 for c in CORNERS}
		for side, (c1, c2), length in (("n", ("nw", "ne"), x1 - x0), ("s", ("sw", "se"), x1 - x0),
				("w", ("nw", "sw"), z1 - z0), ("e", ("ne", "se"), z1 - z0)):   # (2 m of flat wall left on every side)
			if length - cut[c1] - cut[c2] < 2.0 - 1e-6:
				raise ValueError("%s: its %s side is too short for those corners" % (room, side))
		for c in self.towers:   # (a tower stands in a square corner whose two sides keep their old line)
			if c not in CORNERS or c in self.rounded or self.inset[c[0]] or self.inset[c[1]]:
				raise ValueError("%s: no room for a tower in corner %s" % (room, c))
		self.old = {"n": z0, "s": z1, "w": x0, "e": x1}
		L = self.line = {"n": z0 + INSET * self.inset["n"], "s": z1 - INSET * self.inset["s"],
			"w": x0 + INSET * self.inset["w"], "e": x1 - INSET * self.inset["e"]}
		R = self.rounded

		def tower(c):   # (its outline, in the poly's order: nw and se start on their z side's line, ne and sw end on it)
			sx, sz = (1, 1) if c == "nw" else (-1, 1) if c == "ne" else (-1, -1) if c == "se" else (1, -1)
			ox, oz = (x0 if sx > 0 else x1), (z0 if sz > 0 else z1)
			uv = _TOWER_UV if c in ("nw", "se") else _TOWER_UV[::-1]
			return [(ox + sx * u, oz + sz * v) for u, v in uv]
		T = self.towers
		pts = []
		pts += [(L["w"], z0 + CUT), (L["w"] + 1.0, z0 + CUT - SQ3), (x0 + CUT, L["n"])] if "nw" in R else tower("nw") if "nw" in T else [(L["w"], L["n"])]
		pts += [(x1 - CUT, L["n"]), (x1 - CUT + SQ3, L["n"] + 1.0), (L["e"], z0 + CUT)] if "ne" in R else tower("ne") if "ne" in T else [(L["e"], L["n"])]
		pts += [(L["e"], z1 - CUT), (L["e"] - 1.0, z1 - CUT + SQ3), (x1 - CUT, L["s"])] if "se" in R else tower("se") if "se" in T else [(L["e"], L["s"])]
		pts += [(x0 + CUT, L["s"]), (x0 + CUT - SQ3, L["s"] - 1.0), (L["w"], z1 - CUT)] if "sw" in R else tower("sw") if "sw" in T else [(L["w"], L["s"])]
		self.poly = pts

	def edges(self):
		"""(a, b, side) for every edge: side = n/s/w/e for a flat one, '' for a corner's turned walls."""
		out = []
		for i, a in enumerate(self.poly):
			b = self.poly[(i + 1) % len(self.poly)]
			side = ""   # (a corner's or a tower's own walls)
			if abs(a[1] - b[1]) < 1e-6:
				side = "n" if abs(a[1] - self.line["n"]) < 1e-6 else "s" if abs(a[1] - self.line["s"]) < 1e-6 else ""
			elif abs(a[0] - b[0]) < 1e-6:
				side = "w" if abs(a[0] - self.line["w"]) < 1e-6 else "e" if abs(a[0] - self.line["e"]) < 1e-6 else ""
			out.append((a, b, side))
		return out

	def replaces(self, side, line, along):
		"""Is the old wall on `side`, `line`, middle at `along` one this shape takes the place of?"""
		x0, z0, x1, z1 = self.box
		if not self.inset[side] or abs(line - self.old[side]) > 1e-6:
			return False
		lo, hi = (x0, x1) if side in "ns" else (z0, z1)
		return lo < along < hi

	# --- the walls ---
	def walls(self, doors):
		"""[(piece, x, z, rot)]: one row of the new walls (inset sides and corners; a side on its old line keeps its old
		walls). `doors` = {side: [(lo, hi), ...]}: doorway spans on the old wall lines (no new wall in front of them).
		A flat stretch is 2 m walls, and a 1 m narrow wall for an odd metre."""
		out = []
		for a, b, side in self.edges():
			if not side:   # (a corner's turned walls: 2 m; a tower's stubs: 1 m)
				dx, dz = b[0] - a[0], b[1] - a[1]
				el = math.hypot(dx, dz)
				if abs(el - 2.0) > 1e-6 and abs(el - 1.0) > 1e-6:
					raise ValueError("%s: a corner wall is %.3f m" % (self.room, el))
				out.append(("wall" if el > 1.5 else "wall_narrow", (a[0] + b[0]) / 2, (a[1] + b[1]) / 2,
					rot_of(yaw_of_dir(dx, dz) % 180.0)))
				continue
			if not self.inset[side]:
				continue
			along_x = side in "ns"
			lo, hi = sorted((a[0], b[0]) if along_x else (a[1], b[1]))
			stretches = [(lo, hi)]
			for dlo, dhi in doors.get(side, []):
				if dlo + 1.0 < lo - 1e-6 or dhi - 1.0 > hi + 1e-6:
					raise ValueError("%s: the doorway %s-%s on the %s side opens onto a corner wall (flat side %.2f-%.2f)"
						% (self.room, dlo, dhi, side, lo, hi))
				nxt = []
				for s0, s1 in stretches:
					if dhi <= s0 or dlo >= s1:
						nxt.append((s0, s1))
						continue
					if dlo > s0:
						nxt.append((s0, dlo))
					if dhi < s1:
						nxt.append((dhi, s1))
				stretches = nxt
			for s0, s1 in stretches:
				if abs((s1 - s0) - round(s1 - s0)) > 1e-6:
					raise ValueError("%s: a %.3f m stretch on the %s side" % (self.room, s1 - s0, side))
				at = s0
				while at < s1 - 1e-6:
					w = 2.0 if s1 - at >= 2.0 - 1e-6 else 1.0
					mid = at + w / 2
					x, z = (mid, self.line[side]) if along_x else (self.line[side], mid)
					out.append(("wall" if w == 2.0 else "wall_narrow", x, z, 0 if along_x else 1))
					at += w
		return out

	# --- the Conan floor (an 8 x 8 round room) ---
	def conan_floor(self):
		"""[(piece, x, z, rot)]: 6 triangles round the middle, 6 squares on the hexagon's sides, 6 triangles between
		them. The squares face north, south and every 60 deg between (so the north and south rims are a square's edge,
		the east and west ones a triangle's)."""
		x0, z0, x1, z1 = self.box
		if x1 - x0 != 8 or z1 - z0 != 8 or len(self.rounded) != 4:
			raise ValueError("%s: the Conan floor needs an 8 x 8 room with every corner rounded" % self.room)
		cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
		out = []
		for k in range(6):
			phi = 270.0 + 60.0 * k                 # a square's outward direction (from +x toward +z: 270 = north)
			ux, uz = math.cos(math.radians(phi)), math.sin(math.radians(phi))
			# (a triangle at rot 0 has its edge facing +z = direction 90; yaw y turns that to direction 90 - y)
			d = SQ3 - SQ3 / 3.0                    # inner triangle: its outer edge sqrt 3 out, its middle 1/3 of its height in
			out.append(("floor_triangle", cx + ux * d, cz + uz * d, rot_of((90.0 - phi) % 360.0)))
			d = SQ3 + 1.0
			out.append(("floor", cx + ux * d, cz + uz * d, rot_of((90.0 - phi) % 90.0)))
			phi2 = phi + 30.0                      # outer triangle between two squares, its edge on the rim
			vx, vz = math.cos(math.radians(phi2)), math.sin(math.radians(phi2))
			d = (2.0 + SQ3) - SQ3 / 3.0
			out.append(("floor_triangle", cx + vx * d, cz + vz * d, rot_of((90.0 - phi2) % 360.0)))
		return out

	def doorsteps(self, doors, stairs_below=None):
		"""[(x, z)]: a 2 m floor slab under each doorway's hole, from the round floor's rim back into the corridor
		(it covers the 27 cm between the old wall line and the round floor). Where stairs come up to the doorway
		(stairs_below(x, z) is true), the slab lies inside instead, from the old line over the rim (Dec 8: Brassgate's
		Back Stair: a slab out over its top step was a ceiling you walked into)."""
		out = []
		for side, spans in doors.items():
			inward = {"n": 1, "s": -1, "w": 1, "e": -1}[side]
			c = self.old[side] + inward * (INSET - 1.0)
			for lo, hi in spans:
				mid = (lo + hi) / 2
				x, z = (mid, c) if side in "ns" else (c, mid)
				if stairs_below and stairs_below(x, z):
					c2 = self.old[side] + inward * 1.0
					x, z = (mid, c2) if side in "ns" else (c2, mid)
				out.append((x, z))
		return out

	# --- inside? ---
	def dist_in(self, x, z):
		"""How far (x, z) is inside the walls' middle line (negative: outside)."""
		d = min(_seg_dist((x, z), a, b) for a, b, _s in self.edges())
		return d if _point_in(self.poly, x, z) else -d

	def holds(self, x, y, z):
		x0, z0, x1, z1 = self.box
		return x0 - 0.05 <= x <= x1 + 0.05 and z0 - 0.05 <= z <= z1 + 0.05 and self.floor_y - 0.6 <= y <= self.floor_y + self.height

	def nearest_edge(self, x, z, need=0.0):
		"""The edge nearest (x, z) that is at least `need` m long: (a, b, inward unit normal)."""
		best = None
		for a, b, _s in self.edges():
			if math.dist(a, b) < need - 1e-6:
				continue
			d = _seg_dist((x, z), a, b)
			if best is None or d < best[0]:
				best = (d, a, b)
		_d, a, b = best
		el = math.dist(a, b)
		nx, nz = -(b[1] - a[1]) / el, (b[0] - a[0]) / el
		if not _point_in(self.poly, (a[0] + b[0]) / 2 + nx * 0.3, (a[1] + b[1]) / 2 + nz * 0.3):
			nx, nz = -nx, -nz
		return a, b, (nx, nz)

	def plan_entry(self):
		return {"room": self.room, "level": self.level, "floor": round(self.floor_y, 3), "top": round(self.floor_y + self.height, 3),
			"box": list(self.box), "conan": self.conan, "towers": sorted(self.towers), "poly": [[round(p[0], 4), round(p[1], 4)] for p in self.poly]}


def _point_in(poly, x, z):
	inside = False
	for i, (ax, az) in enumerate(poly):
		bx, bz = poly[(i + 1) % len(poly)]
		if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
			inside = not inside
	return inside


def _seg_dist(p, a, b):
	dx, dz = b[0] - a[0], b[1] - a[1]
	t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / (dx * dx + dz * dz)))
	return math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz)


# --- moving the things that stood against the old square walls (or now in a hidden corner) ---
def _corners_of(mid, foot, yaw):
	hx, hz = foot[0] / 2, foot[1] / 2
	out = []
	for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
		vx, vz = turn(sx * hx, sz * hz, yaw)
		out.append((mid[0] + vx, mid[1] + vz))
	return out


def _box_in(box, x, z):
	x0, z0, x1, z1 = box
	return min(x - x0, x1 - x, z - z0, z1 - z)


def refit(shape, x, z, yaw, half=0.3, foot=None, mid=None, room_gap=0.15, loose=False):
	"""Where a thing goes now: (x, z, yaw, moved). It moves if it stood against an old wall this shape replaced (it
	keeps its distance, but from the new wall, turned to face the room), or if any part of it now pokes into a wall or a
	hidden corner (it slides toward the room's middle, just far enough). `half` = its half width; `foot`/`mid` = a
	decor footprint (size, middle); `loose` = junk (it only ever slides, so a pile stays a pile)."""
	x0, z0, x1, z1 = shape.box
	gaps = {"n": z - z0, "s": z1 - z, "w": x - x0, "e": x1 - x}
	side = min(gaps, key=gaps.get)
	d = gaps[side]
	off = (mid[0] - x, mid[1] - z) if foot else (0.0, 0.0)

	def margin(px, pz, pyaw):   # (how far its worst point is inside the new walls)
		if foot:
			ox, oz = turn(*turn(off[0], off[1], -yaw), pyaw)
			return min(shape.dist_in(cx, cz) for cx, cz in _corners_of((px + ox, pz + oz), foot, pyaw))
		return shape.dist_in(px, pz)
	if foot:
		need = min(room_gap, min(_box_in(shape.box, cx, cz) for cx, cz in _corners_of(mid, foot, yaw))) - 0.01
		half = max(foot) / 2
	else:
		need = min(half + room_gap, d) - 0.01
	# (by a wall that moved, or by an old wall a corner tower now stands in front of)
	against = (shape.inset[side] or (shape.towers and margin(x, z, yaw) < need)) and d <= half + 0.45 and not loose
	if margin(x, z, yaw) >= need and not against:
		return x, z, yaw, False
	if against:   # onto the nearest new wall (long enough for it), as far from it as it was from the old one
		a, b, (nx, nz) = shape.nearest_edge(x, z, need=2.0 * half + 0.2)
		el = math.dist(a, b)
		ux, uz = (b[0] - a[0]) / el, (b[1] - a[1]) / el
		t = (x - a[0]) * ux + (z - a[1]) * uz
		m = half + 0.1
		t = max(m, min(el - m, t)) if el > 2 * m else el / 2
		faced = abs(((yaw - SIDE_YAW[side]) + 180.0) % 360.0 - 180.0) < 1.0   # (its back to that wall)
		nyaw = face_yaw(nx, nz) if faced else yaw
		for step in range(40):
			depth = d + 0.05 * step
			px, pz = a[0] + ux * t + nx * depth, a[1] + uz * t + nz * depth
			if margin(px, pz, nyaw) >= need:
				return px, pz, nyaw, True
		raise ValueError("%s: no room for a thing from (%.2f, %.2f)" % (shape.room, x, z))
	cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	dl = math.hypot(cx - x, cz - z)
	for step in range(1, 80):   # (toward the middle, 5 cm at a time)
		f = min(1.0, 0.05 * step / dl)
		px, pz = x + (cx - x) * f, z + (cz - z) * f
		if margin(px, pz, yaw) >= need:
			return px, pz, yaw, True
	raise ValueError("%s: no room for a thing from (%.2f, %.2f)" % (shape.room, x, z))


def fit(shapes, props, creatures, chests, lights, skip_roles=("door",), skip_models=()):
	"""Moves everything in the shaped rooms that the new walls would hide or cut. Returns the things that moved."""
	moved = []

	def find(x, y, z):
		for s in shapes:
			if s.holds(x, y, z):
				return s
		return None
	for p in props:
		if p.get("role") in skip_roles or p["model"] in skip_models:
			continue
		x, y, z = p["pos"]
		s = find(x, y, z)
		if s is None:
			continue
		foot, mid = p.get("foot"), p.get("mid")
		nx, nz, nyaw, did = refit(s, x, z, p["yaw"], foot=foot, mid=mid, loose=p.get("role") == "junk")
		if did:
			if mid:
				ox, oz = turn(*turn(mid[0] - x, mid[1] - z, -p["yaw"]), nyaw)
				p["mid"] = [round(nx + ox, 3), round(nz + oz, 3)]
			p["pos"] = [round(nx, 3), y, round(nz, 3)]
			p["yaw"] = round(nyaw % 360.0, 1)
			moved.append(p.get("label") or p["model"])
	for c in creatures + chests:
		x, y, z = c["pos"]
		s = find(x, y, z)
		if s is None:
			continue
		nx, nz, nyaw, did = refit(s, x, z, c["yaw"], half=0.5, loose="kind" in c and "label" not in c)
		if did:
			c["pos"] = [round(nx, 3), y, round(nz, 3)]
			c["yaw"] = round(nyaw % 360.0, 1)
			moved.append(c.get("label") or c.get("kind"))
	for i, (x, y, z) in enumerate(lights):
		s = find(x, y, z)
		if s is None:
			continue
		nx, nz, _y, did = refit(s, x, z, 0.0, half=0.2)
		if did:
			lights[i] = [round(nx, 2), y, round(nz, 2)]
			moved.append("light")
	return moved


# --- part 2: shaping a room of a finished plan (the JSON, or a maker's plan just before it is written) ---
# (Most makers no longer rebuild their JSON exactly, and the Hammer Works must never be rebuilt: so the shapes are
# put on the plan itself, the same way for the JSON and for its maker. Rooms only meet through doorways, every other
# stretch of a room's box line is rock wall.)
ROCK_WALLS = ("wall", "ruin_wall_worn", "ruin_wall_collapsed", "wall_mossy")
LINE_IDS = ROCK_WALLS + ("half_wall", "wall_narrow", "doorway", "wall_barred")
WALL_PROPS = ("dungeon/wall_old.glb",)    # (the wood dungeons' rotten walls and floors: props in the pieces' places)
FLOOR_PROPS = ("dungeon/floor_old.glb",)
DOOR_PROPS = ("dungeon/dungeon_entrance.glb", "dungeon/wall_cracked.glb", "dungeon/door_loot.glb", "dungeon/gate_round.glb",
	"dungeon/portcullis.glb", "dungeon/brass_door_ring.glb", "dungeon/entrance_stone.glb", "dungeon/gate_iron.glb")   # (doors in a wall line: junk and decor keep 2 m from them, like from a doorway)
FIXED_IDS = ("stairs", "column", "column_shaft", "column_base", "column_capital", "pillar", "railing", "ladder", "beam",
	"brace", "mine_prop", "foundation")


def _along(p, side):
	return p["pos"][0] if side in "ns" else p["pos"][2]


def _on_line(p, side, line, lo, hi):
	x, _y, z = p["pos"]
	r = int(p.get("rot", 0))
	if side in "ns":
		return r in (0, 2) and abs(z - line) < 0.02 and lo < x < hi
	return r in (1, 3) and abs(x - line) < 0.02 and lo < z < hi


def from_plan(plan, room, box, rounded=(), towers=(), conan=False, level=1, floor=None):
	"""A Shape for `room` (its old box), its floor and height read from the plan: the floor is the box's most common
	floor height (or `floor`, where two levels stand over each other), the height reaches the top of the stack of walls
	standing on its box lines from that floor up (a level above it is not counted)."""
	x0, z0, x1, z1 = (float(v) for v in box)
	if floor is None:
		inside = [p["pos"][1] for p in plan["pieces"] if p["id"] == "floor" and x0 < p["pos"][0] < x1 and z0 < p["pos"][2] < z1]
		inside += [p["pos"][1] for p in plan["props"] if p["model"] in FLOOR_PROPS and x0 < p["pos"][0] < x1 and z0 < p["pos"][2] < z1]
		if not inside:
			raise ValueError("%s: no floor in its box" % room)
		fy = min(inside)
		fy = max(set(v for v in inside if v < fy + 1.5), key=inside.count)   # (a pit below the floor: not the floor)
	else:
		fy = float(floor)
	tops = {}   # (wall bottom y: how tall)
	for side, line, lo, hi in (("n", z0, x0, x1), ("s", z1, x0, x1), ("w", x0, z0, z1), ("e", x1, z0, z1)):
		for p in plan["pieces"]:
			if p["id"] in ROCK_WALLS + ("half_wall", "wall_barred", "wall_narrow") and _on_line(p, side, line, lo, hi):
				y = round(p["pos"][1], 2)
				tops[y] = max(tops.get(y, 0.0), 1.0 if p["id"] == "half_wall" else 2.0)
		for p in plan["props"]:
			if p["model"] in WALL_PROPS and _prop_on_line(p, side, line, lo, hi):
				y = round(p["pos"][1], 2)
				tops[y] = max(tops.get(y, 0.0), 2.0)
	top = round(fy, 2)
	while top in tops:
		top = round(top + tops[top], 2)
	return Shape(room, box, rounded, fy, round(top - fy), level, conan=conan, towers=towers)


def _prop_on_line(pr, side, line, lo, hi):
	x, _y, z = pr["pos"]
	along_x = round(pr["yaw"]) % 180 == 0
	if side in "ns":
		return along_x and abs(z - line) < 0.02 and lo < x < hi
	return not along_x and abs(x - line) < 0.02 and lo < z < hi


def apply(plan, shapes, seed=1304, allow_wall_props=False):
	"""Puts the shaped rooms on `plan` (in place): their old box walls on the moved sides go, the new walls (and the
	towers) come in rows up to the old walls' height, looking like the walls they replace (plain, mossy, worn, broken
	at the top, or the wood dungeons' rotten-wall props), a round room gets its floor of triangles; then everything
	that stood in the way moves (fit). Returns what moved. Raises if a doorway, a trap in a wall or a fixed piece
	(stairs, columns...) is in the way."""
	rng = random.Random(seed)
	door_pts = {}   # (room: the middles of its doorways, for the junk's walk lines)
	for sh in shapes:
		pieces, props = plan["pieces"], plan["props"]
		x0, z0, x1, z1 = sh.box
		top = sh.floor_y + sh.height
		doors, gone, gone_props, rows, looks, mat = {}, set(), set(), {}, {}, None
		all_spans = {}   # (every side's doorways, also on sides that keep their line: for the walk lines)

		def in_rows(y):
			return sh.floor_y - 0.05 <= y < top - 0.05

		def wall_row(side, line, lo, hi):
			"""[(kind, index, along, y, look)] of the rock walls and half walls on one box line."""
			out = []
			for i, p in enumerate(pieces):
				if p["id"] in LINE_IDS and _on_line(p, side, line, lo, hi) and in_rows(p["pos"][1]):
					out.append(("piece", i, _along(p, side), p["pos"][1], p["id"]))
			for i, pr in enumerate(props):
				if pr["model"] in WALL_PROPS and _prop_on_line(pr, side, line, lo, hi) and in_rows(pr["pos"][1]):
					out.append(("prop", i, _along(pr, side), pr["pos"][1], pr["model"]))
			return out
		for side in "nsew":
			line = sh.old[side]
			lo, hi = (x0, x1) if side in "ns" else (z0, z1)
			on = wall_row(side, line, lo, hi)
			cover = sorted((a - 1.0, a + 1.0) for kind, i, a, y, look in on
				if look in ROCK_WALLS + ("wall_barred",) + WALL_PROPS and abs(y - sh.floor_y) < 0.05)
			spans, at = [], lo   # (the floor row's stretches no rock wall covers: doorways)
			for c0, c1 in cover:
				if c0 > at + 1e-6:
					spans.append((at, c0))
				at = max(at, c1)
			if at < hi - 1e-6:
				spans.append((at, hi))
			for c in sh.towers:   # (a tower needs its two sides' first 3.73 m to be plain wall)
				if side in c:
					near = lo if c[1 if side in "ns" else 0] in "wn" else hi
					for s0, s1 in spans:
						if s1 > near - TOWER - 0.2 and s0 < near + TOWER + 0.2:
							raise ValueError("%s: a doorway %.1f-%.1f where the %s tower stands" % (sh.room, s0, s1, c))
			for kind, i, a, y, look in on:
				if any(s0 - 1e-6 <= a <= s1 + 1e-6 for s0, s1 in spans):
					continue   # (a doorway's own pieces stay on the old line)
				if look in ("doorway", "wall_narrow"):
					continue
				if look == "wall_barred":   # (a side that keeps its line keeps its barred window, unless a tower stands there)
					by_tower = any(side in c and abs(a - (lo if c[1 if side in "ns" else 0] in "wn" else hi)) < TOWER + 1.2
						for c in sh.towers)
					if sh.inset[side] or by_tower:
						raise ValueError("%s: a barred wall on its %s side" % (sh.room, side))
					continue
				yr = round(y - sh.floor_y, 3)
				rows[yr] = "half_wall" if look == "half_wall" else rows.get(yr, "wall")
				if look != "half_wall":
					looks.setdefault(yr, []).append((kind, look, props[i] if kind == "prop" else None))
				if kind == "piece":
					mat = mat or pieces[i]["mat"]
				if not sh.inset[side]:
					continue   # (a side that keeps its line: its walls only tell the rows and the looks)
				(gone if kind == "piece" else gone_props).add(i)
			all_spans[side] = spans
			if sh.inset[side]:
				doors[side] = spans
				for pr in props:   # (a trap or a secret built into the wall)
					if pr.get("role") in ("trap", "secret") and "wall" in pr["model"] and not allow_wall_props:
						x, y, z = pr["pos"]
						if abs((z if side in "ns" else x) - line) < 0.2 and lo < (x if side in "ns" else z) < hi and in_rows(y):
							raise ValueError("%s: %s in its %s wall" % (sh.room, pr["model"], side))
		for p in pieces:   # (fixed pieces against a moved wall would poke through it)
			if p["id"] in FIXED_IDS and sh.holds(*p["pos"]) and sh.dist_in(p["pos"][0], p["pos"][2]) < 0.3:
				raise ValueError("%s: a %s at %s in the way of its new walls" % (sh.room, p["id"], p["pos"]))
		if not rows or not mat:
			raise ValueError("%s: no walls found on its box" % sh.room)
		new_pieces, new_props = [], []
		top_row = max(y for y, k in rows.items() if k == "wall")
		for pid, x, z, rot in sh.walls(doors):
			a = math.radians(rot * 90.0 if rot < 4 else (rot - 4) * 30.0)
			nx, nz = math.sin(a), math.cos(a)   # (the wall's front: its +z turned by the yaw)
			if not _point_in(sh.poly, x + nx * 0.3, z + nz * 0.3):
				nx, nz = -nx, -nz
			for y, kind in sorted(rows.items()):
				if kind == "half_wall":
					if pid == "wall":
						new_pieces.append(("half_wall", x, sh.floor_y + y, z, rot))
					continue   # (no half-height narrow wall: the ceiling's edge covers a 1 m stub's top)
				if pid != "wall":
					new_pieces.append((pid, x, sh.floor_y + y, z, rot))
					continue
				lk, look, like = rng.choice(looks[y])
				if lk == "prop":
					q = dict(like)
					q["pos"], q["yaw"] = [round(x, 3), round(sh.floor_y + y, 3), round(z, 3)], round(face_yaw(nx, nz), 1)
					new_props.append(q)
					continue
				if look == "ruin_wall_collapsed" and y != top_row:
					look = "ruin_wall_worn"
				new_pieces.append((look, x, sh.floor_y + y, z, rot))
		floor_mat = mat
		if sh.conan:
			tiles = [i for i, p in enumerate(pieces) if p["id"] == "floor" and abs(p["pos"][1] - sh.floor_y) < 0.005
				and x0 < p["pos"][0] < x1 and z0 < p["pos"][2] < z1]
			ptiles = [i for i, pr in enumerate(props) if pr["model"] in FLOOR_PROPS and abs(pr["pos"][1] - sh.floor_y) < 0.005
				and x0 < pr["pos"][0] < x1 and z0 < pr["pos"][2] < z1]
			if len(tiles) + len(ptiles) != 16:
				raise ValueError("%s: a round floor needs the room's 16 floor tiles (it has %d)" % (sh.room, len(tiles) + len(ptiles)))
			floor_mat = pieces[tiles[0]]["mat"] if tiles else mat
			gone |= set(tiles)
			gone_props |= set(ptiles)
		plan["pieces"] = pieces = [p for i, p in enumerate(pieces) if i not in gone]
		plan["props"] = [pr for i, pr in enumerate(props) if i not in gone_props] + new_props
		for pid, x, y, z, rot in new_pieces:
			pieces.append({"id": pid, "mat": mat, "pos": [round(x, 3), round(y, 3), round(z, 3)], "rot": rot})
		door_pts[sh.room] = [((lo + hi) / 2, sh.old[sd]) if sd in "ns" else (sh.old[sd], (lo + hi) / 2)
			for sd, spans in all_spans.items() for lo, hi in (spans or [])]
		if sh.conan:
			for pid, x, z, rot in sh.conan_floor():
				pieces.append({"id": pid, "mat": floor_mat, "pos": [round(x, 3), sh.floor_y, round(z, 3)], "rot": rot})
			def stairs_below(x, z, fy=sh.floor_y):
				return any(p["id"].startswith("stairs") and abs(p["pos"][0] - x) < 1.6 and abs(p["pos"][2] - z) < 1.6
					and fy - 4.0 < p["pos"][1] < fy - 0.05 for p in pieces)
			for x, z in sh.doorsteps({s: v for s, v in doors.items() if v}, stairs_below):   # (1 cm over the corridor's floor)
				pieces.append({"id": "floor", "mat": floor_mat, "pos": [round(x, 3), round(sh.floor_y + 0.01, 3), round(z, 3)], "rot": 0})
	# (a piece standing on another, like a forge's hood on its hearth, rides along with it: Dec 8, Ember Deep)
	cats = [pr for pr in plan["props"] if pr.get("cat") and float(pr.get("hung", 0.0)) <= 0.3]
	riders = []   # [(index, rider, base, its offset from the base, the base's yaw)]
	for i, pr in enumerate(plan["props"]):
		base = next((b for b in cats if b is not pr and math.hypot(b["pos"][0] - pr["pos"][0], b["pos"][2] - pr["pos"][2]) < 0.3
			and 0.3 < pr["pos"][1] - b["pos"][1] < 3.0), None)
		if base is not None:
			riders.append((i, pr, base, [pr["pos"][k] - base["pos"][k] for k in range(3)], float(base.get("yaw", 0.0))))
	ride = {id(r[1]) for r in riders}
	plan["props"] = [pr for pr in plan["props"] if id(pr) not in ride]
	was = {id(pr): list(pr["pos"]) for pr in plan["props"]}
	chest_was = [list(c["pos"]) for c in plan["chests"]]
	moved = fit(shapes, plan["props"], plan["creatures"], plan["chests"], plan["lights"], skip_models=WALL_PROPS + FLOOR_PROPS + DOOR_PROPS)   # (doors stay in their doorways)
	chests_moved = [c["pos"] for c, w in zip(plan["chests"], chest_was) if c["pos"] != w]   # (things by a moved chest: check them too)
	_clear_moved(plan, shapes, door_pts, [pr for pr in plan["props"] if (pr.get("role") == "junk" or pr.get("cat"))
		and (pr["pos"] != was.get(id(pr)) or any(math.hypot(pr["pos"][0] - c[0], pr["pos"][2] - c[2]) < 3.5 for c in chests_moved))])
	for i, pr, base, off, yaw0 in riders:
		if not any(b is base for b in plan["props"]):
			continue   # its base was cleared away, so it goes too
		turned = float(base.get("yaw", 0.0)) - yaw0
		ox, oz = turn(off[0], off[2], turned)
		old = list(pr["pos"])
		pr["pos"] = [round(base["pos"][0] + ox, 3), round(base["pos"][1] + off[1], 3), round(base["pos"][2] + oz, 3)]
		if pr.get("mid") is not None:
			pr["mid"] = [round(pr["mid"][0] + pr["pos"][0] - old[0], 3), round(pr["mid"][1] + pr["pos"][2] - old[2], 3)]
		if "yaw" in pr and turned:
			pr["yaw"] = round(float(pr["yaw"]) + turned, 3)
		plan["props"].insert(i, pr)
	have = [s for s in plan.get("shapes", []) if s["room"] not in {sh.room for sh in shapes}]
	plan["shapes"] = have + [s.plan_entry() for s in shapes]
	return moved


def _clear_moved(plan, shapes, door_pts, moved):
	"""Junk and decor that fit() moved keep their rules (tools/dungeons/junk.py and decor.py; tests/test_dungeon_junk.gd
	and test_dungeon_decor.gd): away from chests, doors, levers, the recipe stand, doorways and stairs, traps and the
	walk line (doorway to doorway, or to the room's middle), and decor never on other decor. A thing whose new spot breaks
	one tries other spots along the new walls (decor turned to face the room); junk with none free is left out (it is
	only clutter), decor with none raises (pick another shape)."""
	keep = []   # [(x, z, y, junk's distance, decor footprint's distance)]
	for c in plan["chests"]:
		keep.append((c["pos"][0], c["pos"][2], c["pos"][1], 1.55, 1.55))
	if plan.get("recipe_stand"):
		r = plan["recipe_stand"]["pos"]
		keep.append((r[0], r[2], r[1], 1.55, 1.55))
	for pc in plan["pieces"]:
		if pc["id"] == "doorway" or pc["id"].startswith("stairs"):
			keep.append((pc["pos"][0], pc["pos"][2], pc["pos"][1], 2.05, 2.05))
	for pr in plan["props"]:
		role, m = pr.get("role", ""), pr["model"]
		x, y, z = pr["pos"]
		if m in DOOR_PROPS:
			keep.append((x, z, y, 2.05, 2.05))
		elif role == "door" or ("lever" in m and not m.startswith("decor/")) or "bridge" in m:
			keep.append((x, z, y, 1.55, 1.55))
		elif role in ("trap", "secret") and y < 1.0 + min(s.floor_y for s in shapes):
			keep.append((x, z, y, 1.25, 0.0))
		elif any(k in m for k in ("rail_", "trap_cart", "plank_walk")):
			keep.append((x, z, y, 1.05, 0.0))
	gone = set()
	for pr in moved:
		x, y, z = pr["pos"]
		sh = next((s for s in shapes if s.holds(x, y, z)), None)
		if sh is None or float(pr.get("hung", 0.0)) > 0.3:
			continue
		decor = bool(pr.get("cat")) and pr.get("foot") is not None
		ds = door_pts.get(sh.room, [])
		mid = ((sh.box[0] + sh.box[2]) / 2, (sh.box[1] + sh.box[3]) / 2)
		lines = [(ds[i], ds[k]) for i in range(len(ds)) for k in range(i + 1, len(ds))] or [(d, mid) for d in ds]
		others = [q for q in plan["props"] if q is not pr and q.get("cat") and q.get("foot") is not None
			and abs(q["pos"][1] - y) < 1.0 and float(q.get("hung", 0.0)) <= 0.3 and id(q) not in gone]
		off = turn(*turn(pr["mid"][0] - x, pr["mid"][1] - z, -pr["yaw"]), 0.0) if decor else (0.0, 0.0)

		def corners(px, pz, yaw):
			ox, oz = turn(off[0], off[1], yaw)
			return _corners_of((px + ox, pz + oz), pr["foot"], yaw)

		def ok(px, pz, yaw):
			if decor:
				cs = corners(px, pz, yaw)
				m2 = (sum(c[0] for c in cs) / 4, sum(c[1] for c in cs) / 4)
				if min(sh.dist_in(*c) for c in cs) < 0.05:
					return False
				if any(abs(ky - y) < 3.5 and fd > 0 and _quad_dist(cs, (kx, kz)) < fd for kx, kz, ky, _jd, fd in keep):
					return False
				if any(_seg_dist(m2, a, b) < 1.25 or min(_seg_dist(c, a, b) for c in cs) < 1.0 for a, b in lines):
					return False
				return not any(_quads_meet(cs, _corners_of(q["mid"], q["foot"], q["yaw"])) for q in others)
			if any(abs(ky - y) < 3.5 and math.dist((px, pz), (kx, kz)) < jd for kx, kz, ky, jd, _fd in keep):
				return False
			return all(_seg_dist((px, pz), a, b) >= 1.25 for a, b in lines)
		if ok(x, z, pr["yaw"]):
			continue
		best = None
		depth0 = max(0.35, sh.dist_in(x, z))
		for (a, b) in zip(sh.poly, sh.poly[1:] + sh.poly[:1]):
			el = math.dist(a, b)
			ux, uz = (b[0] - a[0]) / el, (b[1] - a[1]) / el
			nx, nz = -uz, ux
			if sh.dist_in(a[0] + ux * el / 2 + nx, a[1] + uz * el / 2 + nz) < 0.5:
				nx, nz = -nx, -nz   # (the room's side of the wall)
			yaws = [face_yaw(nx, nz)] if decor else [pr["yaw"]]
			depths = [max(pr["foot"]) / 2 + 0.1, max(pr["foot"]) / 2 + 0.4] if decor else [depth0]
			for yaw in yaws:
				for depth in depths:
					for k in range(int(el / 0.25) + 1):
						px, pz = a[0] + ux * k * 0.25 + nx * depth, a[1] + uz * k * 0.25 + nz * depth
						if sh.dist_in(px, pz) >= min(depth, depth0) - 0.02 and ok(px, pz, yaw):
							d = math.dist((px, pz), (x, z))
							if best is None or d < best[0]:
								best = (d, px, pz, yaw)
		if best is None:
			if decor:
				raise ValueError("%s: no free spot for %s from (%.2f, %.2f)" % (sh.room, pr["model"], x, z))
			gone.add(id(pr))
			continue
		_d, px, pz, yaw = best
		if decor:
			ox, oz = turn(off[0], off[1], yaw)
			pr["mid"] = [round(px + ox, 3), round(pz + oz, 3)]
			pr["yaw"] = round(yaw % 360.0, 1)
		pr["pos"] = [round(px, 3), y, round(pz, 3)]
	plan["props"] = [pr for pr in plan["props"] if id(pr) not in gone]


def _quad_dist(cs, p):
	"""How far point p is from a footprint (0 inside it)."""
	inside = all(((cs[(i + 1) % 4][0] - cs[i][0]) * (p[1] - cs[i][1]) - (cs[(i + 1) % 4][1] - cs[i][1]) * (p[0] - cs[i][0])) >= 0
		for i in range(4))
	inside = inside or all(((cs[(i + 1) % 4][0] - cs[i][0]) * (p[1] - cs[i][1]) - (cs[(i + 1) % 4][1] - cs[i][1]) * (p[0] - cs[i][0])) <= 0
		for i in range(4))
	return 0.0 if inside else min(_seg_dist(p, cs[i], cs[(i + 1) % 4]) for i in range(4))


def _quads_meet(a, b):
	"""Do two footprints overlap? (the separating axis test: no gap along any of their 4 side directions)"""
	for q in (a, b):
		for i in range(2):
			ax, az = q[i + 1][0] - q[i][0], q[i + 1][1] - q[i][1]
			pa = [ax * c[0] + az * c[1] for c in a]
			pb = [ax * c[0] + az * c[1] for c in b]
			if max(pa) <= min(pb) or max(pb) <= min(pa):
				return False
	return True
