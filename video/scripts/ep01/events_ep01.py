"""EP01 long-form: resolve phrase-anchored graphics to output times -> props_ep01.json for the Remotion Ep01 comp.
Each event is pinned to the words he says (searched in order), so it pops exactly on the line."""
import json, re
C = json.load(open("cut.json", encoding="utf-8"))
W = C["words"]; TOTAL = C["total"]
def norm(t): return re.sub(r"[^a-z0-9]", "", t.lower())
NW = [norm(w["w"]) for w in W]

# ---- caption text fixes (whisper mishearings; timing kept) ----
FIX = [("seven days of the icon", "7 Days to Die,"), ("and exiles", "Conan Exiles."), ("holo caps", "Glowcap"),
       ("rottwood", "rootwood"), ("wrought wood", "rootwood"), ("row tree", "root tree"), ("axe wings", "axe swings"),
       ("chopped wood power", "chop power"), ("keep an attack", "keep an eye"), ("already lets go", "Alrighty, let's go"),
       ("defeated the bad", "defeated the bat"), ("lore are accurate", "lore accurate"), ("co op", "co-op"),
       ("to them one", "to, um, one"), ("15 %", "15%"), ("20 %", "20%"), ("10 %", "10%"), ("3 %", "3%"),
       ("without with no lantern", "with no lantern"), ("towards valheim", "as Valheim"), ("fang yeah yeah bat", "fang, yeah, bat")]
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
    w["w"] = w["w"].strip().replace(" %", "%")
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
# ---------------- HOOK (0 - 10.9 s, time-based) ----------------
ev(0.15, "hook", d=3.2, text="Kills turn to *STONE*")
ev(3.5, "hook", d=1.85, text="Ruins *REBUILD* themselves")
ev(5.45, "hook", d=2.3, text="Snails spit *POISON*")
ev(7.9, "hook", d=3.0, text="…and I *broke* my own game")
# v4 (owner fix 15): the recording had no game sound -> say so early
ev(11.3, "note", d=5.5, title="No game sound this episode", sub="my recording settings were wrong. Fixed next time!", icon="VolumeX")
ev("my first dwarven", "logo", d=3.6)
ev("two weeks mostly", "count", to=3, suf=" weeks", label="of building", sub="Day 1: Nov 14", icon="Calendar", color=B, d=3.4)
ev("mostly done with ai", "card", title="Built with AI", sub="I design · AI writes code", icon="Bot", color=P, slot="TR")
ev("feedback rounds", "count", to=1175, label="feedback notes", sub="every one fixed or logged", icon="MessageSquare", color=G, off=-0.8, d=4.0)
# ---------------- CH1 ----------------
ev("long story short ive done", "chapter", n=1, title="Where it started")
ev("deep rise its called", "pic", img="deeprise_header.jpg", name="Deep Rise", sub="my first game", d=6.5)
t0 = at("valheim grounded")
ev(t0, "lineup", title="My favourite survival games", d=5.2, items=[{"img": i, "name": n, "t": round(at(ph, t0) - t0, 3)} for i, n, ph in
   [("valheim_header.jpg", "Valheim", "valheim"), ("grounded_header.jpg", "Grounded", "grounded"),
    ("7dtd_header.jpg", "7 Days to Die", "7 days"), ("conan_classic.jpg", "Conan Exiles", "conan exiles")]])
