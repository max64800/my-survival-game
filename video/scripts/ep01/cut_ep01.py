"""EP01 cut list: hook clips + kept transcript segments, word gaps closed.
Writes cut.json: pieces [{src_s, src_e, out_s}] (frame-snapped to 60 fps) and words remapped to output time."""
import json, re
FPS = 60
S = json.load(open("runs.json", encoding="utf-8"))

# v4: (src_s, src_e[, pic_s, pic_e]): clip 2 keeps the whole line and shows the tower rebuilding sped up (the game froze at 7 FPS there)
HOOK = [(345.00, 348.45), (851.60, 853.95, 851.60, 866.60), (1380.70, 1383.15), (1091.55, 1092.35), (1094.30, 1096.60)]

KEEP = [(0, 0), (2, 12), (15, 17), (19, 20), (22, 26), (28, 33), (35, 38), (40, 43), (51, 59), (62, 73), (74, 76), (82, 85),
        (99, 113), (124, 126), (129, 131), (136, 137), (139, 149), (152, 155), (157, 170), (172, 172), (174, 174),
        (176, 179), (181, 182), (186, 190), (192, 192), (196, 199), (215, 218), (222, 234), (237, 241), (242, 246),
        (256, 257), (260, 262), (263, 265), (275, 278), (280, 283), (286, 294), (308, 308), (310, 310), (312, 317)]
# word phrases to drop: (segment, exact words)
DROP = [(0, "called Dwarves Never Die."), (22, "Basically we can come in here,"), (51, "Bug hotspot,"),
        (59, "so what we need is we need to craft a workbench for workbench we do"),
        (72, "so we kind of let me kill that"), (73, "alrighty so we do need some wood"),
        (75, "so we'll do is"), (76, "we do have enough to grab the workbench"), (82, "the wood."),
        (83, "If at any point of time you do need fiber you can grab these things and they"), (84, "will get you a bunch of fiber."),
        (149, "okay"), (152, "rebuild this tower anywhere."), (153, "But what's going to happen is once we..."),
        (157, "I just want to rebuild and get that blueprint for myself"), (199, "Alrighty, so let's go and"),
        (218, "Okay, so under here we can craft some food,"),
        (222, "So let's go on a little expedition to try to find some of the dripstone that we need to get"), (223, "some water."),
        (237, "some time to actually if you defeat them. There we go, parry this bit."),
        (275, "There is a snail. Snail is not gonna attack me. Alrighty, so"),
        (278, "Let's defeat this slug as well while we can. Come out,"), (294, "and we'll try to get some"),
        (197, "will need to fix. There you go."), (237, "I do"), (238, "still get poison though.")]
# source windows kept whole (visual payoffs inside a talk stretch)
HOLD = [(343.9, 353.2), (1084.9, 1096.6), (1489.5, 1496.0), (1373.0, 1384.0)]
GAP, PRE, POST = 0.30, 0.06, 0.12  # v4: tighter pauses (owner fix 8)

def norm(t): return re.sub(r"[^a-z0-9']", "", t.lower())
words = []
for a, b in KEEP:
    for i in range(a, b + 1):
        ws = [dict(w, seg=i) for w in S[i]["words"]]
        for seg, phrase in DROP:
            if seg != i or not phrase: continue
            p = [norm(x) for x in phrase.split()]
            for k in range(len(ws) - len(p) + 1):
                if [norm(w["w"]) for w in ws[k:k + len(p)]] == p:
                    ws = ws[:k] + ws[k + len(p):]; break
            else: raise SystemExit(f"drop phrase not found in seg {i}: {phrase}")
        words += ws
words.sort(key=lambda w: w["s"])

# talk pieces: split where the gap between words is over GAP
pieces, cur = [], None
for w in words:
    if cur and w["s"] - cur["last"] <= GAP and w["seg"] - cur["seg"] <= 1:
        cur["last"] = w["e"]; cur["seg"] = w["seg"]; cur["w"].append(w)
    else:
        if cur: pieces.append(cur)
        cur = {"first": w["s"], "last": w["e"], "seg": w["seg"], "w": [w]}
pieces.append(cur)
ranges = [[p["first"] - PRE, p["last"] + POST] for p in pieces]
for h in HOLD:
    if any(r[0] < h[1] and h[0] < r[1] for r in ranges): ranges.append(list(h))
ranges.sort()
merged = []
for r in ranges:
    if merged and r[0] <= merged[-1][1] + 0.05: merged[-1][1] = max(merged[-1][1], r[1])
    else: merged.append(r)

snap = lambda t: round(t * FPS) / FPS
out, t = [], 0.0
for kind, rs in (("hook", HOOK), ("body", merged)):  # (hook rows may carry a picture range)
    for r in rs:
        a, b = snap(r[0]), snap(r[1])
        out.append(dict({"kind": kind, "src_s": a, "src_e": b, "out_s": round(t, 4)}, **({"v_s": r[2], "v_e": r[3]} if len(r) > 2 else {}))); t += b - a
total = t

def to_out(x, kind):
    for p in out:
        if p["kind"] == kind and p["src_s"] - 1e-6 <= x <= p["src_e"] + 1e-6: return round(p["out_s"] + x - p["src_s"], 3)
ow = []
for kind, src_words in (("hook", [w for w in sum((s["words"] for s in S), []) if any(h[0] <= w["s"] and w["e"] <= h[1] + 0.15 for h in HOOK)]),
                        ("body", words)):
    for w in src_words:
        s = to_out(w["s"], kind)
        if s is None: continue
        e = to_out(min(w["e"], w["s"] + 1.2), kind) or s + 0.3
        ow.append({"w": w["w"], "s": s, "e": e, "src": w["s"], "kind": kind})
json.dump({"fps": FPS, "total": round(total, 3), "pieces": out, "words": ow}, open("cut.json", "w", encoding="utf-8"), indent=0)
print(f"pieces {len(out)}  total {total/60:.2f} min  words {len(ow)}")
