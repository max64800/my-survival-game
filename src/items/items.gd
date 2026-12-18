class_name Items
## The list of every item in the game, and what it is.
## Source of truth for ids and numbers: docs/design/progression-and-economy.md (section 1).
##
## Fields: name, stack (how many fit in one bag slot), color + short (the placeholder icon),
## kind (tool / food / drink / station / ...), and extra numbers for some kinds:
##   power + tier  : pickaxes and axes (dig/chop power, tier 0 = stone, 1 = copper, 2 = silver)
##   fuel          : seconds of lantern light per piece
##   hunger/thirst : what eating/drinking it refills
##   buff          : food buff id (see Foods)

const DATA := {
	# --- rock and soil
	"dirt": {name = "Dirt", color = Color(0.45, 0.32, 0.2), short = "Di"},
	"moss": {name = "Moss Clump", color = Color(0.3, 0.5, 0.22), short = "Mo"},
	"stone": {name = "Stone", color = Color(0.55, 0.52, 0.5), short = "St"},
	"clay": {name = "Orange Clay", color = Color(0.8, 0.45, 0.25), short = "Cl"},
	"marble": {name = "White Marble", color = Color(0.9, 0.9, 0.88), short = "Ma"},
	"basalt": {name = "Dark Basalt", color = Color(0.2, 0.2, 0.22), short = "Ba"},
	"brown_rock": {name = "Brown Rock", color = Color(0.45, 0.33, 0.24), short = "Br"},
	"ancient_brick": {name = "Ancient Brick", color = Color(0.55, 0.42, 0.35), short = "AB"},
	"sporestone": {name = "Sporestone", color = Color(0.3, 0.25, 0.35), short = "Sp"},
	"amberrock": {name = "Amberrock", color = Color(0.85, 0.65, 0.25), short = "Am"},
	# --- ores and crystals
	"copper_ore": {name = "Copper Ore", color = Color(0.85, 0.5, 0.25), short = "Cu"},
	"tin_ore": {name = "Tin Ore", color = Color(0.68, 0.7, 0.72), short = "Sn"},  ## F697: smelts into a Tin Bar; copper + tin bars = bronze
	"silver_ore": {name = "Silver Ore", color = Color(0.78, 0.8, 0.85), short = "Ag"},
	"crystal_blue": {name = "Blue Glow Crystal", color = Color(0.4, 0.75, 1.0), short = "Cr", kind = "fuel", fuel = 240.0},
	"crystal_green": {name = "Green Glow Crystal", color = Color(0.4, 1.0, 0.5), short = "Cg", kind = "fuel", fuel = 240.0},
	"crystal_violet": {name = "Violet Glow Crystal", color = Color(0.65, 0.45, 1.0), short = "Cv", kind = "fuel", fuel = 300.0},
	"crystal_amber": {name = "Amber Glow Crystal", color = Color(1.0, 0.75, 0.3), short = "Ca", kind = "fuel", fuel = 300.0},
	"crystal_white": {name = "White Glow Crystal", color = Color(0.95, 0.95, 1.0), short = "Cw", kind = "fuel", fuel = 600.0},
	"crystal_red": {name = "Red Glow Crystal", color = Color(1.0, 0.35, 0.3), short = "Cr", kind = "fuel", fuel = 240.0},
	"rusty_scrap": {name = "Rusty Scrap", color = Color(0.55, 0.35, 0.25), short = "Rs"},
	"copper_scrap": {name = "Copper Scrap", color = Color(0.78, 0.47, 0.27), short = "Cs"},  # (F985: from the King's Guards)
	"bronze_scrap": {name = "Bronze Scrap", color = Color(0.72, 0.52, 0.28), short = "Bs"},  # (F1309: from the Forge Golem)
	# --- wood, plants, mushrooms
	"rootwood": {name = "Rootwood", color = Color(0.5, 0.35, 0.2), short = "Rw", kind = "fuel", fuel = 60.0},
	"coal": {name = "Coal", color = Color(0.16, 0.15, 0.15), short = "Co", kind = "fuel", fuel = 120.0},  # from the Charcoal Kiln (id "kiln", F32/F409)
	"mushroom_wood": {name = "Mushroom Timber", color = Color(0.75, 0.65, 0.55), short = "Mw", kind = "fuel", fuel = 60.0},
	"fiber": {name = "Cave Fiber", color = Color(0.55, 0.65, 0.35), short = "Fb"},
	"root_tuber": {name = "Root Tuber", color = Color(0.7, 0.5, 0.3), short = "Tu", kind = "food", hunger = 0},
	"glowcap": {name = "Glowcap", color = Color(0.3, 0.9, 0.85), short = "Gc", kind = "food", hunger = 8},
	"hollowcap": {name = "Hollowcap", color = Color(0.55, 0.4, 0.3), short = "Hc", kind = "food", hunger = 8},
	"bellcap": {name = "Juicy Bellcap", color = Color(0.6, 0.75, 1.0), short = "Bc", kind = "food", hunger = 15, thirst = 25},
	"firecap": {name = "Firecap", color = Color(0.95, 0.3, 0.2), short = "Fc"},
	"mushroom_flesh": {name = "Giant Mushroom Flesh", color = Color(0.85, 0.8, 0.75), short = "Mf"},
	"spore_truffle": {name = "Spore Truffle", color = Color(0.45, 0.35, 0.5), short = "Tr"},
	"ember_morel": {name = "Ember Morel", color = Color(0.95, 0.5, 0.2), short = "Em"},
	# --- animal parts
	"beetle_meat": {name = "Beetle Meat", color = Color(0.7, 0.45, 0.4), short = "Bm", kind = "food", hunger = 10, upset = 0.3},
	"chitin_plate": {name = "Chitin Plate", color = Color(0.3, 0.4, 0.3), short = "Ch"},
	# ---- From the first three creatures (docs/design/monsters-first-three.md)
	"snail_meat": {name = "Snail Meat", color = Color(0.72, 0.62, 0.55), short = "Sn", kind = "food", hunger = 10, upset = 0.3},
	"shell_piece": {name = "Shell Piece", color = Color(0.55, 0.5, 0.44), short = "Sp"},
	"wing_leather": {name = "Wing Leather", color = Color(0.35, 0.28, 0.3), short = "Wl"},
	"bat_fang": {name = "Bat Fang", color = Color(0.92, 0.9, 0.84), short = "Bf"},
	"bat_meat": {name = "Bat Meat", color = Color(0.62, 0.32, 0.34), short = "Bt", kind = "food", hunger = 8, upset = 0.3},  ## cave bats (owner, Nov 19)
	"spider_silk": {name = "Spider Silk", color = Color(0.9, 0.9, 0.86), short = "Sk"},  ## cave spiders: 2 make a rope
	"bug_meat": {name = "Bug Meat", color = Color(0.75, 0.55, 0.45), short = "Bg", kind = "food", hunger = 10, upset = 0.3},
	"glow_gland": {name = "Glow Gland", color = Color(0.5, 0.9, 0.6), short = "Gg", kind = "fuel", fuel = 480.0},  # twice a crystal
	"bolt_fang": {name = "Fang Bolt", color = Color(0.9, 0.88, 0.82), short = "Bf", kind = "ammo"},
	"pickaxe_fang": {name = "Fanged Pickaxe", stack = 1, color = Color(0.85, 0.82, 0.75), short = "Pf", kind = "pickaxe", power = 13, tier = 0, copper = true},  ## the first pickaxe that can mine copper (F115)
	"shield_shell": {name = "Shell Shield", stack = 1, color = Color(0.55, 0.5, 0.44), short = "Ss", kind = "shield", weapon = "shield", tier = 1},
	"glow_lamp": {name = "Glow Lamp", stack = 5, color = Color(0.5, 0.95, 0.6), short = "GL", kind = "station"},
	# Shell armor (owner's choice): between leather (22%) and copper (48%): 19 armor = 38% less damage.
	"helm_shell": {name = "Shell Helm", stack = 1, color = Color(0.58, 0.53, 0.46), short = "SH", kind = "wear", slot = "head", armor = 4, look = "shell"},
	"plate_shell": {name = "Shell Plate", stack = 1, color = Color(0.56, 0.51, 0.45), short = "SP", kind = "wear", slot = "chest", armor = 7, look = "shell"},
	"greaves_shell": {name = "Shell Greaves", stack = 1, color = Color(0.54, 0.49, 0.43), short = "SG", kind = "wear", slot = "legs", armor = 5, look = "shell"},
	"boots_shell": {name = "Shell Boots", stack = 1, color = Color(0.52, 0.47, 0.41), short = "SB", kind = "wear", slot = "feet", armor = 3, look = "shell"},
	"spore_powder": {name = "Spore Powder", color = Color(0.7, 0.65, 0.5), short = "Sp"},  ## ground from spore truffles
	"venom_sac": {name = "Venom Sac", color = Color(0.45, 0.8, 0.35), short = "Vs"},  ## cave spiders
	# --- water
	"waterskin_empty": {name = "Waterskin (empty)", stack = 1, color = Color(0.5, 0.4, 0.3), short = "Ws", kind = "waterskin"},
	"waterskin_dirty": {name = "Waterskin (pool water)", stack = 1, color = Color(0.45, 0.5, 0.35), short = "Ws", kind = "drink", thirst = 25, upset = 0.3, empties_to = "waterskin_empty"},
	"waterskin_clean": {name = "Waterskin (clean)", stack = 1, color = Color(0.35, 0.6, 0.9), short = "Ws", kind = "drink", thirst = 35, sips = 5, empties_to = "waterskin_empty"},
	# F963 (owner, Nov 28: "no drink you can craft at the start"): moss boiled in pool water at the campfire; you keep the skin
	"waterskin_moss_tea": {name = "Waterskin (moss tea)", stack = 1, color = Color(0.45, 0.55, 0.3), short = "Mt", kind = "drink", thirst = 40, sips = 5, empties_to = "waterskin_empty"},
	"water_bucket": {name = "Bucket of Clean Water", stack = 20, color = Color(0.3, 0.55, 0.95), short = "Wb", kind = "drink", thirst = 35},
	# --- refined
	"plank_root": {name = "Rootwood Plank", color = Color(0.65, 0.48, 0.3), short = "Pl"},
	"plank_mushroom": {name = "Mushroom Plank", color = Color(0.82, 0.75, 0.62), short = "Pm"},
	"rope": {name = "Rope", color = Color(0.75, 0.65, 0.45), short = "Ro"},
	"leather": {name = "Leather", color = Color(0.55, 0.35, 0.2), short = "Le"},
	"copper_ingot": {name = "Copper Ingot", color = Color(0.9, 0.55, 0.3), short = "CI"},
	"tin_ingot": {name = "Tin Bar", color = Color(0.6, 0.63, 0.66), short = "TB"},  ## smelter: 2 Tin Ore (F894)
	"bronze_ingot": {name = "Bronze Ingot", color = Color(0.72, 0.55, 0.28), short = "BI"},  ## anvil: 3 Copper Ingots + 1 Tin Bar = 4 (F894)
	"gold_coin": {name = "Gold Coin", stack = 100, color = Color(0.95, 0.75, 0.25), short = "Au"},  ## found in old chests; pays for a perk reset
	"silver_ingot": {name = "Silver Ingot", color = Color(0.85, 0.87, 0.92), short = "SI"},
	"clay_brick": {name = "Clay Brick", color = Color(0.8, 0.4, 0.25), short = "CB"},
	"mortar": {name = "Mortar", color = Color(0.72, 0.68, 0.6), short = "Mo"},  # stone + clay paste for Stonehold and Hearthbrick
	"lantern_lens": {name = "Crystal Lens", color = Color(0.7, 0.9, 1.0), short = "Ln"},
	"cut_stone": {name = "Cut Stone", color = Color(0.62, 0.6, 0.58), short = "CS"},
	"cut_marble": {name = "Cut Marble", color = Color(0.95, 0.95, 0.93), short = "CM"},
	"sporestone_block": {name = "Sporestone Block", color = Color(0.35, 0.3, 0.4), short = "SB"},
	"amber_block": {name = "Amber Block", color = Color(0.9, 0.7, 0.3), short = "AmB"},
	"mushroom_brick": {name = "Mushroom Brick", color = Color(0.8, 0.7, 0.6), short = "MB"},
	# --- rare finds (owner, Nov 19: they came from bosses before)
	"heartwood": {name = "Root Tree Heartwood", color = Color(0.62, 0.3, 0.16), short = "Hw"},  ## chopping a Root Tree; the Copper Pickaxe needs one
	"tree_moss": {name = "Tree Moss", color = Color(0.36, 0.55, 0.26), short = "TM"},  ## peels off a Root Tree's bark when you chop it
	"bloomheart_core": {name = "Bloomheart Core", color = Color(1.0, 0.5, 0.8), short = "BC"},  ## now and then inside a giant mushroom
	"keeper_heartstone": {name = "Keeper's Heartstone", color = Color(1.0, 0.3, 0.3), short = "KH"},  ## the Iron King's drop (F988): Copper Pickaxe + this at the Anvil = Keeper's Pickaxe
	"bandage": {name = "Moss Bandage", stack = 20, color = Color(0.7, 0.75, 0.55), short = "Bn", kind = "food", hunger = 0, heal = 25, heal_time = 15.0},  ## heals 25 over 15 s (right-click; owner F655: 5 s was still too fast)
	# --- tools
	"pickaxe_stone": {name = "Stone Pickaxe", stack = 1, color = Color(0.7, 0.68, 0.62), short = "Pk", kind = "pickaxe", power = 10, tier = 0},
	"pickaxe_copper": {name = "Copper Pickaxe", stack = 1, color = Color(0.9, 0.55, 0.3), short = "Pk", kind = "pickaxe", power = 13, tier = 1},
	# Bronze (F697, owner Nov 25): halfway between copper and silver. Same tier as copper (same rock, durability, reload),
	# plus boost = +15% damage / block (Items.boost). Pickaxe and axe power 15 (copper 13, silver 17).
	"pickaxe_bronze": {name = "Bronze Pickaxe", stack = 1, color = Color(0.72, 0.55, 0.28), short = "Pk", kind = "pickaxe", power = 15, tier = 1, boost = 0.15},
	"pickaxe_silver": {name = "Silver Pickaxe", stack = 1, color = Color(0.85, 0.87, 0.92), short = "Pk", kind = "pickaxe", power = 17, tier = 2},
	# The Keeper's Pickaxe (owner Nov 19, F988): the Iron King's Heartstone set in a copper pickaxe. The only pickaxe that
	# breaks the border rock into Zone 2 (border = true; Zone 2 is not built yet). Digs like silver (tier 2), a bit harder.
	"pickaxe_keeper": {name = "Keeper's Pickaxe", stack = 1, color = Color(0.95, 0.4, 0.3), short = "Pk", kind = "pickaxe", power = 18, tier = 2, border = true},
	"tuber_seed": {name = "Tuber Seed", stack = 20, color = Color(0.7, 0.5, 0.3), short = "TS", kind = "seed"},  ## found in old chests; plant in a Farm Plot for Root Tubers
	"root_seed": {name = "Root Seed", stack = 20, color = Color(0.45, 0.3, 0.18), short = "Rs", kind = "seed"},  ## plant with the Mason's Shovel (owner, Nov 18)
	"masons_shovel": {name = "Mason's Shovel", stack = 1, color = Color(0.66, 0.62, 0.55), short = "Sh", kind = "shovel", tier = 0},  ## levels the ground (owner, Nov 17)
	"axe_stone": {name = "Stone Axe", stack = 1, color = Color(0.7, 0.68, 0.62), short = "Ax", kind = "axe", power = 10, tier = 0},
	"axe_copper": {name = "Copper Axe", stack = 1, color = Color(0.9, 0.55, 0.3), short = "Ax", kind = "axe", power = 13, tier = 1},
	"axe_bronze": {name = "Bronze Axe", stack = 1, color = Color(0.72, 0.55, 0.28), short = "Ax", kind = "axe", power = 15, tier = 1, boost = 0.15},
	"axe_silver": {name = "Silver Axe", stack = 1, color = Color(0.85, 0.87, 0.92), short = "Ax", kind = "axe", power = 17, tier = 2},
	"build_hammer": {name = "Build Hammer", stack = 1, color = Color(0.6, 0.5, 0.4), short = "Hm", kind = "hammer"},
	"lantern": {name = "Lantern", stack = 1, color = Color(1.0, 0.75, 0.4), short = "La", kind = "lantern"},
	"lantern_hip": {name = "Hip Lantern", stack = 1, color = Color(1.0, 0.76, 0.42), short = "HL", kind = "lantern"},  # F562: both hands free (F1189: full light since Dec 8)
	"lantern_back": {name = "Back Lantern", stack = 1, color = Color(1.0, 0.8, 0.45), short = "BL", kind = "lantern"},
	# --- stations (placed in the world)
	"campfire": {name = "Campfire", stack = 1, color = Color(1.0, 0.55, 0.2), short = "Fi", kind = "station"},
	"workbench": {name = "Workbench", stack = 1, color = Color(0.6, 0.45, 0.3), short = "Wk", kind = "station"},
	"smelter": {name = "Smelter", stack = 1, color = Color(0.7, 0.4, 0.3), short = "Sm", kind = "station"},
	"kiln": {name = "Charcoal Kiln", stack = 1, color = Color(0.62, 0.42, 0.32), short = "Ki", kind = "station"},
	"anvil": {name = "Anvil", stack = 1, color = Color(0.35, 0.35, 0.38), short = "An", kind = "station"},
	"armoury_bench": {name = "Armoury Bench", stack = 1, color = Color(0.55, 0.38, 0.24), short = "AB", kind = "station"},  ## all armour + shields (F894)
	"stone_oven": {name = "Stone Oven", stack = 1, color = Color(0.6, 0.45, 0.38), short = "SO", kind = "station"},  ## kitchen level 3 (owner, Nov 20)
	"cooking_pot": {name = "Cooking Pot", stack = 1, color = Color(0.85, 0.5, 0.3), short = "CP", kind = "station"},
	"tanning_rack": {name = "Tanning Rack", stack = 1, color = Color(0.6, 0.45, 0.3), short = "TR", kind = "station"},
	"masonry_table": {name = "Mason's Table", stack = 1, color = Color(0.6, 0.6, 0.6), short = "MT", kind = "station"},
	# Station extras (building polish spec §3): place within 4 m of their station to raise its level.
	"chopping_block": {name = "Chopping Block", stack = 1, color = Color(0.5, 0.36, 0.22), short = "CB", kind = "station"},
	"carpenters_vise": {name = "Carpenter's Vise", stack = 1, color = Color(0.55, 0.42, 0.3), short = "CV", kind = "station"},
	"tool_rack": {name = "Tool Rack", stack = 1, color = Color(0.5, 0.38, 0.26), short = "TR", kind = "station"},
	"chisel_rack": {name = "Chisel Rack", stack = 1, color = Color(0.55, 0.55, 0.55), short = "CR", kind = "station"},
	"stone_saw": {name = "Stone Saw", stack = 1, color = Color(0.62, 0.6, 0.58), short = "SS", kind = "station"},
	"bellows": {name = "Bellows", stack = 1, color = Color(0.45, 0.3, 0.2), short = "Be", kind = "station"},
	"grindstone": {name = "Grindstone", stack = 1, color = Color(0.58, 0.56, 0.53), short = "Gs", kind = "station"},
	"bed": {name = "Bed", stack = 1, color = Color(0.5, 0.35, 0.5), short = "Bd", kind = "station"},
	# Rune-taught things (progression doc 8 rune tables)
	"copper_drip_basin": {name = "Copper Drip Basin", stack = 1, color = Color(0.9, 0.55, 0.3), short = "DB", kind = "station"},
	"crystal_sconce": {name = "Crystal Sconce", stack = 5, color = Color(0.5, 0.8, 1.0), short = "Sc", kind = "station"},
	"crystal_torch": {name = "Crystal Torch", stack = 20, color = Color(0.45, 0.8, 1.0), short = "CT", kind = "station"},
	"glow_marker": {name = "Glow Marker", stack = 10, color = Color(1.0, 0.75, 0.3), short = "GM", kind = "station"},
	"twin_smelter": {name = "Twin Smelter", stack = 1, color = Color(0.75, 0.45, 0.35), short = "TS", kind = "station"},
	"training_dummy": {name = "Training Dummy", stack = 1, color = Color(0.75, 0.65, 0.45), short = "TD", kind = "station"},
	"chest_copper": {name = "Copper-bound Chest", stack = 1, color = Color(0.85, 0.55, 0.3), short = "CC", kind = "chest"},
	"crate_ore": {name = "Ore Crate", stack = 1, color = Color(0.5, 0.42, 0.35), short = "OC", kind = "chest"},
	"whetstone": {name = "Whetstone", color = Color(0.6, 0.62, 0.66), short = "Wh", kind = "tonic", tonic = {damage = 0.05}, seconds = 600.0},
	"bugbane_oil": {name = "Bugbane Oil", color = Color(0.5, 0.85, 0.35), short = "BO", kind = "tonic", tonic = {bugs = 0.15}, seconds = 600.0},
	# F1132 (owner, Dec 2): any 3 Rough gems at the Gem Bench. Hold still 5 s (a hit cancels) and you're home.
	"homing_stone": {name = "Homing Stone", stack = 10, color = Color(0.55, 0.8, 1.0), short = "HS", kind = "homing"},
	"war_horn": {name = "War Horn", stack = 1, color = Color(0.75, 0.6, 0.4), short = "WH", kind = "horn"},
	"spore_bomb": {name = "Spore Bomb", stack = 20, color = Color(0.6, 0.75, 0.4), short = "SB", kind = "throw"},
	"blasting_pod": {name = "Blasting Pod", stack = 20, color = Color(0.95, 0.45, 0.25), short = "BP", kind = "throw"},
	"spore_mask": {name = "Spore Mask", stack = 1, color = Color(0.55, 0.65, 0.45), short = "Mk", kind = "wear", slot = "head", armor = 1, look = "mask"},
	# --- clothes and armor (feedback F23): worn in the head/chest/legs/feet slots.
	# Each armor point soaks up 2% of damage (at most 60%).
	"cap_leather": {name = "Leather Cap", stack = 1, color = Color(0.55, 0.38, 0.24), short = "Cp", kind = "wear", slot = "head", armor = 2, look = "leather"},
	"tunic_leather": {name = "Leather Tunic", stack = 1, color = Color(0.5, 0.34, 0.22), short = "Tu", kind = "wear", slot = "chest", armor = 4, look = "leather"},
	"trousers_leather": {name = "Leather Trousers", stack = 1, color = Color(0.45, 0.32, 0.22), short = "Tr", kind = "wear", slot = "legs", armor = 3, look = "leather"},
	"boots_leather": {name = "Leather Boots", stack = 1, color = Color(0.4, 0.28, 0.18), short = "Bo", kind = "wear", slot = "feet", armor = 2, look = "leather"},
	# Studded set (F736, owner Dec 10): medium armour, leather with riveted copper plates, between leather and copper.
	"cap_studded": {name = "Studded Cap", stack = 1, color = Color(0.62, 0.4, 0.24), short = "SC", kind = "wear", slot = "head", armor = 3, look = "studded"},
	"jerkin_studded": {name = "Studded Jerkin", stack = 1, color = Color(0.6, 0.38, 0.22), short = "SJ", kind = "wear", slot = "chest", armor = 6, look = "studded"},
	"leggings_studded": {name = "Studded Leggings", stack = 1, color = Color(0.56, 0.36, 0.22), short = "SL", kind = "wear", slot = "legs", armor = 4, look = "studded"},
	"boots_studded": {name = "Studded Boots", stack = 1, color = Color(0.52, 0.34, 0.2), short = "SB", kind = "wear", slot = "feet", armor = 3, look = "studded"},
	"helm_copper": {name = "Copper Helm", stack = 1, color = Color(0.9, 0.55, 0.3), short = "He", kind = "wear", slot = "head", armor = 5, look = "copper"},
	"mail_copper": {name = "Copper Mail", stack = 1, color = Color(0.88, 0.52, 0.28), short = "Ma", kind = "wear", slot = "chest", armor = 9, look = "copper"},
	"greaves_copper": {name = "Copper Greaves", stack = 1, color = Color(0.85, 0.5, 0.28), short = "Gr", kind = "wear", slot = "legs", armor = 6, look = "copper"},
	"boots_copper": {name = "Copper-shod Boots", stack = 1, color = Color(0.8, 0.48, 0.26), short = "CB", kind = "wear", slot = "feet", armor = 4, look = "copper"},
	"helm_bronze": {name = "Bronze Helm", stack = 1, color = Color(0.72, 0.55, 0.28), short = "He", kind = "wear", slot = "head", armor = 6, look = "bronze"},
	"mail_bronze": {name = "Bronze Mail", stack = 1, color = Color(0.7, 0.53, 0.27), short = "Ma", kind = "wear", slot = "chest", armor = 10, look = "bronze"},
	"greaves_bronze": {name = "Bronze Greaves", stack = 1, color = Color(0.68, 0.51, 0.26), short = "Gr", kind = "wear", slot = "legs", armor = 7, look = "bronze"},
	"boots_bronze": {name = "Bronze Boots", stack = 1, color = Color(0.65, 0.49, 0.25), short = "BB", kind = "wear", slot = "feet", armor = 5, look = "bronze"},
	# --- backpacks (pack slot): open 10 more bag slots
	"satchel": {name = "Leather Satchel", stack = 1, color = Color(0.6, 0.42, 0.25), short = "Sa", kind = "pack"},
	"prospectors_lens": {name = "Prospector's Lens", stack = 1, color = Color(0.85, 0.9, 1.0), short = "Ln", kind = "lens"},
	"recipe_page": {name = "Old Recipe Page", color = Color(0.85, 0.78, 0.6), short = "Pg", kind = "page"},  ## any kind (old saves)
	# One page kind per thing it teaches, each with its own look (owner, Nov 19; icons: tools/art/make_page_icons.py).
	"cook_page": {name = "Cook's Page", color = Color(0.9, 0.7, 0.4), short = "Ck", kind = "page", page_of = "food"},
	"armour_page": {name = "Armourer's Page", color = Color(0.65, 0.7, 0.8), short = "Ar", kind = "page", page_of = "armour"},
	"weapon_page": {name = "Weaponsmith's Page", color = Color(0.85, 0.5, 0.42), short = "Wp", kind = "page", page_of = "weapon"},
	"tool_page": {name = "Toolmaker's Page", color = Color(0.6, 0.7, 0.45), short = "Tl", kind = "page", page_of = "tool"},
	"blueprint_page": {name = "Old Blueprint", color = Color(0.55, 0.68, 0.85), short = "Bp", kind = "page"},  ## teaches a ready-made building (F98)
	"scroll_mossgate": {name = "Moss Gate Recipe Scroll", color = Color(0.8, 0.62, 0.36), short = "Ms", kind = "page", teaches_recipe = "helm_bronze"},  ## Mossgate Hold's recipe stand: always the Bronze Helm (F844 step 5)
	"scroll_pell": {name = "Pell's Recipe Scroll", color = Color(0.66, 0.55, 0.36), short = "Pl", kind = "page", teaches_recipe = "greaves_bronze"},  ## Old Pell's Diggings' recipe stand (Pell's Last Dig): always the Bronze Greaves (F844)
	"scroll_mossprop": {name = "Root Mine Recipe Scroll", color = Color(0.5, 0.58, 0.36), short = "Mp", kind = "page", teaches_recipe = "crossbow_bronze"},  ## Mossprop Workings' recipe stand (the Top Hall): always the Bronze Crossbow (F844)
	"scroll_hald": {name = "Hald's Recipe Scroll", color = Color(0.62, 0.6, 0.56), short = "Hd", kind = "page", teaches_recipe = "mail_bronze"},  ## the Tomb of Hald Ironbrow's recipe stand: always the Bronze Mail (F844)
	"scroll_barrows": {name = "The Barrow Keeper's Recipe Scroll", color = Color(0.62, 0.6, 0.56), short = "Bw", kind = "page", teaches_recipe = "spear_bronze"},  ## the Quiet Barrows' recipe stand: always the Bronze Spear (F906)
	"scroll_brassgate": {name = "The Vault Captain's Recipe Scroll", color = Color(0.7, 0.6, 0.4), short = "Bg", kind = "page", teaches_recipe = "axe_bronze"},  ## the Brassgate Vault's recipe stand: always the Bronze Axe (F975)
	"scroll_shieldbearers": {name = "Sergeant Halfhelm's Recipe Scroll", color = Color(0.62, 0.56, 0.46), short = "Sb", kind = "page", teaches_recipe = "shield_bronze"},  ## the Hall of the Shieldbearers' recipe stand: always the Bronze Shield (F977)
	"scroll_orrin": {name = "Orrin Stonejaw's Recipe Scroll", color = Color(0.58, 0.52, 0.42), short = "Or", kind = "page", teaches_recipe = "sword_bronze"},  ## the Vigil of Orrin Stonejaw's recipe stand: always the Bronze Sword (F980)
	"scroll_emberdeep": {name = "Ember Deep Recipe Scroll", color = Color(0.6, 0.42, 0.3), short = "Em", kind = "page", teaches_recipe = "mace_bronze"},  ## Emberdeep Forge's recipe stand: always the Bronze Mace (F982)
	"scroll_hammerfall": {name = "Hammer Works Recipe Scroll", color = Color(0.62, 0.46, 0.34), short = "Hw", kind = "page", teaches_recipe = "mace_2h_bronze"},  ## the Hammerfall Works' recipe stand: always the Bronze Great Maul (F984)
	"scroll_cinderhold": {name = "Cinder Foundry Recipe Scroll", color = Color(0.58, 0.4, 0.3), short = "Cf", kind = "page", teaches_recipe = "axe_2h_bronze"},  ## Cinderhold Foundry's recipe stand: always the Bronze Great Axe (F988)
	"scroll_lampwick": {name = "Lamp Tunnel Recipe Scroll", color = Color(0.72, 0.58, 0.34), short = "Lw", kind = "page", teaches_recipe = "boots_bronze"},  ## Lampwick Drift's recipe stand (the Foreman's Office): always the Bronze Boots (F844)
	"watchtower_plans": {name = "Watchtower Plans", color = Color(0.62, 0.7, 0.82), short = "Wp", kind = "page", teaches = "stone_watchtower"},  ## always teaches the Stone Watchtower (its ruin's roof chest, F254)
	"outpost_plans": {name = "Outpost Plans", color = Color(0.62, 0.7, 0.82), short = "Op", kind = "page", teaches = "stone_outpost"},  ## always teaches the Stone Outpost (its ruin's tower roof chest)
	"rope_ladder": {name = "Rope Ladder", stack = 10, color = Color(0.75, 0.65, 0.45), short = "RL", kind = "station"},
	"gem_bench": {name = "Gem Bench", stack = 1, color = Color(0.45, 0.6, 0.75), short = "GB", kind = "station"},
	"rune_slab": {name = "Rune Slab", stack = 1, color = Color(0.5, 0.5, 0.6), short = "RS", kind = "station"},
	"farm_plot": {name = "Farm Plot", stack = 1, color = Color(0.35, 0.25, 0.15), short = "FP", kind = "station"},
	"drip_bucket": {name = "Drip Bucket", stack = 1, color = Color(0.45, 0.4, 0.35), short = "DB", kind = "station"},
	# --- weapons (combat doc 3). tier: 0 stone, 1 copper (and bronze, with boost), 2 silver
	"crossbow_stone": {name = "Wooden Crossbow", stack = 1, color = Color(0.6, 0.45, 0.3), short = "Xb", kind = "weapon", weapon = "crossbow", tier = 0},
	"crossbow_copper": {name = "Copper Crossbow", stack = 1, color = Color(0.9, 0.55, 0.3), short = "Xb", kind = "weapon", weapon = "crossbow", tier = 1},
	"crossbow_bronze": {name = "Bronze Crossbow", stack = 1, color = Color(0.72, 0.55, 0.28), short = "Xb", kind = "weapon", weapon = "crossbow", tier = 1, boost = 0.15},
	"crossbow_silver": {name = "Silver Crossbow", stack = 1, color = Color(0.85, 0.87, 0.92), short = "Xb", kind = "weapon", weapon = "crossbow", tier = 2},
	"bolt_stone": {name = "Stone-tip Bolt", color = Color(0.65, 0.6, 0.55), short = "Bs", kind = "ammo"},
	"bolt_metal": {name = "Metal-tip Bolt", color = Color(0.8, 0.6, 0.4), short = "Bm", kind = "ammo"},
	"bolt_thumper": {name = "Thumper Bolt", color = Color(0.5, 0.45, 0.4), short = "Bt", kind = "ammo"},
	"bolt_ember": {name = "Ember Bolt", color = Color(1.0, 0.4, 0.2), short = "Be", kind = "ammo"},
	"bolt_rime": {name = "Rime Bolt", color = Color(0.45, 0.75, 1.0), short = "Br", kind = "ammo"},
	"bolt_blight": {name = "Blight Bolt", color = Color(0.45, 0.95, 0.4), short = "Bb", kind = "ammo"},
	"bolt_glow": {name = "Glow Bolt", color = Color(0.6, 0.9, 1.0), short = "Bg", kind = "ammo"},
	"sword_stone": {name = "Stone Sword", stack = 1, color = Color(0.65, 0.63, 0.6), short = "Sw", kind = "weapon", weapon = "sword", tier = 0},
	"mace_stone": {name = "Stone Mace", stack = 1, color = Color(0.65, 0.63, 0.6), short = "Mc", kind = "weapon", weapon = "mace", tier = 0},
	"spear_stone": {name = "Stone Spear", stack = 1, color = Color(0.65, 0.63, 0.6), short = "Sp", kind = "weapon", weapon = "spear", tier = 0},
	"shield_stone": {name = "Wooden Shield", stack = 1, color = Color(0.65, 0.63, 0.6), short = "Sh", kind = "shield", weapon = "shield", tier = 0},
	"axe_2h_stone": {name = "Stone Great Axe", stack = 1, color = Color(0.65, 0.63, 0.6), short = "GA", kind = "weapon", weapon = "axe_2h", tier = 0},
	"mace_2h_stone": {name = "Stone Great Maul", stack = 1, color = Color(0.65, 0.63, 0.6), short = "GM", kind = "weapon", weapon = "mace_2h", tier = 0},
	"sword_copper": {name = "Copper Sword", stack = 1, color = Color(0.9, 0.55, 0.3), short = "Sw", kind = "weapon", weapon = "sword", tier = 1},
	"mace_copper": {name = "Copper Mace", stack = 1, color = Color(0.9, 0.55, 0.3), short = "Mc", kind = "weapon", weapon = "mace", tier = 1},
	"spear_copper": {name = "Copper Spear", stack = 1, color = Color(0.9, 0.55, 0.3), short = "Sp", kind = "weapon", weapon = "spear", tier = 1},
	"shield_copper": {name = "Copper Shield", stack = 1, color = Color(0.9, 0.55, 0.3), short = "Sh", kind = "shield", weapon = "shield", tier = 1},
	"axe_2h_copper": {name = "Copper Great Axe", stack = 1, color = Color(0.9, 0.55, 0.3), short = "GA", kind = "weapon", weapon = "axe_2h", tier = 1},
	"mace_2h_copper": {name = "Copper Great Maul", stack = 1, color = Color(0.9, 0.55, 0.3), short = "GM", kind = "weapon", weapon = "mace_2h", tier = 1},
	"sword_bronze": {name = "Bronze Sword", stack = 1, color = Color(0.72, 0.55, 0.28), short = "Sw", kind = "weapon", weapon = "sword", tier = 1, boost = 0.15},
	"mace_bronze": {name = "Bronze Mace", stack = 1, color = Color(0.72, 0.55, 0.28), short = "Mc", kind = "weapon", weapon = "mace", tier = 1, boost = 0.15},
	"spear_bronze": {name = "Bronze Spear", stack = 1, color = Color(0.72, 0.55, 0.28), short = "Sp", kind = "weapon", weapon = "spear", tier = 1, boost = 0.15},
	"shield_bronze": {name = "Bronze Shield", stack = 1, color = Color(0.72, 0.55, 0.28), short = "Sh", kind = "shield", weapon = "shield", tier = 1, boost = 0.15},
	"axe_2h_bronze": {name = "Bronze Great Axe", stack = 1, color = Color(0.72, 0.55, 0.28), short = "GA", kind = "weapon", weapon = "axe_2h", tier = 1, boost = 0.15},
	"mace_2h_bronze": {name = "Bronze Great Maul", stack = 1, color = Color(0.72, 0.55, 0.28), short = "GM", kind = "weapon", weapon = "mace_2h", tier = 1, boost = 0.15},
	"sword_silver": {name = "Silver Sword", stack = 1, color = Color(0.85, 0.87, 0.92), short = "Sw", kind = "weapon", weapon = "sword", tier = 2},
	"mace_silver": {name = "Silver Mace", stack = 1, color = Color(0.85, 0.87, 0.92), short = "Mc", kind = "weapon", weapon = "mace", tier = 2},
	"spear_silver": {name = "Silver Spear", stack = 1, color = Color(0.85, 0.87, 0.92), short = "Sp", kind = "weapon", weapon = "spear", tier = 2},
	"shield_silver": {name = "Silver Shield", stack = 1, color = Color(0.85, 0.87, 0.92), short = "Sh", kind = "shield", weapon = "shield", tier = 2},
	"axe_2h_silver": {name = "Silver Great Axe", stack = 1, color = Color(0.85, 0.87, 0.92), short = "GA", kind = "weapon", weapon = "axe_2h", tier = 2},
	"mace_2h_silver": {name = "Silver Great Maul", stack = 1, color = Color(0.85, 0.87, 0.92), short = "GM", kind = "weapon", weapon = "mace_2h", tier = 2},
	# --- storage (placed in the world)
	"chest_small": {name = "Chest", stack = 1, color = Color(0.55, 0.38, 0.22), short = "Ch", kind = "chest"},
	"barrel": {name = "Storage Barrel", stack = 1, color = Color(0.5, 0.34, 0.2), short = "Ba", kind = "chest"},  # one row (owner, Nov 17)
	"chest_stone": {name = "Stone Chest", stack = 1, color = Color(0.55, 0.55, 0.55), short = "SC", kind = "chest"},
}

