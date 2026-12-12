"""EP02 long-form: resolve phrase-anchored graphics to output times -> props_ep02.json for the Remotion Ep01 comp.
Each event is pinned to the words he says (searched in order), so it pops exactly on the line."""
import json, re
C = json.load(open("cut.json", encoding="utf-8"))
W = sorted(C["words"], key=lambda w: w["s"]); TOTAL = C["total"]
def norm(t): return re.sub(r"[^a-z0-9]", "", t.lower())
NW = [norm(w["w"]) for w in W]

# ---- caption text fixes (whisper mishearings; timing kept) ----
FIX = [("find the last king", "find the lost king"), ("the last king went", "the lost king went"), ("king dumb", "kingdom"),
       ("bosses care", "bosses carry"), ("dungeons care", "dungeons carry"), ("the inventor quite", "the inventory quite"),
       ("dont use bolts", "don't use bows"), ("the maze has", "the mace has"), ("resistant to piers", "resistant to pierce"),
       ("wish list", "wishlist"), ("tried to speed", "tried to spit"), ("in game", "in-game"), ("co op", "co-op")]
words = [dict(w) for w in W]
for a, b in FIX:
    p = [norm(x) for x in a.split()]
    i = 0
    while i <= len(words) - len(p):
        if [norm(w["w"]) for w in words[i:i + len(p)]] == p:
            nb = b.split(); s0, e1 = words[i]["s"], words[i + len(p) - 1]["e"]
            step = (e1 - s0) / len(nb)
            words[i:i + len(p)] = [{"w": x, "s": round(s0 + k * step, 3), "e": round(s0 + (k + 1) * step, 3), "kind": words[i]["kind"]} for k, x in enumerate(nb)]
        i += 1
for w in words:
    w["w"] = w["w"].strip().replace(" %", "%").lstrip("-")
W = words; NW = [norm(w["w"]) for w in W]

cursor = 0.0
def at(phrase, after=None):
    """output time of the first word of phrase, searched from `after` (default: running cursor)."""
    global cursor
    p = [norm(x) for x in phrase.split()]; base = cursor if after is None else after
    for i in range(len(NW) - len(p) + 1):
        if W[i]["s"] >= base - 0.5 and NW[i:i + len(p)] == p:
            if after is None: cursor = W[i]["s"]
            return W[i]["s"]
    raise SystemExit(f"phrase not found after {base:.1f}: {phrase}")

E = []
def ev(phrase, type_, off=0.0, **kw):
    t = at(phrase) + off if isinstance(phrase, str) else phrase
    kw.update(type=type_, t=round(t, 3)); E.append(kw); return kw
def steps(phrase, title, items, color, **kw):
    t0 = at(phrase); its = []
    for txt, icon, ph in items:
        its.append({"text": txt, "icon": icon, "t": round(at(ph, t0) - t0, 3)})
    return ev(t0, "steps", title=title, items=its, color=color, **kw)

Y, R, G, B, P, O = "#FFD600", "#FF4D4D", "#4CD964", "#3FA9F5", "#B57BFF", "#FF9F1C"
# ---------------- HOOK (0 - 11.4 s, time-based) ----------------
ev(0.15, "hook", d=3.9, text="Floors that *KILL* you")
ev(4.2, "hook", d=1.75, text="Ruins *REBUILD* themselves")
ev(6.0, "hook", d=1.5, text="*PARRY* the bats")
ev(7.55, "hook", d=3.7, text="…and a bat I *can't hit*")
ev("this is my game dev vlog", "logo", d=3.6, tag="Devlog #2")
ev("we could not record the audio", "card", title="Game sound is back", sub="fresh world, fixed recording", icon="Volume2", color=G, d=4.5)
# ---------------- CH1 ----------------
ev("long story short this is a dwarven", "chapter", n=1, title="The lost king")
ev("find the lost king", "card", title="Quest: find the lost king", sub="only his key opens the door", icon="Crown", color=Y, d=5)
steps("the dungeon bosses carry", "How to open the door", [
    ("Bosses carry journal pages", "Scroll", "the dungeon bosses carry"),
    ("Stone bosses: seal pieces", "Shield", "bosses of stone"),
    ("Find the king, get his key", "Key", "find the dwarven king")], Y, d=12)
