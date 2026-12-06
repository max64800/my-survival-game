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
ev("my first dwarven", "logo", d=3.6)
ev("first let's play", "card", title="Episode 1", sub="my first let's play", icon="Gamepad2", color=Y)
ev("two weeks mostly", "count", to=3, suf=" weeks", label="of building", sub="Day 1: Nov 14", icon="Calendar", color=B, d=3.4)
ev("mostly done with ai", "card", title="Built with AI", sub="I design · AI writes code", icon="Bot", color=P, slot="TR")
ev("ton of things", "card", title="A TON changed", icon="Wrench", color=O, d=3)
ev("feedback rounds", "count", to=1175, label="feedback notes", sub="every one fixed or logged", icon="MessageSquare", color=G, off=-0.8, d=4.0)
# ---------------- CH1 ----------------
ev("long story short ive done", "chapter", n=1, title="Where it started")
ev("dont even remember", "card", title="Forgot my own game's name", icon="CircleHelp", color=R, d=2.8)
ev("link it down", "card", title="Link in the description", icon="Link", color=B, slot="TR", d=2.8)
ev("deep rise its called", "pic", img="deeprise_header.jpg", name="Deep Rise", sub="my first game", d=6.5)
ev("not a 3d", "card", title="2D · simple · cards", icon="Layers", color=P)
ev("battling with cards", "pic", img="deeprise_shot0.jpg", name="Card battles", sub="3 heroes")
ev("3d survival game", "card", title="Now: a 3D survival game", icon="Mountain", color=Y)
t0 = at("valheim grounded")
ev(t0, "lineup", title="My favourite survival games", d=5.2, items=[{"img": i, "name": n, "t": round(at(ph, t0) - t0, 3)} for i, n, ph in
   [("valheim_header.jpg", "Valheim", "valheim"), ("grounded_header.jpg", "Grounded", "grounded"),
    ("7dtd_header.jpg", "7 Days to Die", "7 days"), ("conan_header.jpg", "Conan Exiles", "conan exiles")]])
ev("return to moria", "pic", img="moria_header.jpg", name="Return to Moria", sub="a dwarf survival game", d=5.5)
ev("that was okay", "card", title="“Okay… not the best”", icon="ThumbsDown", color=R, d=3)
ev("lord of the rings", "card", title="Huge Lord of the Rings fan", icon="Crown", color=Y)
ev("dwarven survival game that i wished", "card", title="The dwarf game I wanted", icon="Pickaxe", color=O)
# ---------------- CH2 ----------------
ev("so this is your spawning", "chapter", n=2, title="The lost king")
ev("big dwarven entrance", "card", title="The kingdom gate", sub="sealed shut", icon="DoorClosed", color=O, off=0.3)
ev("animation is a little", "card", title="Odd animation", sub="on the list", icon="Bug", color=R, slot="TR")
ev("find the lost king", "card", title="Quest: find the lost king", sub="he went into the deep", icon="Crown", color=Y)
ev("the key to the kingdom", "card", title="…and he took the key", icon="KeyRound", color=R)
ev("stone pickaxe", "card", title="Stone pickaxe", sub="TAB to craft", icon="Pickaxe", color=O)
ev("instead of you dragging", "card", title="No dragging", sub="one press → first slot", icon="MousePointerClick", color=G, d=4.5)
ev("start digging", "card", title="Dig!", icon="Pickaxe", color=O, slot="TR", d=2.2)
ev("conan exiles on how", "pic", img="conan_shot1.jpg", name="Conan Exiles", sub="how things break", d=5)
ev("some moss", "card", title="Moss + moths", icon="Leaf", color=G, d=2.4)
ev("night sky", "card", title="Night sky", sub="deep underground", icon="Moon", color=B, d=2.2)
ev("glowing vines", "card", title="Glowing vines", icon="Sparkles", color=G, d=2.0)
ev("bees", "card", title="Glow bees", icon="Bug", color=Y, d=1.6)
ev("some ruins", "card", title="Old dwarf ruins", icon="Castle", color=O, d=2.2)
ev("bats already", "card", title="Bats!", icon="AlertTriangle", color=R, d=1.8)
# ---------------- CH3 ----------------
ev("so these are dwarven ruins", "chapter", n=3, title="Ruins you rebuild")
ev("there are chests", "card", title="Ruins hide chests", sub="recipes, food, rope", icon="Package", color=O)
ev("copper helmet", "card", title="Recipe: copper helmet", icon="HardHat", color=O)
ev("take it all", "card", title="Loot it all", icon="Package", color=G, slot="TR", d=2.4)
ev("watchtower and cabin", "card", title="Blueprints!", sub="Watchtower + Cabin", icon="Scroll", color=Y)
ev("because i suck at building", "card", title="“I suck at building”", sub="so I made ruins do it", icon="Hammer", color=R, off=-0.5, d=3.2)
steps("place a bunch of these ruins", "How ruins work", [
    ("Ruins all over the map", "Castle", "place a bunch"),
    ("A chest lists materials", "Package", "tells you what materials"),
    ("Wood = quick rebuild", "TreePine", "quick rebuild with wood"),
    ("Stone = full rebuild", "BrickWall", "complete rebuild"),
    ("Saved as a blueprint", "Scroll", "save as a blueprint"),
    ("Build it anywhere", "MapPin", "build it anywhere")], Y, d=32)
