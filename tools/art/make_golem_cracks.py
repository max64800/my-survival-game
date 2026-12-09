"""F1311: the Forge Golem's slam cracks, drawn once like his 3D page does (journey/3d/forge_golem, CR[]):
jagged branching lines from the middle. Per look two pictures: *_dark (the split floor, black on clear, used as the
decal's colour) and *_glow (the embers below, orange on black, used as the decal's light).
Run: python3 tools/art/make_golem_cracks.py   -> assets/textures/fx/golem_crack_{0,1,2}_{dark,glow}.png"""
import math, random, os
from PIL import Image, ImageDraw, ImageFilter

S = 512
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "textures", "fx")


def segments(rng):
    segs = []

    def branch(x, y, a, length, w, depth):
        L = 0.0
        while L < length:
            st = 10 + rng.random() * 16
            a2 = a + (rng.random() - .5) * 0.9
            nx, ny = x + math.cos(a2) * st, y + math.sin(a2) * st
            segs.append((x, y, nx, ny, w * (1 - L / length) + 0.6))
            x, y, L = nx, ny, L + st
            a += (rng.random() - .5) * 0.25
            if depth < 2 and rng.random() < 0.11:
                branch(x, y, a + (-1 if rng.random() < .5 else 1) * (0.5 + rng.random() * 0.6), (length - L) * 0.6, w * 0.6, depth + 1)

    n = 8 + int(rng.random() * 4)
    for i in range(n):
        branch(256, 256, (i + rng.random() * 0.6) / n * 6.283, 150 + rng.random() * 90, 7, 0)
    for i in range(14):
        a, r = rng.random() * 6.283, 60 + rng.random() * 60
        branch(256 + math.cos(a) * r, 256 + math.sin(a) * r, a + 1.57 + (rng.random() - .5), 40 + rng.random() * 50, 3, 2)
    return segs


def lines(draw, segs, width_of, col):
    for x0, y0, x1, y1, w in segs:
        wd = max(1, round(width_of(w)))
        draw.line((x0, y0, x1, y1), fill=col, width=wd)
        r = wd / 2
        for (x, y) in ((x0, y0), (x1, y1)):  # (round ends, so the zigzag has no gaps)
            draw.ellipse((x - r, y - r, x + r, y + r), fill=col)


def fade_edge(img):
    """Nothing reaches the picture's edge: a soft round fade, so the decal never shows a square."""
    px = img.load()
    for y in range(S):
        for x in range(S):
            d = math.hypot(x - 255.5, y - 255.5) / 256
            k = max(0.0, min(1.0, (1.0 - d) / 0.12))
            r, g, b, a = px[x, y]
            px[x, y] = (r, g, b, int(a * k))


def make(i):
    rng = random.Random(1311 + i * 7)
    segs = segments(rng)
    # the split: a dark smudge in the middle, wide dark lines
    dark = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    px = dark.load()
    for y in range(S):
        for x in range(S):
            d = math.hypot(x - 256, y - 256) / 120
            a = 0.95 if d < 0 else (0.95 + (0.6 - 0.95) * d / 0.45 if d < 0.45 else max(0.0, 0.6 * (1 - (d - 0.45) / 0.55)))
            if a > 0:
                px[x, y] = (20, 11, 6, int(a * 255))
    lines(ImageDraw.Draw(dark), segs, lambda w: w * 1.6 + 1.5, (16, 8, 4, 242))
    fade_edge(dark)
    dark.save(os.path.join(OUT, "golem_crack_%d_dark.png" % i))
    # the embers: a soft orange glow in the middle, thin hot lines with a blurred halo
    glow = Image.new("RGB", (S, S), (0, 0, 0))
    gp = glow.load()
    for y in range(S):
        for x in range(S):
            d = math.hypot(x - 256, y - 256) / 70
            if d < 1:
                k = 0.55 * (1 - d)
                gp[x, y] = (int(255 * k), int(110 * k), int(30 * k))
    halo = Image.new("RGB", (S, S), (0, 0, 0))
    lines(ImageDraw.Draw(halo), segs, lambda w: w * 0.55 + 4, (255, 110, 30))
    halo = halo.filter(ImageFilter.GaussianBlur(5))
    core = Image.new("RGB", (S, S), (0, 0, 0))
    lines(ImageDraw.Draw(core), segs, lambda w: w * 0.55, (255, 170, 70))
    from PIL import ImageChops
    glow = ImageChops.add(ImageChops.add(glow, halo), core)
    g = glow.convert("RGBA")
    fade_edge(g)  # (alpha fade, then baked into the colour: emission ignores alpha)
    out = Image.new("RGB", (S, S))
    gp, op = g.load(), out.load()
    for y in range(S):
        for x in range(S):
            r, gg, b, a = gp[x, y]
            op[x, y] = (r * a // 255, gg * a // 255, b * a // 255)
    out.save(os.path.join(OUT, "golem_crack_%d_glow.png" % i))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for i in range(3):
        make(i)
    print("made 3 golem crack looks in", os.path.normpath(OUT))