ev("updated the ui", "card", title="New inventory look", icon="LayoutGrid", color=B)
ev("this is how we keep our lantern", "card", title="Crystals = lantern fuel", icon="Gem", color=B)
ev("it turns into stone and then", "card", title="Kills turn to stone", sub="mine them for loot", icon="Pickaxe", color=O, d=4)
ev("turn off the light with l", "card", title="L = lantern off", sub="the caves glow", icon="Lightbulb", color=G)
# ---------------- CH2 ----------------
ev("im a horrible builder", "chapter", n=2, title="Ruins you rebuild")
steps("these ruins are great", "How ruins work", [
    ("Find a ruin", "Castle", "these ruins are great"),
    ("Fill its box with materials", "Package", "if you open the box"),
    ("It rebuilds itself", "BrickWall", "rebuild this entire ruin"),
    ("Get its blueprint", "Scroll", "a blueprint to rebuild")], Y, d=24)
ev("getting water by these droplets", "card", title="Water drips from the ceiling", icon="Droplets", color=B)
steps("in most of the caves", "Every cave has…", [
    ("A ruin", "Castle", "see a ruin"),
    ("…or a dungeon", "Skull", "see a dungeon"),
    ("A sign: how hard + the prize", "MapPin", "a post with how")], P, d=17.5)
ev("get the copper helmet", "card", title="Prize: copper helmet", icon="HardHat", color=O)
ev("right now its staying at 60", "stamp", text="60 FPS", sub="it was 7 last time", color=G, d=2.4)
steps("first it removes all of the debris", "Rebuilding", [
    ("Clears the debris", "Trash2", "first it removes"),
    ("Takes out broken walls", "BrickWall", "remove all of the broken"),
    ("Puts new ones up", "Castle", "and then replace them")], G, d=9)
# ---------------- CH3 ----------------
ev("the tower has been rebuilt but", "chapter", n=3, title="Tower rebuilt… mostly")
ev("some walls even though", "stamp", text="BUG", sub="broken walls stay broken", color=R, d=2.4)
ev("i do like the mace", "card", title="Stone mace", sub="blunt damage", icon="Hammer", color=O)
ev("we still cannot equip the shield", "stamp", text="STILL A BUG", sub="shield + lantern", color=R, d=2.4)
steps("what i did with snails", "Snail spit", [
    ("Block it: less damage", "Shield", "block their spit"),
    ("…but it still poisons you", "Biohazard", "still poison you")], P, d=9)
ev("now i have two stacks", "card", title="2× poison", icon="Biohazard", color=P)
ev("crawling inside the floor", "stamp", text="BUG", sub="snail in the floor", color=R, d=2.2, off=-0.6)
# ---------------- CH4 ----------------
ev("need a lot of fiber", "chapter", n=4, title="Today's plan")
steps("need a lot of fiber", "Today's plan", [
    ("Get fiber, heal up", "Sprout", "need a lot of fiber"),
    ("Craft a crossbow", "Crosshair", "craft a crossbow"),
    ("Hunt bats for fangs", "Target", "hunting the bats because"),
    ("Fangs = better pickaxe", "Pickaxe", "create a better pickaxe")], Y, d=27, off=0.4)
ev("we first need a drip bucket", "card", title="Drip bucket", sub="catches the dripping water", icon="Droplets", color=B, d=4)
ev("my fps drops quite", "stamp", text="FPS DROP", sub="near the chests", color=R, off=-0.5)
ev("i do not have any rope", "card", title="Crafts from your chests", sub="no need to carry it", icon="Package", color=G, d=5)
ev("dwarves dont use bows", "stamp", text="NO BOWS", sub="dwarves use crossbows", color=Y, d=2.6)
ev("completely rebuild the map", "card", title="Brand new map", icon="Map", color=B)
# ---------------- CH5 ----------------
ev("lets get some of those beetles", "chapter", n=5, title="Beetles & food")
steps("lets get some of those beetles", "Beetles", [
    ("They charge at you", "Zap", "gonna charge me"),
    ("Dodge: they get stunned", "Wind", "they get stunned"),
    ("Weak spot: their back", "Target", "their weak spot")], R, d=19)
_t = at("two slots for food", 0); ev(_t, "slots", d=8.5, dt=round(at("one slot for water", _t) - _t, 3)); cursor = _t
E.append({"type": "hl", "t": round(at("on the bottom right hand", 0), 3), "d": 4.5, "x": 1286, "y": 940, "w": 122, "h": 126, "label": "food + drink", "slot": "HL"})
ev("i liked valheim but", "pic", img="valheim_shot1.jpg", name="Valheim", sub="you MUST cook to be strong", d=6)
ev("food gives you a lot of buffs", "card", title="Food = nice buffs", sub="but not a must-have", icon="Utensils", color=G, d=4)
# ---------------- CH6 ----------------
ev("so lets try to complete the first dungeon", "chapter", n=6, title="The first dungeon")
ev("reload the crossbow while", "card", title="Reload = stand still", icon="Timer", color=R)
ev("critical hits if you do land", "card", title="Hit the back = critical", icon="Target", color=Y)
ev("if the beetles encounter", "card", title="Charges smash stone beetles", sub="no more blocked paths", icon="BrickWall", color=O, d=5)
ev("once you deal enough damage", "card", title="Snail shell = tough", sub="it hides when hurt", icon="Shell", color=P)
steps("now the bats are a little", "Bats", [
    ("They fly around + dive", "Wind", "flying around"),
    ("Parry the dive", "Shield", "if you parry them"),
    ("Stunned = easy kill", "Zap", "get stunned like this")], B, d=12)
