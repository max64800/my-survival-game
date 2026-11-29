# The place symbols (F970, owner Nov 29): one small chunky picture per kind of place, used on the fork signposts'
# boards (burnt in), on the compass strip and on the map. White on clear, so the game tints each in its beacon colour.
# Hand-drawn look: wobbly edges, no perfect circles or boxes. Each kind gets a filled one and an outline one
# (the compass shows the outline while a place is close but not found yet, the filled one once it is).
#
#   python3 tools/art/make_place_icons.py        -> assets/icons/places/<kind>.png and <kind>_outline.png
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parents[2] / "assets" / "icons" / "places"
S = 128  # picture size (drawn 4x bigger, then shrunk: soft edges)
B = S * 4
rng = random.Random(970)


def wob(pts, amt=6.0):
	"""Each corner nudged a little: hand-drawn, never a perfect shape."""
	return [(x + rng.uniform(-amt, amt), y + rng.uniform(-amt, amt)) for x, y in pts]


def blob(cx, cy, rx, ry, n=22, amt=0.05):
	"""A lumpy oval (no perfect circles)."""
	return [(cx + math.cos(a) * rx * (1 + rng.uniform(-amt, amt)), cy + math.sin(a) * ry * (1 + rng.uniform(-amt, amt)))
		for a in (i * math.tau / n for i in range(n))]


def ruin(d):
	# a broken tower: stepped battlements, one side fallen away, a dark arched window
	d.polygon(wob([(150, 470), (150, 170), (185, 170), (185, 120), (235, 120), (235, 170), (275, 170), (275, 120),
		(325, 120), (325, 200), (350, 240), (340, 300), (365, 330), (365, 470)]), fill=255)
	d.polygon(wob([(110, 470), (400, 470), (390, 430), (120, 430)], 4), fill=255)  # the stones it stands on
	d.polygon(wob([(225, 300), (225, 250), (238, 228), (262, 228), (275, 250), (275, 300)], 3), fill=0)


def dungeon(d):
	# a skull: lumpy dome, two deep eyes, a nose notch, square teeth
	d.polygon(blob(256, 215, 150, 135), fill=255)
	d.polygon(wob([(170, 300), (342, 300), (330, 400), (182, 400)], 5), fill=255)
	d.polygon(blob(196, 235, 42, 46), fill=0)
	d.polygon(blob(316, 235, 42, 46), fill=0)
	d.polygon(wob([(256, 275), (236, 318), (276, 318)], 3), fill=0)
	for x in (205, 245, 285):
		d.polygon(wob([(x - 2, 360), (x + 22, 360), (x + 22, 404), (x - 2, 404)], 2), fill=0)


def shrine(d):
	# a rune stone: a tall rounded slab with a cut rune (an up-arrow with a crossbar)
	d.polygon(wob([(165, 470), (160, 200), (190, 120), (256, 90), (322, 120), (352, 200), (347, 470)], 7), fill=255)
	d.line(wob([(256, 400), (256, 170)], 3), fill=0, width=30)
	d.line(wob([(256, 175), (200, 245)], 3), fill=0, width=26)
	d.line(wob([(256, 175), (312, 245)], 3), fill=0, width=26)
	d.line(wob([(210, 320), (302, 300)], 3), fill=0, width=24)


def great_hall(d):
	# the Great Hall's front: a flat heavy lintel on four pillars, steps below (Stonehold: flat roofs)
	d.polygon(wob([(95, 175), (417, 175), (430, 115), (82, 115)], 5), fill=255)
	d.polygon(wob([(70, 115), (442, 115), (420, 85), (92, 85)], 4), fill=255)
	for x in (115, 200, 285, 370):
		d.polygon(wob([(x, 175), (x + 32, 175), (x + 34, 415), (x - 2, 415)], 4), fill=255)
	d.polygon(wob([(80, 415), (432, 415), (442, 450), (70, 450)], 4), fill=255)
	d.polygon(wob([(60, 450), (452, 450), (460, 480), (52, 480)], 4), fill=255)


def bed(d):
	# a dwarf bed seen from the side: a chunky frame, a fat pillow, a blanket hump
	d.polygon(wob([(70, 400), (70, 210), (120, 210), (120, 330), (440, 330), (440, 270), (470, 270), (470, 400)], 5), fill=255)
	d.polygon(wob([(70, 400), (100, 400), (100, 450), (70, 450)], 3), fill=255)
	d.polygon(wob([(440, 400), (470, 400), (470, 450), (440, 450)], 3), fill=255)
	d.polygon(blob(175, 300, 52, 34), fill=255)
	d.polygon(wob([(225, 335), (240, 270), (330, 255), (430, 275), (440, 335)], 6), fill=255)


KINDS = {"ruin": ruin, "dungeon": dungeon, "shrine": shrine, "great_hall": great_hall, "bed": bed}


def main():
	OUT.mkdir(parents=True, exist_ok=True)
	for name, draw in KINDS.items():
		mask = Image.new("L", (B, B), 0)
		draw(ImageDraw.Draw(mask))
		# outline: the shape minus a shrunk copy of it (a thick hand-drawn ring), holes stay holes
		inner = mask.filter(ImageFilter.MinFilter(37))
		ring = Image.composite(Image.new("L", (B, B), 0), mask, inner)
		for nm, m in ((name, mask), (name + "_outline", ring)):
			img = Image.new("RGBA", (B, B), (255, 255, 255, 0))
			img.putalpha(m)
			img.resize((S, S), Image.LANCZOS).save(OUT / f"{nm}.png")
		print("PLACE_ICON", name)


if __name__ == "__main__":
	main()