# ---------------- CH4 ----------------
ev("near every single ruin", "card", title="A chest at every ruin", icon="Package", color=O)
ev("two different types", "card", title="2 ways to rebuild", sub="wood or stone", icon="Repeat", color=B)
ev("they hit you you build", "chapter", n=4, title="Fight & survive", off=-0.3)
ev("stun meter", "card", title="Stun meter", sub="every hit fills it", icon="Gauge", color=R)
ev("best weapon", "card", title="Weak weapon", icon="Sword", color=R, slot="TR", d=2.6)
ev("turns into stone you saw", "stamp", text="TURNS TO STONE", color=Y, off=-0.2)
ev("then you can mine it", "card", title="Mine it for loot", icon="Pickaxe", color=O)
ev("die and drop resources", "card", title="No loot piñatas", sub="every kill turns to stone", icon="Mountain", color=B, d=4.2)
ev("one of the curses", "card", title="A curse in the deep", icon="Skull", color=P)
ev("same system as valheim", "pic", img="valheim_shot1.jpg", name="Valheim", sub="food boosts you", d=7)
ev("glowcap", "stats", title="Glowcap", icon="Sparkles", color=G, rows=[{"n": 15, "pre": "+", "suf": "% max health"},
    {"n": 20, "pre": "−", "suf": "% snail damage"}, {"text": "slow healing"}], d=8)
ev("valheim style", "card", title="Valheim-style food", icon="Utensils", color=B, slot="TR", d=3)
ev("wasnt a big fan", "card", title="Food helps", sub="but you don't NEED it to be strong", icon="Utensils", color=G, d=3.6)
ev("look at turn into", "stamp", text="STONE!", color=Y, d=1.6)
ev("get some wood", "card", title="Get wood", icon="TreePine", color=G, slot="TR", d=2.4)
ev("mine shafts", "card", title="Mineshaft = dungeon", sub="later!", icon="Mountain", color=P, off=-0.6)
ev("rebuild that tower", "card", title="Goal: rebuild the tower", icon="Castle", color=Y)
ev("lantern uses crystals", "card", title="Lantern burns crystals", icon="Gem", color=B, d=3.8)
ev("light everything up", "card", title="No crystals = dark", icon="Moon", color=P, slot="TR", d=3)
ev("craft a spear", "card", title="Spear + shield", icon="Swords", color=O)
ev("number three", "card", title="Slot 3: spear", icon="Swords", color=O, slot="TR", d=2.4)
ev("how do i equip a shield", "card", title="Shield won't equip…", icon="Shield", color=R, d=3.0)
ev("lantern okay is there", "card", title="…lantern in the off hand", icon="AlertTriangle", color=R, d=3.0)
ev("yet unlocked", "card", title="Not unlocked yet", icon="Lock", color=R, d=2.6)
ev("first big bug", "stamp", text="BUG #1", sub="shield + lantern", color=R)
ev("without a shield then", "card", title="No shield: fight anyway", icon="Swords", color=R, slot="TR", d=3.2)
ev("i blocked it", "card", title="Block!", icon="Shield", color=G, d=1.6)
ev("parry any attack in my", "card", title="Parry ANY attack", icon="Shield", color=Y)
ev("in grounded you can", "pic", img="grounded_shot1.jpg", name="Grounded", sub="parry everything")
ev("spear or anything else", "card", title="Any weapon can parry", icon="Swords", color=Y, d=3.0)
ev("fewer unblockable", "card", title="Only a few unblockable", sub="bats have none", icon="ShieldAlert", color=O)
ev("food and water", "card", title="Food + water", sub="keep an eye on both", icon="Droplet", color=B)
ev("drip bucket and the", "card", title="Drip bucket", sub="under a dripping ceiling", icon="Droplets", color=B, d=4.2)
ev("help us with the bats", "card", title="Something for bats?", icon="CircleHelp", color=B, slot="TR", d=2.6)
ev("wooden crossbow", "card", title="Wooden crossbow", sub="10 bolts to start", icon="Crosshair", color=O, d=4.2)
ev("craft more bolts", "card", title="Craft more bolts", sub="needs stone", icon="Crosshair", color=O, slot="TR", d=3.6)
steps("two different damage types", "Damage types", [
    ("Bolts = piercing", "Crosshair", "piercing damage"),
    ("Piercing beats bats", "Target", "good damage to use"),
    ("YELLOW number = good hit", "Star", "show as yellow")], Y, d=21)
