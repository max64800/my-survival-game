# Shorts cut from the finished Devlog #2 (video/out/ep02_v1.mp4). Recipe: scripts/ep01/shorts_from_longform/README.md
# Run from video/work/ep02shorts (needs runs.jsonl from transcribe.py there):
#   python ../../scripts/ep02/make_shorts_ep02.py <outdir> [name filter...]
import json, subprocess, sys, os
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.abspath(os.path.join(HERE, "../../..")) + "/"
V = GAME + "video/out/ep02_v1.mp4"
S = os.getcwd() + "/"
OUT = sys.argv[1]; only = sys.argv[2:]
os.makedirs(OUT, exist_ok=True); os.makedirs(S + "b", exist_ok=True)
W = [w for l in open(S + "runs.jsonl") for w in json.loads(l)["words"]]

# name, [(start s, end s), ...], hook, max gap kept
# 01/03/05/07/10 reuse 3-10 s that Shorts 077-090 showed as b-roll: owner OK'd them on Dec 12 (the clip IS the moment).
SH = [
    ("01-floor-kills-you", [(600.1, 633.0)], "THIS FLOOR INSTANTLY KILLS YOU", 0.8),
    ("03-cant-hit-the-bat", [(778.9, 800.2), (828.1, 832.2)], "I CAN'T HIT THIS BAT… IN MY OWN GAME", 0.7),
    ("05-horrible-builder", [(115.6, 157.6)], "I'M A HORRIBLE BUILDER, SO MY RUINS BUILD THEMSELVES", 0.6),
    ("07-skyrim-shortcut-secret-wall", [(691.6, 720.5)], "SKYRIM-STYLE SHORTCUTS… AND A SECRET WALL", 0.7),
    ("10-beetles-charge", [(422.8, 442.7), (525.4, 547.3)], "BEETLES CHARGE YOU. DODGE, THEN HIT THEIR BACK.", 0.7),
    ("02-rebuild-60fps", [(197.2, 229.3)], "WATCH A RUIN REBUILD ITSELF (AT 60 FPS THIS TIME)", 0.9),
    ("04-frost-bat-parry", [(834.4, 867.6)], "PARRY THE FROST BAT. TWICE.", 0.8),
    ("06-parry-diving-bat", [(566.6, 589.8)], "PARRY A DIVING BAT AND IT'S STUNNED", 0.8),
    ("08-valheim-food", [(453.7, 488.45)], "I LIKED VALHEIM'S FOOD… BUT I CHANGED ONE THING", 0.6),
    ("09-shield-or-lantern", [(258.3, 286.0), (746.1, 762.95)], "SHIELD OR LANTERN? WHY NOT BOTH.", 0.6),
    ("11-snail-spit-poison", [(286.3, 327.0)], "BLOCKING SNAIL SPIT STILL POISONS YOU", 0.7),
    ("12-damage-types", [(868.9, 902.0)], "EVERY WEAPON HAS A DAMAGE TYPE", 0.6),
]
SPEED = 1.2
O0, O1 = 978.5, 981.8          # "Wishlist Dwarves Never Fall on Steam today."
GW, GH, GY = 1080, 608, 470    # game picture (whole frame: pop-up cards sit at the right edge)
FX, FY, FW, FH = 1651, 544, 269, 202  # face cam in the long video
CW, CH, CX, CY = 592, 444, 244, 1150  # face cam in the Short


def font(sz): return ImageFont.truetype("C:/Windows/Fonts/impact.ttf", sz)


def hook_png(txt, path):
    im = Image.new("RGBA", (1080, 260), (0, 0, 0, 0)); d = ImageDraw.Draw(im); f = font(70)
    lines, cur = [], ""
    for w in txt.split():
        c = (cur + " " + w).strip()
        if d.textlength(c, font=f) > 940 and cur: lines.append(cur); cur = w
        else: cur = c
    lines.append(cur)
    if len(lines) == 2:  # even out the two lines (no lonely last word)
        ws = txt.split()
        best = min(range(1, len(ws)), key=lambda i: max(d.textlength(" ".join(ws[:i]), font=f), d.textlength(" ".join(ws[i:]), font=f)))
        lines = [" ".join(ws[:best]), " ".join(ws[best:])]
    lh = 82; h = lh * len(lines) + 30
    d.rounded_rectangle((40, 0, 1040, h), radius=28, fill=(15, 12, 10, 225), outline=(240, 180, 60, 255), width=5)
    for i, l in enumerate(lines):
        d.text(((1080 - d.textlength(l, font=f)) / 2, 15 + i * lh), l, font=f, fill=(255, 255, 255, 255))
    im.crop((0, 0, 1080, h)).save(path)
    return h


