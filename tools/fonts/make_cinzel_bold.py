"""F1136 (owner, Dec 4): makes assets/fonts/Cinzel-Bold.ttf, the title font, from the variable Cinzel.ttf.

Cinzel's letters are built from overlapping pieces. The game draws titles in MSDF mode (sharp at any size, F832),
and MSDF leaves little specks where those pieces overlap. This fixes the weight at Bold (700) and joins the
overlapping pieces into one clean outline per letter.
Needs: python3 -m pip install fonttools skia-pathops   Run: python3 tools/fonts/make_cinzel_bold.py
"""
from pathlib import Path

from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

root = Path(__file__).resolve().parents[2]
src = root / "assets/fonts/Cinzel.ttf"
out = root / "assets/fonts/Cinzel-Bold.ttf"
font = instancer.instantiateVariableFont(TTFont(src), {"wght": 700}, overlap=instancer.OverlapMode.REMOVE,
                                         updateFontNames=True, static=True)
font.save(out)
print("made", out.relative_to(root), out.stat().st_size, "bytes")