ev("return to moria", "pic", img="moria_header.jpg", name="Return to Moria", sub="a dwarf survival game", d=5.5)
# ---------------- CH2 ----------------
ev("so this is your spawning", "chapter", n=2, title="The lost king")
ev("find the lost king", "card", title="Quest: find the lost king", sub="…and he took the key", icon="Crown", color=Y, d=5)
ev("stone pickaxe", "card", title="Stone pickaxe", sub="TAB to craft", icon="Pickaxe", color=O)
ev("instead of you dragging", "card", title="No dragging", sub="one press → first slot", icon="MousePointerClick", color=G, d=4.5)
ev("conan exiles on how", "pic", img="conan_classic.jpg", name="Conan Exiles", sub="how things break", d=5)
# ---------------- CH3 ----------------
ev("so these are dwarven ruins", "chapter", n=3, title="Ruins you rebuild")
ev("there are chests", "card", title="Ruins hide chests", sub="recipes, food, rope", icon="Package", color=O)
steps("place a bunch of these ruins", "How ruins work", [
    ("Ruins all over the map", "Castle", "place a bunch"),
    ("A chest lists materials", "Package", "tells you what materials"),
    ("Wood = quick rebuild", "TreePine", "quick rebuild with wood"),
    ("Stone = full rebuild", "BrickWall", "complete rebuild"),
    ("Saved as a blueprint", "Scroll", "save as a blueprint"),
    ("Build it anywhere", "MapPin", "build it anywhere")], Y, d=32)
# ---------------- CH4 ----------------
ev("they hit you you build", "chapter", n=4, title="Fight & survive", off=-0.3)
ev("stun meter", "card", title="Stun meter", sub="every hit fills it", icon="Gauge", color=R)
ev("turns into stone you saw", "stamp", text="TURNS TO STONE", color=Y, off=-0.2)
ev("then you can mine it", "card", title="Kills turn to stone", sub="mine it for the loot", icon="Pickaxe", color=O, d=4.5)
ev("same system as valheim", "pic", img="valheim_shot1.jpg", name="Valheim", sub="food boosts you", d=7)
ev("glowcap", "stats", title="Glowcap", icon="Sparkles", color=G, rows=[{"n": 15, "pre": "+", "suf": "% max health"},
    {"n": 20, "pre": "−", "suf": "% snail damage"}, {"text": "slow healing"}], d=8)
ev("wasnt a big fan", "card", title="Food helps", sub="but you don't NEED it to be strong", icon="Utensils", color=G, d=3.6)
ev("mine shafts", "card", title="Mineshaft = dungeon", sub="later!", icon="Mountain", color=P, off=-0.6)
ev("lantern uses crystals", "card", title="Lantern burns crystals", sub="no crystals = dark", icon="Gem", color=B, d=4.5)
ev("first big bug", "stamp", text="BUG #1", sub="shield + lantern", color=R)
ev("parry any attack in my", "card", title="Parry ANY attack", sub="with any weapon", icon="Shield", color=Y, d=4)
ev("in grounded you can", "pic", img="grounded_shot1.jpg", name="Grounded", sub="parry everything")
ev("fewer unblockable", "card", title="Only a few unblockable", sub="bats have none", icon="ShieldAlert", color=O)
ev("food and water", "card", title="Food + water", sub="keep an eye on both", icon="Droplet", color=B)
ev("drip bucket and the", "card", title="Drip bucket", sub="under a dripping ceiling", icon="Droplets", color=B, d=4.2)
ev("wooden crossbow", "card", title="Wooden crossbow", sub="10 bolts to start", icon="Crosshair", color=O, d=4.2)
# v4 (owner fix 2): teach the 3 damage types (facts from src/combat/combat.gd + monsters.gd)
steps("two different damage types", "3 damage types", [
    ("PIERCE · spear, crossbow", "Crosshair", "two different damage"),
    ("SLASH · sword, axe", "Sword", "so for the bolts"),
    ("BLUNT · mace, shield", "Hammer", "i believe theyre"),
    ("Bats take extra pierce", "Target", "good damage to use"),
    ("Snail shells hate blunt", "Shell", "so thats what were"),
    ("YELLOW number = strong hit", "Star", "show as yellow")], Y, d=22)