ev("shrines in the dungeons", "card", title="Rune shrine", sub="heals you 30 HP", icon="Heart", color=G, d=4)
steps("dungeons have traps", "Traps", [
    ("Stalactites: shoot them down", "Crosshair", "like those stalactites"),
    ("Broken floor: instant death", "Skull", "broken floor so"),
    ("Boulder: mine it away", "Pickaxe", "there is this boulder")], R, d=50)
ev("then this is a boss room", "stamp", text="BOSS ROOM", color=R, off=0.4)
ev("increases your stun meter", "card", title="Hits fill your stun meter", icon="Gauge", color=R)
ev("you do have a stand here", "card", title="Recipe stand", sub="learn new recipes", icon="BookOpen", color=B)
ev("how skyrim dungeons work", "pic", img="skyrim_header.jpg", name="Skyrim", sub="a shortcut back to the start", d=6)
ev("some hidden treasures", "card", title="Hidden treasure", sub="break the cracked wall", icon="Gem", color=Y, d=4)
ev("spiders are quite annoying", "card", title="Spiders", sub="jump in, poison, run away", icon="Bug", color=P, d=4)
# ---------------- CH7 ----------------
ev("now we haul all of this loot", "chapter", n=7, title="Back home")
ev("hip lantern i actually", "card", title="Hip lantern", sub="hangs on your belt", icon="Lamp", color=O)
ev("i can use the shield", "stamp", text="FIXED!", sub="shield + lantern", color=G, d=2.4)
# ---------------- CH8 ----------------
ev("now we need to go and find some bats", "chapter", n=8, title="Bat hunt")
ev("you need bat fangs", "card", title="Bat fangs = pickaxe", icon="Pickaxe", color=Y)
ev("unfortunately i cannot hit it yet", "stamp", text="BUG", sub="can't hit this bat", color=R, d=2.4)
ev("second dungeon with leg armor", "card", title="Dungeon 2: leg armour", icon="Shield", color=O)
steps("four different skill trees", "4 perk trees", [
    ("Heart: co-op", "Heart", "heart is for"),
    ("Bones: health + armour", "Bone", "bones is for"),
    ("Fist: fighting", "Swords", "fist is for"),
    ("Hands: utility", "Hand", "hands is for")], R, d=14)
ev("that time it worked", "stamp", text="IT WORKED", color=G, d=2)
ev("its like a frost bat", "card", title="Frost bat", sub="tougher: no quick stun", icon="Snowflake", color=B)
ev("parry number two here we go", "stamp", text="PARRY ×2", color=Y, d=2)
ev("we got one fang", "card", title="+1 bat fang", icon="Gem", color=Y, d=3)
steps("every weapon has different damage type", "Damage types", [
    ("Crossbow: PIERCE", "Crosshair", "crossbow has pierce"),
    ("Pierce is great on bats", "Target", "good against bats"),
    ("Yellow number = strong hit", "Star", "yellow numbers"),
    ("Mace: BLUNT", "Hammer", "the mace has blunt")], Y, d=22)
# ---------------- CH9 ----------------
ev("very curious to see how the map", "chapter", n=9, title="The new map")
ev("the dungeons have different levels", "card", title="Dungeons show their levels", icon="Layers", color=B, d=4)
steps("a couple of things to fix", "To fix next", [
    ("Broken walls not rebuilt", "BrickWall", "number one is"),
    ("FPS drop in the menus", "Gauge", "number two is")], R, d=14)
HOLD_END = 12.0  # end card stays so YouTube's end screen boxes fit
ev("so wishlist dwarves", "end", d=TOTAL + HOLD_END)
ZOOM = []  # owner rule: NEVER zoom the gameplay