ev("piercing damage and", "card", title="Piercing", sub="good vs bats", icon="Target", color=Y, d=3.6)
ev("reload standing still", "card", title="Reload = stand still", icon="Timer", color=R)
ev("was a crit", "card", title="CRIT!", icon="Zap", color=Y, d=1.8)
ev("not the best gamer", "card", title="“Not the best gamer”", icon="Gamepad2", color=R, d=2.4)
ev("dwarves using bows", "stamp", text="NO BOWS", sub="dwarves use crossbows", color=Y, d=2.6)
ev("stick with crossbows", "card", title="Crossbows only", icon="Crosshair", color=O, d=3)
ev("possibility eventually", "card", title="Bows one day?", sub="unlikely", icon="CircleHelp", color=B, slot="TR", d=3.2)
ev("not lore", "card", title="Lore first", sub="bows don't fit dwarves", icon="BookOpen", color=P)
# ---------------- CH5 ----------------
ev("see what we need to rebuild", "chapter", n=5, title="Rebuild the tower")
ev("start adding the materials", "card", title="Add materials → it rebuilds", sub="lots of rope!", icon="Hammer", color=Y, d=3.4)
steps("start clearing the area", "Rebuilding", [
    ("Clears the debris", "Trash2", "clearing the area"),
    ("Removes broken walls", "BrickWall", "remove all of the broken"),
    ("Builds it back up", "Castle", "start rebuilding them")], G, d=13, off=-0.5)
ev("round doors", "card", title="Round doors only", sub="Lord of the Rings fan", icon="Circle", color=Y, off=-0.4)
ev("7 fps", "stamp", text="7 FPS", sub="while rebuilding", color=R)
ev("just my computer", "card", title="…or just my PC?", icon="Cpu", color=B, d=2.6)
ev("doesnt look original", "card", title="Wood = quick version", icon="TreePine", color=O)
ev("settle your base", "card", title="Make it your base", icon="House", color=G, slot="TR", d=4)
ev("rebuild it with stone", "card", title="Stone = the real deal", sub="harder: needs mortar", icon="BrickWall", color=B, d=7)
# ---------------- CH6 ----------------
ev("some mortar", "card", title="Mortar needed", icon="BrickWall", color=O, slot="TR", d=2.8)
ev("if we press j", "chapter", n=6, title="Perks & skills")
ev("notes obviously", "card", title="J = notes + perks", icon="BookOpen", color=B, d=3.2)
ev("two perks", "count", to=2, label="perk points", sub="so far", icon="Star", color=Y, d=2.8)
steps("4 skill trees", "4 perk trees", [
    ("Heart: co-op", "Heart", "heart is playing"),
    ("Bones: defence", "Bone", "bones basically"),
    ("Fists: attack", "Swords", "fists attack"),
    ("Hands: mining", "Pickaxe", "and hands mining")], R, d=14)