def outro_png(path):
    im = Image.new("RGBA", (GW, GH), (10, 8, 6, 245)); d = ImageDraw.Draw(im)
    lg = Image.open(GAME + "docs/steam/page/art/library_logo_1280x720.png").convert("RGBA"); lg = lg.crop(lg.getbbox())
    r = 900 / lg.width; lg = lg.resize((900, int(lg.height * r)))
    y0 = (GH - lg.height - 140) // 2
    im.alpha_composite(lg, (90, y0))
    f = font(96); s = "WISHLIST ON STEAM"
    d.text(((GW - d.textlength(s, font=f)) / 2, y0 + lg.height + 30), s, font=f, fill=(255, 200, 70, 255), stroke_width=4, stroke_fill=(20, 10, 0, 255))
    im.save(path)


def run(a): subprocess.run(a, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)


outro_png(S + "b/outro.png")
oc = S + "b/outro_src.mp4"
if not os.path.exists(oc):
    run(["ffmpeg", "-y", "-ss", str(O0 - 0.5), "-t", str(O1 - O0 + 1), "-i", V, "-c:v", "libx264", "-crf", "12", "-preset", "veryfast", "-c:a", "pcm_s16le", oc])

for name, ranges, hook, mg in SH:
    if only and not any(o in name for o in only): continue
    segs, said = [], []
    for s0, s1 in ranges:
        ws = [w for w in W if w[1] >= s0 - 0.05 and w[1] < s1 - 0.3]
        said += [w[0] for w in ws]
        a = ws[0][1] - 0.12; prev = ws[0]
        for w in ws[1:]:
            if w[1] - prev[2] > mg: segs.append((a, prev[2] + 0.15)); a = w[1] - 0.12
            prev = w
        segs.append((a, prev[2] + 0.15))
    hook_png(hook, S + f"b/{name}_hook.png")
    # one source clip per range, so far-apart ranges don't need a huge intermediate
    clips, parts, tot, k = [], [], 0, 0
    for s0, s1 in ranges:
        rs = [g for g in segs if s0 - 0.5 <= g[0] <= s1]
        c0 = max(0, rs[0][0] - 1); c1 = rs[-1][1] + 1
        clip = S + f"b/{name}_src{len(clips)}.mp4"
        run(["ffmpeg", "-y", "-ss", str(c0), "-t", str(c1 - c0), "-i", V, "-c:v", "libx264", "-crf", "12", "-preset", "veryfast", "-c:a", "pcm_s16le", clip])
        ci = len(clips); clips.append(clip)
        for x, y in rs:
            x -= c0; y -= c0; tot += y - x
            parts.append(f"[{ci}:v]trim={x:.3f}:{y:.3f},setpts=PTS-STARTPTS[v{k}];[{ci}:a]atrim={x:.3f}:{y:.3f},asetpts=PTS-STARTPTS,afade=t=in:d=0.01,afade=t=out:st={y-x-0.01:.3f}:d=0.01[a{k}]")
            k += 1
    oi = len(clips); hi = oi + 1; ei = oi + 2
    od = O1 - O0; om = 0.5
    parts.append(f"[{oi}:v]trim={om:.3f}:{om+od:.3f},setpts=PTS-STARTPTS[v{k}];[{oi}:a]atrim={om:.3f}:{om+od:.3f},asetpts=PTS-STARTPTS[a{k}]")
    cat = "".join(f"[v{i}][a{i}]" for i in range(k + 1))
    T = (tot + od) / SPEED; Os = tot / SPEED
    g = ";".join(parts) + f";{cat}concat=n={k+1}:v=1:a=1[cv][ca];"
    g += f"[cv]setpts=PTS/{SPEED},fps=30,split=3[b0][g0][c0];"
    g += "[b0]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,gblur=sigma=28,eq=brightness=-0.3[bg];"
    g += f"[g0]scale={GW}:{GH}:flags=lanczos[gm];[c0]crop={FW}:{FH}:{FX}:{FY},scale={CW}:{CH}:flags=lanczos,pad={CW+8}:{CH+8}:4:4:color=white[cm];"
    g += f"[bg][gm]overlay=0:{GY}[l1];[l1][cm]overlay={CX-4}:{CY-4}:enable='lt(t,{Os:.3f})'[l2];"
    g += f"[l2][{hi}:v]overlay=0:200:enable='lt(t,3.6)'[l3];[l3][{ei}:v]overlay=0:{GY}:enable='gte(t,{Os:.3f})'[vo];"
    g += f"[ca]atempo={SPEED},loudnorm=I=-14:TP=-1.5[ao]"
    out = f"{OUT}/{name}.mp4"
    cmd = ["ffmpeg", "-y"]
    for c in clips: cmd += ["-i", c]
    cmd += ["-i", oc, "-loop", "1", "-i", S + f"b/{name}_hook.png", "-loop", "1", "-i", S + "b/outro.png",
            "-filter_complex", g, "-map", "[vo]", "-map", "[ao]", "-t", f"{T:.2f}", "-r", "30", "-c:v", "libx264", "-crf", "18",
            "-preset", "medium", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out]
    run(cmd)
    print(name, f"{T:.1f}s", k, "cuts:", " ".join(said)); sys.stdout.flush()
