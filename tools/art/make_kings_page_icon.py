"""The King's Page icon (F1350, owner Dec 11: "the King's Journal pages in the chest look just like a recipe").
They borrowed the Armourer's Page picture (a helmet sketch). Now a torn-out diary page: the blank parchment from
make_page_icons.py, aged darker, a small crown at the top, rows of handwriting in brown ink, a torn left edge (pulled
out of a bound book), and a deep royal-red wax seal with a gold crown mark. Run from the game folder."""
import random
from PIL import Image, ImageDraw, ImageFilter
import make_page_icons as mp

W, H = mp.W, mp.H
INK = (62, 36, 18)
GOLD = (222, 178, 70)


def crown(d, cx, cy, s, fill, width=2):
    # three points on a band, little balls on the tips
    pts = [(cx - s, cy + s * 0.5), (cx - s, cy - s * 0.35), (cx - s * 0.5, cy + s * 0.1), (cx, cy - s * 0.6),
           (cx + s * 0.5, cy + s * 0.1), (cx + s, cy - s * 0.35), (cx + s, cy + s * 0.5)]
    d.line(pts + [pts[0]], fill=fill, width=width, joint="curve")
    for x, y in ((cx - s, cy - s * 0.35), (cx, cy - s * 0.6), (cx + s, cy - s * 0.35)):
        d.ellipse([x - 1.6, y - 1.6, x + 1.6, y + 1.6], fill=fill)


def handwriting(img, rng):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    y = H * 0.36
    while y < H * 0.84:
        x = W * 0.26 + rng.uniform(0, 3)
        end = W * (0.66 if y > H * 0.7 else 0.8) - rng.uniform(0, 8)
        while x < end:  # a word: a little wiggly scrawl
            n = rng.randint(3, 7)
            pts = []
            for i in range(n * 2):
                pts.append((x + i * 1.6, y + (-2.2 if i % 2 else 1.0) * rng.uniform(0.6, 1.0)))
            d.line(pts, fill=INK + (215,), width=1)
            if rng.random() < 0.3:  # a tall letter
                d.line([(x + 1, y + 1), (x + 2, y - 5)], fill=INK + (215,), width=1)
            x += n * 3.2 + rng.uniform(3, 5)
        y += rng.uniform(7.2, 8.4)
    img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(0.35)))


def torn_left(img, rng):
    a = img.getchannel("A")
    d = ImageDraw.Draw(a)
    x0 = int(W * 0.19)  # (the parchment itself starts about 0.17 in)
    for y in range(0, H, 3):
        cut = x0 + rng.randint(-2, 4)
        d.rectangle([0, y, cut, y + 3], fill=0)
    img.putalpha(a)
    # a faint shadow line along the tear
    sh = ImageDraw.Draw(img)
    for y in range(int(H * 0.12), int(H * 0.92), 3):
        sh.point((x0 + 2 + rng.randint(0, 1), y), fill=(120, 85, 50, 120))


def royal_seal(img):
    d = ImageDraw.Draw(img)
    cx, cy, r = int(W * 0.76), int(H * 0.8), int(W * 0.11)
    red = (128, 18, 26)
    blob = [(cx + r * 1.08 * __import__("math").cos(t / 9 * 6.283), cy + r * (1.0 + 0.1 * (t % 2)) * __import__("math").sin(t / 9 * 6.283)) for t in range(9)]
    d.polygon([(x + 1, y + 2) for x, y in blob], fill=(60, 8, 12, 255))  # (wax drips out unevenly)
    d.polygon(blob, fill=red + (255,))
    d.ellipse([cx - r * 0.72, cy - r * 0.72, cx + r * 0.72, cy + r * 0.72], outline=(170, 40, 45, 255), width=2)
    crown(d, cx, cy + 1, r * 0.42, GOLD + (255,), 2)


if __name__ == "__main__":
    rng = random.Random(1350)
    page = mp.tint(mp.clean, (120, 80, 40), 0.28)  # older, browner paper than any recipe page
    d = ImageDraw.Draw(page)
    crown(d, W * 0.5, H * 0.24, W * 0.07, INK + (230,), 2)
    d.line([(W * 0.32, H * 0.31), (W * 0.68, H * 0.31)], fill=INK + (170,), width=1)
    handwriting(page, rng)
    torn_left(page, rng)
    royal_seal(page)
    page.save(mp.ICONS + "kings_page.png")
    print("ok")