ev("reload standing still", "card", title="Reload = stand still", icon="Timer", color=R)
ev("dwarves using bows", "stamp", text="NO BOWS", sub="dwarves use crossbows", color=Y, d=2.6)
# ---------------- CH5 ----------------
ev("see what we need to rebuild", "chapter", n=5, title="Rebuild the tower")
ev("start adding the materials", "card", title="Add materials → it rebuilds", sub="lots of rope!", icon="Hammer", color=Y, d=3.4)
steps("start clearing the area", "Rebuilding", [
    ("Clears the debris", "Trash2", "clearing the area"),
    ("Removes broken walls", "BrickWall", "remove all of the broken"),
    ("Builds it back up", "Castle", "start rebuilding them")], G, d=13, off=-0.5)
ev("round doors", "card", title="Round doors only", sub="Lord of the Rings fan", icon="Circle", color=Y, off=-0.4)
ev("7 fps", "stamp", text="7 FPS", sub="while rebuilding", color=R)
ev("doesnt look original", "card", title="Wood = quick version", icon="TreePine", color=O)
ev("rebuild it with stone", "card", title="Stone = the real deal", sub="harder: needs mortar", icon="BrickWall", color=B, d=7)
# ---------------- CH6 ----------------
ev("if we press j", "chapter", n=6, title="Perks & skills")
ev("notes obviously", "card", title="J = notes + perks", icon="BookOpen", color=B, d=3.2)
steps("4 skill trees", "4 perk trees", [
    ("Heart: co-op", "Heart", "heart is playing"),
    ("Bones: defence", "Bone", "bones basically"),
    ("Fists: attack", "Swords", "fists attack"),
    ("Hands: mining", "Pickaxe", "and hands mining")], R, d=14)
ev("3 other friends", "count", to=4, label="player co-op", sub="you + 3 friends", icon="Users", color=R, d=3.0)
ev("i do love valheim", "pic", img="valheim_shot2.jpg", name="Valheim", sub="skills grow as you use them", d=5)
ev("what you do in the world", "card", title="Do it → level it", icon="TrendingUp", color=G, d=3)
steps("at level 25", "Woodcutting", [
    ("25 · 10% faster chops", "Axe", "at level 25"),
    ("50 · +1 wood per root tree", "TreePine", "at level 50"),
    ("75 · roots regrow faster", "Sprout", "under 75"),
    ("100 · 15% double wood", "Star", "at level 100")], G, d=17)
ev("every single level you", "card", title="Every level", sub="+3% chop · −2 stamina", icon="TrendingUp", color=G, d=4.2)
ev("convert it to rootwood", "card", title="Rootwood planks", icon="Layers", color=O)
ev("replant the trees", "card", title="Replant trees", icon="Sprout", color=G)
ev("repair everything for free", "card", title="Free repairs", sub="like Valheim", icon="Wrench", color=B)
steps("three different resources", "Build materials", [
    ("Rootwood", "TreePine", "rootwood"),
    ("Cut stone", "BrickWall", "cut stone"),
    ("Clay", "Layers", "clay"),
    ("Copper", "Gem", "some copper")], O, d=6.5)
ev("oops that was not", "stamp", text="OOPS", color=R, d=1.8)
ev("deconstructed it", "card", title="Hammer = deconstruct", icon="Hammer", color=R, slot="TR", d=3.4)
ev("rebuild tower that we have", "stamp", text="TOWER REBUILT", color=G, d=3.0)
# ---------------- CH7 ----------------
ev("do also need a campfire", "chapter", n=7, title="Food, drinks & snails")
ev("under the campfire", "card", title="Campfire", sub="stone + rootwood", icon="Flame", color=O)
ev("in my chest", "card", title="Crafts from your chests", sub="no emptying them first", icon="Package", color=G, d=4.0)
_t = at("two spaces for food", 0); ev(_t, "slots", d=8.5, dt=round(at("the drink", _t) - _t, 3)); cursor = _t
ev("tea that makes you throw up", "card", title="Vomit tea", sub="empties your food slots", icon="CupSoda", color=G, d=5)
steps("this is a snail", "Snails", [
    ("Spit poison", "Biohazard", "spit on you"),
    ("Hide in their shell", "Shell", "hide in its shell"),
    ("Very tough shell", "ShieldAlert", "resistance"),
    ("Parry still poisons", "Shield", "still got poisoned"),
    ("Shields block it", "Shield", "get a shield")], P, d=40)
