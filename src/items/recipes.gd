class_name Recipes
## Every recipe (progression doc sections 1.6, 3.2, 4, 5.4, 6, 10.2).
## Each recipe: station, inputs {item: count}, output item + count, seconds (0 = instant),
## unlock = the items that make it appear when first picked up ([] = known from the start),
##          or "rune"/"ruin"/"dungeon" (taught by a rune, a ruin page, or only its own named page: bronze, F697).
## "water" in the doc means 1 water_bucket here (a clean waterskin sip comes later).

const HAND := "hand"

const LIST := {
	# --- by hand (bag menu)
	# Your first tool, made from what's lying in the starting room (feedback F11). The lantern lies on the floor (owner, Nov 22).
	"pickaxe_stone": {station = HAND, inputs = {stone = 3, rootwood = 2}, output = "pickaxe_stone", count = 1, unlock = []},
	# A stick with a blue crystal on top: cheap light to mark your way (owner F177).
	"crystal_torch": {station = HAND, inputs = {rootwood = 1, crystal_blue = 1}, output = "crystal_torch", count = 2, unlock = ["crystal_blue"]},
	"rope":{station = HAND, inputs = {fiber = 3}, output = "rope", count = 1, unlock = []},
	"campfire": {station = HAND, inputs = {stone = 5, rootwood = 3}, output = "campfire", count = 1, unlock = []},
	"workbench": {station = HAND, inputs = {rootwood = 10, stone = 6}, output = "workbench", count = 1, unlock = []},
	# Rope from cave spiders' silk (owner, Nov 19): the other way to rope.
	"rope_silk": {station = HAND, inputs = {spider_silk = 2}, output = "rope", count = 1, unlock = ["spider_silk"]},
	# A Moss Bandage: right-click it to heal a little.
	"bandage": {station = HAND, inputs = {tree_moss = 5, fiber = 10}, output = "bandage", count = 1, unlock = ["tree_moss"]},
	# Spore Powder, ground from spore truffles by hand (for spore bombs, bugbane oil and the spore mask).
	"spore_powder": {station = HAND, inputs = {spore_truffle = 1}, output = "spore_powder", count = 2, unlock = ["spore_truffle"]},
	"drink_bellcap_juice": {station = HAND, inputs = {bellcap = 2}, output = "drink_bellcap_juice", count = 1, unlock = ["bellcap"]},
	# --- workbench
	"plank_root": {station = "workbench", inputs = {rootwood = 1}, output = "plank_root", count = 2, unlock = []},
	"plank_mushroom": {station = "workbench", inputs = {mushroom_wood = 1}, output = "plank_mushroom", count = 2, unlock = ["mushroom_wood"]},
	"masons_shovel": {station = "workbench", inputs = {stone = 4, rootwood = 3}, output = "masons_shovel", count = 1, unlock = []},
	"axe_stone": {station = "workbench", inputs = {stone = 3, rootwood = 2, rope = 2}, output = "axe_stone", count = 1, unlock = []},
	"build_hammer": {station = "workbench", inputs = {stone = 3, rootwood = 2}, output = "build_hammer", count = 1, unlock = []},
	"bed": {station = "workbench", inputs = {plank_root = 6, tree_moss = 4, leather = 2}, output = "bed", count = 1, unlock = []},
	"tanning_rack": {station = "workbench", inputs = {plank_root = 6, rope = 4}, output = "tanning_rack", count = 1, unlock = ["wing_leather"]},  # bats' wing leather (F398)
	"smelter": {station = "workbench", inputs = {stone = 20, clay = 15}, output = "smelter", count = 1, unlock = ["copper_ore"]},
	"kiln": {station = "workbench", inputs = {stone = 15, clay = 8}, output = "kiln", count = 1, unlock = ["clay"]},
	"stone_oven": {station = "workbench", inputs = {stone = 20, clay = 10, plank_root = 2}, output = "stone_oven", count = 1, unlock = ["clay"]},  # kitchen level 3
	"farm_plot": {station = "workbench", inputs = {dirt = 10, moss = 5, plank_root = 4}, output = "farm_plot", count = 1, unlock = ["glowcap", "hollowcap", "bellcap", "root_tuber"]},
	"barrel": {station = "workbench", inputs = {plank_root = 6, rope = 1}, output = "barrel", count = 1, unlock = []},
	"chest_small": {station = "workbench", inputs = {plank_root = 8, rope = 2}, output = "chest_small", count = 1, unlock = []},
	"chest_stone": {station = "workbench", inputs = {cut_stone = 10, copper_ingot = 2}, output = "chest_stone", count = 1, unlock = ["cut_stone"]},
	"drip_bucket": {station = "workbench", inputs = {plank_root = 4, rope = 1}, output = "drip_bucket", count = 1, unlock = []},
	"rune_slab": {station = "workbench", inputs = {stone = 15, cut_stone = 5}, output = "rune_slab", count = 1, unlock = ["rune_*"]},  # any rune you find (F399)
	"gem_bench": {station = "workbench", inputs = {plank_root = 8, copper_ingot = 4, crystal_blue = 2}, output = "gem_bench", count = 1,
		unlock = ["gem_ember", "gem_rime", "gem_blight", "gem_leech", "gem_jolt", "gem_swift", "gem_bulwark", "gem_keen", "gem_burrow"]},
	# The Armoury Bench (owner, Nov 25, F894): ALL armour and shields are made on it. Cheap, so it comes early: it shows
	# up once you have leather (old saves too, as they have seen leather already).
	"armoury_bench": {station = "workbench", inputs = {plank_root = 8, leather = 3}, output = "armoury_bench", count = 1, unlock = ["leather"]},
	"anvil": {station = "workbench", inputs = {stone = 10, copper_ingot = 30}, output = "anvil", count = 1, unlock = ["copper_ingot"]},
	"cooking_pot": {station = "workbench", inputs = {copper_ingot = 4, stone = 4}, output = "cooking_pot", count = 1, unlock = ["copper_ingot"]},
	# The Mason's Table makes stone/brick building pieces, so it's early (no copper any more).
	"masonry_table": {station = "workbench", inputs = {stone = 12, plank_root = 4}, output = "masonry_table", count = 1, unlock = []},
	# Station extras (building polish spec §3): each one placed near its station raises its level.
	"chopping_block": {station = "workbench", inputs = {rootwood = 6, stone = 2}, output = "chopping_block", count = 1, unlock = []},
	"carpenters_vise": {station = "workbench", inputs = {plank_root = 8, copper_ingot = 1}, output = "carpenters_vise", count = 1, unlock = []},
	"tool_rack": {station = "workbench", inputs = {plank_root = 6, rope = 3}, output = "tool_rack", count = 1, unlock = []},  # copper-free: Workbench level 3 before copper (F115)
	"chisel_rack": {station = "masonry_table", inputs = {cut_stone = 6, plank_root = 4}, output = "chisel_rack", count = 1, unlock = []},
	"stone_saw": {station = "masonry_table", inputs = {cut_stone = 8, copper_ingot = 2}, output = "stone_saw", count = 1, unlock = []},
	"bellows": {station = "anvil", inputs = {leather = 3, plank_root = 4}, output = "bellows", count = 1, unlock = []},
	"grindstone": {station = "anvil", inputs = {cut_stone = 6, plank_root = 4, copper_ingot = 2}, output = "grindstone", count = 1, unlock = []},
	# Clothes and a backpack (feedback F23): leather from the tanning rack. Clothes are made on the Armoury Bench (F894).
	"cap_leather": {station = "armoury_bench", inputs = {leather = 20, fiber = 2}, output = "cap_leather", count = 1, unlock = ["leather"]},
	"tunic_leather": {station = "armoury_bench", inputs = {leather = 20, rope = 1}, output = "tunic_leather", count = 1, unlock = ["leather"]},
	"trousers_leather": {station = "armoury_bench", inputs = {leather = 20, rope = 1}, output = "trousers_leather", count = 1, unlock = ["leather"]},
	"boots_leather": {station = "armoury_bench", inputs = {leather = 20, fiber = 2}, output = "boots_leather", count = 1, unlock = ["leather"]},
	# Studded set (F736, owner Dec 10): medium armour, known once you have a copper ingot.
	"cap_studded": {station = "armoury_bench", inputs = {leather = 15, copper_ingot = 6}, output = "cap_studded", count = 1, unlock = ["copper_ingot"]},
	"jerkin_studded": {station = "armoury_bench", inputs = {leather = 15, copper_ingot = 10}, output = "jerkin_studded", count = 1, unlock = ["copper_ingot"]},
	"leggings_studded": {station = "armoury_bench", inputs = {leather = 15, copper_ingot = 8}, output = "leggings_studded", count = 1, unlock = ["copper_ingot"]},
	"boots_studded": {station = "armoury_bench", inputs = {leather = 15, copper_ingot = 6}, output = "boots_studded", count = 1, unlock = ["copper_ingot"]},
	"satchel": {station = "workbench", inputs = {leather = 4, rope = 2}, output = "satchel", count = 1, unlock = ["leather"]},
	# --- kiln (F32): wood → coal. Also runs by itself from a chest within 5 m (AutoSmelt).
	"coal": {station = "kiln", inputs = {rootwood = 2}, output = "coal", count = 1, seconds = 20, unlock = []},
	# --- smelter (needs wood fuel; times from doc 4.2)
	"copper_ingot": {station = "smelter", inputs = {copper_ore = 2}, output = "copper_ingot", count = 1, seconds = 20, fuel = 1, unlock = ["copper_ore"]},
	"copper_from_scrap": {station = "smelter", inputs = {rusty_scrap = 3}, output = "copper_ingot", count = 1, seconds = 20, fuel = 1, unlock = ["rusty_scrap"]},
	"copper_from_guard_scrap": {station = "smelter", inputs = {copper_scrap = 2}, output = "copper_ingot", count = 1, seconds = 15, fuel = 1, unlock = ["copper_scrap"]},
	"bronze_from_golem_scrap": {station = "smelter", inputs = {bronze_scrap = 2}, output = "bronze_ingot", count = 1, seconds = 15, fuel = 1, unlock = ["bronze_scrap"]},  # (F1309)
	"tin_ingot": {station = "smelter", inputs = {tin_ore = 2}, output = "tin_ingot", count = 1, seconds = 20, fuel = 1, unlock = ["tin_ore"]},  # F894: like copper
	"silver_ingot": {station = "smelter", inputs = {silver_ore = 2}, output = "silver_ingot", count = 1, seconds = 30, fuel = 1, unlock = ["silver_ore"]},
	"clay_brick": {station = "smelter", inputs = {clay = 2}, output = "clay_brick", count = 2, seconds = 10, fuel = 1, unlock = ["clay"]},
	"lantern_lens": {station = "smelter", inputs = {crystal_blue = 3, clay = 1}, output = "lantern_lens", count = 1, seconds = 30, fuel = 1, unlock = ["crystal_blue"]},
	# --- anvil
	# Copper gear is found, not known (owner, Nov 19): each piece needs its own page. Copper tools come from ruin
	# pages, copper armour and weapons from named pages in the ruins' main chests (owner, Nov 24, F844: RUIN_COPPER). The Copper
	# Pickaxe needs Root Tree Heartwood (owner, Nov 19: it came from the Keeper boss before).
	"bronze_ingot": {station = "anvil", inputs = {copper_ingot = 3, tin_ingot = 1}, output = "bronze_ingot", count = 4, unlock = ["tin_ingot"]},  # F894: bronze is mostly copper
	"helm_copper": {station = "armoury_bench", inputs = {copper_ingot = 30, leather = 10}, output = "helm_copper", count = 1, unlock = "ruin"},
	"mail_copper": {station = "armoury_bench", inputs = {copper_ingot = 30, leather = 10}, output = "mail_copper", count = 1, unlock = "ruin"},
	"greaves_copper": {station = "armoury_bench", inputs = {copper_ingot = 30, leather = 10}, output = "greaves_copper", count = 1, unlock = "ruin"},
	"boots_copper": {station = "armoury_bench", inputs = {copper_ingot = 30, leather = 10}, output = "boots_copper", count = 1, unlock = "ruin"},
	"axe_copper": {station = "anvil", inputs = {copper_ingot = 15, plank_root = 3, leather = 1}, output = "axe_copper", count = 1, unlock = "ruin"},
	"pickaxe_copper": {station = "anvil", inputs = {copper_ingot = 15, plank_root = 4, leather = 2, heartwood = 1}, output = "pickaxe_copper", count = 1, unlock = ["heartwood"]},
	"axe_silver": {station = "anvil", inputs = {silver_ingot = 6, plank_mushroom = 3, chitin_plate = 2}, output = "axe_silver", count = 1, unlock = ["silver_ingot"]},
	"pickaxe_silver": {station = "anvil", inputs = {silver_ingot = 8, plank_mushroom = 4, chitin_plate = 2, bloomheart_core = 1}, output = "pickaxe_silver", count = 1, unlock = ["bloomheart_core"]},
	"pickaxe_keeper": {station = "anvil", inputs = {pickaxe_copper = 1, keeper_heartstone = 1}, output = "pickaxe_keeper", count = 1, unlock = ["keeper_heartstone"]},  # F988: the Iron King's prize
	# --- weapons. STARTING VALUES (the design docs had no weapon recipes yet): tune in play-testing.
	"sword_stone": {station = "workbench", inputs = {stone = 5, rootwood = 2, rope = 1}, output = "sword_stone", count = 1, unlock = []},
	"mace_stone": {station = "workbench", inputs = {stone = 6, rootwood = 2, rope = 1}, output = "mace_stone", count = 1, unlock = []},
	"spear_stone": {station = "workbench", inputs = {stone = 3, rootwood = 3, rope = 2}, output = "spear_stone", count = 1, unlock = []},
	"shield_stone": {station = "workbench", inputs = {plank_root = 6, rope = 2}, output = "shield_stone", count = 1, unlock = []},  # (F958, owner Nov 28: the first shield is at the Workbench, for the bats early on)
	"axe_2h_stone": {station = "workbench", inputs = {stone = 8, rootwood = 3, rope = 2}, output = "axe_2h_stone", count = 1, unlock = []},
	"mace_2h_stone": {station = "workbench", inputs = {stone = 10, rootwood = 3, rope = 2}, output = "mace_2h_stone", count = 1, unlock = []},
	"sword_copper": {station = "anvil", inputs = {copper_ingot = 30, plank_root = 2, leather = 1}, output = "sword_copper", count = 1, unlock = "ruin"},
	"sword_silver": {station = "anvil", inputs = {silver_ingot = 5, plank_mushroom = 2, chitin_plate = 1}, output = "sword_silver", count = 1, unlock = ["silver_ingot"]},
	"mace_copper": {station = "anvil", inputs = {copper_ingot = 30, plank_root = 2, leather = 1}, output = "mace_copper", count = 1, unlock = "ruin"},
	"mace_silver": {station = "anvil", inputs = {silver_ingot = 6, plank_mushroom = 2, chitin_plate = 1}, output = "mace_silver", count = 1, unlock = ["silver_ingot"]},
	"spear_copper": {station = "anvil", inputs = {copper_ingot = 30, plank_root = 3, leather = 1}, output = "spear_copper", count = 1, unlock = "ruin"},
	"spear_silver": {station = "anvil", inputs = {silver_ingot = 4, plank_mushroom = 3, chitin_plate = 1}, output = "spear_silver", count = 1, unlock = ["silver_ingot"]},
	"shield_copper": {station = "armoury_bench", inputs = {copper_ingot = 30, plank_root = 4, leather = 2}, output = "shield_copper", count = 1, unlock = "ruin"},
	"shield_silver": {station = "armoury_bench", inputs = {silver_ingot = 5, plank_mushroom = 4, chitin_plate = 2}, output = "shield_silver", count = 1, unlock = ["silver_ingot"]},
	"axe_2h_copper": {station = "anvil", inputs = {copper_ingot = 30, plank_root = 3, leather = 2}, output = "axe_2h_copper", count = 1, unlock = "ruin"},
	"axe_2h_silver": {station = "anvil", inputs = {silver_ingot = 8, plank_mushroom = 3, chitin_plate = 2}, output = "axe_2h_silver", count = 1, unlock = ["silver_ingot"]},
	"mace_2h_copper": {station = "anvil", inputs = {copper_ingot = 30, plank_root = 3, leather = 2}, output = "mace_2h_copper", count = 1, unlock = "ruin"},
	"mace_2h_silver": {station = "anvil", inputs = {silver_ingot = 9, plank_mushroom = 3, chitin_plate = 2}, output = "mace_2h_silver", count = 1, unlock = ["silver_ingot"]},
	# Crossbows and bolts (combat doc 3.6; "starting idea" recipes, tune in play-testing).
	"crossbow_stone": {station = "workbench", inputs = {plank_root = 4, rope = 3, stone = 4}, output = "crossbow_stone", count = 1, unlock = ["rope"]},
	"crossbow_copper": {station = "anvil", inputs = {copper_ingot = 30, plank_root = 3, rope = 2}, output = "crossbow_copper", count = 1, unlock = "ruin"},
	# Bronze (F697 step 4, owner Nov 25): copper's amounts with Bronze Ingots, halfway between copper and silver.
	# unlock = "dungeon": only a named page teaches it (never a random ruin page). Step 5 puts one on each dungeon's
	# recipe stand (the Pickaxe page in Mossgate's big chest).
	"helm_bronze": {station = "armoury_bench", inputs = {bronze_ingot = 30, leather = 10}, output = "helm_bronze", count = 1, unlock = "dungeon"},
	"mail_bronze": {station = "armoury_bench", inputs = {bronze_ingot = 30, leather = 10}, output = "mail_bronze", count = 1, unlock = "dungeon"},
	"greaves_bronze": {station = "armoury_bench", inputs = {bronze_ingot = 30, leather = 10}, output = "greaves_bronze", count = 1, unlock = "dungeon"},
	"boots_bronze": {station = "armoury_bench", inputs = {bronze_ingot = 30, leather = 10}, output = "boots_bronze", count = 1, unlock = "dungeon"},
	"shield_bronze": {station = "armoury_bench", inputs = {bronze_ingot = 30, plank_root = 4, leather = 2}, output = "shield_bronze", count = 1, unlock = "dungeon"},
	"crossbow_bronze": {station = "anvil", inputs = {bronze_ingot = 30, plank_root = 3, rope = 2}, output = "crossbow_bronze", count = 1, unlock = "dungeon"},
	"spear_bronze": {station = "anvil", inputs = {bronze_ingot = 30, plank_root = 3, leather = 1}, output = "spear_bronze", count = 1, unlock = "dungeon"},
	"axe_bronze": {station = "anvil", inputs = {bronze_ingot = 15, plank_root = 3, leather = 1}, output = "axe_bronze", count = 1, unlock = "dungeon"},
	"sword_bronze": {station = "anvil", inputs = {bronze_ingot = 30, plank_root = 2, leather = 1}, output = "sword_bronze", count = 1, unlock = "dungeon"},
	"mace_bronze": {station = "anvil", inputs = {bronze_ingot = 30, plank_root = 2, leather = 1}, output = "mace_bronze", count = 1, unlock = "dungeon"},
	"axe_2h_bronze": {station = "anvil", inputs = {bronze_ingot = 30, plank_root = 3, leather = 2}, output = "axe_2h_bronze", count = 1, unlock = "dungeon"},
	"mace_2h_bronze": {station = "anvil", inputs = {bronze_ingot = 30, plank_root = 3, leather = 2}, output = "mace_2h_bronze", count = 1, unlock = "dungeon"},
	"pickaxe_bronze": {station = "anvil", inputs = {bronze_ingot = 15, plank_root = 4, leather = 2}, output = "pickaxe_bronze", count = 1, unlock = "dungeon"},
	"crossbow_silver": {station = "anvil", inputs = {silver_ingot = 4, plank_mushroom = 3, spider_silk = 1}, output = "crossbow_silver", count = 1, unlock = ["silver_ingot"]},
	"bolt_stone": {station = "workbench", inputs = {plank_root = 1, stone = 2}, output = "bolt_stone", count = 10, unlock = ["rope"]},
	"bolt_metal": {station = "anvil", inputs = {plank_root = 1, copper_ingot = 1}, output = "bolt_metal", count = 10, unlock = ["copper_ingot"]},
	"bolt_thumper": {station = "workbench", inputs = {plank_root = 1, stone = 2, rope = 1}, output = "bolt_thumper", count = 10, unlock = ["rope"]},
	"bolt_ember": {station = "workbench", inputs = {bolt_metal = 10, crystal_red = 1}, output = "bolt_ember", count = 10, unlock = ["crystal_red"]},
	"bolt_rime": {station = "workbench", inputs = {bolt_metal = 10, crystal_blue = 2}, output = "bolt_rime", count = 10, unlock = ["bolt_metal"]},
	"bolt_blight": {station = "workbench", inputs = {bolt_metal = 10, venom_sac = 1}, output = "bolt_blight", count = 10, unlock = ["venom_sac"]},
	"bolt_glow": {station = "workbench", inputs = {plank_root = 1, crystal_blue = 1}, output = "bolt_glow", count = 10, unlock = ["rope"]},
	# Taught by runes (progression doc 8). unlock = "rune": you learn it by carving the rune.
	"crystal_sconce": {station = "workbench", inputs = {stone = 4, crystal_blue = 2}, output = "crystal_sconce", count = 1, unlock = "rune"},
	"rope_ladder": {station = "workbench", inputs = {rope = 10, plank_root = 2}, output = "rope_ladder", count = 1, unlock = "rune"},
	"blasting_pod": {station = "workbench", inputs = {glow_gland = 1, crystal_red = 1, clay = 2}, output = "blasting_pod", count = 2, unlock = "rune"},
	"glow_marker": {station = "workbench", inputs = {plank_mushroom = 2, crystal_amber = 1}, output = "glow_marker", count = 3, unlock = "rune"},
	"prospectors_lens": {station = "anvil", inputs = {silver_ingot = 1, crystal_white = 1, bat_fang = 1}, output = "prospectors_lens", count = 1, unlock = "rune"},
	"training_dummy": {station = "workbench", inputs = {plank_root = 4, fiber = 6, wing_leather = 1}, output = "training_dummy", count = 1, unlock = "rune"},
	"whetstone": {station = "workbench", inputs = {stone = 4, copper_ingot = 1}, output = "whetstone", count = 2, unlock = "rune"},
	"spore_bomb": {station = "workbench", inputs = {spore_powder = 2, glow_gland = 1, rope = 1}, output = "spore_bomb", count = 3, unlock = "rune"},
	"bugbane_oil": {station = "campfire", level = 2, inputs = {venom_sac = 1, spore_powder = 2, mushroom_flesh = 1}, output = "bugbane_oil", count = 2, seconds = 20, unlock = "rune"},
	"war_horn": {station = "anvil", inputs = {chitin_plate = 1, silver_ingot = 2, wing_leather = 2}, output = "war_horn", count = 1, unlock = "rune"},
	"ruin_style": {station = "masonry_table", inputs = {stone = 3, clay = 1}, output = "ancient_brick", count = 2, unlock = "rune"},
	"chest_copper": {station = "anvil", inputs = {plank_root = 10, copper_ingot = 6}, output = "chest_copper", count = 1, unlock = "rune"},
	"crate_ore": {station = "anvil", inputs = {plank_root = 12, copper_ingot = 4}, output = "crate_ore", count = 1, unlock = "rune"},
	"mushroom_style": {station = "masonry_table", inputs = {mushroom_flesh = 2, sporestone = 1}, output = "mushroom_brick", count = 3, unlock = "rune"},
	"twin_smelter": {station = "anvil", inputs = {silver_ingot = 4, clay = 10, sporestone = 10}, output = "twin_smelter", count = 1, unlock = "rune"},
	"copper_drip_basin": {station = "anvil", inputs = {copper_ingot = 4, plank_root = 2}, output = "copper_drip_basin", count = 1, unlock = "rune"},
	"drink_moss_ale": {station = "campfire", level = 2, inputs = {root_tuber = 3, hollowcap = 1, water_bucket = 2}, output = "drink_moss_ale", count = 3, seconds = 30, unlock = "rune"},
	"drink_spore_mead": {station = "campfire", level = 2, inputs = {spore_truffle = 2, ember_morel = 1, water_bucket = 2}, output = "drink_spore_mead", count = 3, seconds = 30, unlock = "rune"},
	"spore_mask": {station = "armoury_bench", inputs = {leather = 2, spore_powder = 3, fiber = 4}, output = "spore_mask", count = 1, unlock = "rune"},
	# A spare hand lantern needs copper (owner, Nov 22: you find your first one in the starting room).
	"lantern": {station = "workbench", inputs = {copper_ingot = 2, rootwood = 1, crystal_blue = 1}, output = "lantern", count = 1, unlock = ["copper_ingot"]},
	"lantern_hip": {station = "workbench", inputs = {stone = 2, rootwood = 1, crystal_blue = 1, leather = 2, rope = 2}, output = "lantern_hip", count = 1, unlock = ["leather"]},  # F562
	"lantern_back": {station = "anvil", inputs = {copper_ingot = 4, leather = 2, lantern_lens = 1, rope = 2}, output = "lantern_back", count = 1, unlock = ["copper_ingot"]},
	# --- masonry table
	"cut_stone": {station = "masonry_table", inputs = {stone = 2}, output = "cut_stone", count = 1, unlock = []},
	"mortar": {station = "masonry_table", inputs = {stone = 2, clay = 2}, output = "mortar", count = 1, unlock = ["clay"]},  # holds Stonehold and Hearthbrick together (Nov 20)
	"cut_marble": {station = "masonry_table", inputs = {marble = 2}, output = "cut_marble", count = 1, unlock = ["marble"]},
	"sporestone_block": {station = "masonry_table", inputs = {sporestone = 2}, output = "sporestone_block", count = 1, unlock = ["sporestone"]},
	"amber_block": {station = "masonry_table", inputs = {amberrock = 2}, output = "amber_block", count = 1, unlock = ["amberrock"]},
	"mushroom_brick": {station = "masonry_table", inputs = {mushroom_flesh = 2, clay = 1}, output = "mushroom_brick", count = 2, unlock = ["mushroom_flesh"]},
	# --- campfire (10 s)
	"dish_glowcap_skewer": {station = "campfire", inputs = {glowcap = 2}, output = "dish_glowcap_skewer", count = 1, seconds = 10, unlock = []},
	"dish_seared_critter": {station = "campfire", inputs = {bat_meat = 1}, output = "dish_seared_critter", count = 1, seconds = 10, unlock = ["bat_meat"]},  # Seared Bat
	"dish_firecap_skewer": {station = "campfire", inputs = {bat_meat = 1, firecap = 1}, output = "dish_firecap_skewer", count = 1, seconds = 10, unlock = "ruin"},
	"dish_beetle_roast": {station = "campfire", inputs = {beetle_meat = 1}, output = "dish_beetle_roast", count = 1, seconds = 10, unlock = ["beetle_meat"]},
	# ---- The first three creatures (docs/design/monsters-first-three.md)
	"dish_cooked_snail": {station = "campfire", inputs = {snail_meat = 1}, output = "dish_cooked_snail", count = 1, seconds = 10, unlock = ["snail_meat"]},
	"dish_roasted_bug": {station = "campfire", inputs = {bug_meat = 1}, output = "dish_roasted_bug", count = 1, seconds = 10, unlock = ["bug_meat"]},
	"dish_snail_stew": {station = "campfire", level = 2, inputs = {snail_meat = 2, hollowcap = 2}, output = "dish_snail_stew", count = 1, seconds = 20, unlock = "ruin"},
	"dish_bug_stew": {station = "campfire", level = 2, inputs = {bug_meat = 2, glowcap = 2}, output = "dish_bug_stew", count = 1, seconds = 20, unlock = "ruin"},
	"leather_from_wing": {station = "tanning_rack", inputs = {wing_leather = 2}, output = "leather", count = 1, seconds = 40, unlock = ["wing_leather"]},
	"waterskin_wing": {station = HAND, inputs = {wing_leather = 2, rope = 1}, output = "waterskin_empty", count = 1, unlock = ["wing_leather"]},
	"shield_shell": {station = "armoury_bench", inputs = {shell_piece = 6, leather = 1}, output = "shield_shell", count = 1, unlock = ["shell_piece"]},
	"bolt_fang": {station = "workbench", inputs = {plank_root = 1, bat_fang = 1}, output = "bolt_fang", count = 6, unlock = ["bat_fang"]},
	"pickaxe_fang": {station = "workbench", level = 2, inputs = {pickaxe_stone = 1, bat_fang = 4, leather = 1}, output = "pickaxe_fang", count = 1, unlock = ["bat_fang"]},  # mines copper (F115)
	"bolt_glow_gland": {station = "workbench", inputs = {plank_root = 1, glow_gland = 1}, output = "bolt_glow", count = 10, unlock = ["glow_gland"]},
	"glow_lamp": {station = "workbench", inputs = {stone = 3, glow_gland = 2}, output = "glow_lamp", count = 1, unlock = ["glow_gland"]},
	"helm_shell": {station = "armoury_bench", inputs = {shell_piece = 3, leather = 1}, output = "helm_shell", count = 1, unlock = ["shell_piece"]},
	"plate_shell": {station = "armoury_bench", inputs = {shell_piece = 5, leather = 2}, output = "plate_shell", count = 1, unlock = ["shell_piece"]},
	"greaves_shell": {station = "armoury_bench", inputs = {shell_piece = 4, leather = 1}, output = "greaves_shell", count = 1, unlock = ["shell_piece"]},
	"boots_shell": {station = "armoury_bench", inputs = {shell_piece = 3, leather = 1}, output = "boots_shell", count = 1, unlock = ["shell_piece"]},
	"dish_stalk_steak": {station = "campfire", inputs = {mushroom_flesh = 2}, output = "dish_stalk_steak", count = 1, seconds = 10, unlock = ["mushroom_flesh"]},
	"dish_ember_skewer": {station = "campfire", inputs = {beetle_meat = 1, ember_morel = 2}, output = "dish_ember_skewer", count = 1, seconds = 10, unlock = ["ember_morel"]},
	"moss_tea": {station = "campfire", inputs = {moss = 2, waterskin_dirty = 1}, output = "waterskin_moss_tea", count = 1, seconds = 10, unlock = []},  # F963: the easy first drink, known from the start
	"boil_water": {station = "campfire", inputs = {waterskin_dirty = 1}, output = "waterskin_clean", count = 1, seconds = 10, unlock = ["waterskin_dirty"]},
	# --- cooking pot (20 s)
	"dish_tuber_mash": {station = "campfire", level = 2, inputs = {root_tuber = 3, water_bucket = 1}, output = "dish_tuber_mash", count = 1, seconds = 20, unlock = "ruin"},
	"dish_hollowcap_stew": {station = "campfire", level = 2, inputs = {hollowcap = 2, snail_meat = 1, water_bucket = 1}, output = "dish_hollowcap_stew", count = 1, seconds = 20, unlock = "ruin"},
	"dish_glow_broth": {station = "campfire", level = 2, inputs = {glowcap = 3, water_bucket = 1}, output = "dish_glow_broth", count = 1, seconds = 20, unlock = "rune"},
	"dish_miners_pie": {station = "campfire", level = 3, inputs = {dish_roasted_bug = 2, root_tuber = 2, hollowcap = 1}, output = "dish_miners_pie", count = 1, seconds = 20, unlock = "ruin"},
	"dish_hearth_stew": {station = "campfire", level = 3, inputs = {dish_seared_critter = 2, hollowcap = 1, firecap = 1, root_tuber = 1, water_bucket = 1}, output = "dish_hearth_stew", count = 1, seconds = 20, unlock = "ruin"},
	"dish_truffle_risotto": {station = "campfire", level = 2, inputs = {spore_truffle = 2, root_tuber = 1, water_bucket = 1}, output = "dish_truffle_risotto", count = 1, seconds = 20, unlock = "ruin"},
	"dish_chitin_crunch": {station = "campfire", level = 2, inputs = {beetle_meat = 2, spore_truffle = 1, moss = 1}, output = "dish_chitin_crunch", count = 1, seconds = 20, unlock = "ruin"},
	"dish_spore_ward_stew": {station = "campfire", level = 2, inputs = {bellcap = 2, ember_morel = 1, moss = 1, water_bucket = 1}, output = "dish_spore_ward_stew", count = 1, seconds = 20, unlock = "rune"},
	"dish_bug_hotpot": {station = "campfire", level = 2, inputs = {beetle_meat = 2, ember_morel = 1, mushroom_flesh = 1, water_bucket = 1}, output = "dish_bug_hotpot", count = 1, seconds = 20, unlock = "ruin"},
	"dish_jungle_pie": {station = "campfire", level = 2, inputs = {beetle_meat = 2, root_tuber = 2, spore_truffle = 1}, output = "dish_jungle_pie", count = 1, seconds = 20, unlock = "rune"},
	"drink_glowcap_tea": {station = "campfire", level = 2, inputs = {glowcap = 2, water_bucket = 1}, output = "drink_glowcap_tea", count = 1, seconds = 20, unlock = "ruin"},
	"drink_gutweed_tea": {station = "campfire", inputs = {moss = 2, water_bucket = 1}, output = "drink_gutweed_tea", count = 1, seconds = 10, unlock = ["moss"]},  # the laxative (owner F824)
	"drink_firecap_cordial": {station = "campfire", level = 2, inputs = {firecap = 1, water_bucket = 2}, output = "drink_firecap_cordial", count = 1, seconds = 20, unlock = "ruin"},
}


