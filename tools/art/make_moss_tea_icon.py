"""Moss Tea waterskin icon (F1179): the clean waterskin picture with its blue water turned into warm mossy tea.
Only the bluish pixels (the water inside) change hue; leather, cork and string stay as painted. Run from the game folder."""
import colorsys
from PIL import Image

ICONS = "assets/icons/"
im = Image.open(ICONS + "waterskin_clean.png").convert("RGBA")
px = im.load()
TEA_HUE = 0.11  # deep amber-olive tea: darker and browner than the dirty skin's yellow-green
for y in range(im.height):
    for x in range(im.width):
        r, g, b, a = px[x, y]
        if a == 0:
            continue
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        if 0.45 < h < 0.72 and s > 0.15:  # the blue water and its highlights
            nr, ng, nb = colorsys.hsv_to_rgb(TEA_HUE - (h - 0.58) * 0.3, min(1.0, s * 1.15), v * 0.7)
            px[x, y] = (int(nr * 255), int(ng * 255), int(nb * 255), a)
im.save(ICONS + "waterskin_moss_tea.png")
print("saved", ICONS + "waterskin_moss_tea.png")