ev("two stacks of poison", "card", title="2× poison", sub="eats your health fast", icon="Biohazard", color=P)
ev("craft any healing", "card", title="Bandage", sub="costs lots of fiber", icon="Bandage", color=G, d=4.0)
ev("second one should stun", "card", title="2 parries = stun", icon="Zap", color=Y, off=-0.8)
ev("healing stops", "stamp", text="HEALING STOPS", sub="when you get hit", color=R, d=2.6, off=-0.5)
# ---------------- CH8 ----------------
ev("now we do have a map", "chapter", n=8, title="Map & dungeons")
ev("put markers", "card", title="Place markers", icon="MapPin", color=B, off=-0.6)
_t = at("one two", at("every dungeon has", 0)) - 0.45; ev(_t, "skulls", d=8.5, st=[round(at(x, _t) - _t, 3) for x in ("one two", "two and", "three skulls")], hl=round(at("this one is one", _t) - _t, 3)); cursor = _t
ev("switch a weapon", "card", title="Weapon swap takes time", sub="like Valheim: no spam", icon="Repeat", color=B, d=5)
ev("this is a hard dungeon", "stamp", text="HARD DUNGEON", color=R, d=2.4, off=-0.4)
ev("fang pickaxe now", "card", title="Tier 2: bat fang pickaxe", icon="Pickaxe", color=Y, off=-0.6, d=4)
ev("need a fang pickaxe", "card", title="Copper needs a fang pickaxe", icon="Lock", color=R)
steps("for the next episode", "Next episode", [
    ("Mine copper", "Pickaxe", "get some copper"),
    ("Craft the copper helmet", "HardHat", "create a copper helmet"),
    ("Then: a dungeon", "Skull", "going into any dungeon")], Y, d=30)
HOLD_END = 12.0  # v2: end card stays 16 s so YouTube's "watch next" + subscribe boxes fit (needs 5-20 s)
ev("thank you guys", "end", d=TOTAL + HOLD_END)

# ---- v4: glowing boxes on the spot he talks about (instead of zooming). x, y, w, h in screen pixels ----
for ph, x, y, w, h, label, d in json.load(open("highlights_v4.json", encoding="utf-8")):
    E.append({"type": "hl", "t": round(at(ph, 0), 3), "d": d, "x": x, "y": y, "w": w, "h": h, "label": label, "slot": "HL"})
ZOOM = []  # v4: owner rule: NEVER zoom the gameplay

# v4: the v3 b-roll / teaser times were v3 output times -> map them through the source to the v4 cut
C3 = json.load(open("cut_v3.json", encoding="utf-8"))["pieces"]
def v4(t3):
    for q in C3:
        if q["out_s"] <= t3 < q["out_s"] + q["src_e"] - q["src_s"]:
            src = q["src_s"] + t3 - q["out_s"]; break
    else: raise SystemExit(f"v3 time {t3} not in cut")
    best = min((q for q in C["pieces"] if q["kind"] == "body"), key=lambda q: 0 if q["src_s"] <= src < q["src_e"] else min(abs(src - q["src_s"]), abs(src - q["src_e"])))
    return round(best["out_s"] + min(max(src, best["src_s"]), best["src_e"] - 0.5) - best["src_s"], 2)
# ---- v2: cover the 80 s loading screen (0:13-1:32) with action from later in the episode ----
BROLL = [480, 740, 140, 650, 355, 845, 512, 705, 470, 860]
b0, b1 = 10.95, at("so this is your spawning", 0) - 0.05  # v3: start right when the hook ends
step = (b1 - b0) / len(BROLL)
for k, src in enumerate(BROLL): E.append({"type": "broll", "t": round(b0 + k * step, 3), "d": round(step, 3), "from": v4(src), "slot": "BR"})