static func get_recipe(id: String) -> Dictionary:
	return LIST.get(id, {})


## The Twin Smelter makes everything a Smelter does (two at a time).
static func station_type(kind: String) -> String:
	return "smelter" if kind == "twin_smelter" else kind


static func for_station(station: String) -> Array:
	var out := []
	station = station_type(station)
	for id in LIST:
		if LIST[id].station == station:
			out.append(id)
	return out


## Raw things you gather instead of make (F103: "where do I get this?").
const GATHER := {
	"stone": "dig rock with a pickaxe (or bare hands), or pick up loose stones",
	"rootwood": "pull thin hanging roots by hand, or chop big roots with an axe",
	"fiber": "pull the green fiber tufts on cave floors by hand",
	"dirt": "dig the soft brown ground",
	"clay": "dig the reddish clay patches",
	"moss": "dig the green mossy ground",
	"copper_ore": "mine copper in the Copper Deeps (far, low caverns) with a Fang Pickaxe",
	"tin_ore": "mine the grey-silver specks in Mossy Hollows' stone walls with a Copper Pickaxe",
	"bat_fang": "hunt cave bats",
	"glow_gland": "hunt rock beetles",
	"crystal_blue": "mine the glowing blue crystals with a pickaxe",
	"leather": "hunt cave bats for wing leather, then tan it on a Tanning Rack",
	"wing_leather": "hunt cave bats",
	"bat_meat": "hunt cave bats",
	"snail_meat": "hunt rock snails",
	"shell_piece": "hunt rock snails",
	"bug_meat": "hunt rock beetles or cave spiders",
	"spider_silk": "hunt cave spiders",
	"venom_sac": "hunt cave spiders (not every one has one)",
	"heartwood": "chop a big Root Tree (axe or pickaxe): sometimes a piece falls out, and always one when it cracks",
	"tree_moss": "chop a big Root Tree: its moss peels off with the wood",
	"rusty_scrap": "look in old ruin chests",
	"copper_scrap": "beat the King's Guards in the deep forges",
	"bronze_scrap": "beat the Forge Golem in Ember Deep",
	"mushroom_wood": "chop giant mushrooms with a copper axe",
	"mushroom_flesh": "chop giant mushrooms with a copper axe",
	"bloomheart_core": "chop giant mushrooms with a copper axe: now and then one is inside",
	"beetle_meat": "hunt great rock beetles in the Fungal Jungle",
	"chitin_plate": "hunt great rock beetles in the Fungal Jungle",
	"spore_truffle": "pick spore truffles in the Fungal Jungle by hand",
	"glowcap": "pick the glowing blue mushrooms on cave floors by hand",
	"bellcap": "pick the pale blue bell mushrooms on cave floors by hand",
	"ember_morel": "pick the glowing orange morels in the Fungal Jungle by hand",
	"amberrock": "dig the amber-coloured rock bands in the Fungal Jungle",
	"crystal_red": "beat an Ember-crested creature (red crystals grow on its back)",
	"waterskin_dirty": "hold an empty Waterskin and look at a pool or a waterfall",
	"water_bucket": "take it from a Drip Bucket once it has filled",
}


