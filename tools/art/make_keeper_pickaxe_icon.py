"""The Keeper's Pickaxe icon (F988): the painted Copper Pickaxe icon with the painted Heartstone icon set into its head,
in a dark iron ring.   python3 tools/art/make_keeper_pickaxe_icon.py"""
from pathlib import Path
from PIL import Image, ImageDraw

GAME = Path(__file__).resolve().parents[2]
ICONS = GAME / "assets" / "icons"
pick = Image.open(ICONS / "pickaxe_copper.png").convert("RGBA")
stone = Image.open(ICONS / "keeper_heartstone.png").convert("RGBA")
W = pick.width
cx, cy, r = int(W * 0.60), int(W * 0.28), int(W * 0.105)  # the head's middle, where the haft goes through
ring = ImageDraw.Draw(pick)
ring.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(38, 34, 32, 255), outline=(20, 18, 16, 255), width=max(1, W // 64))
s = stone.crop(stone.getbbox()).resize((int(r * 1.6), int(r * 1.6)), Image.LANCZOS)
pick.alpha_composite(s, (cx - s.width // 2, cy - s.height // 2))
pick.save(ICONS / "pickaxe_keeper.png")
print("saved", ICONS / "pickaxe_keeper.png", pick.size)
