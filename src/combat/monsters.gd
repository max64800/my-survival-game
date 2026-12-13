class_name Monsters
## Monster data for Mossy Hollows and the Fungal Jungle (combat doc 5.2, 5.3, 6, 7).
## Owner, Nov 19: only these five creatures are in the caves (no bosses, no raids, no other creatures).
## Nov 20: plus the three skeleton miners of the dungeons (Tunnel Rat, Lost Miner, the Foreman: dungeon_only).
## Each attack: tell = seconds of warning before it lands, reach in meters,
## parry: "any" (weapon or shield), "shield" (crushing: only a shield parry works).
## buildup = {poison/burn/chill: amount} fills the target's Ailments meter (combat doc 2.6).
## cloud = a spore cloud left when the attack lands: at "self", "target" or "between" them,
## radius m, time s, rate = poison buildup per second inside, dps = damage per second inside.

## F743: every attack warns you first (one rule for every creature and boss, tests/test_attack_warnings.gd).
const MIN_TELL := 0.5      ## s: an attack's first blow never warns less (the Iron King's floor too)
const FOLLOW_TELL := 0.34  ## s: a combo's later blows (research: warning + swing at least about a third of a second)
const HEAVY_HIT := 20.0    ## damage from which a blow counts as heavy...
const HEAVY_TELL := 0.75   ## ...and warns at least this long

const BOLT_SLAG := Color(1.0, 0.42, 0.12)  ## Emberdeep's hot slag glows deep orange (F982)
const BOLT_AMBER := Color(1.0, 0.66, 0.3)  ## the Vigil of Orrin Stonejaw's temple runes glow amber (the Barrow's are pale blue)