## Where to get `item`: "made by hand", "made at the Workbench", or how to gather it ("" = unknown).
static func how_to_get(item: String) -> String:
	if GATHER.has(item):
		return GATHER[item]
	for id in LIST:
		if LIST[id].output == item:
			return "made by hand (Tab)" if LIST[id].station == HAND else "made at the %s" % Items.display_name(LIST[id].station)
	return ""


## F103 (owner, Dec 4: "nothing says the stone sword's rope comes from fiber"): the hover note on an ingredient in the
## crafting window. Where it comes from, and for a made thing what goes in and where those come from (one step down):
##   "Rope: make it by hand (Tab) from 3 Fiber.\nFiber: pull the green fiber tufts on cave floors by hand."
## "" = nothing known (then no note).
static func where_from(item: String) -> String:
	if GATHER.has(item):
		return "%s: %s." % [Items.display_name(item), GATHER[item]]
	var made := ""
	for id in LIST:
		if LIST[id].output == item and not LIST[id].unlock is String:  # (a ruin/rune recipe isn't the everyday way)
			made = id
			break
	if made == "":
		return ""
	var r: Dictionary = LIST[made]
	var parts: Array = []
	for x in r.inputs:
		parts.append("%d %s" % [r.inputs[x], Items.display_name(x)])
	var place := "by hand (Tab)" if r.station == HAND else "at the %s" % Items.display_name(r.station)
	var lines: Array = ["%s: make it %s from %s." % [Items.display_name(item), place, ", ".join(parts)]]
	for x in r.inputs:
		if GATHER.has(x):
			lines.append("%s: %s." % [Items.display_name(x), GATHER[x]])
	return "\n".join(lines)


