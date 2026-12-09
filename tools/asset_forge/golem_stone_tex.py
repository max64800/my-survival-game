# The hand-built Forge Golem's paint (F1305, Dec 9, round 3): our own brownrock sheets, softened (the small
# cobble lines blurred so each big stone chunk reads as one stone) and coloured like the concept picture's warm
# clay-brown stone. golemstone_a/b/c = three neighbouring stone shades (medium variety), golemstone_edge = the
# lighter worn rims, golemrust_a/b = the rusty iron straps. Run once with python3 (needs Pillow);
# writes assets/textures/creatures/.
from pathlib import Path

from PIL import Image, ImageFilter, ImageStat

ROOT = Path(__file__).resolve().parents[2]
KIT = ROOT / "assets" / "textures" / "kit"
OUT = ROOT / "assets" / "textures" / "creatures"

STONE = {"a": ("brownrock_a", (134, 84, 58)), "b": ("brownrock_b", (122, 72, 48)),
	"c": ("brownrock_c", (112, 76, 56)), "edge": ("brownrock_a", (170, 118, 84))}
RUST = {"a": ("rust_a", (128, 64, 36)), "b": ("rust_b", (112, 56, 34))}


def paint(src, rgb, blur, contrast):
	"""Keep the sheet's light and dark (softened), but in our colour."""
	grey = Image.open(KIT / f"{src}.png").convert("L").filter(ImageFilter.GaussianBlur(blur))
	mean = ImageStat.Stat(grey).mean[0]
	bands = [grey.point(lambda x, c=c: max(0, min(255, int(c * (1 + contrast * (x - mean) / mean))))) for c in rgb]
	return Image.merge("RGB", bands)


for v, (src, rgb) in STONE.items():
	paint(src, rgb, 2.2, 0.55).save(OUT / f"golemstone_{v}.png")
for v, (src, rgb) in RUST.items():
	paint(src, rgb, 0.8, 0.7).save(OUT / f"golemrust_{v}.png")
print("golem textures written")