ev("3 other friends", "count", to=4, label="player co-op", sub="you + 3 friends", icon="Users", color=R, d=3.0)
ev("max health to help", "card", title="Points into max health", icon="HeartPulse", color=R, off=-0.5)
ev("i do love valheim", "pic", img="valheim_shot2.jpg", name="Valheim", sub="skills grow as you use them", d=5)
ev("what you do in the world", "card", title="Do it → level it", icon="TrendingUp", color=G, d=3)
ev("first level at woodcutting", "card", title="Woodcutting: level 1", icon="Axe", color=G, off=-0.4)
steps("at level 25", "Woodcutting", [
    ("25 · 10% faster chops", "Axe", "at level 25"),
    ("50 · +1 wood per root tree", "TreePine", "at level 50"),
    ("75 · roots regrow faster", "Sprout", "under 75"),
    ("100 · 15% double wood", "Star", "at level 100")], G, d=17)
ev("every single level you", "card", title="Every level", sub="+3% chop · −2 stamina", icon="TrendingUp", color=G, d=4.2)
ev("enough wood to rebuild", "card", title="Enough wood?", icon="TreePine", color=G, slot="TR", d=3)
ev("convert it to rootwood", "card", title="Rootwood planks", icon="Layers", color=O)
ev("do a lot just in case", "card", title="Craft a big batch", icon="Layers", color=O, slot="TR", d=2.6)
ev("replant the trees", "card", title="Replant trees", icon="Sprout", color=G)
ev("repair everything for free", "card", title="Free repairs", sub="like Valheim", icon="Wrench", color=B)
ev("need 16 more", "count", to=16, label="more planks", sub="then it's complete", icon="Layers", color=O, d=3.0)
ev("building pieces", "card", title="Building pieces", icon="Blocks", color=O, d=2.6)
steps("three different resources", "Build materials", [
    ("Rootwood", "TreePine", "rootwood"),
    ("Cut stone", "BrickWall", "cut stone"),
    ("Clay", "Layers", "clay"),
    ("Copper", "Gem", "some copper")], O, d=6.5)
ev("oops that was not", "stamp", text="OOPS", color=R, d=1.8)
ev("accidentally deleted a wall", "card", title="Deleted a wall by accident", icon="Trash2", color=R, d=4.5)
ev("deconstructed it", "card", title="Hammer = deconstruct", icon="Hammer", color=R, slot="TR", d=3.4)
ev("will need to be fixed", "card", title="Bug list +1", icon="Bug", color=R, off=-1.0)
ev("not a perfectionist", "card", title="No retakes", sub="this is real game dev", icon="Video", color=Y, d=5.5)
ev("how game development works", "card", title="How game dev really goes", icon="Video", color=B, slot="TR", d=3.2)
ev("rebuild tower that we have", "stamp", text="TOWER REBUILT", color=G, d=3.0)
# ---------------- CH7 ----------------
ev("do also need a campfire", "chapter", n=7, title="Food, drinks & snails")
ev("under the campfire", "card", title="Campfire", sub="stone + rootwood", icon="Flame", color=O)
ev("in my chest", "card", title="Crafts from your chests", sub="no emptying them first", icon="Package", color=G, d=4.0)
_t = at("two spaces for food", 0); ev(_t, "slots", d=8.5, dt=round(at("the drink", _t) - _t, 3)); cursor = _t
ev("drinks right now", "card", title="Drinks: none yet", icon="CupSoda", color=B, d=3)
ev("tea that makes you throw up", "card", title="Vomit tea", sub="empties your food slots", icon="CupSoda", color=G, d=5)
ev("valheim idea", "pic", img="valheim_shot3.jpg", name="Valheim", sub="where the idea came from", d=3.4)
steps("this is a snail", "Snails", [
    ("Spit poison", "Biohazard", "spit on you"),
    ("Hide in their shell", "Shell", "hide in its shell"),
    ("Very tough shell", "ShieldAlert", "resistance"),
    ("Parry still poisons", "Shield", "still got poisoned"),
    ("Shields block it", "Shield", "get a shield")], P, d=40)
