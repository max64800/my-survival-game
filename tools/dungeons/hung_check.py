# F1339 (owner, Dec 11, Pell's Dig: "it is not attached to the wall, so it's floating a little bit"): every wall-hung
# piece of decor (a plan prop with "hung") must have a wall right behind its back, along its whole width.
# F1338 (same day: "an empty bucket that basically is floating in the air"): nothing on the floor stands over a hole.
#   python tools/dungeons/hung_check.py            -> every dungeon plan, each problem on its own line (exit 1 if any)
# The walls it knows: built wall pieces (wall, wall_narrow, half_wall, doorway's sides) and wall models in the props
# (their model's box). The floors: built floor pieces and floor models. Boxes are a model's whole bounds, so a bulgy
# old wall counts as its outermost bulge: a gap measured here is the smallest the eye can see.
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from glb_bounds import bounds  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
PLANS = sorted((ROOT / "blueprints/dungeons").glob("*.json"))
GAP_OK = 0.04       # a hung piece's back at most 4 cm off the wall (wood walls bulge; 4 cm reads as "on it")
LOOK = 0.6          # how far behind a hung piece it looks for a wall
PIECE_WALLS = {"wall": (2, 2, 0.3), "wall_narrow": (1, 2, 0.3), "half_wall": (2, 1, 0.3), "doorway": (2, 2, 0.3),
	"ruin_wall_worn": (2, 2, 0.3), "ruin_wall_collapsed": (2, 2, 0.3), "wall_mossy": (2, 2, 0.3), "wall_barred": (2, 2, 0.3)}
DOOR_HOLE = 1.2     # a doorway's hole is about this wide (times its scale): no wall there to hang on

_b = {}


def mbox(model):
	if model not in _b:
		lo, hi = bounds(str(ROOT / "assets/models" / model))
		_b[model] = ([float(v) for v in lo], [float(v) for v in hi])
	return _b[model]


def is_wall_model(m):
	n = m.split("/")[-1]
	return ("wall" in n and not n.startswith("trap_") and "torch" not in n and "sconce" not in n) or n.startswith("entrance_")


def to_local(p, x, z):
	"""World (x, z) into a prop's own metres (undo its yaw and scale)."""
	a = math.radians(float(p.get("yaw", 0.0)))
	s = float(p.get("scale", 1.0))
	dx, dz = x - p["pos"][0], z - p["pos"][2]
	return (dx * math.cos(a) - dz * math.sin(a)) / s, (dx * math.sin(a) + dz * math.cos(a)) / s


def to_world(p, lx, lz):
	a = math.radians(float(p.get("yaw", 0.0)))
	s = float(p.get("scale", 1.0))
	lx, lz = lx * s, lz * s
	return p["pos"][0] + lx * math.cos(a) + lz * math.sin(a), p["pos"][2] - lx * math.sin(a) + lz * math.cos(a)


def solids(plan):
	"""Test functions inside(x, y, z) for every wall."""
	out = []
	for pc in plan.get("pieces", []):
		if pc.get("id") not in PIECE_WALLS:
			continue
		sx, sy, sz = PIECE_WALLS[pc["id"]]
		sc = float(pc.get("scale", 1.0))
		sx, sy = sx * sc, sy * sc
		r = int(pc.get("rot", 0))
		yaw = 90.0 * r if r < 4 else 30.0 * (r - 4)   # (shapes.rot_of: 0-3 quarter turns, 4-15 = 30 deg steps)
		q = {"pos": pc["pos"], "yaw": yaw}
		door = pc["id"] == "doorway"
		hole = DOOR_HOLE * sc / 2

		def f(x, y, z, q=q, sx=sx, sy=sy, sz=sz, door=door, hole=hole):
			if not (q["pos"][1] <= y <= q["pos"][1] + sy):
				return False
			lx, lz = to_local(q, x, z)
			return abs(lx) <= sx / 2 and abs(lz) <= sz / 2 and not (door and abs(lx) < hole)
		out.append(f)
	for p in plan.get("props", []):
		if not is_wall_model(p["model"]) or p.get("role") == "trap":
			continue
		lo, hi = mbox(p["model"])
		s = float(p.get("scale", 1.0))

		def f(x, y, z, p=p, lo=lo, hi=hi, s=s):
			if not (p["pos"][1] + lo[1] * s <= y <= p["pos"][1] + hi[1] * s):
				return False
			lx, lz = to_local(p, x, z)
			return lo[0] <= lx <= hi[0] and lo[2] <= lz <= hi[2]
		out.append(f)
	return out