static var LIST := {
	# ---- The first three, designed with the owner (docs/design/monsters-first-three.md).
	# shell_hide: when its health drops to each of `at` (fractions) it hides in its shell for `seconds`, taking `cut`
	# less damage (owner, Nov 18: once at half health, once at 10%, 10 s each: you have to wait it out, no stun-lock).
	# swoops: a flyer that cruises high, dives to bite, then climbs away (retreat m, recover s).
	# roosts: starts asleep, hanging from a cave ceiling.
	# climbs (owner, Nov 20, docs/decisions/2026-11-20-creature-climbing.md): "all" = walls and ceilings, "walls" = walls
	# only (out of holes, up ledges); none = never. falls_dazed: knocked off the rock by a hit, it lands on its back,
	# dazed. (Beetles don't climb any more: owner F1331, Dec 11.) wall_runner: chasing, it runs up any wall in its way. ambush: over you on the ceiling it hisses, then drops.
	# soft_back: hits from behind do `back_mult` damage. straight_charge: a charge doesn't steer.
	"rock_snail": {name = "Rock Snail", ragdoll = {stay = ["soft_foot"], hop = 0.3, roll = "side", spin = 3.2, narrow = 0.5}, size = 1.0, hp = 110, armor = 0, stun = 50, slash = 0.75, blunt = 1.25, pierce = 1.0,
		fire = 0.0, frost = 0.0, poison = 0.0, walk = 0.6, run = 0.6, pack = [1, 2], xp = 14, leader = "Old Shellback", leader_chance = 0.15,  # (run = walk: it never runs, owner Nov 17)
		color = Color(0.48, 0.44, 0.38), shape = "rock_snail", neutral = true, climbs = "all", falls_dazed = true, turns_in_place = true, shell_hide = {at = [0.5, 0.1], seconds = 10.0, cut = 0.9},
		attacks = [{name = "Lunging Bite", tell = 0.9, damage = 14, type = "pierce", reach = 1.7, parry = "any"},
			# Spit (owner, Nov 17): short range (2-3 m), a shield stops it completely; he rears up, snaps, a gob flies.
			{name = "Spit", tell = 0.8, damage = 12, type = "blunt", reach = 3.0, min_reach = 1.6, parry = "any", spit = true, shield_stops = true, buildup = {poison = 100}}],
		drops = [["snail_meat", 1, 1.0], ["snail_meat", 1, 0.5], ["shell_piece", 2, 0.8]]},
	# Cave bats (owner, Nov 18): packs of 5-10; hit one and the whole pack wakes and swoops at you, flies back, swoops
	# again; easy (one heavy or two light sword hits each), they drop the wing leather that tans into leather armour.
	"cave_bat": {name = "Cave Bat", turns_in_place = true, turn_speed = 3.2, weaves = true, ragdoll = {hop = 0.4, spin = 6.0}, statue_hits = 1, size = 1.0, hp = 20, armor = 0, stun = 35, slash = 1.0, blunt = 1.0, pierce = 1.25,
		fire = 0.0, frost = 0.0, poison = 0.0, walk = 3.0, run = 6.5, pack = [5, 10], xp = 4, leader = "Bat Matriarch", leader_chance = 0.15,
		color = Color(0.3, 0.26, 0.28), shape = "cave_bat", plain_crest = true, flap_sound = "bat_flap", flies = true, swoops = true, roosts = true, sleeps = true,
		hit_and_run = true, retreat = 7.0, recover = 1.6,
		# F419 (owner, Nov 19): carry a light within 25 m of the roost and they wake; they keep attacking until you
		# leave their cave (they don't give up after 10 s like the others).
		# F428 (owner, Nov 20: "make the bats' aggro range smaller"): 25 m → 12 m.
		# F1173 (owner, Dec 6: "getting attacked constantly"): 12 m → 8 m.
		wake_light = 8.0, stays_in_cave = true,
		# F460 (owner, Nov 20): it circles you, then dives straight THROUGH you at twice its speed (leaving a trail) and
		# climbs away on the other side; no stopping. The tell is worked out from how far it has to fly (Monster._start_dive).
		attacks = [{name = "Dive Through", warn_sound = "bat_screech", tell = 0.6, damage = 6, type = "pierce", reach = 1.2, parry = "any", dive = true}],
		drops = [["wing_leather", 1, 1.0], ["wing_leather", 1, 0.3], ["bat_fang", 1, 0.75], ["bat_meat", 1, 0.8]]},  # (fang 0.4 -> 0.75: F964, owner Nov 28 "too hard to get")
	# The Soot Moth (F1305, owner Dec 8): a dwarf-sized moth of the last dungeons (Ember Deep first). It flutters round
	# you at a distance like a bat, then warns before it dives: its wings fold back, its glowing spots blaze
	# (dive_blaze: Monster.show_tell) and it gives its own rising flutter. Its touch sets you on fire at once (burn
	# 100 = Ailments.FULL: the burn meter fills in one hit). Killed, it bursts into a cloud of ash and embers
	# (ash_burst: Monster.die_visual); no stone body, its loot falls loose. Pack members take turns to dive (DIVE_GAP).
	"soot_moth": {name = "Soot Moth", dungeon_only = true, no_variant = true, turns_in_place = true, turn_speed = 3.0, weaves = true,
		ragdoll = false, loose_loot = true, ash_burst = true, size = 1.0, hp = 26, armor = 0, stun = 35, slash = 1.0, blunt = 1.0, pierce = 1.25,
		fire = -0.5, frost = 0.5, poison = 0.0, walk = 2.6, run = 5.5, pack = [2, 3], xp = 9,
		color = Color(0.3, 0.27, 0.26), shape = "soot_moth", plain_crest = true, flap_sound = "moth_flap", flies = true, swoops = true,
		hit_and_run = true, retreat = 7.0, recover = 1.8, dive_blaze = true,
		attacks = [{name = "Ember Dive", warn_sound = "moth_warn", tell = 0.9, damage = 5, type = "fire", reach = 1.2, parry = "any", dive = true,
			# F1317 (owner, Dec 10: "every one of those attacks should apply poison, fire"): a dive also poisons (2 dives = full).
			buildup = {burn = 100.0, poison = 50.0}}],
		drops = [["coal", 1, 0.6]]},
	# statue_hits: pickaxe hits to break its stone statue (default 2; owner, Nov 21, F586: bats 1, every other creature 2,
	# bosses 5).
	# ragdoll: on death it goes limp and falls apart into physics pieces (Ragdoll; the beetle first, owner Nov 18).
	"rock_beetle": {name = "Rock Beetle", turns_in_place = true, turn_speed = 2.6, ragdoll = true, size = 0.9, hp = 100, armor = 0, stun = 45, slash = 0.75, blunt = 1.25, pierce = 1.0,
		fire = 0.0, frost = 0.0, poison = 0.0, walk = 1.8, run = 4.5, pack = [1, 2], xp = 15, leader = "Rock Beetle Brute", leader_chance = 0.2,
		color = Color(0.42, 0.39, 0.35), shape = "rock_beetle", soft_back = 2.0, straight_charge = true, charge_stars = 5.0, recover = 1.8, plain_crest = true,
		attacks = [{name = "Mandible Snap", warn_sound = "beetle_hiss", tell = 0.7, damage = 10, type = "pierce", reach = 1.7, parry = "any"},
			{name = "Charge", warn_sound = "beetle_rumble", tell = 1.1, damage = 18, type = "blunt", reach = 9.0, parry = "none", lunge = true}],
		drops = [["bug_meat", 2, 1.0], ["glow_gland", 1, 0.6]]},
	"great_rock_beetle": {name = "Great Rock Beetle", elite = true, turns_in_place = true, turn_speed = 1.8, ragdoll = true, statue_hits = 2, size = 1.5, hp = 240, armor = 40, stun = 144, slash = 0.75, blunt = 1.25, pierce = 1.0,
		fire = 0.0, frost = 0.0, poison = 0.25, walk = 2.0, run = 5.0, pack = [1, 1], xp = 45, leader = "Great Rock Beetle Matron", leader_chance = 0.1,
		color = Color(0.33, 0.31, 0.29), shape = "rock_beetle", soft_back = 2.0, straight_charge = true, charge_stars = 5.0, recover = 2.0, plain_crest = true,
		attacks = [{name = "Horn Gore", warn_sound = "beetle_hiss", tell = 0.9, damage = 22, type = "pierce", reach = 2.4, parry = "any"},
			{name = "Charge", warn_sound = "beetle_rumble", tell = 1.3, damage = 30, type = "blunt", reach = 12.0, parry = "none", knockdown = true, lunge = true}],
		drops = [["bug_meat", 4, 1.0], ["glow_gland", 2, 0.9], ["beetle_meat", 2, 1.0], ["chitin_plate", 1, 0.6], ["chitin_plate", 1, 0.3]]},
	# Cave Spider (owner, Nov 19): a Zone 1 pest, Claude 1's model (cave_spider_v0..3.glb), in as it is for the owner to
	# test. Small groups; it scuttles in, bites, and pounces from a few metres (pounce = a leap during the lunge),
	# then skitters back (hit_and_run). Planned later: webs. One heavy hit or two light ones kill it.
	"cave_spider": {name = "Cave Spider", turns_in_place = true, turn_speed = 4.0, ragdoll = {hop = 0.5, spin = 2.0}, statue_hits = 2, size = 1.0, hp = 30, armor = 0, stun = 13, slash = 1.0, blunt = 1.0, pierce = 1.0,
		fire = 0.0, frost = 0.0, poison = 0.0, walk = 2.2, run = 5.5, pack = [3, 5], xp = 6, leader = "Spider Broodmother", leader_chance = 0.15,
		color = Color(0.25, 0.22, 0.2), shape = "cave_spider", plain_crest = true, climbs = "all", wall_runner = true, ambush = true, hit_and_run = true, retreat = 4.0, recover = 1.2,
		attacks = [{name = "Bite", warn_sound = "warn_spider", tell = 0.5, damage = 7, type = "pierce", reach = 1.5, parry = "any", buildup = {poison = 34}},
			{name = "Pounce", warn_sound = "warn_spider", tell = 0.8, damage = 11, type = "pierce", reach = 5.0, parry = "any", lunge = true, pounce = true, buildup = {poison = 34}}],
		drops = [["bug_meat", 1, 1.0], ["bug_meat", 1, 0.4], ["spider_silk", 1, 0.7], ["spider_silk", 1, 0.35], ["venom_sac", 1, 0.3]]},
	# ---- The skeleton miners of Lampwick Drift and Old Pell's Diggings (dungeons 2 and 3; owner OK'd the models Nov 20).
	# They move by a skeleton (CreatureRig), not by named parts. rises: they lie scattered on the floor and get up when
	# someone comes within rise_near m in their room, is seen, or hits them (F462). anim: the move each attack plays (its
	# blow lands when the attack does). height: their body's height (the models are already their real size: size 1).
	# dungeon_only: they only live in dungeons (placed by the plan's "creatures" list, never in cave packs).
	# no_variant: no fiery/icy crystal ones (crystals can't follow the bones; the Lost Miner is icy already).
	# No drops yet (only the statue's stone): asked the owner what the dead miners' bones should give.
	# F467: the Tunnel Rat is a small fast pest in groups, easy to kill, soft hits.
	"tunnel_rat": {name = "Bone Rot", dungeon_only = true, rises = true, rise_near = 11.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 2,
		size = 1.0, height = 1.0, hp = 60, armor = 0, stun = 12, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 0.0, frost = 0.0, poison = 1.0, walk = 2.0, run = 5.0, pack = [3, 5], xp = 5,
		color = Color(0.62, 0.56, 0.45), shape = "tunnel_rat", recover = 0.8,
		# F606: only the overhand chop (readable wind-up); the stab had no warn_sound and was too fast.
		# F1087 (owner, Dec 2): its rusty shovel poisons you. F1219 (owner, Dec 8: "way too easy all across the game"):
		# every hit that lands is 1 poison stack (was 3 hits = 1).
		attacks = [{name = "Shovel Chop", anim = "1H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.55, damage = 6, type = "slash", reach = 1.5, parry = "any", buildup = {poison = 100}}],
		drops = []},
	# F466/F467: the Lost Miner is slow and tough, and its pick is ice cold (chill buildup: 3 hits freeze you).
	"lost_miner": {name = "Hollow Miner", dungeon_only = true, rises = true, rise_near = 11.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 2,
		size = 1.0, height = 1.45, hp = 110, armor = 0, stun = 50, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = -0.25, frost = 0.75, poison = 1.0, walk = 1.0, run = 2.6, pack = [1, 3], xp = 14,
		no_push = true,  # F609: stops at 1.5 m in chase so it can't body-push the player
		color = Color(0.7, 0.82, 0.78), shape = "lost_miner", recover = 1.2,
		# F593: picks shortened so running away gets you out. F605: only the Leaping Chop now (owner Nov 22:
		# "should only do lunge"); Frost Pick and Pick Jab removed. At ≤2 m the miner circles and waits for space.
		# Its leap rushes at 2.6 m/s (was 3.4): the dwarf walks 3 m/s now (was 4), and walking off must still get you out.
		attacks = [{name = "Leaping Chop", anim = "1H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 14, type = "pierce", reach = 3.0, parry = "any", lunge = true, small_lunge = true, lunge_speed = 2.6, rest = 4.0, quiet_after = 3.5, buildup = {chill = 34}}],
		drops = []},
	# The ghosts of the medium dungeons #5-#8 (Claude, Nov 22, 2026; owner: the dwarf's skeleton and his mace moves,
	# "three different attacks, and the boss can do all four"). A ghost is a dwarf wearing a ghost body (Ghost, GhostRig):
	# it floats, swings a ghostly mace with one of the dwarf's own mace moves (anim = DwarfRig's "mace_1".."mace_4", slowed
	# down so you see it coming), and after every quarter of its health it fades into mist and comes back a few metres
	# away, rushing at you (ghost = true: MonsterManager.ghost_fade). Weapons pass half through it (low slash/pierce).
	"ghost_a": {name = "Drifting Shade", dungeon_only = true, sleeps = true, no_variant = true, ragdoll = false, ghost = true, rise_near = 7.0,
		size = 1.0, height = 1.5, hp = 150, armor = 0, stun = 60, slash = 0.8, blunt = 0.9, pierce = 0.6,
		fire = 1.25, frost = 0.25, poison = 0.0, walk = 1.2, run = 3.0, pack = [1, 2], xp = 18,
		color = Color(0.5, 0.95, 0.8), shape = "ghost", recover = 1.2,
		attacks = [{name = "Shade Swing", anim = "mace_1", warn_sound = "warn_ghost", tell = 0.85, damage = 16, type = "blunt", reach = 2.2, parry = "any", rest = 2.5}],
		drops = []},
	"ghost_b": {name = "Wrathful Shade", dungeon_only = true, sleeps = true, no_variant = true, ragdoll = false, ghost = true, rise_near = 7.0,
		size = 1.0, height = 1.6, hp = 140, armor = 0, stun = 55, slash = 0.8, blunt = 0.9, pierce = 0.6,
		fire = 1.25, frost = 0.25, poison = 0.0, walk = 1.4, run = 3.4, pack = [1, 2], xp = 20,
		color = Color(0.55, 0.75, 1.0), shape = "ghost", recover = 1.4,
		# the angry one: it rocks back, mace high, and swoops in with a slanting blow (a short lunge; owner, Nov 22: mace move 2 alone was "just spinning")
		# F1349 (owner Dec 11: "ghosts hit me from quite far"): the ghosts' lunges (Swooping Blow, Grave Smash) had no
		# measured reach, so they landed 2.2-2.4 m out while the mace clearly missed; lunge_reach keeps them up close.
		attacks = [{name = "Swooping Blow", anim = "SliceDiag", warn_sound = "warn_ghost_sting", tell = 0.85, damage = 18, type = "blunt", reach = 3.0, parry = "any", lunge = true, small_lunge = true, lunge_speed = 3.6, lunge_reach = 0.7, rest = 3.5}],
		drops = []},
	"ghost_c": {name = "Bearded Shade", dungeon_only = true, sleeps = true, no_variant = true, ragdoll = false, ghost = true, rise_near = 7.0,
		size = 1.05, height = 1.55, hp = 170, armor = 0, stun = 70, slash = 0.8, blunt = 0.9, pierce = 0.6,
		fire = 1.25, frost = 0.25, poison = 0.0, walk = 1.1, run = 2.8, pack = [1, 1], xp = 22,
		color = Color(0.6, 0.95, 0.7), shape = "ghost", recover = 1.6,
		attacks = [{name = "Old Grudge", anim = "Chop", warn_sound = "beetle_rumble", tell = 1.05, damage = 20, type = "blunt", reach = 2.3, parry = "any", rest = 3.0}],
		drops = []},
	# The ghosts' lord: the bearded shade, bigger and paler, with all four mace moves in one combo (the last one knocks you
	# down), and the big smash alone from further away.
	"ghost_lord": {name = "The Grey Warden", dungeon_only = true, sleeps = true, no_variant = true, ragdoll = false, ghost = true, rise_near = 7.0, boss = true,
		size = 1.35, height = 2.0, hp = 520, armor = 30, stun = 320, slash = 0.8, blunt = 0.9, pierce = 0.6,
		fire = 1.25, frost = 0.25, poison = 0.0, walk = 1.3, run = 3.2, pack = [1, 1], xp = 90,
		color = Color(0.78, 0.9, 1.0), shape = "ghost", recover = 1.8,
		attacks = [{name = "Warden's Combo", anim = "mace_1", warn_sound = "beetle_rumble", tell = 0.9, damage = 16, type = "blunt", reach = 2.6, parry = "any", rest = 6.0,
				follow = {anim = "mace_2", tell = 0.6, damage = 16, warn_sound = null, follow = {anim = "mace_3", tell = 0.6, damage = 18,
					follow = {anim = "mace_4", tell = 0.75, damage = 26, knockdown = true}}}},
			{name = "Grave Smash", anim = "mace_4", warn_sound = "beetle_rumble", tell = 1.0, damage = 24, type = "blunt", reach = 3.4, parry = "any", lunge = true, small_lunge = true, lunge_speed = 3.8, lunge_reach = 1.0, rest = 5.0}],
		drops = []},
	# Tomb of Hald Ironbrow (owner, Nov 24, F843). The mini boss: Hald's oath-brother, a big Bearded Shade who still
	# guards the Honour Chapel. He blocks every hit from the front (front_shield, like the Prop Warden): walk round him.
	# He holds the Bronze Key (DungeonKeys.KEYS.key_bronze) that opens the Bronze door behind Hald's tomb.
	"shield_brother": {name = "The Shield-Brother", dungeon_only = true, mini_boss = true, sleeps = true, no_variant = true, ragdoll = false, ghost = true, rise_near = 7.0,
		# F850 (owner, Nov 25: "he never turns his back"): he turns slowly (turns_in_place: step round him), his shield
		# drops for a moment after each swing (GhostRig.shield_open: hit him then), and he charges behind his shield
		# when you keep away (a dodge-able run; he stands dazed after it, his back open).
		front_shield = true, no_push = true, key = "key_bronze", turns_in_place = true, turn_speed = 1.7,
		size = 1.25, height = 1.9, hp = 280, armor = 20, stun = 200, slash = 0.8, blunt = 0.9, pierce = 0.6,
		fire = 1.25, frost = 0.25, poison = 0.0, walk = 1.1, run = 2.9, pack = [1, 1], xp = 50,
		color = Color(0.62, 0.92, 0.75), shape = "ghost", recover = 1.7,
		attacks = [{name = "Shield Charge", anim = "charge", warn_sound = "beetle_rumble", tell = 1.1, damage = 18, type = "blunt", reach = 8.0, min_reach = 3.5, rest = 8.0, parry = "shield", knockdown = true, lunge = true, straight = true, lunge_reach = 0.7},
			{name = "Oath Chop", anim = "Chop", warn_sound = "beetle_rumble", tell = 1.0, damage = 20, type = "blunt", reach = 2.4, parry = "any", rest = 3.5},
			{name = "Grave Smash", anim = "mace_4", warn_sound = "beetle_rumble", tell = 1.1, damage = 22, type = "blunt", reach = 3.2, parry = "any", lunge = true, small_lunge = true, lunge_speed = 3.4, lunge_reach = 1.0, rest = 7.0}],
		drops = []},
	# Hald's two tomb guards (F849, owner: "2 easy ghost minions fight with him"): small and weak, one slow swing.
	"hald_shade": {name = "Tomb Shade", dungeon_only = true, sleeps = true, no_variant = true, ragdoll = false, ghost = true, rise_near = 9.0,
		size = 0.9, height = 1.4, hp = 70, armor = 0, stun = 40, slash = 0.8, blunt = 0.9, pierce = 0.6,
		fire = 1.25, frost = 0.25, poison = 0.0, walk = 1.1, run = 2.6, pack = [1, 1], xp = 8,
		color = Color(0.55, 0.85, 0.95), shape = "ghost", recover = 1.6,
		attacks = [{name = "Shade Swing", anim = "mace_1", warn_sound = "warn_ghost", tell = 1.0, damage = 9, type = "blunt", reach = 2.1, parry = "any", rest = 3.5}],
		drops = []},
	# The end boss: Hald Ironbrow himself (owner: "final boss is a ghost, obviously"): the ghosts' lord body and moves
	# (all four mace moves in one combo, mist every quarter of his health), rising from his tomb. F849 (owner, Nov 25:
	# "too easy"): he runs you down (faster than you walk), swings more often, and two Tomb Shades rise with him.
	"hald_ironbrow": {name = "Hald Ironbrow", dungeon_only = true, sleeps = true, no_variant = true, ragdoll = false, ghost = true, rise_near = 7.0, boss = true,
		no_push = true, size = 1.4, height = 2.1, hp = 560, armor = 30, stun = 320, slash = 0.8, blunt = 0.9, pierce = 0.6,
		fire = 1.25, frost = 0.25, poison = 0.0, walk = 1.6, run = 4.3, pack = [1, 1], xp = 100,
		color = Color(0.8, 0.88, 1.0), shape = "ghost", recover = 1.8,
		attacks = [{name = "Ironbrow's Combo", anim = "mace_1", warn_sound = "beetle_rumble", tell = 0.9, damage = 16, type = "blunt", reach = 2.6, parry = "any", rest = 4.0, chain = true,
				follow = {anim = "mace_2", tell = 0.6, damage = 16, warn_sound = null, follow = {anim = "mace_3", tell = 0.6, damage = 18,
					follow = {anim = "mace_4", tell = 0.75, damage = 26, knockdown = true}}}},
			{name = "Grave Smash", anim = "mace_4", warn_sound = "beetle_rumble", tell = 1.0, damage = 24, type = "blunt", reach = 3.4, parry = "any", lunge = true, small_lunge = true, lunge_speed = 4.6, lunge_reach = 1.0, rest = 3.5}],
		drops = []},
	# The Quiet Barrows (F906, owner Nov 25: "ghosts and spiders, the boss a rune ghost"). The Barrow Warden: a big
	# Bearded Shade who leads the Keepers' Barrow (not a boss: two keepers rise with him).
	"barrow_warden": {name = "The Barrow Warden", dungeon_only = true, sleeps = true, no_variant = true, ragdoll = false, ghost = true, rise_near = 8.0,
		size = 1.1, height = 1.75, hp = 240, armor = 15, stun = 160, slash = 0.8, blunt = 0.9, pierce = 0.6,
		fire = 1.25, frost = 0.25, poison = 0.0, walk = 1.2, run = 3.2, pack = [1, 1], xp = 40,
		color = Color(0.62, 0.9, 0.8), shape = "ghost", recover = 1.7,
		attacks = [{name = "Warden's Chop", anim = "Chop", warn_sound = "beetle_rumble", tell = 1.0, damage = 18, type = "blunt", reach = 2.4, parry = "any", rest = 3.5},
			{name = "Grave Smash", anim = "mace_4", warn_sound = "beetle_rumble", tell = 1.1, damage = 20, type = "blunt", reach = 3.2, parry = "any", lunge = true, small_lunge = true, lunge_speed = 3.4, lunge_reach = 1.0, rest = 6.0}],
		drops = []},
	# The end boss: the Barrow Keeper, a rune ghost (owner). He holds the Barrow Key (DungeonKeys.KEYS.key_barrow) to
	# the King's Grave. Up close he fights with the ghost boss's mace moves. Step 2 (Nov 30): from 4.5 to 14 m away he
	# throws glowing rune bolts (RuneBolt): a rune lights in his hand, he throws, and it really flies. Step aside or
	# roll and it misses; a pillar or wall stops it; a shield stops it completely; a perfect parry bats it away. So
	# standing far off is the worst place: close in and he has to use his mace.
	"barrow_keeper": {name = "The Barrow Keeper", bar_lower = 0.8, dungeon_only = true, sleeps = true, no_variant = true, ragdoll = false, ghost = true, rise_near = 7.0, boss = true,
		no_push = true, key = "key_barrow", size = 1.45, height = 2.15, hp = 600, armor = 30, stun = 340, slash = 0.8, blunt = 0.9, pierce = 0.6,
		fire = 1.25, frost = 0.25, poison = 0.0, walk = 1.6, run = 4.3, pack = [1, 1], xp = 110,
		color = Color(0.7, 0.85, 1.0), shape = "ghost", recover = 1.8,
		attacks = [{name = "Keeper's Combo", anim = "mace_1", warn_sound = "beetle_rumble", tell = 0.9, damage = 16, type = "blunt", reach = 2.6, parry = "any", rest = 4.0, chain = true, step_in = 2.6,
				follow = {anim = "mace_2", tell = 0.6, damage = 16, warn_sound = null, follow = {anim = "mace_3", tell = 0.6, damage = 18,
					follow = {anim = "mace_4", tell = 0.75, damage = 26, knockdown = true}}}},
			{name = "Grave Smash", anim = "mace_4", warn_sound = "beetle_rumble", tell = 1.0, damage = 24, type = "blunt", reach = 3.4, parry = "any", lunge = true, small_lunge = true, lunge_speed = 4.6, lunge_reach = 1.0, rest = 3.5},
			{name = "Rune Bolt", anim = "throw", tell = 0.85, damage = 14, type = "blunt", reach = 14.0, min_reach = 4.5, parry = "any", shield_stops = true, rest = 2.4,
				bolt = 10.0, homing = 50.0, buildup = {chill = 35}}],  # (homing: it bends after you a little, F1018)  # (bolt = its speed in m/s: about 1 s to fly 10 m, time to step aside)
		drops = []},
	# The end boss with his Lost Miners (F467): only the spinning whirl (only a shield parries it, the last turn
	# knocks you down: step back out of it). F645 (owner, Nov 22): the Great Chop removed — it was readable and
	# parryable, breaking the "spin only" feel. Owner, Nov 20: 30% less health (420 -> 294); chat 16 (F532, the
	# owner's OK on the balance plan): 450 and armor 50, and his swings break the stone of fallen miners (like a beetle's charge).
	"foreman": {name = "The Pit Boss", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 5, boss = true,
		smashes_statues = true, no_push = true, size = 1.0, height = 1.9, hp = 450, armor = 50, stun = 360, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 0.0, frost = 0.5, poison = 1.0, walk = 1.4, run = 3.6, pack = [1, 1], xp = 80,
		color = Color(0.55, 0.5, 0.44), shape = "foreman", recover = 1.6,
		# Owner, Nov 21 ("when he spins he should move towards the player: you have to dodge that"): the whirl now
		# goes on for 4 more turns (about 4 s in all), sliding after you at 2.6 m/s (you walk 3, run 5.2): every
		# turn hits (12), the last one hardest (20) and it knocks you down. Each follow turn gives 0.9 s to dodge.
		# Nov 22: tells raised from 0.5 to 0.9 s — was near-untelegraphed; now the glint shows 0.5 s before each blow.
		# F1342 (owner, Dec 11: "I can still parry his first spin"): nothing parries the whirl now, not even a shield
		# (it was "shield"); holding guard only blocks it. Roll out of it, like the Prop Warden's Plank Sweep (F1202).
		attacks = [{name = "Pick Whirl", anim = "2H_Melee_Attack_Spin", warn_sound = "beetle_rumble", tell = 0.97, damage = 12, type = "blunt", reach = 1.8, rest = 9.0, parry = "none", knockdown = false, knock = 2.0,
			follow = {tell = 0.9, damage = 12, whirl_speed = 1.5, warn_sound = null, knock = 2.5, follow = {tell = 0.9, damage = 12, knock = 2.5,
				follow = {tell = 0.9, damage = 12, knock = 2.5, follow = {tell = 0.9, damage = 20, knockdown = true, knock = 3.5}}}}},
			# F679 (owner, Nov 22): other attacks besides spin; a heavy overhead chop for close-range pressure.
			{name = "Pick Crack", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 18, type = "blunt", reach = 2.2, parry = "any", knock = 2.5, rest = 5.0}],
		drops = []},
	# Mossprop Workings' boss (owner, Nov 21): a mossy skeleton miner with a felling axe and a plank shield on his left
	# arm (his own model, F468): hits from the front do a fifth (MonsterManager._shield_blocks) unless heavy or he is stunned.
	# F548 (owner, Nov 21: "a different boss, not the Pit Boss's moves"): he holds the shield up in front while he walks
	# at you (ShieldArm), swings the axe one-handed, and from 3.5-8 m he charges behind the shield in a straight line
	# (knocks you down; step aside and he runs past, then stands catching his breath: hit his back).
	# F547: 300 health (was 420: "way too much"), and the Plank Sweep comes at random against the chop (same reach).
	# Rally Slam (owner's picks, Nov 21): about every 25 s, if a fallen Lost Miner lies in stone in his room, he raises
	# his plank and slams it down (2 s: a deep rumble, the statues glow and shake), then up to 2 of them get up (never
	# more than 3 miners up at once). Hit him during the slam (his shield is up over his head) and it is called off;
	# a statue you mined away can't be raised. He doesn't smash his own miners' stone (the Pit Boss does; owner kept it, Nov 21).
	"prop_warden": {name = "The Prop Warden", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 5, boss = true,
		front_shield = true, no_push = true, size = 1.0, height = 1.9, hp = 300,  # (no_push, F728: like the Pit Boss, F675)
		shield_always = true,  # F1357 (owner, Dec 11: "his shield should always be in front of him, also when he attacks")
		armor = 50, stun = 240, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 1.25, frost = 0.5, poison = 1.0, walk = 1.3, run = 3.3, pack = [1, 1], xp = 80,
		color = Color(0.5, 0.52, 0.4), shape = "foreman", recover = 1.6,
		attacks = [{name = "Axe Chop", anim = "1H_Melee_Attack_Chop", warn_sound = "beetle_rumble", tell = 0.9, damage = 22, type = "slash", reach = 2.3, rest = 5.0, parry = "any", knock = 2.5},
			{name = "Plank Sweep", anim = "2H_Melee_Attack_Spin", warn_sound = "beetle_rumble", tell = 0.97, damage = 16, type = "blunt", reach = 2.3, rest = 8.0, parry = "none", knockdown = true, knock = 3.5},  # (F1202: nothing parries the spin; a shield blocks it)
			{name = "Shield Charge", anim = "Running_B", warn_sound = "beetle_rumble", tell = 1.2, damage = 20, type = "blunt", reach = 8.0, min_reach = 3.5, rest = 9.0, parry = "shield", knockdown = true, lunge = true, straight = true, lunge_reach = 0.7},  # (F1203: a hit only when he really runs into you, 1.5 m; was 3 m, F671)
			{name = "Rally Slam", anim = "2H_Melee_Attack_Chop", warn_sound = "beetle_rumble", tell = 2.0, damage = 0, type = "blunt", reach = 14.0, rest = 25.0, parry = "any", raise_miners = 2, land_sound = "thud"}],
		drops = []},
	# The Brassgate Vault's boss (owner, Nov 28, F975: "a big armoured lost miner" with a big shield): the Prop Warden's
	# moves, a quarter bigger and tougher, in his own brass look (kaykit_miners.py: brass helm, red coat, a tall
	# brass-faced oak shield). His shield blocks from the front (front_shield) but he lowers it after every swing and
	# after his charge (shield_drops: CreatureRig.lower_shield): hit him then, or from the side. No Rally Slam (the
	# Vault's no_raising). He holds the Vault Key (DungeonKeys.KEYS.key_vault) to the Strongroom.
	"vault_captain": {name = "The Vault Captain", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 5, boss = true,
		# F1387 (owner, Dec 13: the shield "hangs beside him"): shield_front = held flat in front of his chest, up through
		# his charge and every swing (shield_always); it only drops in his rest after a swing. F1384 (owner, Dec 13: "I
		# defeated him with no problems"): +30% health (420 -> 546) and +30% damage on every move.
		front_shield = true, shield_front = true, shield_always = true, shield_drops = true, no_push = true, spin_flat = true, key = "key_vault", size = 1.25, height = 2.35, hp = 546,
		armor = 60, stun = 300, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 1.0, frost = 0.5, poison = 1.0, walk = 1.3, run = 3.3, pack = [1, 1], xp = 100,
		color = Color(0.72, 0.58, 0.3), shape = "foreman", recover = 1.6,
		attacks = [{name = "Axe Chop", anim = "1H_Melee_Attack_Chop", warn_sound = "beetle_rumble", tell = 0.9, damage = 31, type = "slash", reach = 2.6, rest = 5.0, parry = "any", knock = 2.5},
			{name = "Shield Sweep", anim = "2H_Melee_Attack_Spin", warn_sound = "beetle_rumble", tell = 0.97, damage = 23, type = "blunt", reach = 2.6, rest = 8.0, parry = "shield", knockdown = true, knock = 3.5},
			{name = "Shield Charge", anim = "Running_B", warn_sound = "beetle_rumble", tell = 1.2, damage = 29, type = "blunt", reach = 8.0, min_reach = 3.5, rest = 9.0, parry = "shield", knockdown = true, lunge = true, straight = true, lunge_reach = 0.7}],  # (no Rally Slam: the Vault's map says no_raising)
		drops = []},
	# The Captain's bodyguard leader (Claude, F975): a big Hollow Miner in the Pit Boss's body, not a boss (the exit
	# lever only waits for the Captain). His pick chop is slow and heavy; the miners with him are ordinary ones.
	# F1214 (owner, Dec 8: "that big skeleton does not fit through the room. And he got aggressive when I entered the
	# other room"): keeps_room = he wakes only for you in his own room and never follows you out of it.
	"vault_guard": {name = "Vault Guard", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, keeps_room = true,
		no_push = true, size = 1.1, height = 1.9, hp = 220, armor = 30, stun = 120, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 0.0, frost = 0.5, poison = 1.0, walk = 1.2, run = 3.0, pack = [1, 1], xp = 35,
		color = Color(0.66, 0.6, 0.48), shape = "foreman", recover = 1.4,
		attacks = [{name = "Pick Crack", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 16, type = "blunt", reach = 2.2, parry = "any", knock = 2.5, rest = 4.0}],
		drops = []},
	# The King's Guards (owner, Nov 30, F985): old dwarf guards in their copper plate, standing still as armour on display
	# in the forges' big halls (dungeons 10 + 11) until you come close: then they creak, shake off the dust and fight
	# with their own moves (KingsGuard.MOVES, looks: KingsGuardRig). A strong skeleton, a bit tougher (you can take on
	# a few at once). F1057 (owner, Dec 2: "quite easy"): about 1.8x health, more armour, a 200 stun meter, hits 30% harder.
	# F1052 (owner, Dec 2): beaten, he falls and turns to stone like a skeleton; the copper scrap comes out when you mine him.
	# anim "kg_light_<n>" = his combo's hit n, "kg_heavy" = his heavy (KingsGuardRig.attack).
	# F1243/F1236 (owner, Dec 8: "they stand still when they attack, you keep them away by stepping back"; "the sword
	# guard's reach is too short"): every King's Guard swing steps in after you (step_in m/s, like the Barrow Keeper).
	"kings_guard_1": {name = "King's Guard (shield)", guard = 1, hp = 260, front_shield = true, shield_drops = true, dungeon_only = true, rises = true, sleeps = true, rise_near = 5.0, statue = true, no_variant = true, ragdoll = false, no_push = true,
		size = 1.0, height = 1.45, armor = 25, stun = 200, slash = 0.9, blunt = 1.25, pierce = 0.75,
		fire = 0.75, frost = 0.5, poison = 0.0, walk = 1.2, run = 2.8, pack = [1, 1], xp = 40,
		color = Color(0.72, 0.45, 0.28), shape = "kings_guard", recover = 1.3,
		drops = [["copper_scrap", 2, 1.0], ["copper_scrap", 1, 0.5]],
		attacks = [{name = "Guard's Mace", step_in = 2.6, anim = "kg_light_0", warn_sound = "warn_bones", tell = 1.0, damage = 13, type = "blunt", reach = 2.2, parry = "any", rest = 4.2,
				follow = {anim = "kg_light_1", tell = 0.8, damage = 16, warn_sound = null}},
			{name = "Guard's Smash", step_in = 2.6, anim = "kg_heavy", warn_sound = "warn_bones", tell = 1.0, damage = 21, type = "blunt", reach = 2.3, parry = "any", knock = 2.5, rest = 6.0}]},
	"kings_guard_2": {name = "King's Guard (sword)", guard = 2, hp = 250, dungeon_only = true, rises = true, sleeps = true, rise_near = 5.0, statue = true, no_variant = true, ragdoll = false, no_push = true,
		size = 1.0, height = 1.45, armor = 25, stun = 200, slash = 0.9, blunt = 1.25, pierce = 0.75,
		fire = 0.75, frost = 0.5, poison = 0.0, walk = 1.2, run = 2.8, pack = [1, 1], xp = 40,
		color = Color(0.72, 0.45, 0.28), shape = "kings_guard", recover = 1.3,
		drops = [["copper_scrap", 2, 1.0], ["copper_scrap", 1, 0.5]],
		attacks = [{name = "Guard's Sword", step_in = 2.6, anim = "kg_light_0", warn_sound = "warn_bones", tell = 1.0, damage = 10, type = "slash", reach = 2.2, parry = "any", rest = 4.2,
				follow = {anim = "kg_light_1", tell = 0.8, damage = 10, warn_sound = null, follow = {anim = "kg_light_2", tell = 0.85, damage = 16}}},
			{name = "Guard's Cleave", step_in = 2.6, anim = "kg_heavy", warn_sound = "warn_bones", tell = 1.0, damage = 21, type = "slash", reach = 2.3, parry = "any", rest = 6.0}]},
	"kings_guard_3": {name = "King's Guard (great axe)", guard = 3, hp = 290, dungeon_only = true, rises = true, sleeps = true, rise_near = 5.0, statue = true, no_variant = true, ragdoll = false, no_push = true,
		size = 1.0, height = 1.45, armor = 25, stun = 200, slash = 0.9, blunt = 1.25, pierce = 0.75,
		fire = 0.75, frost = 0.5, poison = 0.0, walk = 1.2, run = 2.8, pack = [1, 1], xp = 40,
		color = Color(0.72, 0.45, 0.28), shape = "kings_guard", recover = 1.3,
		drops = [["copper_scrap", 2, 1.0], ["copper_scrap", 1, 0.5]],
		attacks = [{name = "Guard's Chop", step_in = 2.2, anim = "kg_light_0", warn_sound = "warn_bones", tell = 1.0, damage = 23, type = "slash", reach = 2.5, parry = "any", knock = 2.5, rest = 3.5},
			{name = "Guard's Spin", step_in = 2.2, anim = "kg_heavy", warn_sound = "warn_bones", tell = 1.1, damage = 21, type = "slash", reach = 2.6, parry = "any", rest = 6.0}]},
	"kings_guard_4": {name = "King's Guard (spear)", guard = 4, hp = 260, dungeon_only = true, rises = true, sleeps = true, rise_near = 5.0, statue = true, no_variant = true, ragdoll = false, no_push = true,
		size = 1.0, height = 1.45, armor = 25, stun = 200, slash = 0.9, blunt = 1.25, pierce = 0.75,
		fire = 0.75, frost = 0.5, poison = 0.0, walk = 1.2, run = 2.8, pack = [1, 1], xp = 40,
		color = Color(0.72, 0.45, 0.28), shape = "kings_guard", recover = 1.3,
		drops = [["copper_scrap", 2, 1.0], ["copper_scrap", 1, 0.5]],
		attacks = [{name = "Guard's Thrusts", step_in = 2.6, anim = "kg_light_0", warn_sound = "warn_bones", tell = 1.0, damage = 13, type = "pierce", reach = 2.8, parry = "any", rest = 4.2,
				follow = {anim = "kg_light_1", tell = 0.8, damage = 13, warn_sound = null}},
			{name = "Guard's Sweep", step_in = 2.6, anim = "kg_light_2", warn_sound = "warn_bones", tell = 1.1, damage = 16, type = "blunt", reach = 2.4, parry = "any", rest = 5.0}]},
	# Cinderhold Foundry (owner, Nov 30, F988). The two King's Captains: step 1 stand-ins = big King's Guards (1.3x) with
	# the guards' normal moves (their own look and one special move each are build step 4). The Crucible Captain (shield +
	# mace) holds the Foundry Key, the Watch Captain (great axe) the Crown Key: both open the Throne Door. Not bosses.
	"kings_captain_1": {name = "The Crucible Captain", guard = 1, mini_boss = true, statue_hits = 3, shoves = true, look = 5, key = "key_foundry", hp = 360, front_shield = true, dungeon_only = true, rises = true, sleeps = true, rise_near = 10.0, statue = true, no_variant = true, ragdoll = false, no_push = true,
		size = 1.3, height = 1.9, armor = 35, stun = 200, slash = 0.9, blunt = 1.25, pierce = 0.75,
		fire = 0.5, frost = 0.5, poison = 0.0, walk = 1.2, run = 3.0, pack = [1, 1], xp = 70,
		color = Color(0.72, 0.45, 0.28), shape = "kings_guard", recover = 1.4,
		drops = [["gold_coin", 6, 1.0]],
		attacks = [{name = "Captain's Mace", anim = "kg_light_0", warn_sound = "warn_bones", tell = 0.8, damage = 14, type = "blunt", reach = 2.6, parry = "any", rest = 3.0,
				follow = {anim = "kg_light_1", tell = 0.6, damage = 16, warn_sound = null}},
			{name = "Captain's Smash", anim = "kg_heavy", warn_sound = "warn_bones", tell = 1.05, damage = 22, type = "blunt", reach = 2.8, parry = "any", knock = 3.0, rest = 6.0},
			# His Shield Charge (owner, Dec 4): he crouches behind his shield and runs straight at you (only a shield stops
			# it: the red outline). A hit knocks you flat; sidestep and he runs on, and if he hits a wall he crashes and is
			# dazed (wall_crash: Monster._crash_into_wall): hit him then.
			{name = "Shield Charge", anim = "charge", warn_sound = "beetle_rumble", tell = 1.2, damage = 20, type = "blunt", reach = 8.0, min_reach = 3.5, rest = 9.0, parry = "shield",
				knockdown = true, knock = 3.5, lunge = true, straight = true, lunge_reach = 0.7, wall_crash = true}]},
	"kings_captain_2": {name = "The Watch Captain", guard = 3, mini_boss = true, statue_hits = 3, look = 6, key = "key_crown", hp = 380, dungeon_only = true, rises = true, sleeps = true, rise_near = 10.0, statue = true, no_variant = true, ragdoll = false, no_push = true,
		size = 1.3, height = 1.9, armor = 30, stun = 200, slash = 0.9, blunt = 1.25, pierce = 0.75,
		fire = 0.5, frost = 0.5, poison = 0.0, walk = 1.2, run = 3.0, pack = [1, 1], xp = 70,
		color = Color(0.72, 0.45, 0.28), shape = "kings_guard", recover = 1.4,
		drops = [["gold_coin", 6, 1.0]],
		attacks = [{name = "Captain's Chop", anim = "kg_light_0", warn_sound = "warn_bones", tell = 1.05, damage = 24, type = "slash", reach = 3.0, parry = "any", knock = 3.0, rest = 3.5},
			{name = "Captain's Spin", anim = "kg_heavy", warn_sound = "warn_bones", tell = 1.15, damage = 20, type = "slash", reach = 3.1, parry = "any", rest = 6.0},
			# His Leap Slam (owner, Dec 4): from far off he crouches, jumps high and lands axe-first where you stood (the
			# Master of the Works' Hammerfall leap: a dark shadow grows there first, roll away). The landing knocks you
			# flat, a small shock ring rolls out (jump it), no falling stones, then he is stuck a moment: hit him.
			{name = "Leap Slam", anim = "kg_light_0", warn_sound = "beetle_rumble", tell = 1.5, damage = 24, type = "slash", reach = 11.0, min_reach = 4.5, parry = "any",
				knockdown = true, knock = 3.0, rest = 10.0, leap = 0.6, leap_high = 2.2, shock = 5.0, shock_damage = 8, shocks = 1, stones = 0, daze_after = 2.0}]},
	# The Chain Warden (F1305, owner Dec 8): an undead dwarf forge overseer with a hook on a long chain (ChainWarden,
	# looks ChainWardenRig, chain WardenChain), for the last dungeons, slowly taking the King's Guards' place. Slim:
	# fewer hit points and less armour than a guard, but he hits from far. F1315 (owner Dec 10): his fight from his 3D page
	# (journey/3d/chain_warden "Full fight"), one string with no rests in between:
	#   Shove Punch: you come within 2 m, his LEFT fist: little damage, a big shove (~2.2 m back, a small hop: knock, hop).
	#   then (then: [...]) his Chain 1-2: the chain sweeps LOW round him, right to left, on round behind him, straight back
	#     left to right (strikes 1.0 s and 2.0 s in). Jump it: it only hits feet lower than MonsterManager.CHAIN_JUMP.
	#     Judged by the chain's own path (WardenChain.combo_angle) as it passes you, on each player's own computer.
	#   then his Hook Throw: hooked, he drags you right up to his fist (MonsterManager.ask_hook; a roll breaks free) and
	#     punches you away again (MonsterManager.after_drag). Missed: he stumbles forward off balance, a blue glow: hit him now.
	# On his own (when the punch is resting): the 1-2 in chain reach, the Hook Throw from afar (it too ends in the punch).
	"chain_warden": {name = "Chain Warden", hp = 200, dungeon_only = true, sleeps = true, statue = true, no_variant = true, ragdoll = false,
		size = 1.0, height = 1.45, armor = 12, stun = 150, slash = 1.1, blunt = 1.0, pierce = 0.9,
		fire = 0.6, frost = 1.0, poison = 0.0, walk = 1.3, run = 3.0, pack = [1, 1], xp = 40,
		color = Color(1.0, 0.45, 0.12), shape = "chain_warden", recover = 1.2,
		drops = [["copper_scrap", 2, 1.0], ["copper_scrap", 1, 0.5]],
		attacks = [{name = "Shove Punch", anim = "cw_punch", tell = 0.6, damage = 6, type = "blunt", reach = 2.0, parry = "any", knock = 8.9, hop = 2.4, rest = 7.0,
				then = ["Chain 1-2", "Hook Throw"]},
			{name = "Chain 1-2", anim = "cw_combo", tell = 2.55, damage = 16, type = "blunt", reach = 3.4, parry = "any", knock = 2.5, rest = 5.0, chain_combo = true},
			{name = "Hook Throw", anim = "cw_throw", tell = 1.0, damage = 10, type = "pierce", reach = 9.0, min_reach = 3.5, parry = "any", rest = 6.0,
				bolt = 12.0, bolt_look = "hook", hook_reach = 9.5, homing = 20.0, knock = 0.0}]},
	# The Forge Golem (F1305, owner Dec 9): a 3 m stone-and-iron golem with glowing cracks (GolemRig plays his moves).
	# Owner: "the right haymaker and left haymaker go one after another, like a little combo; if they hit, a lot of damage
	# and ragdoll". The haymakers only hit in front of him (arc) and he turns slowly (turn_speed), so a dwarf who keeps
	# running round him can hit his back. "If he cannot land one or two hits on you with haymaker, then he just does the
	# slam" (Monster._golem_pick): after two missed haymakers, or you staying behind him, both fists hammer the floor and
	# shock rings roll out (jump one, roll through the next; or run far away).
	"forge_golem": {name = "Forge Golem", golem = true, no_stun = true, dungeon_only = true, sleeps = true, statue = true, no_variant = true, ragdoll = false, no_push = true,
		keeps_room = true, statue_hits = 5, size = 1.0, height = 3.0, body_r = 0.95, hp = 420, armor = 40, stun = 320,
		slash = 0.6, blunt = 1.25, pierce = 0.5, fire = 0.0, frost = 1.25, poison = 0.0, walk = 0.9, run = 1.5,
		turns_in_place = true, turn_speed = 0.85, pack = [1, 1], xp = 90,
		color = Color(0.5, 0.46, 0.42), shape = "forge_golem", recover = 1.4,
		drops = [["bronze_scrap", 3, 1.0], ["bronze_scrap", 2, 0.6]],  # (F1309: 3-5 Bronze Scrap, 2 melt into a Bronze Ingot)
		attacks = [{name = "Right Haymaker", anim = "fg_hay_r", warn_sound = "beetle_rumble", tell = 1.15, damage = 32, type = "blunt", reach = 3.1,
				parry = "shield", arc = 110.0, front_only = true, fling = true, knock = 0.0, rest = 4.5,
				follow = {name = "Left Haymaker", anim = "fg_hay_l", tell = 0.85, warn_sound = null}},
			{name = "Two-Fist Slam", anim = "fg_slam", warn_sound = "beetle_rumble", tell = 2.2, damage = 45, type = "blunt", reach = 5.0, blow_reach = 2.6,
				parry = "none", arc = 150.0, fling = true, knock = 0.0, rest = 8.0, slam_only = true,
				quake = 9.0, quake_rings = 2, quake_gap = 0.5, quake_damage = 22}]},
	# The Iron King (F981/F988 step 3, Dec 4): Cinderhold's boss in the Throne Hall. His own body (IronKing, 2.6 m) and
	# fight brain (IronKingBrain: 3 phases, telegraphed blows, fire rings, Fade and Rush) on IronKingRig; the host's
	# Monster runs the brain (Monster._king_think), every computer plays its move orders (MonsterManager._ev_king).
	# His blows hurt only through his real weapon's hit box, judged by each player's own computer. He starts seated on
	# his throne (a statue: still until you come near). Owner Dec 4: +60% health per extra player (party_hp), and as much
	# harder to stun. size x height = his 2.6 m capsule; `attacks` stays empty (the brain picks them).
	"iron_king": {name = "The Iron King", boss = true, iron_brain = true, statue_hits = 5, hp = 900, dungeon_only = true, rises = true, sleeps = true, rise_near = 12.0, statue = true, loose_loot = true, no_variant = true, ragdoll = false, no_push = true,
		size = 1.7, height = 1.55, armor = 60, stun = 480, party_hp = 0.6, slash = 0.9, blunt = 1.1, pierce = 0.75,
		fire = 0.0, frost = 0.5, poison = 0.0, walk = 3.0, run = 3.6, pack = [1, 1], xp = 200,
		color = Color(0.42, 0.43, 0.46), shape = "iron_king", recover = 1.6,
		drops = [["keeper_heartstone", 1, 1.0], ["gold_coin", 12, 1.0]],
		attacks = []},
	# Step 2 (F977/F1183): his own fight. His tower shield blocks from the front; he turns slowly (turns_in_place), so
	# step round him and hit his back. Shield Bash: shield up, a hard step into you, only in front of him (arc). Shield
	# Charge: a straight run you sidestep (shield down after it); into a wall, he stands dazed (wall_crash).
	# He holds the Armoury Key (DungeonKeys.KEYS.key_armoury) to the Captain's Armoury.
	"halfhelm": {name = "Sergeant Halfhelm", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 5, boss = true, keeps_room = true,
		front_shield = true, shield_drops = true, no_push = true, key = "key_armoury", turns_in_place = true, turn_speed = 1.4, size = 1.25, height = 2.35, hp = 420,
		armor = 60, stun = 300, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 1.0, frost = 0.5, poison = 1.0, walk = 1.3, run = 3.3, pack = [1, 1], xp = 100,
		color = Color(0.62, 0.6, 0.55), shape = "foreman", recover = 1.6,
		attacks = [{name = "Axe Chop", anim = "1H_Melee_Attack_Chop", warn_sound = "beetle_rumble", tell = 0.9, damage = 24, type = "slash", reach = 2.6, rest = 5.0, parry = "any", knock = 2.5},
			{name = "Shield Bash", anim = "Block", warn_sound = "beetle_rumble", tell = 0.9, damage = 20, type = "blunt", reach = 3.2, arc = 100.0, rest = 6.0, parry = "shield", knockdown = true, knock = 4.0,
				lunge = true, small_lunge = true, lunge_speed = 4.5, lunge_reach = 1.0},
			{name = "Shield Charge", anim = "Running_B", warn_sound = "beetle_rumble", tell = 1.2, damage = 22, type = "blunt", reach = 8.0, min_reach = 3.5, rest = 9.0, parry = "shield", knockdown = true, lunge = true, straight = true, lunge_reach = 0.7, wall_crash = true}],  # (no Rally Slam: the Vault's map says no_raising)
		drops = []},
	# His bodyguard leader in the Sergeant's Quarters (Claude, F977): like the Vault Guard. keeps_room (F1224): both
	# are too big for the round doors, so they wait for you in their own room.
	"shield_guard": {name = "Shield Guard", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, keeps_room = true,
		no_push = true, size = 1.1, height = 1.9, hp = 220, armor = 30, stun = 120, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 0.0, frost = 0.5, poison = 1.0, walk = 1.2, run = 3.0, pack = [1, 1], xp = 35,
		color = Color(0.66, 0.6, 0.48), shape = "foreman", recover = 1.4,
		attacks = [{name = "Pick Crack", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 16, type = "blunt", reach = 2.2, parry = "any", knock = 2.5, rest = 4.0}],
		drops = []},
	# The Vigil of Orrin Stonejaw (owner, Nov 28, F980). The Rune Caller: a skeleton acolyte that throws glowing rune
	# bolts from far away. Step 2 (Nov 30): from 4.5 to 13 m away an amber rune lights in its hand, it thrusts its
	# staff and the bolt flies (RuneBolt, like the Barrow Keeper's): step aside, roll, hide behind a pillar or hold up a
	# shield. Up close it still jabs with its staff, so closing in is the way to beat it.
	"rune_caller": {name = "Rune Caller", dungeon_only = true, rises = true, rise_near = 11.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 2,
		size = 1.0, height = 1.45, hp = 90, armor = 0, stun = 50, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = -0.25, frost = 0.75, poison = 1.0, walk = 1.0, run = 2.6, pack = [1, 2], xp = 16,
		no_push = true, color = Color(0.62, 0.7, 0.85), shape = "lost_miner", recover = 1.2,
		bolt_color = BOLT_AMBER,
		attacks = [{name = "Rune Staff Jab", anim = "1H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 12, type = "blunt", reach = 3.0, parry = "any", lunge = true, small_lunge = true, lunge_speed = 2.6, rest = 4.0, quiet_after = 3.5},
			{name = "Rune Bolt", anim = "1H_Melee_Attack_Stab", tell = 1.0, damage = 10, type = "blunt", reach = 13.0, min_reach = 4.5, parry = "any", shield_stops = true, rest = 3.2,
				bolt = 9.0}],  # (9 m/s: over a second to fly 10 m, time to step aside)
		drops = []},
	# The Rune Elder (Claude, F980): the Acolyte's Sanctum's leader, a big skeleton like the Shield Guard (not a boss).
	# Step 2: he throws a bigger, slower rune bolt too (from 4.5 to 12 m), so his Rune Callers are never alone at range.
	"rune_elder": {name = "Rune Elder", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false,
		no_push = true, size = 1.1, height = 1.9, hp = 220, armor = 30, stun = 120, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 0.0, frost = 0.5, poison = 1.0, walk = 1.2, run = 3.0, pack = [1, 1], xp = 35,
		color = Color(0.6, 0.64, 0.78), shape = "foreman", recover = 1.4, bolt_color = BOLT_AMBER,
		attacks = [{name = "Staff Crack", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 16, type = "blunt", reach = 2.2, parry = "any", knock = 2.5, rest = 4.0},
			{name = "Elder's Bolt", anim = "1H_Melee_Attack_Stab", tell = 1.1, damage = 16, type = "blunt", reach = 12.0, min_reach = 4.5, parry = "any", shield_stops = true, rest = 4.5,
				bolt = 8.0, knock = 3.0}],
		drops = []},
	# The Bell-Ringer (owner, Nov 28, F980): the Vigil's boss, a huge skeleton with a bell-hammer under the great bell.
	# The Pit Boss's moves, a quarter bigger, and (step 2, Nov 30) the Bell Strike: he swings his hammer up at the great
	# bell (a long wind-up, a rumble, a bronze ring on the floor shows how far it reaches) and BONG: a ring wave rolls out
	# 10 m and knocks you flat unless a pillar (or a wall) stands between you (MonsterManager.ring_wave; a shield doesn't
	# help, a well-timed roll does). Then he stands dazed 3.5 s while the bell hums: hit him then. He holds the Rune Key
	# (DungeonKeys.KEYS.key_rune) to Orrin's Rest.
	"bell_ringer": {name = "The Bell-Ringer", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 5, boss = true,
		no_push = true, key = "key_rune", size = 1.25, height = 2.35, spin_flat = true, hp = 450, armor = 50, stun = 360, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 0.0, frost = 0.5, poison = 1.0, walk = 1.3, run = 3.4, pack = [1, 1], xp = 100,
		color = Color(0.6, 0.55, 0.45), shape = "foreman", recover = 1.6,
		# F1051 (owner, Dec 2: "he does one spin, but then he can still hit you when he's getting close, even though he's
		# not spinning any more"): his whirl is one spin and one blow (it was 4 blows after a single visible turn).
		attacks = [{name = "Hammer Whirl", anim = "2H_Melee_Attack_Spin", warn_sound = "beetle_rumble", tell = 0.97, damage = 22, type = "blunt", reach = 2.2, rest = 9.0, parry = "shield", knockdown = true, knock = 3.5},
			{name = "Hammer Crack", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 20, type = "blunt", reach = 2.6, parry = "any", knock = 2.5, rest = 5.0},
			{name = "Bell Strike", anim = "2H_Melee_Attack_Chop", warn_sound = "beetle_rumble", tell = 1.3, damage = 18, type = "blunt", reach = 10.0, parry = "any", knockdown = true, knock = 4.0,
				ring = 10.0, daze_after = 3.5, rest = 13.0}],
		drops = []},
	# Emberdeep Forge (owner, Nov 28, F982). The Slag Thrower: a skeleton smith that lobs glowing lumps of hot slag from
	# far away. Step 2b (Nov 30): from 4.5 to 13 m away a lump of slag glows and hisses in its hand, it throws, and the
	# lump flies in a low arc to where you stood (RuneBolt look "slag"): step aside, roll, hide behind a pillar or hold
	# up a shield. A hit burns (fire, burn build-up). Up close it still swipes with its tongs, so close in to beat it.
	"slag_thrower": {name = "Slag Thrower", dungeon_only = true, rises = true, rise_near = 11.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 2,
		size = 1.0, height = 1.45, hp = 90, armor = 0, stun = 50, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = -0.5, frost = 0.75, poison = 1.0, walk = 1.0, run = 2.6, pack = [1, 2], xp = 16,
		no_push = true, color = Color(0.8, 0.55, 0.4), shape = "lost_miner", recover = 1.2,
		bolt_color = BOLT_SLAG, bolt_look = "slag",
		attacks = [{name = "Tongs Swipe", anim = "1H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 12, type = "blunt", reach = 3.0, parry = "any", lunge = true, small_lunge = true, lunge_speed = 2.6, rest = 4.0, quiet_after = 3.5},
			{name = "Slag Lob", anim = "1H_Melee_Attack_Stab", tell = 1.0, damage = 10, type = "fire", reach = 13.0, min_reach = 4.5, parry = "any", shield_stops = true, rest = 3.4,
				bolt = 9.0, buildup = {burn = 30.0}}],  # (9 m/s along the ground: over a second to fly 10 m)
		drops = []},
	# The Forge Guard (owner, F982): leads the pack in the Foreman's Office, a big Hollow Miner like the Vault Guard (not a boss).
	"forge_guard": {name = "Forge Guard", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false,
		no_push = true, size = 1.1, height = 1.9, hp = 220, armor = 30, stun = 300, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = -0.25, frost = 0.5, poison = 1.0, walk = 1.2, run = 3.0, pack = [1, 1], xp = 35,
		color = Color(0.62, 0.5, 0.42), shape = "foreman", recover = 1.4,
		attacks = [{name = "Hammer Crack", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 16, type = "blunt", reach = 2.2, parry = "any", knock = 2.5, rest = 4.0}],
		drops = []},
	# The Forge Foreman (owner, Nov 28, F982): Emberdeep's boss, a huge skeleton smith with a smith's hammer, a bit bigger
	# than the Bell-Ringer. The Pit Boss's moves (hammer sweep, hammer chop) and (step 2b, Nov 30) the Molten Pour: he
	# strides to the great furnace's chain and hauls on it (a long wind-up, clanks and a hiss); glowing metal floods the
	# Heart's floor for 6 s (MonsterManager.molten_pour): it burns hard but never kills at once; up on one of the 4 raised
	# brick blocks you are safe. Then he stands dazed 4 s: hit him then. His own look is a later step. He holds the Forge
	# Key (DungeonKeys.KEYS.key_forge) to the Forge Treasury.
	"forge_foreman": {name = "The Forge Foreman", dungeon_only = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 5, boss = true,
		no_push = true, key = "key_forge", size = 1.3, height = 2.45, hp = 480, armor = 50, stun = 380, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = -0.25, frost = 0.5, poison = 1.0, walk = 1.3, run = 3.4, pack = [1, 1], xp = 110,
		color = Color(0.58, 0.46, 0.36), shape = "foreman", recover = 1.6,
		attacks = [{name = "Hammer Sweep", anim = "2H_Melee_Attack_Spin", warn_sound = "beetle_rumble", tell = 0.97, damage = 12, type = "blunt", reach = 2.3, rest = 9.0, parry = "shield", knockdown = false, knock = 2.0,
			follow = {tell = 0.9, damage = 12, whirl_speed = 1.5, warn_sound = null, knock = 2.5, follow = {tell = 0.9, damage = 12, knock = 2.5,
				follow = {tell = 0.9, damage = 20, knockdown = true, knock = 3.5}}}},
			{name = "Hammer Chop", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 20, type = "blunt", reach = 2.7, parry = "any", knock = 2.5, rest = 5.0},
			{name = "Molten Pour", anim = "2H_Melee_Attack_Chop", warn_sound = "shell_clank", tell = 2.8, damage = 10, type = "fire", reach = 16.0, min_reach = 3.5, parry = "any",
				pour = 6.0, daze_after = 0.0, rest = 18.0, buildup = {burn = 15.0}}],  # (10 a second while it glows)
		drops = [["copper_ingot", 4, 1.0], ["copper_ingot", 2, 0.5], ["coal", 6, 1.0]]},  # F1074 (owner, Dec 2): his stone body gives forge loot
	# The Hammerfall Works (owner, Nov 28, F984). The Gearmaster: the gear galleries' mini boss, a big Rune Caller who
	# throws spinning gear bolts. Step 4 (owner's picks, Dec 1): up close a staff crack; from afar the Gear Fan (3 flat
	# spinning gears in a fan: step aside or hide behind a shield) and the Rolling Gear (a big gear rolls along the floor
	# at you: JUMP over it, a shield won't stop it). His own look: a brass helm crowned with gear teeth, a cog staff.
	# He holds the Gear Key (DungeonKeys.KEYS.key_gear), one of the two locks on the hub gate. Not a boss (the way-out
	# lever waits only for the Master of the Works).
	# F1083 (owner, Dec 2: "too easy, you can stun-lock him"): faster wind-ups and rests, the Gear Fan throws 3, then 5,
	# then 4 gears (in turn, the same on every computer), faster gears, and a bigger stun bar (it also grows after each stun).
	# F1262 (owner, Dec 8: "his flying gears give no way to dodge"): every Gear Fan gear rolls along the floor (jump
	# them), and the Rolling Gear sends 3. F1263 ("stunned far too easily, you can keep him stunned forever"): stun 280 -> 480.
	"gearmaster": {name = "The Gearmaster", dungeon_only = true, mini_boss = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 3,
		no_push = true, key = "key_gear", size = 1.2, height = 2.1, hp = 300, armor = 30, stun = 480, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = 0.0, frost = 0.5, poison = 1.0, walk = 1.2, run = 3.0, pack = [1, 1], xp = 60,
		color = Color(0.66, 0.6, 0.5), shape = "foreman", recover = 1.4, bolt_color = BOLT_AMBER, bolt_look = "gear",
		attacks = [{name = "Gear Staff Crack", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.75, damage = 18, type = "blunt", reach = 2.3, parry = "any", knock = 2.5, rest = 2.6},
			{name = "Gear Fan", anim = "1H_Melee_Attack_Stab", warn_sound = "shell_clank", tell = 0.75, damage = 12, type = "slash", reach = 13.0, min_reach = 4.5, parry = "any", shield_stops = true, rest = 2.2,
				bolt = 9.0, fan = [3, 5, 4], bolt_look = "roller", knock = 2.0},
			{name = "Rolling Gear", anim = "2H_Melee_Attack_Chop", warn_sound = "shell_clank", tell = 1.0, damage = 16, type = "blunt", reach = 14.0, min_reach = 3.5, parry = "shield", rest = 4.0,
				bolt = 8.0, fan = 3, bolt_look = "roller", knockdown = true, knock = 3.0}],  # (no shield_stops: jump them)
		drops = []},
	# The Smeltwarden (owner, F984): the undercroft's mini boss, a big skeleton smith with a long ladle. Step 4 (owner's
	# picks, Dec 1): up close a ladle crack; the Ladle Splash: a long wind-up (the ladle's metal glows brighter and
	# hisses), then a wide sweep of hot metal in front of him (4.5 m: jump BACK) that leaves burning puddles on the floor
	# for 5 s (MonsterManager.ladle_splash). His own look: a hooded leather mask with glowing eye slits, a long ladle.
	# He holds the Hammer Key (key_hammer). Not a boss.
	"smeltwarden": {name = "The Smeltwarden", dungeon_only = true, mini_boss = true, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 3,
		no_push = true, key = "key_hammer", size = 1.25, height = 2.25, hp = 320, armor = 40, stun = 180, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = -0.5, frost = 0.5, poison = 1.0, walk = 1.2, run = 3.0, pack = [1, 1], xp = 60,
		color = Color(0.6, 0.46, 0.36), shape = "foreman", recover = 1.4,
		attacks = [{name = "Ladle Crack", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 18, type = "blunt", reach = 2.6, parry = "any", knock = 2.5, rest = 4.0},
			{name = "Ladle Splash", anim = "2H_Melee_Attack_Chop", warn_sound = "beetle_hiss", tell = 1.5, damage = 20, type = "fire", reach = 4.5, parry = "shield", knock = 3.0, rest = 7.0,
				buildup = {burn = 25.0}, splash = 7.0, puddle_damage = 9.0, puddle_buildup = {burn = 15.0}}],  # (puddles: 9 every half second, F1090)
		drops = []},
	# The Master of the Works (owner, F984): the Hammerfall Works' boss, a huge armoured skeleton smith with a giant
	# hammer, bigger than the Forge Foreman. His own look (iron master smith, F984 step 5). Hammerfall (owner, Dec 1): he
	# crouches while his hammer glows, leaps high and lands where you stood (a shadow shows where); a shock ring rolls out
	# (jump it), 5 stones fall from the ceiling (each with a shadow first), then he is stuck 3 s: hit him.
	# No key: the treasury portcullis lifts when he falls.
	"master_of_works": {name = "The Master of the Works", dungeon_only = true, rage_at = 0.5, rises = true, rise_near = 10.0, sleeps = true, no_variant = true, ragdoll = false, statue_hits = 5, boss = true,
		no_push = true, size = 1.4, height = 2.6, hp = 540, armor = 60, stun = 420, down_cut = 0.5, slash = 1.0, blunt = 1.25, pierce = 0.75,
		fire = -0.25, frost = 0.5, poison = 1.0, walk = 1.3, run = 3.4, pack = [1, 1], xp = 130,
		color = Color(0.55, 0.5, 0.44), shape = "foreman", recover = 1.6,
		attacks = [{name = "Hammer Sweep", anim = "2H_Melee_Attack_Spin", warn_sound = "beetle_rumble", tell = 0.97, damage = 13, type = "blunt", reach = 2.4, rest = 9.0, parry = "shield", knockdown = false, knock = 2.0,
			follow = {tell = 0.9, damage = 13, whirl_speed = 1.5, warn_sound = null, knock = 2.5, follow = {tell = 0.9, damage = 13, knock = 2.5,
				follow = {tell = 0.9, damage = 22, knockdown = true, knock = 3.5}}}},
			{name = "Hammer Chop", anim = "2H_Melee_Attack_Chop", warn_sound = "warn_bones", tell = 0.9, damage = 22, type = "blunt", reach = 2.8, parry = "any", knock = 2.5, rest = 5.0},
			{name = "Hammerfall", anim = "2H_Melee_Attack_Chop", warn_sound = "beetle_rumble", tell = 1.7, damage = 24, type = "blunt", reach = 16.0, min_reach = 4.0, parry = "any",
				knockdown = true, knock = 3.0, rest = 11.0, leap = 0.6, shock = 12.0, shock_damage = 14, shocks = 3, shock_gap = 0.75, shock_buildup = {burn = 50.0},
				stones = 5, stone_damage = 15, daze_after = 3.0},  # (leap: s in the air; shock_buildup: 2 rings = burning, F1112)
			# His rage (F1094, owner Dec 2: "he keeps slamming the floor and you must time every jump"): under half health he
			# slams 5 times in an uneven beat; each slam sends a burning shock ring out (MonsterManager.rage_slam).
			{name = "Rage Slams", anim = "2H_Melee_Attack_Chop", warn_sound = "beetle_rumble", tell = 1.1, damage = 12, type = "blunt", reach = 8.0, parry = "any",
				rage_only = true, rest = 12.0, slam = 10.0, knock = 2.0, buildup = {burn = 50.0},
				follow = {tell = 0.8, warn_sound = null, follow = {tell = 1.2, follow = {tell = 0.7, follow = {tell = 1.0, damage = 16}}}}}],
		drops = []},
}


## {} for a creature the game no longer has (an old save's, Nov 19: the bosses and the
## other early creatures were taken out; only the five in LIST are left).
static func info(id: String) -> Dictionary:
	return LIST.get(id, {})


## Pack leader (doc 6.2) and the boost it gives its pack (doc 6.3). No crown: you spot it by its size (owner, Nov 19,
## F421: "take the crown off and make them a lot bigger").
const LEADER := {size = 1.8, hp = 2.5, damage = 1.3, stun = 1.5, armor = 25, xp = 3}  ## (armor 25: an elite, F532)
const PACK_BOOST := {damage = 0.20, speed = 0.15, stun = 0.25, decay = 2.0, radius = 15.0}

## Which monsters live where in each biome: big caverns / small rooms.
const SPAWNS := {
	# Owner's choice (Nov 14): only the first three for now. Snails + small beetles in Mossy Hollows,
	# bats roost in caverns everywhere, big beetles in the Fungal Jungle. (Old lists in git history.)
	# Bats aren't here: every cave has its own roost of them (MonsterManager._spawn_roost, owner Nov 19).
	# Cave spiders (owner, Nov 19): a Zone 1 pest, in big caverns and small rooms.
	"mossy": {big = ["rock_snail", "rock_snail", "rock_beetle", "cave_spider"], small = ["rock_snail", "rock_beetle", "cave_spider"]},
	"fungal": {big = ["great_rock_beetle"], small = ["great_rock_beetle"]},
}

const SIGHT := 15.0
const SIGHT_DARK := 8.0
const HEAR_RUN := 12.0
const SNEAK_SIGHT := 0.6  ## F735: crouched, creatures see you only this much as far
const SNEAK_HEAR := 0.4  ## and hear you this much as far
const HEAR_WALK := 6.0
const HEAR_DIG := 20.0
const LEASH := 40.0
const GIVE_UP := 10.0  ## seconds without reaching you before going home
const WANDER_RADIUS := 15.0


## Crystal variants (combat doc 7): crystals grow on their backs, glow, and add a power.
## shortcut: gem drops wait for the gem system; elemental resists are stored but only matter
## once players deal elemental damage.
const VARIANTS := {
	"red": {name = "Ember-crested", color = Color(1.0, 0.35, 0.2), extra_damage = 5, buildup = {burn = 30}, crystal = "crystal_red", count = 4, fire = 0.75, frost = -0.5},
	"blue": {name = "Rime-crested", color = Color(0.4, 0.75, 1.0), extra_damage = 5, buildup = {chill = 30}, crystal = "crystal_blue", count = 4, frost = 0.75, fire = -0.5},
	"green": {name = "Blight-crested", color = Color(0.4, 1.0, 0.45), extra_damage = 4, buildup = {poison = 35}, crystal = "crystal_green", count = 4, poison = 1.0, fire = -0.25},
	"violet": {name = "Shift-crested", color = Color(0.7, 0.45, 1.0), blink = 8.0, crystal = "crystal_violet", count = 3, pierce_mult = 1.25},
	"amber": {name = "Amber-crested", color = Color(1.0, 0.7, 0.25), armor = 40, crystal = "crystal_amber", count = 4, blunt_mult = 1.25},
}
const VARIANT_STATS := {hp = 1.4, damage = 1.1, stun = 1.2, xp = 2, armor = 25}  ## (armor: crested ones are elites, F532; amber has its own)
## [chance a spawned monster is a crystal variant, colour split] per biome (doc 7.3).
const VARIANT_CHANCE := {
	"mossy": [0.04, {red = 0.3, blue = 0.3, amber = 0.3, violet = 0.1}],
	"fungal": [0.07, {green = 0.35, red = 0.2, violet = 0.2, amber = 0.15, blue = 0.1}],
}


## Two dice (0..1) -> "" (normal) or a variant colour.
static func roll_variant(biome: String, chance_roll: float, colour_roll: float) -> String:
	var c: Array = VARIANT_CHANCE.get(biome, [0.0, {}])
	if chance_roll >= c[0]:
		return ""
	var acc := 0.0
	for colour in c[1]:
		acc += c[1][colour]
		if colour_roll < acc:
			return colour
	return c[1].keys()[-1]


## A monster's final numbers, with leader/variant boosts applied. Used for damage math.
static func target_stats(id: String, leader: bool, variant: String = "") -> Dictionary:
	var m: Dictionary = info(id)
	var v: Dictionary = VARIANTS.get(variant, {})
	return {armor = m.armor + (LEADER.armor if leader else 0) + (v.get("armor", VARIANT_STATS.armor) if variant != "" else 0), slash = m.slash,
		blunt = m.blunt * v.get("blunt_mult", 1.0), pierce = m.pierce * v.get("pierce_mult", 1.0),
		fire = v.get("fire", m.fire), frost = v.get("frost", m.frost), poison = v.get("poison", m.poison)}


static func max_hp(id: String, leader: bool, variant: String = "", players := 1) -> float:
	return info(id).hp * (GHOST_HP if info(id).get("ghost", false) else 1.0) * (LEADER.hp if leader else 1.0) * (VARIANT_STATS.hp if variant != "" else 1.0) 		* (1.0 + party_share(id, leader, variant) * (clampi(players, 1, 4) - 1))


## F532 (owner, chat 16): only elites and bosses wear armor. Elite = a pack leader, a crested one, or one marked
## elite (the Great Rock Beetle); boss = marked boss.
static func rank(id: String, leader: bool, variant: String = "") -> String:
	var m: Dictionary = info(id)
	if m.get("boss", false):
		return "boss"
	return "elite" if leader or variant != "" or m.get("elite", false) else "normal"


## F1026 (owner, Dec 1: "ghosts are quite strong, 20% less HP, all across the board"): every ghost (ghost = true,
## bosses too) has 80% of its listed health. XP stays the same (owner's choice).
const GHOST_HP := 0.8


## More health for each extra player in the world (owner, chat 16: bosses the most, elites a bit, the rest 30%).
const PARTY_HP := {normal = 0.30, elite = 0.50, boss = 0.75}


## How much more health (and stun) each extra player adds: its own `party_hp` (the Iron King: 0.6, owner Dec 4), else
## by its rank (PARTY_HP).
static func party_share(id: String, leader: bool, variant: String = "") -> float:
	return float(info(id).get("party_hp", PARTY_HP[rank(id, leader, variant)]))


## How many players are in the world now (1 when there's no game running, e.g. in tests).
static func party() -> int:
	var auth := GameAuthority.instance
	return clampi(auth.players.size(), 1, 4) if auth else 1


## Which food guard protects you from this creature (food plan: eat its meat, fear it less). "" = none.
static func food_guard(kind: String) -> String:
	if kind.contains("bat"):
		return "bat"
	if kind.contains("beetle"):
		return "beetle"
	if kind.contains("spider"):
		return "spider"
	if kind.contains("snail"):
		return "snail"
	return ""
