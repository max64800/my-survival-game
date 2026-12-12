"""EP02 cut list: hook clips + kept transcript segments, word gaps closed.
Writes cut.json: pieces [{src_s, src_e, out_s}] (frame-snapped to 60 fps) and words remapped to output time."""
import json, re
FPS = 60
S = json.load(open("runs.json", encoding="utf-8"))

# (src_s, src_e[, pic_s, pic_e]): clip 2 shows the tower rebuilding, sped up
HOOK = [(1223.55, 1227.75), (401.20, 403.00, 372.0, 403.0), (1710.65, 1712.20), (1573.10, 1576.95)]

KEEP = [(0, 7), (8, 22), (32, 38), (49, 49), (52, 55), (61, 65), (67, 67), (69, 90), (94, 99), (106, 106), (111, 117), (118, 118),
        (121, 126), (131, 139), (144, 144), (148, 158), (163, 172), (174, 177), (180, 198), (199, 200), (204, 204), (206, 208),
        (209, 212), (216, 225), (231, 233), (235, 236), (239, 240), (245, 249), (250, 258), (267, 272), (274, 278), (280, 280)]
# word phrases to drop: (segment, exact words)
DROP = [(0, "so if you watch the first game dev vlog, sorry, a lot of it is going to be repeating a lot of information."),
        (2, "let's"), (3, "see I have that quest yes"),
        (52, "rope"),
        
        (99, "and"), (106, "So in this chest there's gonna be a lot bunch of raw materials like this"),
        (106, "I will keep some crystals so this is going to be our somewhat of a food supply and raw materials are gonna go here"),
        (111, "materials yep okay the other part is"), (112, "we do"), (113, "need more bolts so we're going to create some okay 20 is good enough"),
        (121, "Dungeon one. And then we re-"), (122, "to refill the dungeon,"), (123, "or"),
        (141, "what is this glowing gland okay so two food is ready so we're"), (144, "i do need a little bit more bolts i feel like"),
        (153, "Okay, so that's two. You can do a very nice, not enough,"), (154, "Come on, there we go. Oh, so yes, if"),
        (156, "Because we had quite a few issues with them while that should have hit."),
        (172, "Whoa, it was close. Alrighty, we are doing pretty well to be honest. I did not expect the"),
        (177, "so have to"),
        (197, "And then obviously we do"), (198, "have to mine all of them. There you go."), (198, "So"),
        (199, "dungeon, back to our"), (200, "Alrighty so store"), (204, "bug meat. There you go."), (204, "What do we need? Oh,"),
        (208, "So for the lantern, any equipment that I'm not using we're"), (209, "gonna put here, same with coins."),
        (212, "find some to not find but to"), (230, "now i don't mind exploring let's try it one more"),
        (250, "where's the second bat it's the second thing okay"), (255, "and I totally forgot that we..."),
        (262, "and then"), (265, "I discovered whoa that"), (273, "okay let me see if we have a lot of water now yep"),
        (274, "five"), (278, "25 FPS most likely because of this but I'll look into it"),
        (280, "going to say dwarves never die, but it's")]
# source windows kept whole (visual payoffs inside a talk stretch)
HOLD = [(395.0, 403.0), (1219.0, 1228.0), (1700.0, 1713.0)]
GAP, PRE, POST = 0.30, 0.06, 0.12  # ep01 v4 tight pauses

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
            else: print(f"NOTFOUND seg {i}: {phrase} || {[w['w'] for w in ws]}")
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
