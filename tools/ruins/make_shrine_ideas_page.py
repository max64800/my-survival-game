# The 3D page of the rune shrine ideas (owner, Dec 4, F1122: "we need a better rune shrine"): today's round hole and
# three new shrine places cut into a tunnel's wall, dressed with our own finished decor models.
#   python tools/ruins/make_shrine_ideas_page.py <page folder>
# Copies tools/ruins/shrine_ideas_page.html into the folder as index.html and the models (text glTF) into m/.
import base64
import json
import shutil
import struct
import sys
from pathlib import Path

GAME = Path(__file__).resolve().parents[2]
page = Path(sys.argv[1])
(page / "m").mkdir(parents=True, exist_ok=True)
MODELS = ["qb_family_shrine", "altar_candles", "ancestor_stone_tall", "ancestor_stone_small", "qb_incense_stand",
	"vo_kneeling_stone", "stepping_stones", "stone_lantern", "candle_cluster", "vo_prayer_tablets", "world_stone"]
for n in MODELS:
	dat = (GAME / f"assets/models/decor/{n}.glb").read_bytes()
	ln = struct.unpack("<I", dat[12:16])[0]
	g = json.loads(dat[20:20 + ln])
	b = dat[20 + ln + 8:]
	g["buffers"] = [{"byteLength": len(b), "uri": "data:application/octet-stream;base64," + base64.b64encode(b).decode()}]
	(page / "m" / f"{n}.json").write_text(json.dumps(g, separators=(",", ":")))
shutil.copy(GAME / "tools/ruins/shrine_ideas_page.html", page / "index.html")
print("page written:", page, len(MODELS), "models")