## Dishes and drinks are added from Foods (one list for food data).
static var _all := {}


static func _data() -> Dictionary:
	if _all.is_empty():
		_all = DATA.duplicate()
		_all.merge(DungeonKeys.item_data())  # dungeon keys (owner, Nov 20, F237)
		_all.merge(Quest.item_data())  # the king's pages (F1130)
		for r in RuneSlab.RUNES:  # runes found while exploring, carved at the Rune Slab
			var colour := RuneSlab.colour_of(r)
			_all["rune_" + r] = {name = "%s Rune (%s)" % [colour.capitalize(), RuneSlab.COLOURS[colour].capitalize()],
				color = {"ochre": Color(0.8, 0.6, 0.25), "crimson": Color(0.85, 0.2, 0.25), "cobalt": Color(0.2, 0.35, 0.85), "verdant": Color(0.3, 0.8, 0.35)}[colour],
				short = "R" + r.right(2), kind = "rune"}
		for g in Gems.NORMAL:  # 9 gems x Rough / Cut / Polished (docs/design/gems.md)
			for lv in range(1, Gems.MAX_LEVEL + 1):
				var key := Gems.with_level(g, lv)
				_all["gem_" + key] = {name = Gems.full_name(key), color = Gems.NORMAL[g].color, short = "G" + g.left(1).to_upper() + str(lv), kind = "gem", stack = 20, gem_level = lv}
		for g in Gems.EPIC:
			_all["gem_" + g] = {name = Gems.EPIC[g].name, color = Gems.EPIC[g].color, short = "E" + g.left(1).to_upper(), kind = "gem", stack = 5}
		for r in Recipes.LIST:  # a named page always teaches the same copper/bronze recipe, and its name says which (owner, Nov 19, F237)
			if Recipes.LIST[r].unlock is String and Recipes.LIST[r].unlock in ["ruin", "dungeon"] and Recipes.LIST[r].station in ["anvil", "armoury_bench"]:
				var pg: String = Recipes.PAGE_OF_KIND[Recipes.page_kind(r)]
				_all["page_" + r] = DATA[pg].merged({name = "%s: %s" % [DATA[pg].name, display_name(Recipes.LIST[r].output)], recipe = r, icon_of = pg}, true)
		for id in Foods.DISHES:
			var f: Dictionary = Foods.DISHES[id]
			_all[id] = {name = f.name, stack = 20, color = f.get("color", Color(0.9, 0.7, 0.4)), short = f.get("short", "Fd"),
				kind = "drink" if f.get("drink", false) else "food", hunger = f.get("hunger", 0), thirst = f.get("thirst", 0), buff = id}
	return _all