# ---- v2: "COMING UP" teasers = open loops that give a reason to keep watching ----
def tease(target, title, items, d=4.2):
    busy = [(e["t"], e["t"] + e.get("d", DEF[e["type"]])) for e in E if (e.get("slot") or SLOT[e["type"]]) in ("TR", "C")]
    t = target = v4(target)
    while t < target + 40:
        if all(b <= t - 0.2 or a >= t + d + 0.2 for a, b in busy): break
        t += 0.25
    else: raise SystemExit(f"no room for tease near {target}")
    E.append({"type": "tease", "t": round(t, 3), "d": d, "title": title, "slot": "T", "items": [{"at": v4(a), "text": x} for a, x in items]})
SLOT0 = {"lineup": "TR", "card": "TL", "count": "TL", "stats": "TL", "pic": "TR", "steps": "TR", "slots": "TR", "skulls": "TR",
         "stamp": "C", "logo": "C", "chapter": "B", "hook": "H", "end": "E", "note": "TL", "hl": "HL"}
SLOT, DEF = SLOT0, {"lineup": 5, "card": 3.2, "count": 3.4, "stats": 6, "pic": 3.6, "steps": 12, "slots": 8, "skulls": 8, "stamp": 1.9, "logo": 3.6, "chapter": 2.6, "hook": 2, "end": 5, "note": 5, "hl": 3}
tease(60, "COMING UP", [(480, "A tower rebuilds itself"), (740, "Poison snails"), (845, "A HARD dungeon")])
tease(268, "STILL TO COME", [(480, "Rebuild a whole tower"), (650, "Round doors only"), (740, "Snail poison")])
tease(530, "STILL TO COME", [(740, "Poison snails"), (853, "The hard dungeon")], d=3.4)
tease(745, "LAST UP", [(845, "A HARD dungeon"), (860, "…and episode 2")], d=3.4)

# ---- per-slot trimming: a new element in the same slot ends the old one ----
SLOT = {"lineup": "TR", "card": "TL", "count": "TL", "stats": "TL", "pic": "TR", "steps": "TR", "slots": "TR", "skulls": "TR",
        "stamp": "C", "logo": "C", "chapter": "B", "hook": "H", "end": "E", "broll": "BR", "tease": "T", "note": "TL", "hl": "HL"}
DEF = {"lineup": 5, "card": 3.2, "count": 3.4, "stats": 6, "pic": 3.6, "steps": 12, "slots": 8, "skulls": 8, "stamp": 1.9, "logo": 3.6, "chapter": 2.6, "hook": 2, "end": 5, "broll": 8, "tease": 4, "note": 5, "hl": 3}
E.sort(key=lambda e: e["t"])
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
KEY = set("""stone rebuild poison poisoned valheim grounded conan exiles moria deep rise ai king key kingdom pickaxe ruins ruin chest chests blueprint
wood bats bat stun curse curses glowcap health snails snail lantern crystals shield spear bug parry water bucket crossbow bolts piercing yellow
bows lore tower rope debris round doors fps mortar perks skill trees heart bones fists hands co-op valheim woodcutting free repair clay copper
wall deleted perfectionist campfire food drink tea throw spit shell tame heal healing bandage stun map markers dungeon skulls skull hard fang
helmet wishlist steam dwarven dwarves dungeons cards heroes 3d survival beautiful oops""".split())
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
json.dump(props, open("props_v4.json", "w", encoding="utf-8"), ensure_ascii=False)
gaps = []
ts = sorted([e["t"] for e in E] + [e["t"] + it["t"] for e in E if e["type"] in ("steps", "lineup") for it in e["items"]] + [z[0] for z in ZOOM])
for a, b in zip(ts, ts[1:]):
    if b - a > 4.5: gaps.append(f"{int(a//60)}:{a%60:04.1f}+{b-a:.1f}s")
print(f"events {len(E)}  sfx {len(SFX)}  caps {len(caps)}  total {TOTAL:.1f}s  avg every {TOTAL/len(E):.1f}s")
print("drifts", nd, "gaps>4.5s:", " ".join(gaps))
print("\n".join(warn))