## What has to happen before a locked recipe shows ("" = it isn't locked).
## Which page kind teaches a ruin recipe (owner, Nov 19): "food", "armour", "weapon" or "tool".
static func page_kind(id: String) -> String:
	var out: String = LIST[id].output
	match Items.kind(out):
		"food", "drink":
			return "food"
		"wear", "shield":
			return "armour"
		"weapon":
			return "weapon"
	return "tool"


## The recipe-page item that teaches this kind ("food" -> "cook_page").
const PAGE_OF_KIND := {food = "cook_page", armour = "armour_page", weapon = "weapon_page", tool = "tool_page"}


## The ruin recipes a page can teach (the Old Recipe Page from old saves: any of them).
static func page_recipes(page_id: String) -> Array:
	var kind: String = Items.info(page_id).get("page_of", "")
	return LIST.keys().filter(func(r): return LIST[r].unlock is String and LIST[r].unlock == "ruin" and (kind == "" or page_kind(r) == kind))


## Each ruin always teaches the same copper armour/weapon, from a named page in its main chest (owner, Nov 24, F844;
## docs/decisions/2026-11-24-zone1-metal-and-loot.md section 1). Keys are RuinTower.ruin_name. Small ruins teach
## armour, the grand ruins the big weapons. The Old Kiln (Copper Greaves) isn't in the game yet, so the Outpost
## holds its page until it is; new ruins (F740) take over the doubles.
const RUIN_COPPER := {
	tower = ["helm_copper"],
	outpost = ["boots_copper", "greaves_copper"],
	kiln = [],
	brewhall = ["mail_copper"],
	spire = ["crossbow_copper", "spear_copper"],
	manor = ["shield_copper", "axe_copper"],
	prow_hall = ["sword_copper", "mace_copper"],
	twin_gate = ["axe_2h_copper", "mace_2h_copper"],
	smeltery = [],
	brickcrown = [],
	minehead = [],
	cliff_galleries = [],
	pillar_spiral = [],
}