static func exists(id: String) -> bool:
	return _data().has(id)


static func info(id: String) -> Dictionary:
	return _data().get(id, {})


static func stack_size(id: String) -> int:
	return info(id).get("stack", ItemWeights.default_stack(id))  # (by kind since F793: stone 50, food 20...)


static func display_name(id: String) -> String:
	return info(id).get("name", id)


static func color(id: String) -> Color:
	return info(id).get("color", Color.MAGENTA)


static func short_label(id: String) -> String:
	return info(id).get("short", id.left(2))


## Folder with one picture per item: res://assets/icons/<item id>.png (made by tools/asset_forge/icons.py).
const ICON_DIR := "res://assets/icons/"
static var _icons := {}


## The item's picture, or null if it has none yet (then show color + short label instead).
static func icon(id: String) -> Texture2D:
	if not _icons.has(id):
		var key:=str(info(id).get("icon_of",id))
		var path := ICON_DIR + key + ".png"  # (a dungeon page uses its kind's picture)
		if preload("res://src/art/tier_gear.gd").includes(key):
			path=ICON_DIR+"equipment/"+key+".res"
		if not ResourceLoader.exists(path) and id.begins_with("rune_"):
			path = ICON_DIR + "rune_" + id.split("_")[1] + ".png"  # all runes of one colour share a picture
		_icons[id] = load(path) if ResourceLoader.exists(path) else null
	return _icons[id]


static func kind(id: String) -> String:
	return info(id).get("kind", "material")


## Pickaxe strength (×10 scale: stone pickaxe = 10). 0 = not a pickaxe.
static func dig_power(id: String) -> int:
	return info(id).power if kind(id) == "pickaxe" else 0


## Tool tier: 0 stone, 1 copper, 2 silver, ... -1 = not a tool.
static func tier(id: String) -> int:
	return info(id).get("tier", -1)


## Extra strength on top of the tier: 0.15 = +15% damage (and +5% shield block, Combat.boost_block).
## Bronze has it: copper's tier, halfway to silver (F697, owner Nov 25).
static func boost(id: String) -> float:
	return info(id).get("boost", 0.0)


## Which of two items is the better one: tier, then boost (a Bronze Shield beats a Copper Shield).
static func rank(id: String) -> float:
	return tier(id) + boost(id)


## Seconds of lantern light one of this item gives. 0 = not fuel.
static func fuel_seconds(id: String) -> float:
	return info(id).get("fuel", 0.0)


static func ids() -> Array:
	return _data().keys()