ev("snail that just spawned", "card", title="Snail!", icon="Snail", color=P, d=2.4)
ev("you get poisoned", "card", title="Poisoned", icon="Biohazard", color=P, d=2.6)
ev("more snails", "card", title="More snails…", icon="Snail", color=R, d=2.6)
ev("parry the spit", "card", title="Can I parry spit?", icon="CircleHelp", color=B, d=3.4)
ev("two stacks of poison", "card", title="2× poison", sub="eats your health fast", icon="Biohazard", color=P)
ev("tame these", "card", title="Tame snails?", sub="one day", icon="Snail", color=G, d=4.0, off=-0.3)
ev("not have enough hp", "card", title="Low health: run!", icon="HeartCrack", color=R)
ev("run away", "card", title="Run away!", icon="Footprints", color=R, slot="TR", d=2.4)
ev("craft any healing", "card", title="Bandage", sub="costs lots of fiber", icon="Bandage", color=G, d=4.0)
ev("one for now", "card", title="Heal: 1 bandage", icon="HeartPulse", color=G, slot="TR", d=3)
ev("second one should stun", "card", title="2 parries = stun", icon="Zap", color=Y, off=-0.8)
ev("got hit while", "card", title="Hit while healing…", icon="HeartCrack", color=R, d=2.6)
ev("healing stops", "stamp", text="HEALING STOPS", sub="when you get hit", color=R, d=2.6, off=-0.5)
ev("cannot just spam heals", "card", title="No heal spam in fights", icon="Ban", color=R)
# ---------------- CH8 ----------------
ev("way to get water", "card", title="Quest: find water", icon="Droplets", color=B, d=3)
ev("now we do have a map", "chapter", n=8, title="Map & dungeons")
ev("map is quite large", "card", title="A big map", icon="Map", color=B)
ev("put markers", "card", title="Place markers", icon="MapPin", color=B, off=-0.6)
_t = at("one two", at("every dungeon has", 0)) - 0.45; ev(_t, "skulls", d=8.5, st=[round(at(x, _t) - _t, 3) for x in ("one two", "two and", "three skulls")], hl=round(at("this one is one", _t) - _t, 3)); cursor = _t
ev("better copper crossbow", "card", title="Reward: copper crossbow", icon="Crosshair", color=Y, off=-0.3)
ev("switch a weapon", "card", title="Weapon swap takes time", sub="like Valheim: no spam", icon="Repeat", color=B, d=5)
ev("drip bucket is here", "card", title="Drip bucket placed", icon="Droplets", color=B)
ev("peek into this dungeon", "card", title="A peek inside…", icon="Eye", color=P)
ev("this is a hard dungeon", "stamp", text="HARD DUNGEON", sub="3 skulls", color=R, d=2.4, off=-0.4)
ev("definitely not ready", "card", title="Not ready. Yet.", icon="Skull", color=R)
ev("upgrade our pickaxe", "card", title="Pickaxe upgrade", icon="Pickaxe", color=O)
ev("fang pickaxe now", "card", title="Tier 2: bat fang pickaxe", icon="Pickaxe", color=Y, off=-0.6, d=4)
ev("changing how it looks", "card", title="Copper look: redo planned", icon="Wrench", color=B, d=3.0)
ev("need a fang pickaxe", "card", title="Copper needs a fang pickaxe", icon="Lock", color=R)
ev("30 minutes", "card", title="End of episode 1", icon="Clock", color=Y, off=-0.3)
steps("for the next episode", "Next episode", [
    ("Mine copper", "Pickaxe", "get some copper"),
    ("Craft the copper helmet", "HardHat", "create a copper helmet"),
    ("Then: a dungeon", "Skull", "going into any dungeon")], Y, d=30)
ev("already lost", "card", title="…already lost", icon="Compass", color=R, d=2.4)
ev("enough time passed", "card", title="Water ready yet?", icon="Hourglass", color=B, d=3.2)
ev("nothing yet", "card", title="Not yet: episode 2!", icon="Droplet", color=Y, d=3.4)
HOLD_END = 12.0  # v2: end card stays 16 s so YouTube's "watch next" + subscribe boxes fit (needs 5-20 s)
ev("thank you guys", "end", d=TOTAL + HOLD_END)

ZOOM = [(0.6, 1.10, 2.2), (at("deep rise its called", 0), 1.06, 1.2), (at("hell yeah", 0) - 0.3, 1.1, 1.3),
        (at("first big bug", 0), 1.08, 1.4), (at("7 fps", 0), 1.08, 1.4), (at("oops that was", 0), 1.1, 1.6),
        (at("looks beautiful", 600), 1.06, 2.0), (at("hard dungeon", 0), 1.08, 1.6), (at("still got poisoned", 300), 1.08, 1.4),
        (at("turns into stone you saw", 0), 1.08, 1.6), (at("parry any attack", 0), 1.05, 1.2), (at("dwarves using bows", 0), 1.06, 1.4)]