## The other ruin pages: each kind as likely as how many recipes it can teach. `roll` 0..1.
## Random pages are food and copper tools only; copper armour and weapons are the named pages above (F554, F844).
const RUIN_PAGE_KINDS := ["food", "tool"]
static func random_page(roll: float) -> String:
	var kinds := RUIN_PAGE_KINDS
	var counts := kinds.map(func(k): return page_recipes(PAGE_OF_KIND[k]).size())
	var total := 0
	for c in counts:
		total += c
	var x := roll * total
	for i in kinds.size():
		x -= counts[i]
		if x < 0.0:
			return PAGE_OF_KIND[kinds[i]]
	return "cook_page"


static func unlock_hint(id: String) -> String:
	var u = LIST[id].unlock
	if u is String:
		if u == "dungeon":
			return "learned from a %s found in dungeons" % Items.display_name(PAGE_OF_KIND[page_kind(id)])
		return "learned from a %s found in ruins" % Items.display_name(PAGE_OF_KIND[page_kind(id)]) if u == "ruin" else "learned from a rune"
	if u.is_empty():
		return ""
	return "shows up once you've found: " + " or ".join(u.map(func(x): return "any rune" if x == "rune_*" else Items.display_name(x)))


## True if picking up/having these items makes the recipe show up.
## `seen` = every item id the player (or world) has ever held. `taught` = recipe ids learned from runes/ruins.
static func is_unlocked(id: String, seen: Dictionary, taught: Dictionary) -> bool:
	var u = LIST[id].unlock
	if u is String:
		return taught.has(id)
	if u.is_empty():
		return true
	for item in u:
		if item.ends_with("*"):  # "rune_*" = any item whose id starts with "rune_" (F399)
			for s in seen:
				if str(s).begins_with(item.trim_suffix("*")):
					return true
		elif seen.has(item):
			return true
	return false
