"""Cut the ChatGPT Homing Stone sheet (2 x 2: four ideas for the same item) into the Homing Stone's icon (F1132, Dec 2:
idea 1 = a little house with a round door, picked by Claude; the owner can swap with pick=2..4).

Usage: <AI3D_HOME>/venv-web/Scripts/python tools/art/cut_homing_stone_icon.py [pick=1..4] [all=1]
  all=1 writes all four to journey/icons/homing_stone_<n>.png so the owner can choose; pick=n writes the game icon.
Background removal: rembg with ISNet (Apache-2.0).
"""
import sys
from pathlib import Path
from PIL import Image
from rembg import new_session, remove

GAME = Path(__file__).resolve().parents[2]
args = dict(a.split("=", 1) for a in sys.argv[1:] if "=" in a)
pick = int(args.get("pick", "1"))
sheet = Image.open(GAME / "tools/art/sheets/homing_stone_sheet_dec02.png").convert("RGB")
w, h = sheet.size
s = new_session("isnet-general-use")


def cut(i):
	c, r = (i - 1) % 2, (i - 1) // 2
	pad = 0.01
	cell = remove(sheet.crop((int((c + pad) * w / 2), int((r + pad) * h / 2), int((c + 1 - pad) * w / 2), int((r + 1 - pad) * h / 2))), session=s)
	cell = cell.crop(cell.getchannel("A").point(lambda a: 255 if a > 24 else 0).getbbox())
	side = int(max(cell.size) / 0.92)
	sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
	sq.paste(cell, ((side - cell.width) // 2, (side - cell.height) // 2))
	return sq.resize((128, 128), Image.LANCZOS)


if args.get("all") == "1":
	out = GAME / "journey" / "icons"
	out.mkdir(parents=True, exist_ok=True)
	for i in range(1, 5):
		cut(i).save(out / f"homing_stone_{i}.png")
		print("homing_stone", i, "ok")
else:
	cut(pick).save(GAME / "assets/icons/homing_stone.png")
	print("homing_stone.png <- idea", pick)