# ---- v2: cover the 80 s loading screen (0:13-1:32) with action from later in the episode ----
BROLL = [480, 740, 140, 650, 355, 845, 512, 705, 470, 860]
b0, b1 = 10.95, at("so this is your spawning", 0) - 0.05  # v3: start right when the hook ends
step = (b1 - b0) / len(BROLL)
for k, src in enumerate(BROLL): E.append({"type": "broll", "t": round(b0 + k * step, 3), "d": round(step, 3), "from": src, "slot": "BR"})

# ---- v2: "COMING UP" teasers = open loops that give a reason to keep watching ----
def tease(target, title, items, d=4.2):
    busy = [(e["t"], e["t"] + e.get("d", DEF[e["type"]])) for e in E if (e.get("slot") or SLOT[e["type"]]) in ("TL", "C")]
    t = target
    while t < target + 40:
        if all(b <= t - 0.2 or a >= t + d + 0.2 for a, b in busy): break
        t += 0.25
    else: raise SystemExit(f"no room for tease near {target}")
    E.append({"type": "tease", "t": round(t, 3), "d": d, "title": title, "slot": "T", "items": [{"at": a, "text": x} for a, x in items]})
SLOT0 = {"lineup": "TR", "card": "TL", "count": "TL", "stats": "TL", "pic": "TR", "steps": "TR", "slots": "TR", "skulls": "TR",
         "stamp": "C", "logo": "C", "chapter": "B", "hook": "H", "end": "E"}
SLOT, DEF = SLOT0, {"lineup": 5, "card": 3.2, "count": 3.4, "stats": 6, "pic": 3.6, "steps": 12, "slots": 8, "skulls": 8, "stamp": 1.9, "logo": 3.6, "chapter": 2.6, "hook": 2, "end": 5}
tease(60, "COMING UP", [(480, "A tower rebuilds itself"), (740, "Poison snails"), (845, "A HARD dungeon")])
tease(268, "STILL TO COME", [(480, "Rebuild a whole tower"), (650, "Round doors only"), (740, "Snail poison")])
tease(530, "STILL TO COME", [(740, "Poison snails"), (853, "The hard dungeon")], d=3.4)
tease(745, "LAST UP", [(845, "A HARD dungeon"), (860, "…and episode 2")], d=3.4)

# ---- per-slot trimming: a new element in the same slot ends the old one ----
SLOT = {"lineup": "TR", "card": "TL", "count": "TL", "stats": "TL", "pic": "TR", "steps": "TR", "slots": "TR", "skulls": "TR",
        "stamp": "C", "logo": "C", "chapter": "B", "hook": "H", "end": "E", "broll": "BR", "tease": "T"}
DEF = {"lineup": 5, "card": 3.2, "count": 3.4, "stats": 6, "pic": 3.6, "steps": 12, "slots": 8, "skulls": 8, "stamp": 1.9, "logo": 3.6, "chapter": 2.6, "hook": 2, "end": 5, "broll": 8, "tease": 4}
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
       "chapter": ["whoosh", "whoosh_b", "whoosh_c"], "hook": ["impact", "impact_b"], "end": ["shine"], "tease": ["whoosh_b"], "broll": []}
VOL = {"pop": .22, "pop_b": .22, "pop_c": .22, "count_roll": .18, "swish": .26, "swish_b": .26, "swish_c": .26, "page_flip": .25,
       "thock": .3, "stamp": .32, "low_hit": .42, "whoosh": .28, "whoosh_b": .28, "whoosh_c": .28, "impact": .3, "impact_b": .3,
       "shine": .3, "tick": .16, "click": .16, "glitch": .22}
