"""Dungeon recipe scroll icons (F1180, owner Dec 7: "sketch of its item"): every recipe scroll shows a brown ink sketch
of the exact bronze item it teaches, on the old parchment, with a bronze-green (verdigris) wax seal so dungeon scrolls
don't look like the shop pages (blue/red/green/amber seals). The scroll list and what each teaches are read from
src/items/items.gd (teaches_recipe = ...). Run from the game folder."""
import re
import sys

sys.path.insert(0, "tools/art")
from make_page_icons import ICONS, sketched_page  # noqa: E402

PAPER, AMOUNT = (190, 160, 110), 0.25  # warm, older paper
SEAL = (60, 120, 100)  # verdigris, like old bronze

src = open("src/items/items.gd", encoding="utf-8").read()
scrolls = re.findall(r'"(scroll_\w+)": \{[^\n]*?teaches_recipe = "(\w+)"', src)
assert len(scrolls) >= 12, scrolls
for sid, item in scrolls:
    sketched_page(PAPER, AMOUNT, item, SEAL).save(ICONS + sid + ".png")
    print(sid, "->", item)
