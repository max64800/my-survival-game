# RETIRED (Dec 9): the hand-built Forge Golem rounds. The game model is now made by
# tools/asset_forge/builds/monster_forge_golem_trellis.py. Kept here only as a record (does not run from here).
# The Forge Golem's stone texture (F1305): our own brownrock sheets made lighter and warmer (a reddish clay brown),
# to match the concept picture's stone; and golemrust_*, lighter rust for its iron bands. Run once with python3 (needs Pillow); writes assets/textures/kit/golemrock_*.png.
from pathlib import Path

from PIL import Image

KIT = Path(__file__).resolve().parents[3] / "assets" / "textures" / "kit"
GAIN = (1.55, 1.3, 1.3)  # brownrock's average (88, 65, 46) -> about the picture's lit stone (125, 83, 60)

for v in ("a", "b", "c"):
	im = Image.open(KIT / f"brownrock_{v}.png").convert("RGB")
	bands = [b.point(lambda x, g=g: min(255, int(x * g))) for b, g in zip(im.split(), GAIN)]
	Image.merge("RGB", bands).save(KIT / f"golemrock_{v}.png")
	print("wrote", f"golemrock_{v}.png")
# The bands: our rust sheets made lighter and redder, like the picture's rusty iron.
RUST = (1.45, 1.25, 1.15)
for v in ("a", "b", "c"):
	im = Image.open(KIT / f"rust_{v}.png").convert("RGB")
	bands = [b.point(lambda x, g=g: min(255, int(x * g))) for b, g in zip(im.split(), RUST)]
	Image.merge("RGB", bands).save(KIT / f"golemrust_{v}.png")
	print("wrote", f"golemrust_{v}.png")