# ---- "COMING UP" teasers = open loops that give a reason to keep watching ----
def tease(target, title, items, d=4.2):
    busy = [(e["t"], e["t"] + e.get("d", DEF[e["type"]])) for e in E if (e.get("slot") or SLOT[e["type"]]) in ("TR", "C")]
    t = target
    while t < target + 40:
        if all(b <= t - 0.2 or a >= t + d + 0.2 for a, b in busy): break
        t += 0.25
    else: raise SystemExit(f"no room for tease near {target}")
    E.append({"type": "tease", "t": round(t, 3), "d": d, "title": title, "slot": "T", "items": [{"at": round(at(a, 0), 2), "text": x} for a, x in items]})
SLOT = {"lineup": "TR", "card": "TL", "count": "TL", "stats": "TL", "pic": "TR", "steps": "TR", "slots": "TR", "skulls": "TR",
        "stamp": "C", "logo": "C", "chapter": "B", "hook": "H", "end": "E", "note": "TL", "hl": "HL"}
DEF = {"lineup": 5, "card": 3.2, "count": 3.4, "stats": 6, "pic": 3.6, "steps": 12, "slots": 8, "skulls": 8, "stamp": 1.9, "logo": 3.6, "chapter": 2.6, "hook": 2, "end": 5, "note": 5, "hl": 3}
tease(62, "COMING UP", [("starting to rebuild it slowly", "A tower rebuilds itself"), ("so lets try to complete the first dungeon", "The first dungeon"), ("its like a frost bat", "A frost bat fight")])
tease(300, "STILL TO COME", [("dungeons have traps", "Deadly traps"), ("unfortunately i cannot hit it yet", "A bat I can't hit")])
tease(560, "STILL TO COME", [("how skyrim dungeons work", "A Skyrim-style shortcut"), ("four different skill trees", "4 perk trees")], d=3.6)
tease(800, "LAST UP", [("its like a frost bat", "The frost bat"), ("very curious to see how the map", "The new map")], d=3.6)

# ---- per-slot trimming: a new element in the same slot ends the old one ----
SLOT = {"lineup": "TR", "card": "TL", "count": "TL", "stats": "TL", "pic": "TR", "steps": "TR", "slots": "TR", "skulls": "TR",
        "stamp": "C", "logo": "C", "chapter": "B", "hook": "H", "end": "E", "broll": "BR", "tease": "T", "note": "TL", "hl": "HL"}
DEF = {"lineup": 5, "card": 3.2, "count": 3.4, "stats": 6, "pic": 3.6, "steps": 12, "slots": 8, "skulls": 8, "stamp": 1.9, "logo": 3.6, "chapter": 2.6, "hook": 2, "end": 5, "broll": 8, "tease": 4, "note": 5, "hl": 3}
E.sort(key=lambda e: e["t"])
import sys
if "dbg" in sys.argv: [print(e["title"], [it["t"] for it in e["items"]]) for e in E if e["type"] == "steps"]
warn = []
for e in E:
    e.setdefault("d", DEF[e["type"]]); e["slot"] = e.get("slot") or SLOT[e["type"]]
for i, e in enumerate(E):
    nxt = [x for x in E[i + 1:] if x["slot"] == e["slot"]]
    end = min(e["t"] + e["d"], TOTAL + (HOLD_END if e["type"] == "end" else 0))
    if nxt and nxt[0]["t"] - 0.05 < end: end = nxt[0]["t"] - 0.05
    e["d"] = round(end - e["t"], 3)
    if e["type"] == "steps": e["items"] = [it for it in e["items"] if it["t"] < e["d"] - 0.6]
    if e["d"] < 1.3 and e["type"] != "end": warn.append(f"short {e['type']} {e.get('title', e.get('name', e.get('text')))} {e['d']}s at {e['t']}")
# end card hides everything else
endt = [e["t"] for e in E if e["type"] == "end"][0]
for e in E:
    if e["type"] != "end" and e["t"] + e["d"] > endt: e["d"] = round(max(0.3, endt - e["t"]), 3)

# ---- SFX by role (varied) ----
ROT = {"lineup": ["swish"], "card": ["pop", "pop_b", "pop_c"], "count": ["count_roll"], "stats": ["count_roll"], "pic": ["swish", "swish_b", "swish_c"],
       "steps": ["page_flip"], "slots": ["thock"], "skulls": ["thock"], "stamp": ["stamp"], "logo": ["low_hit"],
       "chapter": ["whoosh", "whoosh_b", "whoosh_c"], "hook": ["impact", "impact_b"], "end": ["shine"], "tease": ["whoosh_b"], "broll": [], "note": ["pop"], "hl": ["tick"]}
