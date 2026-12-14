"""F1269 (owner, Dec 8: "brick dungeons need more variety: the walls all look the same; add windows and moss on some"):
about 1 plain clay-brick wall in 4 becomes an old one: a mossy wall (about 2 in 3 of them) or a bricked-up barred
window (Pieces "wall_mossy" / "wall_barred"; models: tools/asset_forge/builds/brick_wall_aged.py).

Every make_<brick dungeon>.py calls vary(pieces, props) right before it writes its plan. The pick comes from a hash of
the wall's spot, not the dungeon's dice, so running it again (or adding something elsewhere) changes nothing else, and
running it twice gives the same walls. Walls with a torch, trap or anything else hung within 1.2 m stay plain, so
nothing hangs over a window or sinks into the moss.
"""
import hashlib

SHARE = 0.25     # about 1 wall in 4 (owner)
MOSSY = 0.65     # of those: mossy; the rest get a barred window
# F1280 (owner, Dec 8: "moss is still very rare; many more brick walls should be mossy, with more moss round them"):
# moss grows in damp patches. The walls are cut into CELL-sized blocks; about DAMP of the blocks are damp, and there
# most walls are mossy (DAMP_MOSSY), so mossy walls stand together. Elsewhere it stays like F1269. All in all about
# 1 wall in 3 is mossy now (was 1 in 6); the barred windows stay about as many.
CELL = 6.0       # m
DAMP = 0.4
DAMP_MOSSY = 0.7
CLEAR = 1.2      # m: no prop this close to the wall's middle


def _roll(pos, salt):
	h = hashlib.md5(("%s|%.3f|%.3f|%.3f" % (salt, *pos)).encode()).digest()
	return int.from_bytes(h[:4], "little") / 2.0 ** 32


def vary(pieces, props):
	"""Age clear brick walls and keep plain brick behind attached props."""
	spots = [p["pos"] for p in props]
	count = {"wall_mossy": 0, "wall_barred": 0}
	for p in pieces:
		if p["mat"] != "clay_brick" or (p["id"] != "wall" and p["id"] not in count):
			continue
		mid = (p["pos"][0], p["pos"][1] + 1.0, p["pos"][2])
		if any(sum((a - b) ** 2 for a, b in zip(mid, s)) < CLEAR * CLEAR for s in spots):
			p["id"] = "wall"
			continue
		if p["id"] != "wall":
			continue
		cell = tuple(float(int(c // CELL)) for c in p["pos"])
		damp = _roll(cell, "f1280-damp") < DAMP
		if damp:
			if _roll(p["pos"], "f1280") >= DAMP_MOSSY + SHARE * (1.0 - MOSSY):
				continue
		elif _roll(p["pos"], "f1269") >= SHARE:
			continue
		if damp:
			p["id"] = "wall_mossy" if _roll(p["pos"], "f1280") < DAMP_MOSSY else "wall_barred"
		else:
			p["id"] = "wall_mossy" if _roll(p["pos"], "f1269-look") < MOSSY else "wall_barred"
		count[p["id"]] += 1
	return count
