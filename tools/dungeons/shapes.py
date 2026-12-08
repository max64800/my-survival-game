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
#   * A side between two square corners stays on its old line: the maker keeps its old walls there.
# The plan's "shapes" list tells the tests where the walls are (tests/test_dungeon_shapes.gd).
import math

SQ3 = math.sqrt(3.0)
INSET = 2.0 - SQ3          # a side next to a rounded corner stands this far inside the room's old wall line
CUT = 3.0                  # a rounded corner starts this far from the old corner along each side (INSET + 1 + sqrt 3)
CORNERS = ("nw", "ne", "se", "sw")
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

	def __init__(self, room, box, rounded, floor_y, height, level=1, conan=False):
		self.room, self.box, self.rounded = room, tuple(float(v) for v in box), set(rounded)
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
		if min(x1 - x0, z1 - z0) < 8:
			raise ValueError("%s: a shaped room needs 8 m or more each way" % room)
		self.old = {"n": z0, "s": z1, "w": x0, "e": x1}
		L = self.line = {"n": z0 + INSET * self.inset["n"], "s": z1 - INSET * self.inset["s"],
			"w": x0 + INSET * self.inset["w"], "e": x1 - INSET * self.inset["e"]}
		R = self.rounded
		pts = []
		pts += [(L["w"], z0 + CUT), (L["w"] + 1.0, z0 + CUT - SQ3), (x0 + CUT, L["n"])] if "nw" in R else [(L["w"], L["n"])]
		pts += [(x1 - CUT, L["n"]), (x1 - CUT + SQ3, L["n"] + 1.0), (L["e"], z0 + CUT)] if "ne" in R else [(L["e"], L["n"])]
		pts += [(L["e"], z1 - CUT), (L["e"] - 1.0, z1 - CUT + SQ3), (x1 - CUT, L["s"])] if "se" in R else [(L["e"], L["s"])]
		pts += [(x0 + CUT, L["s"]), (x0 + CUT - SQ3, L["s"] - 1.0), (L["w"], z1 - CUT)] if "sw" in R else [(L["w"], L["s"])]
		self.poly = pts

	def edges(self):
		"""(a, b, side) for every edge: side = n/s/w/e for a flat one, '' for a corner's turned walls."""
		out = []
		for i, a in enumerate(self.poly):
			b = self.poly[(i + 1) % len(self.poly)]
			if abs(a[1] - b[1]) < 1e-6:
				side = "n" if abs(a[1] - self.line["n"]) < 1e-6 else "s"
			elif abs(a[0] - b[0]) < 1e-6:
				side = "w" if abs(a[0] - self.line["w"]) < 1e-6 else "e"
			else:
				side = ""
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
			if not side:
				dx, dz = b[0] - a[0], b[1] - a[1]
				if abs(math.hypot(dx, dz) - 2.0) > 1e-6:
					raise ValueError("%s: a corner wall is %.3f m" % (self.room, math.hypot(dx, dz)))
				out.append(("wall", (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, rot_of(yaw_of_dir(dx, dz) % 180.0)))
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

	def doorsteps(self, doors):
		"""[(x, z)]: a 2 m floor slab under each doorway's hole, from the round floor's rim back into the corridor
		(it covers the 27 cm between the old wall line and the round floor)."""
		out = []
		for side, spans in doors.items():
			inward = {"n": 1, "s": -1, "w": 1, "e": -1}[side]
			c = self.old[side] + inward * (INSET - 1.0)
			for lo, hi in spans:
				mid = (lo + hi) / 2
				out.append((mid, c) if side in "ns" else (c, mid))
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
			"box": list(self.box), "conan": self.conan, "poly": [[round(p[0], 4), round(p[1], 4)] for p in self.poly]}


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
	against = shape.inset[side] and d <= half + 0.45 and not loose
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


def fit(shapes, props, creatures, chests, lights, skip_roles=("door",)):
	"""Moves everything in the shaped rooms that the new walls would hide or cut. Returns the things that moved."""
	moved = []

	def find(x, y, z):
		for s in shapes:
			if s.holds(x, y, z):
				return s
		return None
	for p in props:
		if p.get("role") in skip_roles:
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