VOL = {"pop": .06, "pop_b": .06, "pop_c": .06, "count_roll": .05, "swish": .07, "swish_b": .07, "swish_c": .07, "page_flip": .07,
       "thock": .07, "stamp": .08, "low_hit": .09, "whoosh": .07, "whoosh_b": .07, "whoosh_c": .07, "impact": .08, "impact_b": .08,
       "shine": .1, "tick": .05, "click": .05, "glitch": .05}  # v4: was .16-.42 (owner: "very quiet", hook too loud)
SFX, cnt = [], {}
for e in E:
    r = ROT[e["type"]]; k = cnt.get(e["type"], 0); cnt[e["type"]] = k + 1
    if not r: continue
    if e["type"] == "tease":
        for j in range(1, len(e["items"])): SFX.append({"t": round(e["t"] + j * e["d"] / len(e["items"]), 3), "s": ["swish", "swish_b"][j % 2], "v": .06})
    s = r[k % len(r)]
    if e["type"] == "stamp" and e.get("color") == R: SFX.append({"t": e["t"], "s": "glitch", "v": .05})
    SFX.append({"t": e["t"], "s": s, "v": VOL[s]})
    if e["type"] == "lineup":
        for j, it in enumerate(e["items"][1:]): SFX.append({"t": round(e["t"] + it["t"], 3), "s": ["swish_b", "swish_c", "swish"][j % 3], "v": .06})
    if e["type"] == "steps":
        for j, it in enumerate(e["items"][1:]): SFX.append({"t": round(e["t"] + it["t"], 3), "s": ["tick", "click"][j % 2], "v": .04})

# ---- captions: short chunks, one key word highlighted ----
KEY = set("""stone rebuild rebuilt poison poisoned valheim skyrim king key kingdom pickaxe ruins ruin chest chests blueprint
bats bat stun shield lantern crystals bug parry water bucket crossbow bolts pierce blunt yellow bows tower debris walls fps
perks skill trees heart bones fist hands co-op food drink spit shell heal shrine map dungeon dungeons boss traps floor boulder
stalactites fang fangs helmet wishlist steam dwarven dwarves beetles spiders snail snails mace treasure hidden recipe frost""""".split())
caps, cur = [], []
def flush():
    if not cur: return
    txt = [w["w"] for w in cur]
    ks = [i for i, w in enumerate(txt) if norm(w) in KEY or re.search(r"\d", w)]
    if not ks:
        ln = [len(norm(w)) for w in txt]; ks = [ln.index(max(ln))] if max(ln) >= 5 else []
    caps.append({"t": cur[0]["s"], "e": cur[-1]["e"], "w": txt, "k": ks[0] if ks else -1}); cur.clear()
for i, w in enumerate(words):
    if cur and (w["s"] - cur[-1]["e"] > 0.35 or len(cur) >= 4 or sum(len(x["w"]) + 1 for x in cur) + len(w["w"]) > 24
                or cur[-1]["w"][-1:] in ".?!,"):
        flush()
    cur.append(w)
flush()
for i, c in enumerate(caps):
    nxt = caps[i + 1]["t"] if i + 1 < len(caps) else TOTAL
    c["e"] = round(min(max(c["e"] + 0.25, c["t"] + 0.5), nxt), 3); c["t"] = round(c["t"], 3)

nd = nm = 0
ZOOM.sort()
chap = [{"t": e["t"], "n": e["n"], "title": e["title"]} for e in E if e["type"] == "chapter"]
props = {"duration": round(TOTAL + HOLD_END, 3), "base": TOTAL, "events": E, "zooms": [dict({"t": round(a, 3), "s": s, "d": round(d, 3)}, **({"k": k, "o": o} if k in ("drift", "menu") else {})) for a, s, d, k, o in ZOOM], "sfx": SFX, "caps": caps, "chapters": chap, "bed": True}
props["face"] = {"x": 1651, "y": 544, "w": 269, "h": 202}
json.dump(props, open("props_ep02.json", "w", encoding="utf-8"), ensure_ascii=False)
gaps = []
ts = sorted([e["t"] for e in E] + [e["t"] + it["t"] for e in E if e["type"] in ("steps", "lineup") for it in e["items"]] + [z[0] for z in ZOOM])
for a, b in zip(ts, ts[1:]):
    if b - a > 4.5: gaps.append(f"{int(a//60)}:{a%60:04.1f}+{b-a:.1f}s")
print(f"events {len(E)}  sfx {len(SFX)}  caps {len(caps)}  total {TOTAL:.1f}s  avg every {TOTAL/len(E):.1f}s")
print("drifts", nd, "gaps>4.5s:", " ".join(gaps))
print("\n".join(warn))