SFX, cnt = [], {}
for e in E:
    r = ROT[e["type"]]; k = cnt.get(e["type"], 0); cnt[e["type"]] = k + 1
    if not r: continue
    if e["type"] == "tease":
        for j in range(1, len(e["items"])): SFX.append({"t": round(e["t"] + j * e["d"] / len(e["items"]), 3), "s": ["swish", "swish_b"][j % 2], "v": .24})
    s = r[k % len(r)]
    if e["type"] == "stamp" and e.get("color") == R: SFX.append({"t": e["t"], "s": "glitch", "v": .2})
    SFX.append({"t": e["t"], "s": s, "v": VOL[s]})
    if e["type"] == "lineup":
        for j, it in enumerate(e["items"][1:]): SFX.append({"t": round(e["t"] + it["t"], 3), "s": ["swish_b", "swish_c", "swish"][j % 3], "v": .22})
    if e["type"] == "steps":
        for j, it in enumerate(e["items"][1:]): SFX.append({"t": round(e["t"] + it["t"], 3), "s": ["tick", "click"][j % 2], "v": .16})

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

ts2 = sorted([e["t"] for e in E] + [e["t"] + it["t"] for e in E if e["type"] in ("steps", "lineup") for it in e["items"]] + [z[0] for z in ZOOM])
for a, b in zip(ts2, ts2[1:]):
    if b - a > 5.5:
        c = [w for w in words if a + 1.8 < w["s"] < b - 1.8 and (norm(w["w"]) in KEY or re.search(r"\d", w["w"]))]
        if c: ZOOM.append((c[0]["s"] - 0.05, 1.045, 1.1))
# v2: slow camera drifts fill every quiet stretch (> 3.4 s without a new pop-up), so the picture never sits still
ZOOM = [(a, s_, d, "punch", None) for a, s_, d in ZOOM]
ORG = ["42% 42%", "30% 50%", "55% 38%", "40% 60%"]
ts3 = sorted([e["t"] for e in E if e["type"] != "end"] + [e["t"] + it["t"] for e in E if e["type"] in ("steps", "lineup", "tease") for it in e.get("items", []) if "t" in it]
             + [z[0] for z in ZOOM])
endT = [e["t"] for e in E if e["type"] == "end"][0]
nd = 0
for a, b in zip(ts3, ts3[1:]):
    if b - a > 3.4 and b < endT:
        busy = [z for z in ZOOM if z[0] < b and z[0] + z[2] > a + 0.4]
        st = max([a + 0.4] + [z[0] + z[2] for z in busy]); dur = min(b - st - 0.2, 7.0)
        if dur > 2.2: ZOOM.append((st, 1.06 + 0.01 * (nd % 2), dur, "drift", ORG[nd % 4])); nd += 1
# v3: menu stretches (found by menu_detect.py + menu_runs.json) zoom in slowly on the part of the menu that is being used
MENU = json.load(open("menu_runs.json"))
for t0, t1, ox, oy in MENU:
    a, b = t0 + 0.3, t1 - 0.1
    if b - a < 2.5 or a > endT: continue
    ZOOM = [z for z in ZOOM if not (z[3] == "drift" and z[0] < b and z[0] + z[2] > a)]
    ZOOM.append((a, 1.2, b - a, "menu", f"{ox}% {oy}%"))
nm = len(MENU)
ZOOM.sort()
chap = [{"t": e["t"], "n": e["n"], "title": e["title"]} for e in E if e["type"] == "chapter"]
props = {"duration": round(TOTAL + HOLD_END, 3), "base": TOTAL, "events": E, "zooms": [dict({"t": round(a, 3), "s": s, "d": round(d, 3)}, **({"k": k, "o": o} if k in ("drift", "menu") else {})) for a, s, d, k, o in ZOOM], "sfx": SFX, "caps": caps, "chapters": chap}
json.dump(props, open("props_ep01.json", "w", encoding="utf-8"), ensure_ascii=False)
gaps = []
ts = sorted([e["t"] for e in E] + [e["t"] + it["t"] for e in E if e["type"] in ("steps", "lineup") for it in e["items"]] + [z[0] for z in ZOOM])
for a, b in zip(ts, ts[1:]):
    if b - a > 4.5: gaps.append(f"{int(a//60)}:{a%60:04.1f}+{b-a:.1f}s")
print(f"events {len(E)}  sfx {len(SFX)}  caps {len(caps)}  total {TOTAL:.1f}s  avg every {TOTAL/len(E):.1f}s")
print("drifts", nd, "gaps>4.5s:", " ".join(gaps))
print("\n".join(warn))