def hung_gaps(plan):
	"""[(model, pos, [gap at its left, middle, right] (None: no wall within LOOK))] for every hung prop."""
	walls = solids(plan)
	res = []
	for p in plan.get("props", []):
		if not p.get("hung"):
			continue
		lo, hi = mbox(p["model"])
		s = float(p.get("scale", 1.0))
		y = p["pos"][1] + (lo[1] + hi[1]) / 2 * s
		a = math.radians(float(p.get("yaw", 0.0)))
		bx, bz = -math.sin(a), -math.cos(a)   # straight back (its local -z)
		gaps = []
		for lx in (lo[0] + 0.1, (lo[0] + hi[0]) / 2, hi[0] - 0.1):
			g = None
			for nudge in (0.0, -0.04, 0.04):   # (the 3 cm seam where two wall boards meet is not "no wall")
				x0, z0 = to_world(p, lx + nudge, lo[2])
				for i in range(int(LOOK / 0.01) + 1):
					d = i * 0.01
					if g is not None and d >= g:
						break
					if any(f(x0 + bx * d, y, z0 + bz * d) for f in walls):
						g = d
						break
			gaps.append(g)
		res.append((p["model"], p["pos"], gaps))
	return res


def problems(plan):
	out = []
	for model, pos, gaps in hung_gaps(plan):
		if gaps == [None, None, None]:
			continue   # (on the cave's rock or high over the built walls: see unseen())
		bad = [g for g in gaps if g is None or g > GAP_OK]
		if bad:
			out.append("%s at %s: back is %s m off the wall (left, middle, right; None = no wall)" % (
				model.split("/")[-1], [round(v, 2) for v in pos], [None if g is None else round(g, 2) for g in gaps]))
	return out


def unseen(plan):
	"""Hung pieces with no built wall behind them at all (cave rock, or over a wall's top): this check can't see them."""
	return ["%s at %s" % (m.split("/")[-1], [round(v, 2) for v in pos]) for m, pos, gaps in hung_gaps(plan) if gaps == [None] * 3]


SEAT_GAP = 0.01     # seat() leaves a hung piece's back this far off the wall (rule 2: no two surfaces in one place)


def seat(plan):
	"""Moves every hung piece that hangs off the wall straight back onto it (SEAT_GAP from its nearest point).
	Only when a wall is behind it at all three points: one that hangs past a wall's end or over a step is left for its
	maker to place again (problems() still names it). Returns [(model, how far it moved)]."""
	moved = []
	todo = [p for p in plan.get("props", []) if p.get("hung")]
	for p, (model, pos, gaps) in zip(todo, hung_gaps(plan)):
		if None in gaps or min(gaps) <= SEAT_GAP + 0.005:
			continue
		d = min(gaps) - SEAT_GAP
		a = math.radians(float(p.get("yaw", 0.0)))
		dx, dz = -math.sin(a) * d, -math.cos(a) * d
		p["pos"] = [round(p["pos"][0] + dx, 3), p["pos"][1], round(p["pos"][2] + dz, 3)]
		if "mid" in p:
			p["mid"] = [round(p["mid"][0] + dx, 3), round(p["mid"][1] + dz, 3)]
		moved.append((model, round(d, 3)))
	return moved


if __name__ == "__main__":
	n = 0
	for path in PLANS:
		plan = json.loads(path.read_text(encoding="utf-8"))
		for line in problems(plan):
			print("%s: %s" % (path.stem, line))
			n += 1
		for line in unseen(plan):
			print("  (not checked, no built wall behind it) %s: %s" % (path.stem, line))
	print("%d problem(s)" % n)
	sys.exit(1 if n else 0)
