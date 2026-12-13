# Lampwick Drift's creatures (dungeon 2, owner Nov 20, 2026: "download them and try to adjust them a little bit"):
# old dwarf miners who never left, made from the free CC0 "KayKit Character Pack: Skeletons" by Kay Lousberg
# (tools/asset_forge/packs/kaykit_skeletons/, MODEL-RULES rule 1 for free packs). The pack's skeleton, skin and
# moves are kept; the body is reshaped (pose baked into the rest pose: stoop, broad chest, dwarf size), every
# surface repainted with our own hand-painted kit pictures (aged bone, miner's wool, rusty iron, old leather), and
# each gets our own mining gear (sheet: docs/art/dungeon-model-sheets/junk_small_mine.jpg): a ragged beard, a
# miner's helmet, a pickaxe or shovel. The gear is skinned to one bone each, so it moves with the pack's moves.
#
#   blender --background --factory-startup --python builds/kaykit_miners.py -- <out_dir> [only=lost_miner,...]
#
# Models (Godot: front +Z, feet on y = 0; parts = separate meshes):
#   tunnel_rat_<grime|soot|rust>  (Skeleton_Minion) small fast pest, 0.95 m: hunched, scruffy beard, cap, little shovel
#   lost_miner_<frost|rime|ghost> (Skeleton_Rogue) old frosty ghost miner, 1.4 m: icy pale bone, long beard, helmet with a dead
#                lamp, a pickaxe
#   foreman      (Skeleton_Warrior) the end boss, 1.85 m: broad, iron foreman's helmet with a lit lamp and a badge,
#                a thick beard, a heavy two-handed pick
# Parts: body meshes keep the pack's names (..._Head, _Jaw, _ArmLeft ...), plus "beard", "helmet", "lamp_glow",
# "tool" (the game can drop the tool on death). Animations: the KEEP list below (the pack's names).
import colorsys
import math
import os
import random
import sys
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Quaternion, Vector

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import glb_jpeg_clean  # noqa: E402  (Godot can't read Blender's JPEGs with their extra info blocks)
sys.path.insert(0, str(Path(__file__).resolve().parent))
import skeleton_gear  # noqa: E402  (F1343: the miners' hand-built picks and beards)

ROOT = Path(__file__).resolve().parents[3]
PACK = Path(__file__).resolve().parents[1] / "packs" / "kaykit_skeletons"
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = Path(next((a for a in ARGS if "=" not in a), str(ROOT / "assets" / "models" / "creatures")))
ONLY = next((a.split("=", 1)[1].split(",") for a in ARGS if a.startswith("only=")), None)
rng = random.Random(3)

# The pack's moves the dungeon needs (the rest are dropped: smaller files).
KEEP = ["Idle", "Idle_Combat", "Walking_A", "Walking_D_Skeletons", "Running_A", "Running_B", "1H_Melee_Attack_Chop",
	"1H_Melee_Attack_Stab", "2H_Melee_Attack_Chop", "2H_Melee_Attack_Spin", "2H_Melee_Idle", "Hit_A", "Hit_B",
	"Death_A", "Death_C_Skeletons", "Skeletons_Awaken_Floor", "Skeletons_Inactive_Floor_Pose", "Spawn_Ground_Skeletons",
	"Taunt", "Block", "Dodge_Backward", "Unarmed_Melee_Attack_Punch_A", "Cheer", "Interact"]

# Paint: kit picture -> tinted copy. (picture, tint rgb, keep contrast 0..1, glow)
# (round 3, owner Nov 21: every tint darkened, 'they're too cheerful')
PAINT = {
	"bone": ("limestone_b", (0.51, 0.46, 0.37), 0.55, 0.0),
	"bone_ghost": ("limestone_b", (0.44, 0.43, 0.37), 0.6, 0.0),
	"bone_grime": ("limestone_c", (0.41, 0.38, 0.32), 0.55, 0.0),
	"wool": ("sack_b", (0.23, 0.20, 0.15), 1.0, 0.0),
	"wool_ghost": ("sack_b", (0.13, 0.14, 0.12), 1.0, 0.0),
	"wool_dark": ("sack_b", (0.15, 0.14, 0.12), 0.9, 0.0),
	"iron": ("iron_b", (0.30, 0.28, 0.26), 0.6, 0.0),
	"leather": ("leather_dark", (0.28, 0.20, 0.14), 0.7, 0.0),
	"beard": ("ropev_a", (0.37, 0.36, 0.34), 1.0, 0.0),
	"beard_ghost": ("ropev_a", (0.33, 0.35, 0.32), 1.0, 0.0),
	"beard_red": ("ropev_a", (0.33, 0.18, 0.10), 1.0, 0.0),
	"wood": ("wood_b", (0.28, 0.21, 0.14), 1.0, 0.0),
	# (F1362 round 4, owner Dec 13: the Lost Miner's bone_/wool_/leather_/beard_ ghost, frost and rime paints made darker and
	# much less blue: slate-grey cloaks, brown leather, grey beards)
	# looks (owner, Nov 20: colour variety for the Rat and the Lost Miner; the Lost Miner gives you frost)
	"bone_soot": ("limestone_c", (0.30, 0.28, 0.26), 0.6, 0.0),
	"wool_soot": ("sack_b", (0.11, 0.10, 0.10), 0.9, 0.0),
	"beard_soot": ("ropev_a", (0.23, 0.22, 0.22), 1.0, 0.0),
	"bone_rust": ("limestone_c", (0.45, 0.35, 0.26), 0.6, 0.0),
	"wool_rust": ("sack_b", (0.25, 0.14, 0.09), 0.9, 0.0),
	"beard_brown": ("ropev_a", (0.28, 0.21, 0.14), 1.0, 0.0),
	"bone_frost": ("limestone_b", (0.45, 0.42, 0.36), 0.6, 0.0),  # (F1362 round 2, owner: the Lost Miners' bones ivory like the concept, a light frost on top)
	"wool_frost": ("sack_b", (0.14, 0.17, 0.23), 0.9, 0.0),
	"beard_frost": ("ropev_a", (0.38, 0.38, 0.37), 1.0, 0.0),
	"bone_rime": ("limestone_b", (0.48, 0.45, 0.39), 0.6, 0.0),
	"wool_rime": ("sack_b", (0.20, 0.21, 0.23), 0.9, 0.0),
	"beard_rime": ("ropev_a", (0.44, 0.43, 0.41), 1.0, 0.0),
	"copper": ("copper_b", (0.51, 0.37, 0.27), 1.0, 0.0),
	# owner, Nov 21 (F527 round 2): every look its own clothes (the brown shirt was on all of them)
	"shirt_moss": ("sack_b", (0.17, 0.19, 0.11), 0.9, 0.0),
	"shirt_soot": ("sack_b", (0.09, 0.08, 0.08), 0.9, 0.0),
	"shirt_rust": ("sack_b", (0.29, 0.12, 0.06), 0.9, 0.0),
	"leather_soot": ("leather_dark", (0.11, 0.10, 0.09), 0.7, 0.0),
	"leather_tan": ("leather_dark", (0.31, 0.24, 0.17), 0.7, 0.0),
	"leather_ghost": ("leather_dark", (0.14, 0.12, 0.09), 0.7, 0.0),
	"leather_frost": ("leather_dark", (0.17, 0.12, 0.08), 0.7, 0.0),
	"leather_rime": ("leather_dark", (0.20, 0.15, 0.11), 0.7, 0.0),
	"wool_moss": ("sack_b", (0.20, 0.18, 0.12), 0.9, 0.0),
	"wool_frost2": ("sack_b", (0.15, 0.16, 0.17), 0.9, 0.0),
	"wool_rime2": ("sack_b", (0.20, 0.19, 0.18), 0.9, 0.0),
	# round 3: pitch-black iron for the helmets and the tools' heads
	"iron_black": ("iron_b", (0.07, 0.07, 0.06), 0.7, 0.0),
	# the Prop Warden (Mossprop Workings' boss, F468): moss-stained bone, rotten grey-green timber, a mossy beard
	"bone_moss": ("limestone_c", (0.43, 0.44, 0.33), 0.6, 0.0),
	"wool_mossy": ("sack_b", (0.14, 0.17, 0.09), 0.9, 0.0),
	"leather_rot": ("leather_dark", (0.19, 0.16, 0.10), 0.7, 0.0),
	"beard_moss": ("ropev_a", (0.22, 0.25, 0.16), 1.0, 0.0),
	"plank_rot": ("wood_b", (0.27, 0.26, 0.19), 1.0, 0.0),
	"plank_dark": ("wood_b", (0.17, 0.16, 0.11), 1.0, 0.0),
	"moss": ("soil_b", (0.19, 0.29, 0.09), 1.0, 0.0),
	# the Vault Captain (Brassgate Vault's boss, F975, owner: "a big armoured lost miner, grand + brass"): old brass
	# armour gone dull and dark in the creases, a faded red guard's coat, ash-grey beard, dark oak behind his shield
	"brass": ("bronze_b", (0.60, 0.45, 0.20), 0.8, 0.0),
	"brass_dark": ("bronze_dark", (0.34, 0.24, 0.11), 0.8, 0.0),
	"bone_vault": ("limestone_b", (0.50, 0.46, 0.39), 0.55, 0.0),
	"wool_red": ("sack_b", (0.27, 0.08, 0.06), 0.9, 0.0),
	"leather_vault": ("leather_dark", (0.22, 0.15, 0.10), 0.7, 0.0),
	"beard_ash": ("ropev_a", (0.31, 0.30, 0.28), 1.0, 0.0),
	"oak_dark": ("wood_b", (0.20, 0.14, 0.09), 1.0, 0.0),
	# Sergeant Halfhelm (Hall of the Shieldbearers, F977 step 2): a soldier's faded blue-grey coat, grey bone
	"wool_blue": ("sack_b", (0.13, 0.15, 0.20), 0.9, 0.0),
	"bone_soldier": ("limestone_b", (0.47, 0.45, 0.41), 0.55, 0.0),
	# the Vigil of Orrin Stonejaw (F980 step 4): the temple's acolytes in old red robes, their elder in dark ash-red, the
	# Bell-Ringer in dull bell bronze with a faded red coat
	"robe_red": ("sack_b", (0.31, 0.07, 0.05), 0.9, 0.0),
	"robe_deep": ("sack_b", (0.17, 0.05, 0.05), 0.9, 0.0),
	"bone_temple": ("limestone_b", (0.50, 0.45, 0.36), 0.55, 0.0),
	"leather_temple": ("leather_dark", (0.17, 0.12, 0.09), 0.7, 0.0),
	"beard_white": ("ropev_a", (0.52, 0.50, 0.47), 1.0, 0.0),
	"bronze_bell": ("bronze_b", (0.55, 0.38, 0.18), 0.8, 0.0),
	"bronze_dark": ("bronze_dark", (0.33, 0.22, 0.10), 0.8, 0.0),
	# Emberdeep Forge (F982 step 3, owner's picks Nov 30): soot-stained bone, burnt leather smith's aprons, ash-grey
	# rags, soot-black iron; the Foreman's beard singed rust-red
	"bone_forge": ("limestone_c", (0.38, 0.34, 0.29), 0.6, 0.0),
	"bone_scorch": ("limestone_c", (0.31, 0.27, 0.23), 0.6, 0.0),
	"leather_apron": ("leather_dark", (0.27, 0.16, 0.09), 0.75, 0.0),
	"leather_scorch": ("leather_dark", (0.13, 0.09, 0.07), 0.7, 0.0),
	"wool_ash": ("sack_b", (0.17, 0.16, 0.15), 0.9, 0.0),
	"iron_soot": ("iron_b", (0.14, 0.13, 0.12), 0.7, 0.0),
	"iron_dent": ("iron_b", (0.30, 0.29, 0.28), 0.6, 0.0),
	"beard_ember": ("ropev_a", (0.30, 0.14, 0.07), 1.0, 0.0),
	"twine": ("ropev_a", (0.30, 0.25, 0.17), 1.0, 0.0),  # (F1362: the Tunnel Rat's shovel grip and rope belt)
}
TILE = {"bone": 0.7, "bone_ghost": 0.7, "bone_grime": 0.7, "wool": 0.6, "wool_ghost": 0.6, "wool_dark": 0.6,
	"iron": 0.45, "iron_black": 0.45, "leather": 0.5, "beard": 0.25, "beard_ghost": 0.25, "beard_red": 0.25, "wood": 0.5, "copper": 0.4, "brass": 0.45, "brass_dark": 0.45}
for _k in PAINT:
	TILE.setdefault(_k, 0.35 if _k == "moss" else 0.25 if _k.startswith("beard") else 0.6 if _k.startswith(("wool", "shirt")) else 0.5 if _k.startswith("leather") else 0.7)

# body: which paint each of the pack's colour kinds gets
CREATURES = {
	"tunnel_rat": dict(src="Skeleton_Minion", height=0.95, drop=[], poncho=True, head_k=0.8,  # (owner, Nov 22: smaller heads on the Rat and the Lost Miner)
		paint={"bone": "bone_grime", "cloth": "wool_moss", "metal": "iron", "leather": "leather", "shirt": "shirt_moss"},
		eyes=(1.0, 0.72, 0.2), eye_glow=2.2, beard="beard", beard_len=0.36, beard_w=0.40,
		pose={"spine": (22, 0, 0), "chest": (10, 0, 0), "head": (-24, 0, 0)}, chest_scale=(1.05, 1.0, 1.0),
		helmet="cap", tool="rat_shovel", new_beard=True,
		# F1362 (Dec 13, owner: "do the small rat... improve his small body and shovel", in the Lost Miner's style): the
		# body hand-built bone by bone (skeleton_body.py, the "rat" outfit), a hand-built shovel, a flat sideways swing
		new_body=True, old_beard=True, outfit="rat", arms_in=14, side_swing=True,
		looks={"grime": {}, "soot": dict(paint={"bone": "bone_soot", "cloth": "wool_soot", "leather": "leather_soot", "shirt": "shirt_soot"}, beard="beard_soot", eyes=(1.0, 0.42, 0.12)),
			"rust": dict(paint={"bone": "bone_rust", "cloth": "wool_soot", "leather": "leather_tan", "shirt": "shirt_rust"}, beard="beard_brown", eyes=(0.85, 1.0, 0.3))}),
	"lost_miner": dict(src="Skeleton_Rogue", height=1.4, drop=["Skeleton_Rogue_Hood"], head_k=0.82,
		paint={"bone": "bone_ghost", "cloth": "wool_ghost", "metal": "iron", "leather": "leather_ghost", "shirt": "leather_ghost"},
		eyes=(0.45, 1.0, 0.75), eye_glow=2.6, beard="beard_ghost", beard_len=0.70, beard_w=0.50, ghost=0.05,
		pose={"spine": (10, 0, 0), "chest": (6, 0, 0), "head": (-12, 0, 0)}, chest_scale=(1.15, 1.0, 1.1),
		helmet="miner", tool="pickaxe", new_beard=True, new_body=True, old_beard=True, arms_in=24, diagonal_chop=True,  # (round 5: arms_in 16 -> 24, "hands closer to the body")
		looks={"frost": dict(paint={"bone": "bone_frost", "cloth": "wool_frost2", "leather": "leather_frost", "shirt": "leather_frost"}, beard="beard_frost", eyes=(0.5, 0.82, 1.0)),
			"rime": dict(paint={"bone": "bone_rime", "cloth": "wool_rime2", "leather": "leather_rime", "shirt": "leather_rime"}, beard="beard_rime", eyes=(0.35, 0.95, 1.0)),
			"ghost": dict(eyes=(0.55, 0.9, 1.0))}),
	"foreman": dict(src="Skeleton_Warrior", height=1.85, drop=["Skeleton_Warrior_Helmet"], head_k=0.86,  # (owner, Nov 22: his head too, after the others shrank)
		paint={"bone": "bone", "cloth": "wool_dark", "metal": "iron", "leather": "leather", "shirt": "leather"},
		eyes=(1.0, 0.45, 0.12), eye_glow=3.0, beard="beard_red", beard_len=0.62, beard_w=0.62,
		pose={"spine": (0, 0, 0), "chest": (-4, 0, 0), "head": (4, 0, 0)}, chest_scale=(1.32, 1.12, 1.25),
		# F1362 (Dec 13, owner: "both body and tool", "copy the Lost Miner style", boss gear: horned crested helmet,
		# shoulder plates, long braided red beard with rings, chain and keys on the belt): hand-built bone by bone
		# (skeleton_body.py, the "foreman" outfit) with a heavier pick (skeleton_gear "boss_pick")
		helmet="foreman", tool="boss_pick", new_beard=True, new_body=True, outfit="foreman", rib_k=(1.15, 1.1, 1.13),
		two_hand_grip=("2H_Melee_Attack_Chop", "2H_Melee_Attack_Spin", "2H_Melee_Idle"), looks={"": {}}),
	# Mossprop Workings' boss (F468): the miner who propped the tunnels, rotted with them. A rotten-timber helm with
	# moss on it, a double-bit felling axe (his Great Chop), a big plank shield on the left arm (blocks from the front).
	"prop_warden": dict(src="Skeleton_Warrior", height=1.9, drop=["Skeleton_Warrior_Helmet"],
		paint={"bone": "bone_moss", "cloth": "wool_mossy", "metal": "iron", "leather": "leather_rot", "shirt": "leather_rot"},
		eyes=(0.75, 1.0, 0.35), eye_glow=3.0, beard="beard_moss", beard_len=0.66, beard_w=0.60,
		pose={"spine": (0, 0, 0), "chest": (-4, 0, 0), "head": (4, 0, 0)}, chest_scale=(1.32, 1.12, 1.25),
		helmet="warden", tool="felling_axe", shield="plank", tache_in=0.02, head_k=0.86, looks={"": {}}),  # (tache_in: his moustache floated 1 cm off the face)
	# The Brassgate Vault's boss (F975): the guard captain who never left his post. Broader than the Warden (the game
	# makes him a quarter bigger again), his armour painted brass, a brass helm with a crest and a nose guard, the felling
	# axe, and a tall oak shield faced with brass plates and a brass rim (blocks from the front).
	"vault_captain": dict(src="Skeleton_Warrior", height=1.9, drop=["Skeleton_Warrior_Helmet"],
		paint={"bone": "bone_vault", "cloth": "wool_red", "metal": "brass", "leather": "leather_vault", "shirt": "wool_red"},
		eyes=(1.0, 0.78, 0.3), eye_glow=3.0, beard="beard_ash", beard_len=0.66, beard_w=0.62,
		pose={"spine": (0, 0, 0), "chest": (-6, 0, 0), "head": (4, 0, 0)}, chest_scale=(1.4, 1.15, 1.3),
		# F1362 (Dec 13, owner: "copy the Lost Miner style, but more knightly"; "new axe + new shield"; "keep all 3 attacks,
		# remake the swings"): hand-built bone by bone (skeleton_body.py, the "captain" outfit) in old dented brass armour
		# gone green, a crested knight's helmet, a one-handed battle axe and a round vault-door shield; the Lost Miner's chop
		helmet="captain", tool="battle_axe", shield="vault", head_k=0.86, new_beard=True, new_body=True, outfit="captain",
		rib_k=(1.15, 1.1, 1.13), diagonal_chop=True, looks={"": {}}),
	# The Hall of the Shieldbearers' boss (F977 step 2, F1183): Sergeant Halfhelm, a big skeleton soldier. A dented iron
	# soldier's helm with its right half broken away (his name), a nose guard and one cheek guard, a faded blue coat,
	# a short bearded war axe, and a tall curved tower shield: dark oak, iron rim, iron boss, a faded blue painted band.
	"halfhelm": dict(src="Skeleton_Warrior", height=1.9, drop=["Skeleton_Warrior_Helmet"],
		paint={"bone": "bone_soldier", "cloth": "wool_blue", "metal": "iron_dent", "leather": "leather_vault", "shirt": "wool_blue"},
		eyes=(0.55, 0.85, 1.0), eye_glow=3.0, beard="beard_ash", beard_len=0.6, beard_w=0.62,
		pose={"spine": (0, 0, 0), "chest": (-6, 0, 0), "head": (4, 0, 0)}, chest_scale=(1.4, 1.15, 1.3),
		helmet="halfhelm", tool="war_axe", shield="tower", tache_in=0.02, head_k=0.86, looks={"": {}}),
	# The Vigil of Orrin Stonejaw (F980 step 4). The Rune Caller: a lean acolyte in a red robe, the pack's own hood kept
	# up (no helmet), a tall rune staff with an amber stone that glows like its bolts.
	"rune_caller": dict(src="Skeleton_Rogue", height=1.45, drop=[], head_k=0.82,
		paint={"bone": "bone_temple", "cloth": "robe_red", "metal": "bronze_dark", "leather": "leather_temple", "shirt": "robe_red"},
		eyes=(1.0, 0.6, 0.18), eye_glow=2.8, beard="beard_white", beard_len=0.66, beard_w=0.46,
		pose={"spine": (12, 0, 0), "chest": (6, 0, 0), "head": (-12, 0, 0)}, chest_scale=(1.1, 1.0, 1.05),
		helmet="hood", tool="rune_staff", grip=(0.07, -39, -6, 18), looks={"": {}}),  # (grip: owner, Dec 1 F1034)
	# The Rune Elder (the Sanctum's leader, the Last Acolyte): a big acolyte in deep red, a tall pointed acolyte's cap
	# with a glowing rune on its front, the same rune staff.
	"rune_elder": dict(src="Skeleton_Warrior", height=1.85, drop=["Skeleton_Warrior_Helmet"], head_k=0.86,
		paint={"bone": "bone_temple", "cloth": "robe_deep", "metal": "bronze_dark", "leather": "leather_temple", "shirt": "robe_deep"},
		eyes=(1.0, 0.6, 0.18), eye_glow=3.0, beard="beard_white", beard_len=0.72, beard_w=0.6,
		pose={"spine": (6, 0, 0), "chest": (0, 0, 0), "head": (-4, 0, 0)}, chest_scale=(1.25, 1.1, 1.2),
		helmet="acolyte", tool="rune_staff", grip=(0.10, -15, 0, 7), looks={"": {}}),  # (grip: owner, Dec 1 F1034)
	# The Bell-Ringer (Orrin's Vigil's boss): broad, armour painted dull bell bronze, a bronze helm with a bell's crown
	# loop on top, and the great bell hammer (Hammer Whirl, Hammer Crack, Bell Strike).
	"bell_ringer": dict(src="Skeleton_Warrior", height=1.9, drop=["Skeleton_Warrior_Helmet"], head_k=0.86,
		paint={"bone": "bone_temple", "cloth": "robe_red", "metal": "bronze_bell", "leather": "leather_temple", "shirt": "robe_red"},
		eyes=(1.0, 0.7, 0.25), eye_glow=3.0, beard="beard_ash", beard_len=0.66, beard_w=0.64,
		pose={"spine": (0, 0, 0), "chest": (-6, 0, 0), "head": (4, 0, 0)}, chest_scale=(1.4, 1.15, 1.3),
		helmet="ringer", tool="bell_hammer", grip=(-0.03, 39, 0, -20), tache_in=0.02, looks={"": {}}),  # (grip: owner, Dec 1 F1040)
	# Emberdeep Forge (F982 step 3, owner's picks Nov 30). The Slag Thrower: a lean sooty smith in a burnt leather
	# apron and a soft leather cap, long iron tongs holding a glowing lump of slag, ember eyes, a short singed beard.
	"slag_thrower": dict(src="Skeleton_Rogue", height=1.45, drop=["Skeleton_Rogue_Hood"], head_k=0.82,
		paint={"bone": "bone_forge", "cloth": "wool_ash", "metal": "iron_soot", "leather": "leather_scorch", "shirt": "wool_ash"},
		eyes=(1.0, 0.5, 0.12), eye_glow=2.8, beard="beard_soot", beard_len=0.62, beard_w=0.63,
		pose={"spine": (12, 0, 0), "chest": (6, 0, 0), "head": (-12, 0, 0)}, chest_scale=(1.1, 1.0, 1.05),
		helmet="smith", tool="tongs", apron="leather_apron", looks={"": {}}),
	# The Forge Guard: broad, soot-black iron, a flat-topped iron helm with a face grille, a heavy two-handed smith's hammer.
	"forge_guard": dict(src="Skeleton_Warrior", height=1.9, drop=["Skeleton_Warrior_Helmet"], head_k=0.86,
		paint={"bone": "bone_forge", "cloth": "wool_ash", "metal": "iron_soot", "leather": "leather_scorch", "shirt": "wool_ash"},
		eyes=(1.0, 0.45, 0.1), eye_glow=3.0, beard="beard_soot", beard_len=0.62, beard_w=0.63,
		pose={"spine": (0, 0, 0), "chest": (-6, 0, 0), "head": (4, 0, 0)}, chest_scale=(1.36, 1.12, 1.28),
		helmet="grille", tool="smith_hammer", tache_in=0.02, looks={"": {}}),
	# The Forge Foreman (Emberdeep's boss): the biggest, a thick scorched leather apron over black iron, an iron helm
	# with glowing cracks, a great forge hammer whose faces glow red-hot.
	"forge_foreman": dict(src="Skeleton_Warrior", height=1.9, drop=["Skeleton_Warrior_Helmet"], head_k=0.86,
		paint={"bone": "bone_scorch", "cloth": "wool_ash", "metal": "iron_black", "leather": "leather_scorch", "shirt": "leather_scorch"},
		eyes=(1.0, 0.4, 0.08), eye_glow=3.4, beard="beard_ember", beard_len=0.66, beard_w=0.63,
		pose={"spine": (0, 0, 0), "chest": (-6, 0, 0), "head": (4, 0, 0)}, chest_scale=(1.42, 1.15, 1.32),
		helmet="ember", tool="forge_hammer", apron="leather_apron", tache_in=0.02, looks={"": {}}),
	# The Hammerfall Works (F984 step 4, owner's picks Dec 1). The Gearmaster: a tall skeleton in a deep robe with dark
	# brass, a brass helm crowned with a ring of gear teeth and a little cog on the brow (an amber boss), and a tall
	# staff topped by a bronze cog whose middle glows amber (the gears he throws).
	"gearmaster": dict(src="Skeleton_Warrior", height=1.85, drop=["Skeleton_Warrior_Helmet"], head_k=0.86,
		paint={"bone": "bone_temple", "cloth": "robe_deep", "metal": "brass_dark", "leather": "leather_vault", "shirt": "robe_deep"},
		eyes=(1.0, 0.72, 0.25), eye_glow=3.0, beard="beard_ash", beard_len=0.68, beard_w=0.6,
		pose={"spine": (6, 0, 0), "chest": (0, 0, 0), "head": (-4, 0, 0)}, chest_scale=(1.25, 1.1, 1.2),
		helmet="gearcrown", tool="cog_staff", looks={"": {}}),
	# The Smeltwarden: a big skeleton smith in a thick scorched apron, a hooded leather smelter's mask with an iron visor
	# and two glowing eye slits, and a long iron ladle whose bowl holds glowing metal (it brightens before his splash).
	"smeltwarden": dict(src="Skeleton_Warrior", height=1.9, drop=["Skeleton_Warrior_Helmet"], head_k=0.86,
		paint={"bone": "bone_scorch", "cloth": "wool_ash", "metal": "iron_soot", "leather": "leather_scorch", "shirt": "leather_scorch"},
		eyes=(1.0, 0.48, 0.1), eye_glow=3.2, beard="beard_soot", beard_len=0.62, beard_w=0.63,
		pose={"spine": (0, 0, 0), "chest": (-6, 0, 0), "head": (4, 0, 0)}, chest_scale=(1.42, 1.15, 1.32),
		helmet="smeltmask", tool="ladle", apron="leather_apron", tache_in=0.035, looks={"": {}}),
	# The Master of the Works (F984 step 5, owner's picks Dec 1): the iron master smith. The biggest of the smiths, heavy
	# dented grey iron plate under a thick scorched apron, a tall crested iron helm with a visor and one glowing eye slit,
	# and the giant square forge hammer (one face flat, one spiked, brass bands; a seam in its head glows before Hammerfall).
	"master_of_works": dict(src="Skeleton_Warrior", height=1.95, drop=["Skeleton_Warrior_Helmet"], head_k=0.86,
		paint={"bone": "bone_scorch", "cloth": "wool_ash", "metal": "iron_dent", "leather": "leather_scorch", "shirt": "leather_scorch"},
		eyes=(1.0, 0.42, 0.08), eye_glow=3.4, beard="beard_ash", beard_len=0.66, beard_w=0.64,
		pose={"spine": (0, 0, 0), "chest": (-6, 0, 0), "head": (4, 0, 0)}, chest_scale=(1.46, 1.16, 1.34),
		helmet="master", tool="master_hammer", apron="leather_apron", tache_in=0.02, looks={"": {}}),
}

# owner, Nov 21 (F527): "the heads are too big, make them normal size": every head is this much of the pack's
# (Nov 22: smaller again, "I want to see drastic change": part of the slim-down below)
HEAD_BASE = (0.40, 0.47, 0.45)
HEAD_SCALE = HEAD_BASE  # (set for each creature in build(): its head_k times HEAD_BASE)
# owner, Nov 22: "they look like toys, shrink the parts, drastic change". The pack's bones are fat toy tubes; every
# limb is squeezed toward its bone's middle line: thin in the middle, knobby at the joints (real bones), and the
# toy mitten hands and boots shrunk. (bone: (middle, ends)) = how much of the old thickness is left.
# (Nov 22, round 2, owner: "the legs give it away, keep them thin; the fists still look big; remove the poncho")
SLIM_LIMB = {"upperarm": (0.38, 0.62), "lowerarm": (0.36, 0.6), "upperleg": (0.28, 0.5), "lowerleg": (0.26, 0.46)}
SLIM_END = {"wrist": 0.45, "hand": 0.42, "foot": 0.48, "toes": 0.48}  # (fists round their middle, boots flat on the floor)
SLIM_TORSO = {"hips": (0.66, 0.7), "spine": (0.6, 0.72), "chest": (0.72, 0.8)}  # (width, depth) round the spine line
# Nov 22 (owner): a vase: shoulders stay, the waist goes very thin, the hips widen out again. The waist squeeze goes by
# height (hips = 0, neck = 1): (where it is thinnest, how wide the pinch is, how much thinner side to side, front to back)
WAIST = (0.42, 0.2, 0.5, 0.3)
HK = sum(HEAD_SCALE) / 3  # the gear round the head (helmet, lamp, beard) shrinks with it

_mats = {}
SHALLOW = ("cap", "smith")  # caps sit low on the skull (helmets higher)


def verdigris(out):
	"""F1362 (Dec 13, owner: "more damage and age, green-stained brass"): soft green-blue patches of verdigris over
	old brass, thickest in the dark pits of the picture. The patch pattern wraps round, so the tiles join."""
	h, w = out.shape[:2]
	g = np.random.default_rng(1362).random((9, 9)).astype(np.float32)
	g[8, :], g[:, 8] = g[0, :], g[:, 0]
	ys, xs = np.linspace(0, 8, h, endpoint=False), np.linspace(0, 8, w, endpoint=False)
	y0, x0 = ys.astype(int), xs.astype(int)
	fy, fx = (ys - y0)[:, None], (xs - x0)[None, :]
	fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
	n = (g[y0][:, x0] * (1 - fy) * (1 - fx) + g[y0 + 1][:, x0] * fy * (1 - fx) + g[y0][:, x0 + 1] * (1 - fy) * fx
		+ g[y0 + 1][:, x0 + 1] * fy * fx)
	lum = out[..., :3].mean(-1)
	dark = 1 - lum / max(1e-4, float(lum.max()))
	m = np.clip((n * 0.9 + dark * 0.45 - 0.92) * 2.5, 0, 0.6)[..., None]  # (first try: camouflage, far too much)
	green = np.array((0.15, 0.30, 0.24), dtype=np.float32) * (0.75 + 0.5 * lum / max(1e-4, float(lum.mean())))[..., None]
	out[..., :3] = out[..., :3] * (1 - m) + green * m


def paint_mat(kind, glow=None):
	"""Our hand-painted kit picture, tinted for this creature (a copy made here with numpy)."""
	key = (kind, glow)
	if key in _mats:
		return _mats[key]
	if kind.endswith("_old") and kind not in PAINT:
		# F1362 round 10 (owner: "the arm bones more brittle, with cracks, and darker... very old, dusty, a little creepy"):
		# the same bone paint gone dark and brown with age, its pits and grain standing out more
		pic, tint, keep, _ = PAINT[kind[:-4]]
		tint, keep = (tint[0] * 0.60, tint[1] * 0.55, tint[2] * 0.49), min(1.0, keep + 0.35)
	else:
		pic, tint, keep, _ = PAINT[kind]
	src = bpy.data.images.load(str(kit.TEX / f"{pic}.png"), check_existing=True)
	w, h = src.size
	px = np.array(src.pixels[:], dtype=np.float32).reshape(h, w, 4)
	lum = px[..., :3] @ np.array([0.3, 0.59, 0.11], dtype=np.float32)
	l = 1.0 + keep * (lum / max(1e-4, float(lum.mean())) - 1.0)
	out = np.empty_like(px)
	out[..., :3] = np.clip(l[..., None] * np.array(tint, dtype=np.float32), 0, 1)
	out[..., 3] = 1.0
	if kind.startswith("bone"):
		bone_marks(out, kind)
	if kind == "brass_verd":
		verdigris(out)
	img = bpy.data.images.new(f"miner_{kind}", w, h)
	img.pixels[:] = out.ravel()
	img.filepath_raw = str(OUT / "_tex" / f"miner_{kind}.png")
	img.file_format = "PNG"
	img.save()
	m = bpy.data.materials.new(f"miner_{kind}")
	m.use_nodes = True
	b = m.node_tree.nodes["Principled BSDF"]
	t = m.node_tree.nodes.new("ShaderNodeTexImage")
	t.image = img
	m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
	metal = kind in ("iron", "copper") or kind.startswith("brass")
	b.inputs["Metallic"].default_value = 0.5 if metal else 0.0
	b.inputs["Roughness"].default_value = 0.5 if metal else 0.9
	if glow:
		m.node_tree.links.new(t.outputs["Color"], b.inputs["Emission Color"])  # (the paint glows: black cracks stay black)
		b.inputs["Emission Strength"].default_value = glow
	m["tile"] = TILE[kind] if kind in TILE else TILE[kind[:-4]]
	_mats[key] = m
	return m


def bone_marks(px, kind):
	"""Owner, Nov 21 (F527): black cracks and pick scratches all over the bones (the Foreman also dark stains).
	Drawn into the bone paint, wrapping round its edges (the picture repeats over the body)."""
	h, w = px.shape[:2]
	r = random.Random(sum(map(ord, kind)))
	tone = px[..., :3].reshape(-1, 3).mean(axis=0)
	dark, rim = np.clip(tone * 0.08, 0, 1), np.clip(tone * 1.2 + 0.05, 0, 1)

	def seg(x0, y0, x1, y1, wd, col):
		rr = wd / 2
		for ox in (-w, 0, w):
			for oy in (-h, 0, h):
				a0, b0, a1, b1 = x0 + ox, y0 + oy, x1 + ox, y1 + oy
				xa, xb = int(max(0, min(a0, a1) - rr - 1)), int(min(w, max(a0, a1) + rr + 2))
				ya, yb = int(max(0, min(b0, b1) - rr - 1)), int(min(h, max(b0, b1) + rr + 2))
				if xa >= xb or ya >= yb:
					continue
				yy, xx = np.mgrid[ya:yb, xa:xb].astype(np.float32)
				dx, dy = a1 - a0, b1 - b0
				t = np.clip(((xx - a0) * dx + (yy - b0) * dy) / max(1e-6, dx * dx + dy * dy), 0, 1)
				d = np.hypot(xx - (a0 + t * dx), yy - (b0 + t * dy))
				al = np.clip(rr + 0.5 - d, 0, 1)[..., None]
				px[ya:yb, xa:xb, :3] = px[ya:yb, xa:xb, :3] * (1 - al) + col * al
	s = w / 512
	old = kind.endswith("_old")
	if kind == "bone" or old:  # the Foreman: old dark stains soaked into the bone (and every "_old" bone: more of them)
		yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
		wob = 1 + 0.3 * np.sin(xx * 0.09 + yy * 0.07)
		for _ in range(16 if old else 9):
			cx, cy, rad = r.uniform(0, w), r.uniform(0, h), r.uniform(18, 46) * s
			for ox in (-w, 0, w):
				for oy in (-h, 0, h):
					d = np.hypot(xx - cx - ox, yy - cy - oy) / rad
					k = np.clip(np.clip(1.2 - d, 0, 1) * 0.55 * wob, 0, 0.7)
					px[..., :3] *= (1 - k)[..., None]
	if old:
		rim = np.clip(tone * 1.05, 0, 1)  # (old bone: the cracks' rims have gone dull too)
	for _ in range(12 if old else 5):  # cracks: uneven zigzags with a pale worn rim
		x, y = r.uniform(0, w), r.uniform(0, h)
		ang = r.uniform(0, math.pi)
		pts = [(x, y)]
		for _ in range(7):
			ang += r.uniform(-0.7, 0.7)
			step = r.uniform(14, 30) * s
			x, y = x + math.cos(ang) * step, y + math.sin(ang) * step
			pts.append((x, y))
		for col, wd in ((rim, 9 * s), (dark, 5.5 * s)):
			for i in range(len(pts) - 1):
				tw = 1 - 0.6 * i / len(pts)
				seg(*pts[i], *pts[i + 1], max(2, wd * tw), col)
	for _ in range(4):  # pick scratches: 2-3 straight parallel gouges
		x, y = r.uniform(0, w), r.uniform(0, h)
		ang, ln = r.uniform(0, math.pi), r.uniform(70, 130) * s
		dx, dy = math.cos(ang), math.sin(ang)
		for j in range(r.randint(2, 3)):
			ox, oy = -dy * j * 11 * s, dx * j * 11 * s
			for col, wd in ((rim, 7 * s), (dark, 4 * s)):
				seg(x + ox, y + oy, x + ox + dx * ln, y + oy + dy * ln, wd, col)


def socket_mat():
	if "socket" not in _mats:
		m = bpy.data.materials.new("socket_black")
		m.use_nodes = True
		b = m.node_tree.nodes["Principled BSDF"]
		b.inputs["Base Color"].default_value = (0.008, 0.007, 0.007, 1)
		b.inputs["Roughness"].default_value = 1.0
		_mats["socket"] = m
	return _mats["socket"]


def glow_mat(name, rgb, strength):
	m = bpy.data.materials.new(name)
	m.use_nodes = True
	b = m.node_tree.nodes["Principled BSDF"]
	b.inputs["Base Color"].default_value = (*rgb, 1)
	b.inputs["Emission Color"].default_value = (*rgb, 1)
	b.inputs["Emission Strength"].default_value = strength
	return m


def classify(rgb):
	"""The pack paints by colour cells: light warm = bone, strong red = cloth, grey = metal, the rest = leather."""
	h, s, v = colorsys.rgb_to_hsv(*rgb)
	if s < 0.1 and v < 0.85:
		return "metal"
	if s > 0.25 and (h > 0.85 or h < 0.02):
		return "cloth"
	if v > 0.6 and s < 0.5 and h <= 0.15:  # the pack's shaded bone (it was painted leather: brown patches)
		return "bone"
	if v > 0.5 and s >= 0.5 and h <= 0.1:  # the red-brown shirt and the Rat's cloak
		return "shirt"
	if v > 0.62 and s < 0.4 and 0.02 <= h <= 0.2:
		return "bone"
	if v > 0.55 and s < 0.25:
		return "bone"
	return "leather"


def uv_box(o, tile):
	"""Like kit._uv_box, one material at a time (each its own picture size)."""
	bpy.ops.object.select_all(action="DESELECT")
	o.select_set(True)
	bpy.context.view_layer.objects.active = o
	for i, slot in enumerate(o.material_slots):
		t = slot.material.get("tile") if slot.material else None
		if not t:
			continue
		bpy.ops.object.mode_set(mode="EDIT")
		bpy.ops.mesh.select_all(action="DESELECT")
		o.active_material_index = i
		bpy.ops.object.material_slot_select()
		bpy.ops.uv.cube_project(cube_size=t, scale_to_bounds=False)
		bpy.ops.object.mode_set(mode="OBJECT")
	uv = o.data.uv_layers.active.data
	du, dv = rng.random(), rng.random()
	for d in uv:
		d.uv = (d.uv[0] + du, d.uv[1] + dv)


def repaint(o, cfg):
	"""Read each face's colour off the pack's picture, then give it our painted material of that kind."""
	me = o.data
	if o.name.endswith("_Eyes"):  # owner, Nov 21 (F527): pitch-black eyes ("socket", not a flashing "eye*" material)
		me.materials.clear()
		me.materials.append(socket_mat())
		return
	src = me.materials[0]
	img = next(n.image for n in src.node_tree.nodes if n.type == "TEX_IMAGE")
	w, h = img.size
	px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
	uv = me.uv_layers.active.data
	kinds = list(cfg["paint"])
	slots = {}
	me.materials.clear()
	for k in kinds:
		slots[k] = len(me.materials)
		me.materials.append(paint_mat(cfg["paint"][k], glow=cfg.get("ghost") if k in ("bone",) else None))
	for f in me.polygons:
		u = sum(uv[l].uv[0] for l in f.loop_indices) / f.loop_total
		v = sum(uv[l].uv[1] for l in f.loop_indices) / f.loop_total
		c = px[min(h - 1, int((v % 1) * h)), min(w - 1, int((u % 1) * w)), :3]
		f.material_index = slots[classify(tuple(float(x) for x in c))]
		if o.name.endswith("_Head") and max(c) < 0.3:  # the inside of the eye sockets: black as well
			if "socket" not in slots:
				slots["socket"] = len(me.materials)
				me.materials.append(socket_mat())
			f.material_index = slots["socket"]
	uv_box(o, None)


def skin_to(o, arm, bone):
	"""Make a loose part move with one bone (weight 1), like the rest of the body."""
	vg = o.vertex_groups.get(bone) or o.vertex_groups.new(name=bone)
	vg.add(range(len(o.data.vertices)), 1.0, "REPLACE")
	if not any(m.type == "ARMATURE" for m in o.modifiers):
		m = o.modifiers.new("Armature", "ARMATURE")
		m.object = arm
	o.parent = arm
	o.matrix_parent_inverse = arm.matrix_world.inverted()


def unparent_bone(o, arm):
	"""Bone-parented parts (the cape) become skinned parts: same place, weight 1 to that bone."""
	bone = o.parent_bone
	mw = o.matrix_world.copy()
	o.parent = None
	o.data.transform(mw)
	o.matrix_world = Matrix.Identity(4)
	skin_to(o, arm, bone)


def apply_mods(o, keep_armature=False):
	bpy.ops.object.select_all(action="DESELECT")
	o.select_set(True)
	bpy.context.view_layer.objects.active = o
	for m in list(o.modifiers):
		if keep_armature and m.type == "ARMATURE":
			continue
		bpy.ops.object.modifier_apply(modifier=m.name)


def reshape(arm, meshes, cfg):
	"""Stoop, broad chest: pose the bones, bake that into the skin and the rest pose (the moves then keep it)."""
	arm.animation_data.action = None
	for pb in arm.pose.bones:
		pb.rotation_mode = "QUATERNION"
		pb.location = (0, 0, 0)
		pb.rotation_quaternion = (1, 0, 0, 0)
		pb.scale = (1, 1, 1)
	for b, deg in cfg["pose"].items():
		arm.pose.bones[b].rotation_quaternion = Euler([math.radians(a) for a in deg]).to_quaternion()
	arm.pose.bones["chest"].scale = cfg["chest_scale"]
	# owner, Nov 21 (F527): the pack's big cartoon skull is shrunk to a normal head, a bit narrower than tall
	# (bone space: x = width, y = up, z = depth); the 1/chest part undoes the chest's scale the head inherits
	hs = HEAD_SCALE
	arm.pose.bones["head"].scale = tuple(hs[i] / cfg["chest_scale"][i] for i in range(3))
	bpy.context.view_layer.update()
	for o in meshes:
		apply_mods(o)
	bpy.ops.object.select_all(action="DESELECT")
	bpy.context.view_layer.objects.active = arm
	arm.select_set(True)
	bpy.ops.object.mode_set(mode="POSE")
	bpy.ops.pose.select_all(action="SELECT")
	bpy.ops.pose.armature_apply(selected=False)
	bpy.ops.object.mode_set(mode="OBJECT")
	for o in meshes:
		m = o.modifiers.new("Armature", "ARMATURE")
		m.object = arm


def slim(arm, meshes):
	"""Nov 22 (owner: 'not toy-ish, drastic'): squeeze every surface point toward its bones (in the rest pose, after
	reshape). Each bone moves the point its own way; the point ends up at the weighted mix, so elbows and knees
	stay smooth. The bone lines themselves stay put, so every move still fits."""
	mw = arm.matrix_world
	bones = {}
	for b in arm.data.bones:
		base = b.name.split(".")[0]
		if base in SLIM_LIMB or base in SLIM_END or base in SLIM_TORSO:
			x = (mw.to_3x3() @ b.x_axis).normalized()
			bones[b.name] = (base, mw @ b.head_local, mw @ b.tail_local, x)
	spine_x = (mw.to_3x3() @ arm.data.bones["hips"].x_axis).normalized()
	hip_z, neck_z = (mw @ arm.data.bones["hips"].head_local).z, (mw @ arm.data.bones["head"].head_local).z

	def move(base, h, t, bx, p):
		if base in SLIM_LIMB:
			mid, ends = SLIM_LIMB[base]
			ax = t - h
			L2 = ax.length_squared
			s = max(0.0, min(1.0, (p - h).dot(ax) / L2))
			on = h + ax * s
			f = ends + (mid - ends) * math.sin(math.pi * s)  # thinnest at the middle of the bone
			return on + (p - on) * f
		if base in SLIM_END:
			k = SLIM_END[base]
			if base in ("foot", "toes"):  # narrower and shorter, the soles stay on the floor
				return Vector((h.x + (p.x - h.x) * k, h.y + (p.y - h.y) * k, p.z))
			c = (h + t) * 0.5  # fists shrink round their middle, so they still close round the handle
			return c + (p - c) * k
		wf, df = SLIM_TORSO[base]
		at, sp, wk, dk = WAIST
		bell = math.exp(-(((p.z - hip_z) / (neck_z - hip_z) - at) / sp) ** 2)
		wf, df = wf * (1 - wk * bell), df * (1 - dk * bell)
		ax = (t - h).normalized()
		d = p - h
		along = ax * d.dot(ax)
		perp = d - along
		w = spine_x * perp.dot(spine_x)  # side to side
		return h + along + w * wf + (perp - w) * df  # (front to back: the rest)

	for o in meshes:
		if o.name.endswith(("_Head", "_Jaw", "_Eyes")):
			continue  # (the head has its own scale: HEAD_SCALE)
		names = {g.index: g.name for g in o.vertex_groups}
		om, oi = o.matrix_world, o.matrix_world.inverted()
		for v in o.data.vertices:
			p = om @ v.co
			acc, tw = Vector((0, 0, 0)), 0.0
			for g in v.groups:
				bn = names.get(g.group)
				if g.weight <= 0 or bn not in bones:
					continue
				acc += move(*bones[bn], p) * g.weight
				tw += g.weight
			if tw > 0:
				rest = 1.0 - min(tw, 1.0)
				v.co = oi @ ((acc / tw) * min(tw, 1.0) + p * rest)


def bounds(objs):
	vs = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
	return Vector([min(v[i] for v in vs) for i in range(3)]), Vector([max(v[i] for v in vs) for i in range(3)])


def group(objs, name):
	"""Join the gear's kit parts (modifiers applied) into one object."""
	for o in objs:
		apply_mods(o)
	bpy.ops.object.select_all(action="DESELECT")
	for o in objs:
		o.select_set(True)
	bpy.context.view_layer.objects.active = objs[0]
	bpy.ops.object.join()
	o = bpy.context.object
	# the joined object keeps the first part's own place and turn; place() only moves the shape, so that leftover
	# turn threw the Orrin tools a metre out of the hand (F1040, F1034: the handle cylinder was first). Bake it in.
	bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
	o.name = name
	return o


def new_objs(before):
	return [o for o in bpy.data.objects if o not in before and o.type == "MESH"]


# ---------------------------------------------------------------- gear (built in the rest pose, armature space)

def beard(jaw_lo, jaw_hi, chest_front, cfg):
	"""A chunky dwarf beard over the chest: a solid pad under the jaw, flat thick locks fanned below it (longest in
	the middle), each lock a 4-sided wedge with a chopped tip; a moustache round the mouth. Every lock overlaps the pad."""
	before = set(bpy.data.objects)
	m = paint_mat(cfg["beard"])
	length, width = cfg["beard_len"], cfg["beard_w"] * (0.5 + 0.5 * HK)  # (F527: narrower with the smaller jaw)
	k = HK
	front = min(jaw_lo.y + 0.06 * k, chest_front - 0.02)  # in front of the ribs, not inside them
	top = jaw_lo.z + 0.14 * k
	pf, pb = min(jaw_lo.y + 0.02 * k, front), jaw_lo.y + 0.18 * k  # the pad reaches forward to the locks (F527)
	kit.box((width, pb - pf, 0.2 * k), (0, (pf + pb) / 2, top - 0.06 * k), m, bevel=0.04 * k, wobble=0.015 * k)  # the pad
	n = 5
	for i in range(n):
		t = i / (n - 1) - 0.5
		ln = length * (1.0 - 0.7 * abs(t)) * rng.uniform(0.92, 1.04)
		w = width / n * 1.45
		bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=w * 0.2, radius2=w, depth=ln, location=(0, 0, 0),
			rotation=(0, 0, math.radians(45)))
		o = bpy.context.object
		o.scale = (1.0, 0.45, 1.0)
		bpy.ops.object.transform_apply(scale=True, rotation=True)
		o.location = (t * width * 0.86, front - w * 0.2 + 0.03 * abs(t) + 0.022 * (i % 2), top - 0.08 * k - ln / 2)  # neighbours at their own depth: no flicker
		o.rotation_euler = (math.radians(-8), math.radians(-t * 26), 0)
		o.data.materials.append(m)
		kit.roughen(o, amount=0.014, cuts=1, seed=i)
	for s in (-1, 1):  # moustache
		# (owner, Nov 22: it floated above the beard with a gap once the head got smaller: now it rests on the beard's top)
		o = kit.cone(0.06 * k, 0.02 * k, 0.24 * k, (s * 0.11 * k, front - 0.03 * k + cfg.get("tache_in", 0.0), top + 0.01 * k), m, rot=(0, s * 66, 0), verts=5, bevel=0.0)
		o.scale = (1.0, 0.6, 1.0)
	objs = new_objs(before)
	if cfg.get("new_beard"):  # F1343 (owner, Dec 11: "still blocky"): swept wavy locks, skeleton_gear.py
		# (the old blocks above are still made, then thrown away: they use the shared dice, and skipping them moved the
		# helmet's dents onto the skull, shimmer)
		for o in objs:
			bpy.data.objects.remove(o, do_unlink=True)
		objs = skeleton_gear.beard(jaw_lo, front, top, width, length, k, PAINT[cfg["beard"]][1], cfg["beard"],
			cfg.get("tache_in", 0.0), seed=len(cfg["beard"]), old=bool(cfg.get("old_beard")))
		return group(objs, "beard")
	for o in objs:
		uv_box(o, None)
	return group(objs, "beard")


def helmet(head_lo, head_hi, kind):
	"""A miner's helmet like the sheet's: a chunky dome, a brim, an iron band with rivets; a lamp in front."""
	if kind == "hood":   # (the Rune Caller keeps the pack's hood up: nothing on the head)
		return None, None
	before = set(bpy.data.objects)
	cx, cy = (head_lo.x + head_hi.x) / 2, (head_lo.y + head_hi.y) / 2 - 0.01 * HK
	rx = (head_hi.x - head_lo.x) / 2 * 1.24
	ry = (head_hi.y - head_lo.y) / 2 * 1.3  # (F527: the smaller skull's back poked through the dome)
	z0 = head_hi.z - (0.42 if kind not in SHALLOW else 0.36) * HK
	tall = head_hi.z + {"foreman": 0.12, "ember": 0.12, "grille": 0.2, "smith": 0.09, "smeltmask": 0.1, "master": 0.13}.get(kind, 0.07) * HK - z0  # the dome's top clears the skull
	shell = paint_mat({"warden": "plank_rot", "captain": "brass", "acolyte": "robe_deep", "ringer": "bronze_bell", "smith": "leather_scorch", "grille": "iron_soot", "gearcrown": "brass", "smeltmask": "leather_scorch", "master": "iron_dent", "halfhelm": "iron_dent"}.get(kind, "iron_black"))  # (round 3: black helmets, the Rat's cap too)
	band = paint_mat({"captain": "brass_dark", "acolyte": "bronze_dark", "ringer": "bronze_dark", "smith": "leather_apron", "ember": "iron_soot", "gearcrown": "brass_dark", "smeltmask": "iron_soot", "master": "iron_soot"}.get(kind, "iron_black"))
	# dome: a squashed low-poly half ball, a bit dented
	bpy.ops.mesh.primitive_uv_sphere_add(segments=10, ring_count=6, radius=1.0, location=(cx, cy, z0))
	d = bpy.context.object
	bm = bmesh.new()
	bm.from_mesh(d.data)
	bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -0.01], context="VERTS")
	if kind == "halfhelm":  # his name: a chunk broke out of the dome's right back (a jagged edge)
		bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.x > 0.32 + rng.uniform(-0.1, 0.1) and v.co.y > -0.15 + rng.uniform(-0.12, 0.12)], context="VERTS")
	for v in bm.verts:
		v.co.x *= rx
		v.co.y *= ry
		if kind == "grille":  # the Forge Guard's helm: a flat top
			v.co.z = min(v.co.z, 0.72)
		v.co.z *= tall + rng.uniform(-0.015, 0.015)
		v.co += Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1))) * 0.012 * HK
	bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.035 * HK)
	bm.to_mesh(d.data)
	bm.free()
	d.data.materials.append(shell)
	for p in d.data.polygons:
		p.use_smooth = False
	# brim: a flat ring all round (wider at the back on the foreman's); the soldier's helm has none (the band is its edge)
	bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=1.0, depth=0.04 * HK, location=(cx, cy, z0 + 0.0))
	b = bpy.context.object
	b.scale = (rx * 1.2, ry * 1.2, 1)
	bpy.ops.object.transform_apply(scale=True)
	kit.roughen(b, amount=0.01 * HK, cuts=1, seed=5)
	b.data.materials.append(shell)
	if kind == "halfhelm":
		bpy.data.objects.remove(b)
		b = None
	# band with rivets
	bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=1.0, depth=0.075 * HK, location=(cx, cy, z0 + 0.065 * HK))
	r = bpy.context.object
	r.scale = (rx * 1.02, ry * 1.02, 1)
	bpy.ops.object.transform_apply(scale=True)
	r.data.materials.append(band)
	for k in range(8):
		a = 2 * math.pi * k / 8 + 0.2
		kit.rivet((cx + math.cos(a) * rx * 1.04, cy + math.sin(a) * ry * 1.04, z0 + 0.065 * HK), band, r=0.02 * HK)
	if kind not in ("cap", "acolyte", "smith", "grille", "gearcrown", "smeltmask", "master", "halfhelm"):  # the ridge over the top (the sheet's strap)
		bpy.ops.mesh.primitive_torus_add(major_radius=1.0, minor_radius=0.035 * HK, major_segments=16, minor_segments=4,
			location=(cx, cy, z0), rotation=(0, math.radians(90), 0))
		st = bpy.context.object  # the strap over the top, following the dome
		st.scale = (tall + 0.02 * HK, ry + 0.02 * HK, tall + 0.02 * HK)
		bpy.ops.object.transform_apply(scale=True, rotation=True)
		bm = bmesh.new()
		bm.from_mesh(st.data)
		bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < z0 + 0.04 * HK - st.location.z], context="VERTS")
		bm.to_mesh(st.data)
		bm.free()
		st.data.materials.append(band)
		uv_box(st, None)
	for o in (d, b, r):
		if o:
			uv_box(o, None)
	parts = new_objs(before)
	front = (cx, cy - ry * 1.04, z0 + 0.12 * HK)
	glow = None
	if kind in ("miner", "foreman"):  # lamp: a copper cup on a bracket, glass broken on the Lost Miner's
		cop = paint_mat("copper")
		k = HK
		kit.box((0.12 * k, 0.05 * k, 0.12 * k), (front[0], front[1] - 0.005 * k, front[2]), band, bevel=0.012 * k, wobble=0.004 * k)
		kit.cylinder(0.075 * k, 0.09 * k, (front[0], front[1] - 0.07 * k, front[2] + 0.01 * k), cop, rot=(90, 0, 0), verts=10, bevel=0.008 * k)
		kit.ring(0.075 * k, 0.014 * k, (front[0], front[1] - 0.115 * k, front[2] + 0.01 * k), band, rot=(90, 0, 0), seg=12)
		parts = new_objs(before)
		before2 = set(bpy.data.objects)
		if kind == "foreman":
			kit.cylinder(0.062 * k, 0.012 * k, (front[0], front[1] - 0.115 * k - 0.004, front[2] + 0.01 * k), glow_mat("lamp_glow", (1.0, 0.72, 0.3), 4.0), rot=(90, 0, 0), verts=10, bevel=0.0)
			glow = new_objs(before2)[0]
			glow.name = "lamp_glow"
		else:
			kit.cylinder(0.062 * k, 0.012 * k, (front[0], front[1] - 0.115 * k - 0.004, front[2] + 0.01 * k), kit.mat("charcoal"), rot=(90, 0, 0), verts=10, bevel=0.0)
			parts += new_objs(before2)
		if kind == "foreman":  # the badge on the band's side (the sheet's octagon with a peak)
			pass
	if kind == "captain":  # the Vault Captain's brass helm: no lamp; a crest of chunky blocks over the top, a nose guard
		before2 = set(bpy.data.objects)
		k = HK
		dk = paint_mat("brass_dark")
		for i in range(5):  # front to back over the dome, each block overlapping the next (no gaps, no shimmer)
			t = (i - 2) / 2.4
			a = t * 1.05
			y = cy + math.sin(a) * ry * 0.98
			z = z0 + math.cos(a) * tall * 0.98
			kit.box((0.07 * k, 0.13 * k, 0.11 * k - abs(t) * 0.03 * k), (cx, y, z + 0.04 * k), dk, bevel=0.012 * k, wobble=0.006 * k,
				rot=(-math.degrees(a), 0, rng.uniform(-2, 2)))
		kit.box((0.06 * k, 0.05 * k, 0.2 * k), (cx, cy - ry * 1.08, z0 - 0.04 * k), dk, bevel=0.012 * k, wobble=0.005 * k)  # nose guard
		kit.rivet((cx, cy - ry * 1.13, z0 + 0.03 * k), dk, r=0.018 * k)
		parts += new_objs(before2)
	if kind == "halfhelm":  # nose guard, one cheek guard on the whole (left) side, a dent knocked into the brow
		before2 = set(bpy.data.objects)
		k = HK
		kit.box((0.065 * k, 0.05 * k, 0.22 * k), (cx, cy - ry * 1.06, z0 - 0.05 * k), band, bevel=0.012 * k, wobble=0.005 * k)
		kit.rivet((cx, cy - ry * 1.11, z0 + 0.04 * k), band, r=0.018 * k)
		kit.box((0.05 * k, 0.16 * k, 0.2 * k), (cx - rx * 1.04, cy - ry * 0.35, z0 - 0.06 * k), shell, bevel=0.014 * k, wobble=0.006 * k,
			rot=(0, -8, rng.uniform(-3, 3)))
		kit.rivet((cx - rx * 1.03, cy - ry * 0.35, z0 + 0.0), band, r=0.016 * k)
		parts += new_objs(before2)
	if kind == "acolyte":  # the Rune Elder's cap: a tall soft cone rising out of the dome, tip bent back; a glowing rune in front
		before2 = set(bpy.data.objects)
		k = HK
		kit.cone(rx * 0.82, rx * 0.5, 0.2 * k, (cx, cy, z0 + tall * 0.75 + 0.1 * k), shell, verts=10, bevel=0.01 * k)
		kit.cone(rx * 0.54, 0.03 * k, 0.24 * k, (cx, cy + 0.04 * k, z0 + tall * 0.75 + 0.3 * k), shell, rot=(-14, 0, 0), verts=10, bevel=0.01 * k)
		parts += new_objs(before2)
		before2 = set(bpy.data.objects)
		kit.gem((cx, cy - ry * 1.07, z0 + 0.065 * k), (0.035 * k, 0.02 * k, 0.05 * k), glow_mat("rune_glow", (1.0, 0.55, 0.15), 4.0), seed=3)
		glow = new_objs(before2)[0]
		glow.name = "rune_glow"
	if kind == "ringer":  # the Bell-Ringer's bronze helm: no lamp; a bell's crown loop on top
		before2 = set(bpy.data.objects)
		k = HK
		kit.cylinder(rx * 0.35, 0.05 * k, (cx, cy, z0 + tall + 0.0 * k), band, verts=12, bevel=0.01 * k)
		kit.ring(0.06 * k, 0.018 * k, (cx, cy, z0 + tall + 0.07 * k), band, rot=(90, 0, 0), seg=12)
		parts += new_objs(before2)
	if kind == "warden":  # the Prop Warden's timber helm: no lamp, moss growing over the top and spilling on the brim
		before2 = set(bpy.data.objects)
		k = HK
		moss_clump((cx + 0.03 * k, cy + 0.02 * k, z0 + tall * 0.92), (rx * 0.75, ry * 0.7, 0.07 * k))
		moss_clump((cx - rx * 0.62, cy + ry * 0.35, z0 + tall * 0.55), (0.11 * k, 0.13 * k, 0.07 * k))
		moss_clump((cx + rx * 0.9, cy - ry * 0.2, z0 + 0.03 * k), (0.12 * k, 0.15 * k, 0.05 * k))
		parts += new_objs(before2)
	if kind == "grille":  # the Forge Guard's helm: a flat iron lid on top, a face grille of bars hung from the brim
		before2 = set(bpy.data.objects)
		k = HK
		top = z0 + tall * 0.72
		lid = kit.cylinder(1.0, 0.03 * k, (cx, cy, top + 0.005 * k), band, verts=12, bevel=0.008 * k)
		for v in lid.data.vertices:  # (the lid's points are round its own middle)
			v.co.x, v.co.y = v.co.x * rx * 0.78, v.co.y * ry * 0.78
		gy = cy - ry * 1.1  # in front of the face, inside the brim's edge (the bars hang from it)
		low = z0 - 0.3 * k
		for x in (-0.36, -0.12, 0.12, 0.36):
			kit.box((0.026 * k, 0.026 * k, z0 - low + 0.02 * k), (cx + x * rx, gy + abs(x) * 0.25 * ry, (z0 + low) / 2), band, bevel=0.006 * k, wobble=0.003 * k)
		for z in (z0 - 0.13 * k, low + 0.012 * k):
			kit.box((rx * 0.86, 0.024 * k, 0.024 * k), (cx, gy - 0.018 * k, z), band, bevel=0.006 * k, wobble=0.003 * k)
		for x in (-0.36, 0.36):
			kit.rivet((cx + x * rx, gy - 0.03 * k, z0 - 0.13 * k), band, r=0.016 * k)
		parts += new_objs(before2)
	if kind == "smith":  # the Slag Thrower's soft leather cap: a rolled brim band, a flap hanging over the back of the neck
		before2 = set(bpy.data.objects)
		k = HK
		kit.box((rx * 1.5, 0.03 * k, 0.16 * k), (cx, cy + ry * 1.12, z0 - 0.06 * k), shell, bevel=0.01 * k, wobble=0.006 * k, rot=(-14, 0, 0))
		parts += new_objs(before2)
	if kind == "gearcrown":  # the Gearmaster's brass helm: a crown of gear teeth standing on the band, a cog on the brow
		before2 = set(bpy.data.objects)
		k = HK
		for i in range(14):
			a = 2 * math.pi * i / 14 + 0.11
			if math.sin(a) < -0.93:
				continue  # (none right over the brow cog)
			kit.box((0.05 * k, 0.04 * k, 0.085 * k), (cx + math.cos(a) * rx * 0.99, cy + math.sin(a) * ry * 0.99, z0 + 0.14 * k), band,
				bevel=0.008 * k, wobble=0.003 * k, rot=(0, 0, math.degrees(a) + 90))  # (each stands 5 mm into the band's top)
		ec = (cx, cy - ry * 1.07, z0 + 0.1 * k)  # the brow cog: a little brass wheel pressed into the band, teeth all round
		kit.cylinder(0.06 * k, 0.03 * k, ec, band, rot=(90, 0, 0), verts=12, bevel=0.005 * k)
		for i in range(8):
			a = 2 * math.pi * i / 8
			kit.box((0.026 * k, 0.026 * k, 0.03 * k), (ec[0] + math.cos(a) * 0.068 * k, ec[1], ec[2] + math.sin(a) * 0.068 * k), band,
				bevel=0.004 * k, wobble=0.0, rot=(0, -math.degrees(a), 0))
		parts += new_objs(before2)
		before2 = set(bpy.data.objects)
		kit.cylinder(0.026 * k, 0.05 * k, (ec[0], ec[1] - 0.004 * k, ec[2]), glow_mat("glow_gear", (1.0, 0.62, 0.18), 4.0), rot=(90, 0, 0), verts=8, bevel=0.003 * k)
		glow = group(new_objs(before2), "gear_glow")
	if kind == "smeltmask":  # the Smeltwarden's hooded leather mask: flaps down the back and sides, an iron visor with eye slits
		before2 = set(bpy.data.objects)
		k = HK
		kit.box((rx * 1.7, 0.035 * k, 0.26 * k), (cx, cy + ry * 1.14, z0 - 0.1 * k), shell, bevel=0.012 * k, wobble=0.008 * k, rot=(-10, 0, 0))
		for sx in (-1, 1):  # side flaps over the ears (hung from the brim)
			kit.box((0.035 * k, ry * 1.3, 0.2 * k), (cx + sx * rx * 1.14, cy + ry * 0.1, z0 - 0.07 * k), shell, bevel=0.01 * k, wobble=0.006 * k, rot=(0, sx * 8, 0))
		vy = cy - ry * 1.13
		kit.box((rx * 1.05, 0.03 * k, 0.17 * k), (cx, vy, z0 - 0.07 * k), band, bevel=0.01 * k, wobble=0.004 * k)  # the visor's middle (hung from the brim)
		for sx in (-1, 1):  # its cheeks, bent back round the face
			kit.box((rx * 0.55, 0.03 * k, 0.15 * k), (cx + sx * rx * 0.72, vy + ry * 0.2, z0 - 0.07 * k), band, bevel=0.01 * k, wobble=0.004 * k, rot=(0, 0, sx * 32))
			kit.rivet((cx + sx * rx * 0.4, vy - 0.018 * k, z0 - 0.015 * k), band, r=0.015 * k)
			kit.rivet((cx + sx * rx * 0.4, vy - 0.018 * k, z0 - 0.13 * k), band, r=0.015 * k)
		parts += new_objs(before2)
		before2 = set(bpy.data.objects)
		hot = glow_mat("glow_ember", (1.0, 0.45, 0.1), 4.0)
		for sx in (-1, 1):  # two eye slits glowing through the visor (each sunk half into it)
			kit.box((0.11 * k, 0.04 * k, 0.022 * k), (cx + sx * rx * 0.34, vy - 0.012 * k, z0 - 0.075 * k), hot, bevel=0.0, wobble=0.0)
		glow = group(new_objs(before2), "ember_glow")
	if kind == "master":  # the Master of the Works' helm: a tall crest of iron blocks over the top, a visor with one glowing slit
		before2 = set(bpy.data.objects)
		k = HK
		for i in range(6):  # front to back over the dome, each block overlapping the next (no gaps, no shimmer); tallest mid-way
			t = (i - 2.5) / 2.9
			a = t * 1.1
			y = cy + math.sin(a) * ry * 0.98
			z = z0 + math.cos(a) * tall * 0.98
			kit.box((0.06 * k, 0.12 * k, 0.17 * k - abs(t) * 0.07 * k), (cx, y, z + 0.06 * k), band, bevel=0.012 * k, wobble=0.007 * k,
				rot=(-math.degrees(a), 0, rng.uniform(-3, 3)))
		vy = cy - ry * 1.12
		kit.box((rx * 1.15, 0.035 * k, 0.2 * k), (cx, vy, z0 - 0.08 * k), shell, bevel=0.012 * k, wobble=0.006 * k)  # the visor (hung from the brim)
		for sx in (-1, 1):  # its cheeks, bent back round the face, a rivet each
			kit.box((rx * 0.5, 0.035 * k, 0.18 * k), (cx + sx * rx * 0.78, vy + ry * 0.22, z0 - 0.08 * k), shell, bevel=0.012 * k, wobble=0.005 * k, rot=(0, 0, sx * 34))
			kit.rivet((cx + sx * rx * 0.44, vy - 0.02 * k, z0 - 0.02 * k), band, r=0.017 * k)
		kit.box((0.05 * k, 0.05 * k, 0.12 * k), (cx, vy - 0.02 * k, z0 - 0.16 * k), band, bevel=0.01 * k, wobble=0.004 * k)  # a nose bar under the slit
		parts += new_objs(before2)
		before2 = set(bpy.data.objects)
		kit.box((rx * 0.85, 0.045 * k, 0.03 * k), (cx, vy - 0.012 * k, z0 - 0.06 * k), glow_mat("glow_ember", (1.0, 0.4, 0.08), 4.0), bevel=0.0, wobble=0.0)  # the eye slit (sunk half into the visor)
		glow = group(new_objs(before2), "ember_glow")
	if kind == "ember":  # the Forge Foreman's helm: black iron, a brow plate, glowing cracks running over the dome
		before2 = set(bpy.data.objects)
		k = HK
		kit.box((rx * 1.3, 0.05 * k, 0.07 * k), (cx, cy - ry * 1.06, z0 + 0.1 * k), band, bevel=0.012 * k, wobble=0.005 * k)
		parts += new_objs(before2)
		before2 = set(bpy.data.objects)
		hot = glow_mat("glow_ember", (1.0, 0.36, 0.08), 4.0)
		for a0, e0, steps in ((-0.6, 0.25, 4), (0.5, 0.35, 4), (2.6, 0.2, 3), (-2.4, 0.3, 3), (1.4, 0.55, 3)):
			a, e = a0, e0
			for i in range(steps):  # a zigzag of short glowing chips, each sunk half into the dome
				a2, e2 = a + rng.uniform(-0.22, 0.22), e + 0.14
				am, em = (a + a2) / 2, min(1.35, (e + e2) / 2)
				p = Vector((cx + math.cos(am) * math.cos(em) * rx, cy + math.sin(am) * math.cos(em) * ry, z0 + math.sin(em) * tall))
				n = Vector((math.cos(am) * math.cos(em) / rx, math.sin(am) * math.cos(em) / ry, math.sin(em) / tall)).normalized()
				q = n.to_track_quat("Z", "Y").to_euler()
				kit.box((0.022 * k, 0.07 * k, 0.03 * k), tuple(p), hot, bevel=0.0, wobble=0.0, rot=tuple(math.degrees(v) for v in q))
				a, e = a2, e2
		glow = group(new_objs(before2), "ember_glow")
	return group([p for p in parts if p is not glow], "helmet"), glow


# ---------------------------------------------------------------- cracked skulls (owner, Nov 21: F527)
# The skull's bone faces get their own picture: the creature's bone paint, with bold cracks (a dark groove with a
# pale worn rim, rule 6) and pick scratches painted in. Each of the 6 sides of the skull has its own square of the
# picture (a crack on the forehead doesn't repeat on the back of the head). Cracks are drawn round the skull in
# "around" degrees (0 = the face, 90 = his left side) and "up" (0 = the eyes, 1 = the helmet's brim, -1 = below).
CRACKS = {
	"rune_caller": [("c", -14, 1.1, -34, -0.8, 1.0), ("c", 30, 0.3, 50, -0.6, 0.7), ("s", 50, 1.0, 66, -0.4, 0.6),
		("s", 60, 1.0, 76, -0.35, 0.6)],
	"rune_elder": [("c", 18, 1.1, 40, -0.8, 1.1), ("c", -28, 0.5, -50, -0.9, 0.8), ("s", -56, 1.0, -72, -0.4, 0.65),
		("c", 160, 1.1, 185, -0.9, 1.0)],
	"bell_ringer": [("c", -20, 1.1, -44, -0.8, 1.1), ("c", 28, 0.9, 50, -0.9, 0.9), ("s", 58, 1.0, 74, -0.4, 0.65),
		("s", 68, 1.0, 84, -0.35, 0.65), ("c", 170, 1.1, 192, -0.9, 1.0)],
	# (kind, around0, up0, around1, up1, width): "c" = a zigzag crack, "s" = a straight pick scratch
	"tunnel_rat": [("c", 14, 1.1, 34, -0.9, 1.0), ("c", 24, 0.2, 58, -0.2, 0.6), ("s", -30, 1.0, -46, -0.5, 0.6),
		("s", -40, 1.0, -56, -0.45, 0.6), ("s", -50, 1.0, -66, -0.4, 0.6), ("c", 170, 1.1, 150, -1.0, 0.9)],
	"lost_miner": [("c", -12, 1.1, -36, -0.9, 1.0), ("c", -24, 0.2, -2, -0.5, 0.6), ("c", 34, 0.0, 44, -1.1, 0.8),
		("s", 48, 1.0, 64, -0.4, 0.6), ("s", 58, 1.0, 74, -0.35, 0.6), ("s", 68, 1.0, 84, -0.3, 0.6),
		("c", -150, 1.1, -170, -1.0, 0.9)],
	"foreman": [("c", 16, 1.1, 36, -0.8, 1.1), ("c", 26, 0.3, 60, -0.1, 0.7), ("c", -30, 0.1, -44, -1.1, 0.9),
		("s", -46, 1.0, -64, -0.4, 0.65), ("s", -56, 1.0, -74, -0.35, 0.65), ("s", -66, 1.0, -84, -0.3, 0.65),
		("c", 165, 1.1, 190, -0.9, 1.0), ("c", 100, 1.1, 115, -0.6, 0.8)],
	"halfhelm": [("c", -62, 1.4, -92, -0.8, 1.3), ("c", -100, 1.3, -78, -0.6, 1.0), ("s", 24, 1.0, 40, -0.4, 0.6),
		("s", -20, 0.9, -36, -0.5, 0.6), ("c", -150, 1.2, -175, -0.9, 1.0)],  # (the big ones on his bare right side)
	"vault_captain": [("c", 20, 1.1, 42, -0.8, 1.1), ("c", -32, 0.9, -54, -0.9, 0.9), ("s", -60, 1.0, -76, -0.4, 0.65),
		("s", -70, 1.0, -86, -0.35, 0.65), ("c", -165, 1.1, -190, -0.9, 1.0)],
	"slag_thrower": [("c", 16, 1.1, 38, -0.8, 1.0), ("c", -26, 0.4, -48, -0.6, 0.7), ("s", -54, 1.0, -70, -0.4, 0.6),
		("c", 165, 1.1, 188, -0.9, 0.9)],
	"forge_guard": [("c", -16, 1.1, -38, -0.8, 1.1), ("c", 30, 0.8, 54, -0.9, 0.9), ("s", 60, 1.0, 76, -0.4, 0.65),
		("c", -160, 1.1, -185, -0.9, 1.0)],
	"forge_foreman": [("c", 22, 1.1, 44, -0.8, 1.1), ("c", -24, 1.0, -46, -0.9, 1.0), ("c", -60, 0.4, -92, 0.0, 0.7),
		("s", 62, 1.0, 78, -0.4, 0.65), ("s", 72, 1.0, 88, -0.35, 0.65), ("c", 170, 1.1, 194, -0.9, 1.0)],
	"gearmaster": [("c", -20, 1.1, -42, -0.8, 1.1), ("c", 26, 0.6, 48, -0.9, 0.8), ("s", 56, 1.0, 72, -0.4, 0.65),
		("c", 165, 1.1, 190, -0.9, 1.0)],
	"master_of_works": [("c", 24, 1.1, 46, -0.8, 1.1), ("c", -26, 1.0, -48, -0.9, 1.0), ("s", 60, 1.0, 76, -0.4, 0.65),
		("c", -150, 1.1, -176, -0.9, 1.0)],
	"smeltwarden": [("c", 20, 1.1, 40, -0.8, 1.1), ("c", -30, 0.7, -52, -0.9, 0.9), ("s", -60, 1.0, -76, -0.4, 0.65),
		("s", -70, 1.0, -86, -0.35, 0.65), ("c", -168, 1.1, -192, -0.9, 1.0)],
	"prop_warden": [("c", -18, 1.1, -40, -0.8, 1.1), ("c", 30, 0.9, 52, -0.9, 0.9), ("c", -60, 0.4, -95, 0.0, 0.7),
		("s", 60, 1.0, 76, -0.4, 0.65), ("s", 70, 1.0, 86, -0.35, 0.65), ("c", 160, 1.1, 185, -0.9, 1.0)],
}


def crack_skull(head, eyes, cfg, name, brim_z, extra=()):
	from mathutils.bvhtree import BVHTree
	me = head.data
	bone_key = cfg["paint"]["bone"]
	slot = list(cfg["paint"]).index("bone")  # repaint() adds the slots in this order
	src = paint_mat(bone_key, glow=cfg.get("ghost"))
	base_img = next(n.image for n in src.node_tree.nodes if n.type == "TEX_IMAGE")
	bw, bh = base_img.size
	base = np.array(base_img.pixels[:], dtype=np.float32).reshape(bh, bw, 4)
	mw = head.matrix_world.copy()  # (all in world space, like the helmet's brim height)
	vs = [mw @ v.co for v in me.vertices]
	lo = Vector([min(v[i] for v in vs) for i in range(3)])
	hi = Vector([max(v[i] for v in vs) for i in range(3)])
	c, size = (lo + hi) / 2, max(hi - lo) * 1.02
	FILL = 0.88  # how much of its square each side's picture uses
	cell = int(2 * bw * size / FILL / TILE[bone_key])  # twice the body's paint detail, so the cracks stay crisp
	# the picture: 3 x 2 squares, each the bone paint (shifted so no two sides match)
	big = np.repeat(np.repeat(base, 2, axis=0), 2, axis=1)
	big = np.tile(big, (cell // big.shape[0] + 2, cell // big.shape[1] + 2, 1))
	pic = np.zeros((cell * 2, cell * 3, 4), dtype=np.float32)
	for k in range(6):
		oy, ox = rng.randrange(big.shape[0] - cell), rng.randrange(big.shape[1] - cell)
		r, q = divmod(k, 3)
		pic[r * cell:(r + 1) * cell, q * cell:(q + 1) * cell] = big[oy:oy + cell, ox:ox + cell]

	def side(n):  # which square: the axis the face looks along and its sign
		a = max(range(3), key=lambda i: abs(n[i]))
		return a * 2 + (1 if n[a] > 0 else 0)

	def to_uv(p, k):
		a = k // 2
		u_ax, v_ax = [(1, 2), (0, 2), (0, 1)][a]
		tu = 0.5 + (p[u_ax] - c[u_ax]) / size * FILL
		tv = 0.5 + (p[v_ax] - c[v_ax]) / size * FILL
		r, q = divmod(k, 3)
		return ((q + tu) / 3, (r + tv) / 2)

	uv = me.uv_layers.active.data
	for f in me.polygons:
		if f.material_index != slot:
			continue
		k = side(mw.to_3x3() @ f.normal)
		for li, vi in zip(f.loop_indices, f.vertices):
			uv[li].uv = to_uv(vs[vi], k)
	# the cracks: points round the skull, found by shooting a ray at it from outside
	bm = bmesh.new()
	bm.from_mesh(me)
	bm.transform(mw)
	tree = BVHTree.FromBMesh(bm)
	ez = sum(((eyes.matrix_world @ v.co).z for v in eyes.data.vertices), 0.0) / len(eyes.data.vertices) if eyes else c.z
	ez = min(ez, brim_z - 0.05)

	def surf(around, up):
		z = ez + up * max(brim_z - ez, 0.22 * (hi.z - lo.z)) if up >= 0 else ez + up * (ez - lo.z) * 0.75
		d = Vector((math.sin(math.radians(around)), -math.cos(math.radians(around)), 0))
		hit = tree.ray_cast(Vector((c.x, c.y, z)) + d * size * 3, -d)
		return (hit[0], hit[1]) if hit[0] is not None else (None, None)

	tone = base[..., :3].reshape(-1, 3).mean(axis=0)
	dark = np.clip(tone * 0.07, 0, 1)  # (round 2: black)
	mid = np.clip(tone * 0.42, 0, 1)
	rim = np.clip(tone * 1.25 + 0.04, 0, 1)
	px_per_m = cell / size * FILL
	H, W = pic.shape[:2]

	def line(x0, y0, x1, y1, w, col):  # a thick line with round ends (pixels, y up like the picture)
		r = w / 2
		xa, xb = int(max(0, min(x0, x1) - r - 1)), int(min(W, max(x0, x1) + r + 2))
		ya, yb = int(max(0, min(y0, y1) - r - 1)), int(min(H, max(y0, y1) + r + 2))
		if xa >= xb or ya >= yb:
			return
		yy, xx = np.mgrid[ya:yb, xa:xb].astype(np.float32)
		dx, dy = x1 - x0, y1 - y0
		t = np.clip(((xx - x0) * dx + (yy - y0) * dy) / max(1e-6, dx * dx + dy * dy), 0, 1)
		d = np.hypot(xx - (x0 + t * dx), yy - (y0 + t * dy))
		a = np.clip(r + 0.5 - d, 0, 1)[..., None]  # soft 1-pixel edge
		pic[ya:yb, xa:xb, :3] = pic[ya:yb, xa:xb, :3] * (1 - a) + col * a
	r2 = random.Random(sum(map(ord, name)) + 7)
	lines = []  # (kind, points, width): the cracks, each with a hairline branch or two
	for kind, a0, u0, a1, u1, wid in list(CRACKS[name]) + list(extra):
		if kind == "e":  # (F1362 round 4) a dark splat round an eye: a filled blot, jagged rays out of it
			for k in range(5):
				du = (k - 2) * 0.16 * wid
				lines.append(("e", [(a0 - 15 * wid, u0 + du - 0.08), (a0, u0 + du), (a0 + 15 * wid, u0 + du + 0.08)], wid * 1.1))
			for k in range(9):
				ph = 2 * math.pi * (k + r2.uniform(-0.25, 0.25)) / 9
				ln = r2.uniform(0.6, 1.15)
				end = (a0 + math.cos(ph) * 34 * wid * ln, u0 + math.sin(ph) * 0.9 * wid * ln)
				bend = (a0 + math.cos(ph + r2.uniform(-0.2, 0.2)) * 20 * wid * ln, u0 + math.sin(ph) * 0.55 * wid * ln)
				lines.append(("r", [(a0, u0), bend, end], wid * 0.55))
			continue
		n = 14 if kind == "c" else 3
		key = []
		for i in range(n + 1):
			t = i / n
			a, u = a0 + (a1 - a0) * t, u0 + (u1 - u0) * t
			if kind == "c" and 0 < i < n:  # an uneven zigzag, like real cracked bone
				a += r2.choice((-1, 1)) * r2.uniform(1.0, 6.0)
				u += r2.uniform(-0.07, 0.07)
			key.append((a, u))
		lines.append((kind, key, wid))
		if kind == "c":
			for _ in range(r2.randint(1, 2)):
				j = r2.randint(3, n - 4)
				a, u = key[j]
				da, du = r2.choice((-1, 1)) * r2.uniform(10, 18), r2.uniform(-0.45, 0.15)
				br = [(a + da * t + r2.uniform(-2, 2) * (0 < t < 1), u + du * t) for t in (0, 0.35, 0.7, 1.0)]
				lines.append(("b", br, wid * 0.45))
	for kind, key, wid in lines:
		pts = [surf(a, u) for a, u in key]
		width0 = 0.1 * size * wid * px_per_m  # (round 2: owner wanted them a lot bigger)
		layers = ((rim, 0.25), (mid, 0.0), (dark, -0.4)) if kind not in "ser" else ((rim, 0.18), (mid, 0.05), (dark, -0.25)) if kind == "s" else \
			((mid, 0.12), (dark, 0.0))
		for col, extra in layers:
			for i in range(len(pts) - 1):
				(p0, n0), (p1, n1) = pts[i], pts[i + 1]
				if p0 is None or p1 is None:
					continue
				t = i / max(1, len(pts) - 1)
				w = width0 * ((1.0 - 0.7 * t) if kind not in "se" else 1.0 if kind == "e" else (0.6 + 0.6 * math.sin(math.pi * t)))
				if kind == "r":  # (rays: thick at the blot, sharp at the tip)
					w = width0 * (1.0 - 0.85 * (i + 0.5) / (len(pts) - 1))
				w = max(2.0, w * (1 + extra))
				for k in range(6):  # into every square whose side faces the crack's spot
					a = k // 2
					sg = 1 if k % 2 else -1
					if max(sg * n0[a], sg * n1[a]) < 0.3:
						continue
					q0, q1 = to_uv(p0, k), to_uv(p1, k)
					line(q0[0] * W, q0[1] * H, q1[0] * W, q1[1] * H, w, col)
	pic[..., 3] = 1.0
	sk = bpy.data.images.new(f"skull_{name}_{bone_key}", W, H)
	sk.pixels[:] = pic.ravel()
	sk.filepath_raw = str(OUT / "_tex" / f"skull_{name}_{bone_key}.png")
	sk.file_format = "PNG"
	sk.save()
	m = src.copy()
	m.name = f"skull_{name}_{bone_key}"
	next(nd for nd in m.node_tree.nodes if nd.type == "TEX_IMAGE").image = sk
	me.materials[slot] = m
	bm.free()


def tool(kind):
	"""The gear in the hand, built along +Y (the hand slot's axis, like KayKit's own weapons), grip at 0."""
	before = set(bpy.data.objects)
	wood, ir = paint_mat("wood"), paint_mat("iron_black")  # (round 3: black heads, dark wood)
	if kind in ("pickaxe", "big_pick", "boss_pick"):  # F1343: hand-forged by skeleton_gear.py (the old box-stack pick below is unused)
		skeleton_gear.pick(kind, wood, paint_mat("leather"))
	elif kind == "old_pick":
		L = 1.0 if kind == "pickaxe" else 1.35
		r = 0.04 if kind == "pickaxe" else 0.055
		kit.cylinder(r, L, (0, L / 2 - 0.2, 0), wood, rot=(90, 0, 0), verts=7, bevel=0.006)
		hy = L - 0.25
		kit.box((r * 3.1, r * 3.6, r * 3.1), (0, hy, 0), ir, bevel=0.012, wobble=0.006)  # the socket (well clear of the points: no flicker)
		span = 0.42 if kind == "pickaxe" else 0.62
		for s in (-1, 1):  # two curved points (each a bent tapering wedge)
			for k in range(3):
				if k == 0 and s > 0:
					continue  # the middle piece is one block across both sides (two would overlap: flicker)
				t0 = k / 3
				zc = 0.0 if k == 0 else s * span * (t0 + 1 / 6) / 2
				w = r * (2.3 - 1.6 * t0)
				kit.box((w, w * 1.2, (span / 3 * 0.6 + 0.02) * (1.8 if k == 0 else 1.0)), (0, hy - 0.07 * t0 * t0 * 3, zc), ir, bevel=0.01, wobble=0.006,
					rot=(s * 22 * t0, 0, 0))
		for k in range(2):
			kit.ring(r * 1.15, 0.012, (0, hy - 0.12 - k * 0.06, 0), ir, rot=(90, 0, 0), seg=10)
	elif kind == "rat_shovel":  # F1362: hand-built (skeleton_gear.py), the Bone Rot's poison slime kept (F1107)
		# (round 2, owner: "a bunch of white stuff at the end of his shovel, which is odd": the glowing slime is gone;
		# "the shovel needs to be 90 degrees rotated, so the thin part hits you": turned in his hand so the blade's
		# edge lies along the way his hand swings, SIDE_SWING's lead_vec)
		for o in skeleton_gear.shovel(wood, paint_mat("twine"), None):
			o.matrix_world = Matrix.Rotation(math.radians(-29.4), 4, "Y") @ o.matrix_world
	elif kind == "shovel":
		kit.cylinder(0.03, 0.75, (0, 0.2, 0), wood, rot=(90, 0, 0), verts=7, bevel=0.005)
		kit.box((0.2, 0.05, 0.035), (0, -0.19, 0), wood, bevel=0.01, wobble=0.004)  # the D-grip's bar
		kit.box((0.06, 0.24, 0.17), (0, 0.67, 0), ir, bevel=0.01, wobble=0.006)  # socket
		kit.box((0.28, 0.32, 0.035), (0, 0.92, 0.02), ir, bevel=0.02, wobble=0.012)  # the dented blade
		# F1107 (owner, Dec 2): the Bone Rots poison you, so their blades wear a glowing green slime: smears on both faces,
		# thick at the cutting edge, with drips running back down the blade (blobs sunk half into the iron: no flicker)
		goo = glow_mat("poison_goo", (0.35, 0.95, 0.12), 2.2)
		rng = random.Random(1107)
		for zf, s in ((0.0375, 1), (0.0025, -1)):
			for k in range(7):  # the edge band
				x = -0.12 + 0.04 * k + rng.uniform(-0.012, 0.012)
				r = rng.uniform(0.022, 0.034)
				bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1, location=(x, 1.05 - rng.uniform(0, 0.03), zf + s * r * 0.15))
				o = bpy.context.active_object
				o.scale = (r * 1.3, r, r * 0.45)
				o.data.materials.append(goo)
				bpy.ops.object.shade_smooth()
			for x in (-0.08, 0.01, 0.09) if s > 0 else (-0.04, 0.06):  # drips: long thin runs with a fat drop at the end
				ln = rng.uniform(0.09, 0.17)
				bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1, location=(x, 1.03 - ln / 2, zf + s * 0.002))
				o = bpy.context.active_object
				o.scale = (0.011, ln / 2, 0.006)
				o.data.materials.append(goo)
				bpy.ops.object.shade_smooth()
				bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1, location=(x, 1.03 - ln, zf + s * 0.004))
				o = bpy.context.active_object
				o.scale = (0.02, 0.024, 0.011)
				o.data.materials.append(goo)
				bpy.ops.object.shade_smooth()
	elif kind == "battle_axe":  # F1362: the Vault Captain's one-handed battle axe, hand-forged by skeleton_gear.py
		skeleton_gear.battle_axe(wood, paint_mat("leather_vault"), paint_mat("brass_dark"))
	elif kind == "felling_axe":  # the Prop Warden's: a long timberman's handle, a double-bit iron head (two blades)
		L, r = 1.3, 0.05
		kit.cylinder(r, L, (0, L / 2 - 0.2, 0), wood, rot=(90, 0, 0), verts=7, bevel=0.006)
		hy = L - 0.28
		kit.box((r * 2.9, r * 3.4, r * 2.9), (0, hy, 0), ir, bevel=0.012, wobble=0.006)  # the eye of the head
		for s in (-1, 1):  # each blade: a wedge that flares out to a wide thin edge
			zc = s * (r * 1.45 + 0.11)
			b = kit.box((0.07, 0.15, 0.24), (0, hy, zc), ir, bevel=0.01, wobble=0.0)
			for v in b.data.vertices:  # (the kit bakes the place into the points: measure from the blade's middle)
				t = s * (v.co.z - zc) / 0.24 + 0.5  # 0 at the eye, 1 at the edge
				v.co.y = hy + (v.co.y - hy) * (1.0 + 1.1 * t)
				v.co.x *= 1.0 - 0.75 * t
		for k in range(2):
			kit.ring(r * 1.15, 0.012, (0, hy - 0.13 - k * 0.06, 0), ir, rot=(90, 0, 0), seg=10)
	elif kind == "war_axe":  # Halfhelm's: a short soldier's handle, leather grip, one bearded blade, a back spike
		L, r = 0.85, 0.045
		kit.cylinder(r, L, (0, L / 2 - 0.15, 0), wood, rot=(90, 0, 0), verts=7, bevel=0.006)
		kit.cylinder(r * 1.12, 0.22, (0, -0.02, 0), paint_mat("leather_vault"), rot=(90, 0, 0), verts=7, bevel=0.005)
		hy = L - 0.26
		kit.box((r * 2.9, r * 3.6, r * 2.9), (0, hy, 0), ir, bevel=0.012, wobble=0.006)  # the eye of the head
		zc = r * 1.45 + 0.1
		b = kit.box((0.06, 0.13, 0.22), (0, hy, zc), ir, bevel=0.01, wobble=0.0)
		for v in b.data.vertices:  # the blade flares out, its lower corner dropping into a beard
			t = (v.co.z - zc) / 0.22 + 0.5
			v.co.y = hy + (v.co.y - hy) * (1.0 + 0.9 * t) - (0.07 * t if v.co.y < hy else 0.0)
			v.co.x *= 1.0 - 0.75 * t
		sp = kit.box((0.05, 0.05, 0.13), (0, hy, -(r * 1.45 + 0.06)), ir, bevel=0.008, wobble=0.0)
		for v in sp.data.vertices:  # the back spike tapers to a point
			if v.co.z < -(r * 1.45 + 0.06):
				v.co.x *= 0.3
				v.co.y = hy + (v.co.y - hy) * 0.3
		kit.ring(r * 1.15, 0.012, (0, hy - 0.12, 0), ir, rot=(90, 0, 0), seg=10)
	elif kind == "rune_staff":  # the acolytes': a tall dark staff, bronze bands, an iron claw cage holding an amber rune stone
		L, r = 1.55, 0.032
		kit.cylinder(r, L, (0, L / 2 - 0.45, 0), wood, rot=(90, 0, 0), verts=7, bevel=0.005)
		top = L - 0.45
		bz = paint_mat("bronze_dark")
		for y in (top - 0.42, top - 0.06):
			kit.ring(r * 1.2, 0.012, (0, y, 0), bz, rot=(90, 0, 0), seg=10)
		for k in range(4):  # the claws: bent prongs from the staff's head round the stone
			a = math.pi / 2 * k + 0.4
			p0 = (math.cos(a) * r * 0.7, top - 0.02, math.sin(a) * r * 0.7)
			p1 = (math.cos(a) * 0.065, top + 0.09, math.sin(a) * 0.065)
			p2 = (math.cos(a) * 0.025, top + 0.2, math.sin(a) * 0.025)
			for q0, q1 in ((p0, p1), (p1, p2)):
				d = Vector(q1) - Vector(q0)
				c = (Vector(q0) + Vector(q1)) / 2
				e = d.to_track_quat("Z", "Y").to_euler()
				kit.cylinder(0.011, d.length + 0.012, tuple(c), ir, rot=tuple(math.degrees(v) for v in e), verts=6, bevel=0.0)
		kit.gem((0, top + 0.11, 0), (0.05, 0.075, 0.05), glow_mat("rune_glow", (1.0, 0.55, 0.15), 3.5), seed=7)
	elif kind == "bell_hammer":  # the Bell-Ringer's: a long iron-bound handle, a great bronze maul head (its face leads the swing)
		L, r = 1.3, 0.05
		kit.cylinder(r, L, (0, L / 2 - 0.2, 0), wood, rot=(90, 0, 0), verts=7, bevel=0.006)
		hy = L - 0.28
		bz, bd = paint_mat("bronze_bell"), paint_mat("bronze_dark")
		kit.cylinder(0.13, 0.36, (0, hy, 0), bz, rot=(0, 90, 0), verts=12, bevel=0.02)  # the head, across the swing
		for x in (-0.19, 0.19):  # dark rims round both faces, a little wider (the faces wear bright)
			kit.cylinder(0.142, 0.05, (x, hy, 0), bd, rot=(0, 90, 0), verts=12, bevel=0.012)
		kit.ring(0.135, 0.014, (0, hy, 0), bd, rot=(0, 90, 0), seg=14)  # a band round its middle
		for k in range(3):
			kit.ring(r * 1.15, 0.012, (0, hy - 0.2 - k * 0.07, 0), ir, rot=(90, 0, 0), seg=10)
	elif kind == "tongs":  # the Slag Thrower's: two long iron arms riveted near the grip, bent jaws gripping a glowing lump
		L = 0.82
		for s in (-1, 1):
			kit.box((0.026, 0.62, 0.02), (s * 0.026, 0.33, 0), ir, bevel=0.005, wobble=0.003, rot=(0, 0, -s * 2.2))  # the arm
			kit.box((0.024, 0.16, 0.02), (s * 0.05, L - 0.12, 0), ir, bevel=0.005, wobble=0.003, rot=(0, 0, s * 12))  # the jaw, bent out
			kit.box((0.05, 0.026, 0.024), (s * 0.052, L - 0.04, 0), ir, bevel=0.005, wobble=0.002)  # its lip, bent in round the lump
			kit.box((0.034, 0.16, 0.03), (s * 0.02, -0.02, 0), paint_mat("leather_scorch"), bevel=0.006, wobble=0.003)  # leather grip wrap
		kit.cylinder(0.022, 0.07, (0, 0.13, 0), ir, rot=(0, 90, 0), verts=8, bevel=0.004)  # the pivot rivet through both arms
		kit.gem((0, L - 0.08, 0), (0.085, 0.075, 0.07), glow_mat("glow_slag", (1.0, 0.42, 0.1), 3.0), seed=11)  # the slag lump
	elif kind in ("smith_hammer", "forge_hammer"):  # the Forge Guard's / the Foreman's: a long handle, a big iron head across the swing
		big = kind == "forge_hammer"
		L, r = (1.35, 0.055) if big else (1.15, 0.045)
		hy = L - 0.28
		kit.cylinder(r, hy + 0.2, (0, hy / 2 - 0.1, 0), wood, rot=(90, 0, 0), verts=7, bevel=0.006)  # (ends in the head's middle)
		hw, hh = (0.44, 0.2) if big else (0.34, 0.15)
		kit.box((hw, hh, hh), (0, hy, 0), ir, bevel=0.02, wobble=0.008)  # the head
		kit.box((hh * 0.75, hh * 1.25, hh * 1.25), (0, hy, 0), paint_mat("iron_soot"), bevel=0.012, wobble=0.006)  # the collar round the eye
		for x in (-1, 1):
			if big:  # both faces red-hot: a glowing slab sunk into each end, standing 1.5 cm proud
				kit.box((0.04, hh * 0.86, hh * 0.86), (x * (hw / 2 + 0.0), hy, 0), glow_mat("glow_hot", (1.0, 0.33, 0.07), 3.5), bevel=0.008, wobble=0.0)
			else:  # a chamfered striking face, a bit smaller than the head
				kit.box((0.05, hh * 0.84, hh * 0.84), (x * (hw / 2 + 0.005), hy, 0), ir, bevel=0.015, wobble=0.004)
		for k in range(3):
			kit.ring(r * 1.15, 0.012, (0, hy - 0.2 - k * 0.07, 0), ir, rot=(90, 0, 0), seg=10)
	elif kind == "master_hammer":  # the Master of the Works': a long wrapped handle, a huge square iron head (flat face, spiked face)
		L, r = 1.45, 0.06
		hy = L - 0.3
		kit.cylinder(r, hy + 0.22, (0, hy / 2 - 0.09, 0), wood, rot=(90, 0, 0), verts=7, bevel=0.006)  # (ends in the head's middle)
		lea = paint_mat("leather_scorch")
		for i in range(5):  # the grip: leather wraps, each a little tilted (hand-wound)
			kit.cylinder(r * 1.22, 0.07, (0, -0.12 + i * 0.075, 0), lea, rot=(90 + rng.uniform(-6, 6), 0, 0), verts=8, bevel=0.006)
		hw, hh = 0.5, 0.26
		kit.box((hw, hh, hh), (0, hy, 0), ir, bevel=0.03, wobble=0.012)  # the head (chunky, chipped by its wobble)
		bz = paint_mat("brass")
		for x in (-0.16, 0.16):  # two brass bands round the head, 1.5 cm proud all round
			kit.box((0.06, hh + 0.03, hh + 0.03), (x, hy, 0), bz, bevel=0.01, wobble=0.004)
		kit.box((0.06, hh * 0.86, hh * 0.86), (hw / 2 + 0.012, hy, 0), ir, bevel=0.02, wobble=0.005)  # the flat striking face (+x)
		for dy, dz in ((-0.065, -0.065), (-0.065, 0.065), (0.065, -0.065), (0.065, 0.065)):  # the spiked face (-x): four short iron spikes
			sp = kit.cone(0.05, 0.008, 0.13, (-hw / 2 - 0.055, hy + dy, dz), ir, rot=(0, -90, 0), verts=6, bevel=0.004)
			bpy.ops.object.select_all(action="DESELECT")
			sp.select_set(True)
			bpy.context.view_layer.objects.active = sp
			bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)  # (a turned part first in the join turned the whole hammer away)
		kit.box((hh * 0.75, hh * 1.2, hh * 1.2), (0, hy, 0), paint_mat("iron_soot"), bevel=0.014, wobble=0.006)  # the collar round the eye
		for i in range(3):
			kit.ring(r * 1.2, 0.013, (0, hy - 0.24 - i * 0.07, 0), ir, rot=(90, 0, 0), seg=10)
		for sz in (-1, 1):  # a glowing seam across both broad sides of the head (bright before Hammerfall), sunk half in
			kit.box((hw * 0.36, 0.025, 0.03), (0.0, hy, sz * (hh / 2 + 0.003)), glow_mat("glow_hammer", (1.0, 0.45, 0.1), 1.5), bevel=0.0, wobble=0.0)
	elif kind == "cog_staff":  # the Gearmaster's: a tall dark staff, brass bands, an iron fork holding a brass cog whose hub glows
		L, r = 1.6, 0.034
		kit.cylinder(r, L, (0, L / 2 - 0.45, 0), wood, rot=(90, 0, 0), verts=7, bevel=0.005)
		top = L - 0.45
		bz, br = paint_mat("brass_dark"), paint_mat("brass")
		for y in (top - 0.5, top - 0.12):
			kit.ring(r * 1.2, 0.012, (0, y, 0), bz, rot=(90, 0, 0), seg=10)
		R, t = 0.15, 0.025  # the cog's radius, half its thickness
		gy = top + R + 0.05
		kit.box((2 * t + 0.07, 0.05, 0.05), (0, top, 0), ir, bevel=0.006, wobble=0.003)  # the fork's foot on the staff's end
		for s_ in (-1, 1):  # the fork: two iron prongs from the foot up past the axle (clear of the glowing hub)
			kit.box((0.02, gy - top + 0.05, 0.034), (s_ * (t + 0.02), (top + gy) / 2 + 0.02, 0), ir, bevel=0.004, wobble=0.002)
		kit.cylinder(R, 2 * t, (0, gy, 0), br, rot=(0, 90, 0), verts=14, bevel=0.006)  # the cog
		for i in range(10):
			a = 2 * math.pi * i / 10 + 0.15
			kit.box((2 * t * 0.86, 0.05, 0.045), (0, gy + math.cos(a) * (R + 0.018), math.sin(a) * (R + 0.018)), br,
				bevel=0.005, wobble=0.002, rot=(math.degrees(a), 0, 0))
		kit.cylinder(0.014, 2 * t + 0.08, (0, gy, 0), ir, rot=(0, 90, 0), verts=8, bevel=0.003)  # the axle through the fork
		kit.cylinder(0.05, 2 * t + 0.012, (0, gy, 0), glow_mat("glow_gear", (1.0, 0.62, 0.18), 3.5), rot=(0, 90, 0), verts=10, bevel=0.004)  # the glowing hub
	elif kind == "ladle":  # the Smeltwarden's: a long iron rod, a leather grip, a deep iron bowl of glowing metal (open toward +x)
		L = 1.55
		end = L - 0.3
		kit.cylinder(0.022, L, (0, L / 2 - 0.3, 0), ir, rot=(90, 0, 0), verts=7, bevel=0.004)
		kit.cylinder(0.034, 0.42, (0, -0.04, 0), paint_mat("leather_scorch"), rot=(90, 0, 0), verts=8, bevel=0.006)  # the grip wrap
		for y in (0.2, end - 0.06):
			kit.ring(0.03, 0.01, (0, y, 0), ir, rot=(90, 0, 0), seg=10)
		R = 0.17
		by = end + R - 0.01
		bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=R, location=(0, by, 0))
		bw = bpy.context.object
		bm = bmesh.new()
		bm.from_mesh(bw.data)
		bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.x > 0.012], context="VERTS")
		for v in bm.verts:
			v.co += Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1))) * 0.006
		bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.016)
		bm.to_mesh(bw.data)
		bm.free()
		bw.data.materials.append(ir)
		for p in bw.data.polygons:
			p.use_smooth = False
		kit.box((0.05, 0.07, 0.05), (-0.01, end + 0.01, 0), ir, bevel=0.008, wobble=0.003)  # the socket joining rod and bowl
		kit.cylinder(R * 0.93, 0.022, (-R * 0.25, by, 0), glow_mat("glow_ladle", (1.0, 0.42, 0.08), 3.0), rot=(0, 90, 0), verts=12, bevel=0.004)  # molten metal
	o = group(new_objs(before), "tool")
	if kind in ("pickaxe", "big_pick", "boss_pick", "felling_axe", "war_axe"):  # owner, Nov 20 (F465): the point leads the swing (it hit with the flat side)
		o.data.transform(Matrix.Rotation(math.radians(90), 4, "Y"))
	return o


def moss_clump(loc, size):
	"""A lumpy cushion of moss (half sunk into whatever it grows on)."""
	bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=1.0, location=loc)
	o = bpy.context.object
	o.scale = size
	bpy.ops.object.transform_apply(scale=True)
	return kit._finish(o, paint_mat("moss"), 0, min(size) * 0.25)


def brass_shield():
	"""The Vault Captain's tall shield (F975), in the left forearm's own space (as shield()): three thick dark oak planks
	behind, faced with two big brass plates (top and bottom, sunk into the oak), a raised brass rim round the edge,
	a band across the middle, rows of rivets along the rim. Bigger than the Warden's."""
	before = set(bpy.data.objects)
	oak, br, dk, strap = paint_mat("oak_dark"), paint_mat("brass"), paint_mat("brass_dark"), paint_mat("leather_vault")
	W, T, ZC, BOT, H = 0.27, 0.06, 0.16, -0.5, 1.08  # plank width, thickness, middle (z), bottom, height
	xs = [(i - 1) * (W - 0.004) for i in range(3)]
	for i, x in enumerate(xs):  # the oak (each plank overlaps the next a little: no gaps)
		kit.box((W + 0.004, H + rng.uniform(-0.01, 0.01), T), (x, BOT + H / 2, ZC), oak, bevel=0.012, wobble=0.007,
			rot=(0, 0, rng.uniform(-0.8, 0.8)))
	FZ = ZC + T / 2  # the oak's front
	WW = 3 * W - 0.05  # the brass plates: a little inside the rim
	for y0, y1 in ((BOT + 0.07, BOT + H * 0.5 - 0.02), (BOT + H * 0.5 + 0.02, BOT + H - 0.07)):
		kit.box((WW, y1 - y0, 0.024), (0, (y0 + y1) / 2, FZ + 0.012 - 0.01), br, bevel=0.01, wobble=0.006, rot=(0, 0, rng.uniform(-0.8, 0.8)))
	X = 1.5 * W + 0.01
	for x in (-X + 0.03, X - 0.03):  # the rim: up both sides ...
		kit.box((0.07, H + 0.04, 0.05), (x, BOT + H / 2, FZ + 0.025 - 0.012), dk, bevel=0.012, wobble=0.006)
	for y in (BOT + 0.025, BOT + H - 0.025):  # ... and across the top and bottom (between the sides, sunk into them)
		kit.box((2 * X - 0.1, 0.07, 0.044), (0, y, FZ + 0.022 - 0.012), dk, bevel=0.012, wobble=0.006)
	kit.box((2 * X - 0.1, 0.06, 0.036), (0, BOT + H * 0.5, FZ + 0.018 - 0.008), dk, bevel=0.01, wobble=0.005)  # the band between the plates
	# (no lock-face boss in the middle any more: owner, Dec 13, F1387, "something odd sits in the middle of the shield")
	for y in (BOT + 0.025, BOT + H - 0.025):  # rivets along the rim
		for x in (-0.3, -0.1, 0.1, 0.3):
			kit.rivet((x, y, FZ + 0.034), br, r=0.016)
	for y in (-0.08, 0.13):  # two leather straps behind, round the forearm (sunk 0.5 cm into the oak)
		kit.box((0.18, 0.05, 0.09), (0.0, y, ZC - T / 2 + 0.005 - 0.045), strap, bevel=0.008, wobble=0.004)
	o = group(new_objs(before), "shield")
	o.data.transform(o.matrix_world)
	o.matrix_world = Matrix.Identity(4)
	return o


def tower_shield():
	"""Sergeant Halfhelm's tower shield (F977 step 2), in the left forearm's own space (as shield()): taller than the
	Vault Captain's, four dark oak planks bent round in a shallow curve (the outer ones turned back), a faded blue
	painted band across, an iron rim, a round iron boss, rows of rivets, notches knocked out of the top edge."""
	before = set(bpy.data.objects)
	oak, ir, dk, blue, strap = paint_mat("oak_dark"), paint_mat("iron_dent"), paint_mat("iron_black"), paint_mat("wool_blue"), paint_mat("leather_vault")
	W, T, ZC, BOT, H = 0.21, 0.06, 0.16, -0.56, 1.22
	BEND = 9.0  # degrees each outer plank turns back
	planks = []
	for i in range(4):
		x = (i - 1.5) * (W - 0.006)
		turn = (i - 1.5) / 1.5 * BEND
		z = ZC - abs(i - 1.5) * 0.018
		p = kit.box((W + 0.006, H + rng.uniform(-0.01, 0.01), T), (x, BOT + H / 2, z), oak, bevel=0.012, wobble=0.007,
			rot=(0, -turn, rng.uniform(-0.6, 0.6)))
		for v in p.data.vertices:  # notches knocked out of the top
			if v.co.y > BOT + H - 0.03 and rng.random() < 0.4:
				v.co.y -= rng.uniform(0.02, 0.06)
		planks.append((x, z, turn))
	FZ = ZC + T / 2
	for j, (x, z, turn) in enumerate(planks):  # the painted band and the rim's side pieces follow each plank's turn
		kit.box((W - 0.01, 0.2, 0.012), (x, BOT + H * 0.62, z + T / 2 + 0.006 - 0.004), blue, bevel=0.004, wobble=0.003, rot=(0, -turn, 0))
		for y in (BOT + 0.02, BOT + H - 0.055):  # (wider than the plank and clear of its ends: no shimmer)
			kit.box((W + 0.024, 0.065 + 0.02 * (j % 2), T + 0.03 + 0.02 * (j % 2)), (x, y, z), ir, bevel=0.01, wobble=0.005, rot=(0, -turn, 0))
			kit.rivet((x, y, z + T / 2 + 0.015 + 0.01 * (j % 2) + 0.004), dk, r=0.015)
	for s in (-1, 1):  # the rim up both outer edges, centred on the outer plank's own (turned) middle: no shimmer
		xp, zp, _t = planks[0 if s < 0 else 3]
		a = math.radians(-s * BEND)
		kit.box((0.06, H + 0.02, T + 0.04), (xp + s * 0.112 * math.cos(a), BOT + H / 2, zp - s * 0.112 * math.sin(a)), ir, bevel=0.012, wobble=0.006, rot=(0, -s * BEND, 0))
	kit.cylinder(0.13, 0.07, (0, BOT + H * 0.45, FZ + 0.035 - 0.012), ir, verts=10, bevel=0.02)  # the boss
	kit.cylinder(0.06, 0.04, (0, BOT + H * 0.45, FZ + 0.07 + 0.006), dk, verts=8, bevel=0.012)
	for k in range(6):
		a = 2 * math.pi * (k + 0.5) / 6
		kit.rivet((math.cos(a) * 0.105, BOT + H * 0.45 + math.sin(a) * 0.105, FZ + 0.06), dk, r=0.014)
	for y in (-0.08, 0.13):  # two leather straps behind, round the forearm (sunk 0.5 cm into the oak)
		kit.box((0.18, 0.05, 0.09), (0.0, y, ZC - T / 2 + 0.005 - 0.045), strap, bevel=0.008, wobble=0.004)
	o = group(new_objs(before), "shield")
	o.data.transform(o.matrix_world)
	o.matrix_world = Matrix.Identity(4)
	return o


def shield(kind):
	"""The Prop Warden's plank shield, in the left forearm's own space: x = across, y = along the arm (to the hand),
	z = out from the arm (the strap at 0). Four rotten planks with broken tops,
	two battens and a brace nailed across the front, an iron band on the bottom, moss in the joints."""
	if kind == "vault":  # F1362 (Dec 13, owner: "the shield looks like a vault door"): skeleton_body.vault_shield
		import skeleton_body
		before = set(bpy.data.objects)
		skeleton_body.vault_shield(sys.modules[__name__])
		o = group(new_objs(before), "shield")
		o.data.transform(o.matrix_world)
		o.matrix_world = Matrix.Identity(4)
		return o
	if kind == "brass":
		return brass_shield()
	if kind == "tower":
		return tower_shield()
	before = set(bpy.data.objects)
	rot, dark, ir, strap = paint_mat("plank_rot"), paint_mat("plank_dark"), paint_mat("iron_black"), paint_mat("leather_rot")
	W, GAP, T, ZC = 0.15, 0.014, 0.05, 0.15  # plank width, gap between, thickness, middle (z)
	BOT = -0.42
	xs = [(i - 1.5) * (W + GAP) for i in range(4)]
	for i, x in enumerate(xs):
		h = 0.92 + rng.uniform(-0.03, 0.04) - (0.12 if i == 3 else 0.0)  # the last plank broke off short
		p = kit.box((W + rng.uniform(-0.01, 0.0), h, T), (x, BOT + h / 2, ZC), dark if i == 1 else rot, bevel=0.012, wobble=0.008,
			rot=(0, 0, rng.uniform(-1.5, 1.5)))
		for v in p.data.vertices:  # rotten, broken top end
			if v.co.y > h / 2 - 0.02:
				v.co.y -= rng.uniform(0.0, 0.07) + (0.06 * (v.co.x / W + 0.5) if i == 3 else 0.0)
	FZ = ZC + T / 2  # the planks' front
	for y in (-0.22, 0.28):  # battens across the front (sunk 0.8 cm into the planks)
		kit.box((0.68, 0.09, 0.035), (0, y, FZ + 0.0175 - 0.008), dark, bevel=0.01, wobble=0.006, rot=(0, 0, rng.uniform(-2, 2)))
		for x in xs:
			kit.rivet((x + rng.uniform(-0.02, 0.02), y + rng.uniform(-0.015, 0.015), FZ + 0.035 - 0.004), ir, r=0.017)
	ang = math.degrees(math.atan2(0.41, 0.52))  # the brace between them (front 1.2 cm behind the battens' front)
	kit.box((0.66, 0.075, 0.03), (0, 0.03, FZ + 0.015 - 0.01), rot, bevel=0.01, wobble=0.005, rot=(0, 0, ang))
	kit.box((0.70, 0.06, 0.075), (0, BOT + 0.025, ZC), ir, bevel=0.01, wobble=0.006)  # iron band round the bottom
	for x in (-0.3, 0.0, 0.3):
		kit.rivet((x, BOT + 0.025, ZC + 0.0375 - 0.004), ir, r=0.015)
	for y in (-0.08, 0.13):  # two leather straps behind, round the forearm (sunk 0.5 cm into the planks)
		kit.box((0.16, 0.05, 0.09), (0.0, y, ZC - T / 2 + 0.005 - 0.045), strap, bevel=0.008, wobble=0.004)
	moss_clump((xs[0] + 0.03, 0.28 + 0.05, FZ + 0.02), (0.11, 0.035, 0.03))  # moss on the battens' tops and the plank ends
	moss_clump((xs[2] + 0.04, -0.22 + 0.05, FZ + 0.02), (0.13, 0.035, 0.03))
	moss_clump((xs[1], BOT + 0.9, ZC), (0.08, 0.05, 0.045))
	moss_clump((xs[3] - 0.05, BOT + 0.06, FZ + 0.01), (0.10, 0.04, 0.03))
	o = group(new_objs(before), "shield")
	o.data.transform(o.matrix_world)  # (the join keeps the first part's place: bake it in, so place() is exact)
	o.matrix_world = Matrix.Identity(4)
	return o


def apron(arm, meshes, cfg):
	"""A smith's leather half-apron (F982): from the belt at the waist to half way down the shins. Each row of the cloth
	is laid 2.5 cm in front of the body's most forward point at that height (it hangs flat over the gap between the
	legs) and curves back at the sides; it never comes closer than 2 cm to the body anywhere. The belt round the waist
	hugs the pinched waist all the way round, 1.2 cm off. Rest pose, armature space. The cloth's top rows move with
	the hips, its lower rows more and more with the thigh behind them (so the knees don't poke through when he walks)."""
	from mathutils.bvhtree import BVHTree
	torso = [o for o in meshes if "Arm" not in o.name and o.name not in ("tool", "beard", "helmet")]
	vs, fs = [], []
	for o in torso:
		mw, n = o.matrix_world, len(vs)
		vs += [mw @ v.co for v in o.data.vertices]
		fs += [[n + i for i in f.vertices] for f in o.data.polygons]
	bvh = BVHTree.FromPolygons(vs, fs)
	mw = arm.matrix_world
	hip = mw @ arm.data.bones["hips"].head_local
	knee_l, knee_r = (mw @ arm.data.bones["lowerleg." + s].head_local for s in "lr")
	leg_x = {"l": (mw @ arm.data.bones["upperleg.l"].head_local).x, "r": (mw @ arm.data.bones["upperleg.r"].head_local).x}
	lo, hi = bounds(torso)
	neck = mw @ arm.data.bones["head"].head_local
	top = hip.z + WAIST[0] * (neck.z - hip.z)  # the belt line: the pinched waist
	bot = (knee_l.z + knee_r.z) / 2 - 0.17  # the hem: half way down the shins
	W = (hi.x - lo.x) * 0.36  # half its width
	NX, NZ = 11, 8
	def front_at(x, z):  # the body's front (smallest y) at (x, z), or None
		h = bvh.ray_cast(Vector((x, lo.y - 1.0, z)), Vector((0, 1, 0)), 3.0)
		return h[0].y if h[0] else None
	grid = []
	for j in range(NZ):
		t = j / (NZ - 1)
		z = top + (bot - top) * t
		hits = [front_at(-W + 2 * W * i / (NX - 1), z) for i in range(NX)]
		row_front = min([h for h in hits if h is not None] or [hip.y])
		row = []
		for i in range(NX):
			u = i / (NX - 1) * 2 - 1  # -1 .. 1 across
			x = u * W * (1.0 + 0.12 * t)  # a little wider at the hem
			y = row_front - 0.025 + 0.09 * u * u * (1.0 - 0.6 * t)  # curving back round the hips, flatter lower down
			if hits[i] is not None:
				y = min(y, hits[i] - 0.02)
			zz = z + (rng.uniform(-0.03, 0.015) if j == NZ - 1 else 0.0)  # the burnt, ragged hem
			row.append(Vector((x, y, zz)))
		grid.append(row)
	me = bpy.data.meshes.new("apron")
	bm = bmesh.new()
	vv = [[bm.verts.new(p) for p in row] for row in grid]
	for j in range(NZ - 1):
		for i in range(NX - 1):
			bm.faces.new((vv[j][i], vv[j][i + 1], vv[j + 1][i + 1], vv[j + 1][i]))
	bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.012)
	bm.to_mesh(me)
	bm.free()
	o = bpy.data.objects.new("apron", me)
	bpy.context.collection.objects.link(o)
	me.materials.append(paint_mat(cfg["apron"]))
	for f in me.polygons:
		f.use_smooth = False
	uv_box(o, None)
	# weights: hips at the belt, the thigh behind each point more and more toward the hem
	g_hip = o.vertex_groups.new(name="hips")
	g_l, g_r = o.vertex_groups.new(name="upperleg.l"), o.vertex_groups.new(name="upperleg.r")
	for v in me.vertices:
		t = max(0.0, min(1.0, (top - v.co.z) / (top - bot)))
		leg = 0.75 * t * t
		side = max(0.0, min(1.0, (v.co.x - leg_x["r"]) / (leg_x["l"] - leg_x["r"])))
		side = side * side * (3 - 2 * side)
		g_hip.add([v.index], 1.0 - leg, "REPLACE")
		g_l.add([v.index], leg * side, "REPLACE")
		g_r.add([v.index], leg * (1.0 - side), "REPLACE")
	m = o.modifiers.new("Armature", "ARMATURE")
	m.object = arm
	o.parent = arm
	o.matrix_parent_inverse = arm.matrix_world.inverted()
	# the belt: a strap round the waist at the apron's top, hugging the body all round
	before = set(bpy.data.objects)
	belt_mat = paint_mat("leather_scorch")
	c = Vector((hip.x, hip.y, top + 0.01))
	N = 16
	pts = []
	for k in range(N):
		a = 2 * math.pi * k / N
		d = Vector((math.cos(a), math.sin(a), 0))
		h = bvh.ray_cast(c + d * 0.6, -d, 0.6)
		r = ((h[0] - c).length if h[0] else 0.12) + 0.014
		pts.append(c + d * r)
	for k in range(N):
		p0, p1 = pts[k], pts[(k + 1) % N]
		mid, dd = (p0 + p1) / 2, p1 - p0
		yaw = math.degrees(math.atan2(dd.y, dd.x))
		odd = k % 2  # (every other piece a little taller and thicker: their overlapping ends never share a surface)
		kit.box((dd.length + 0.012, 0.012 + 0.008 * odd, 0.045 + 0.012 * odd), tuple(mid), belt_mat, bevel=0.003, wobble=0.0, rot=(0, 0, yaw))
	front = min(pts, key=lambda q: q.y)
	kit.box((0.06, 0.016, 0.055), (front.x, front.y - 0.006, front.z), paint_mat("iron_soot"), bevel=0.006, wobble=0.002)  # the buckle
	b = group(new_objs(before), "belt")
	skin_to(b, arm, "hips")
	return o, b


def place(obj, mat):
	obj.data.transform(mat)


# ---------------------------------------------------------------- build

def _action_fcurves(action):
	"""Return all FCurves for an action — works with Blender 3.x (flat) and 4.4+ (layered)."""
	if hasattr(action, "fcurves"):        # Blender 3.x flat API
		return list(action.fcurves)
	result = []                           # Blender 4.4+ layered actions
	for layer in getattr(action, "layers", []):
		for strip in layer.strips:
			# Blender 4.4–5.x: channelbag(slot) or iterate channelbags
			if hasattr(strip, "channelbags"):
				for cb in strip.channelbags:
					result.extend(cb.fcurves)
			elif hasattr(strip, "channelbag"):
				for slot in action.slots:
					try:
						cb = strip.channelbag(slot)
						if cb:
							result.extend(cb.fcurves)
					except Exception:
						pass
	return result


def _blend_walk_into_spin():
	"""F684: blend Walking_A leg rotations into the WHIRL window (0.62–1.25 s) of
	2H_Melee_Attack_Spin so the foreman's feet appear to step rather than slide
	when the game moves him forward during whirl_speed follow attacks."""
	spin = bpy.data.actions.get("2H_Melee_Attack_Spin")
	walk = bpy.data.actions.get("Walking_A")
	if not spin or not walk:
		return
	fps = float(bpy.context.scene.render.fps)
	w0 = 0.62 * fps   # WHIRL start frame (matches creature_rig.gd WHIRL.x)
	w1 = 1.25 * fps   # WHIRL end frame  (matches creature_rig.gd WHIRL.y)
	wlen = float(walk.frame_range[1] - walk.frame_range[0])
	if wlen <= 0.0:
		return
	leg_kw = ("upperleg", "lowerleg", "foot", "toes")
	spin_fcs = _action_fcurves(spin)
	walk_fcs = _action_fcurves(walk)
	walk_lookup = {(fc.data_path, fc.array_index): fc for fc in walk_fcs}
	for s_fc in spin_fcs:
		if not any(k in s_fc.data_path for k in leg_kw):
			continue
		w_fc = walk_lookup.get((s_fc.data_path, s_fc.array_index))
		if w_fc is None:
			continue
		for t in (0.0, 0.25, 0.5, 0.75, 1.0):
			frame = w0 + t * (w1 - w0)
			walk_frame = float(walk.frame_range[0]) + t * wlen * 0.5
			spin_val = s_fc.evaluate(frame)
			walk_val = w_fc.evaluate(walk_frame)
			blended = spin_val * 0.35 + walk_val * 0.65
			kp = s_fc.keyframe_points.insert(frame, blended)
			kp.interpolation = "LINEAR"
		s_fc.update()


def _quat_keys(action, bone):
	"""The 4 rotation_quaternion FCurves of a bone in an action (None if it has none)."""
	path = f'pose.bones["{bone}"].rotation_quaternion'
	fcs = {fc.array_index: fc for fc in _action_fcurves(action) if fc.data_path == path}
	return [fcs.get(i) for i in range(4)] if len(fcs) == 4 else None


def _arms_in(arm, deg):
	"""F1362 round 4 (owner: "arms closer to the body"): every move's upper arms turned `deg` toward the sides, about
	the body's front-back line, as if the shoulder joint sat a little lower."""
	for side, sg in (("l", 1), ("r", -1)):
		M = arm.data.bones["upperarm." + side].matrix_local.to_3x3()
		L = (M.inverted() @ Matrix.Rotation(math.radians(deg * sg), 3, "Y") @ M).to_quaternion()
		for act in bpy.data.actions:
			fcs = _quat_keys(act, "upperarm." + side)
			if not fcs:
				continue
			frames = sorted({kp.co[0] for fc in fcs for kp in fc.keyframe_points})
			vals = []
			for f in frames:
				q = Quaternion([fc.evaluate(f) for fc in fcs])
				vals.append(L @ q)
			for f, q in zip(frames, vals):
				for i, fc in enumerate(fcs):
					fc.keyframe_points.insert(f, q[i], options={"REPLACE", "FAST"})
			for fc in fcs:
				fc.update()


# the Foreman's two-handed carry, from the middle of his shoulders: the right hand's spot (ahead, up, to his left) and
# the way the handle points (ahead, up, to his left)
HOLD_2H = tuple(float(v) for v in os.environ.get("HOLD_2H", "0.48,-0.2,-0.14,0.3,0.0,0.95").split(","))


def _left_hand_on_haft(arm, names, y_grip=0.42):
	"""F1362, the Foreman (owner: "he's not holding the pickaxe with his left hand whenever he's doing any kind of
	attacks"): the pack's two-handed moves were made for a narrow body and a sword; on his wide ribs the left hand
	swung through the air 0.3-1.4 m from the haft (in the spin the pack lets go with it). In every frame of the moves
	in `names` the left hand's root is put on the haft, `y_grip` up it from the right hand and `off` out from its
	middle line (on the side the pack had the hand). Where the left arm can't reach that far, the right hand is pulled
	in toward the left shoulder first (its wrist keeps the haft pointing the same way). Each arm: the elbow's angle,
	then the whole arm round the shoulder, the smallest turns that do it.
	Round 3 (owner: "his hand is on the pickaxe, but... he's holding it with his knuckles, not around the pick", and
	a circle further up the handle): the left hand's own grip hollow (handslot.l, the mirror of the one the pick sits
	in on the right) is put ON the handle's middle line, its thumb side toward the pick's head, so the fingers wrap
	round the wood. The hand may sit anywhere round the handle: each frame takes the turn that bends the wrist least.
	(owner, same round: "when he's done the whirl attack, his right arm is bent and under his armpit": that was the
	right hand being pulled in up to 0.7 m.) Now the left hand first SLIDES down the handle toward the right hand
	(from `y_grip` to `y_low`) when it can't reach; only what is still missing is taken by pulling the right hand in.
	Round 4 (owner: "he's grabbing it from the top, he needs to grab it from the bottom with his left hand... his
	left arm is sliding towards his right arm when it shouldn't, on every hit... his right arm is weird when he
	spins"): the left palm now faces the OPPOSITE way to the right palm (right hand over the handle, left hand under
	it); the left hand stays on ONE spot of the handle (no sliding; the right hand comes in where needed); and in the
	whirl's two-handed carry the right elbow is told where to point (down and out), not left where the solver put it."""
	ad = arm.animation_data or arm.animation_data_create()
	nla_was, act_was = ad.use_nla, ad.action
	ad.use_nla = False
	sc = bpy.context.scene
	pbs = arm.pose.bones
	slot_in_hand = arm.data.bones["hand.r"].matrix_local.inverted() @ arm.data.bones["handslot.r"].matrix_local
	rel = {bn: pbs[bn].parent.bone.matrix_local.inverted() @ pbs[bn].bone.matrix_local
		for bn in ("upperarm.l", "lowerarm.l", "hand.l", "upperarm.r", "lowerarm.r", "wrist.r")}
	if "handslot.l" in arm.data.bones:
		slot_l_rest = arm.data.bones["handslot.l"].matrix_local
	else:
		mir = Matrix.Diagonal((-1.0, 1.0, 1.0, 1.0))
		slot_l_rest = mir @ arm.data.bones["handslot.r"].matrix_local @ mir
	slot_l = arm.data.bones["hand.l"].matrix_local.inverted() @ slot_l_rest
	def palm(slot):  # in the hand's own axes: from the hand's bone line toward the grip hollow = the way the palm faces
		v = slot.translation.copy()
		v.y = 0.0
		return v.normalized()
	palm_r, palm_l = palm(slot_in_hand), palm(slot_l)
	print("GRIP palm offsets", slot_in_hand.translation[:], slot_l.translation[:])
	same = float(os.environ.get("GRIP_SAME", -1))  # -1: the palms face opposite ways
	grip_y = float(os.environ.get("GRIP_FLIP", 1))  # with the palms opposite the thumbs point opposite ways too (measured: the other way bends the wrist 89-178 degrees)

	def about(p, R):
		return Matrix.Translation(p) @ R.to_matrix().to_4x4() @ Matrix.Translation(-p)

	def reach(side, c, T):
		"""Turn the arm so the point c (riding on the forearm) lands on T. Returns the upper arm's and forearm's new
		places and how far c really moved."""
		ub, lb = pbs["upperarm." + side], pbs["lowerarm." + side]
		a, b = ub.head.copy(), lb.head.copy()
		l1, l2 = (b - a).length, (c - b).length
		d = min(max((T - a).length, abs(l1 - l2) + 0.01), l1 + l2 - 0.004)
		th = math.acos(min(1.0, max(-1.0, (l1 * l1 + l2 * l2 - d * d) / (2 * l1 * l2))))
		u, v = (a - b).normalized(), (c - b).normalized()
		n = u.cross(v)
		if n.length < 1e-4:
			n = u.cross(Vector((0.3, 0.5, -0.8)))
		n.normalize()
		R1 = Quaternion(n, th - u.angle(v))
		R2 = (b + R1 @ (c - b) - a).rotation_difference(T - a)
		Mu = about(a, R2) @ ub.matrix
		Ml = about(a, R2) @ about(b, R1) @ lb.matrix
		return Mu, Ml, about(a, R2) @ about(b, R1) @ c
	for name in names:
		act = bpy.data.actions.get(name)
		bones = [bn for bn in rel if act and _quat_keys(act, bn)]
		if len(bones) < len(rel):
			print("GRIP no such move, or an arm bone without keys:", name, bones)
			continue
		ad.action = act
		f_end = float(act.frame_range[1])
		frames = [float(f) for f in range(int(f_end) + 1)] + ([f_end] if f_end % 1 else [])
		vals = {bn: [] for bn in rel}
		was, pulls, bends = [], [], []
		# pass 1: how far up the handle the left hand can reach in each frame, and how far out of reach the pick is
		ys, ex = [], []
		for f in frames:
			sc.frame_set(int(f), subframe=f - int(f))
			S = pbs["handslot.r"].matrix.copy()  # (the pack MOVES the slot in the hand in two-handed moves: never the rest spot)
			a_l = pbs["upperarm.l"].head
			L = (pbs["lowerarm.l"].head - a_l).length + (pbs["hand.l"].head - pbs["lowerarm.l"].head).length - 0.03
			cand = [y_grip]
			y = min(cand, key=lambda y_: (round(max(0.0, (S @ Vector((0.0, y_, 0.0)) - a_l).length - L), 3), -y_))
			ys.append(y)
			ex.append(max(0.0, (S @ Vector((0.0, y, 0.0)) - a_l).length - L))
		n = len(frames)
		print("GRIP left arm length %.2f, shoulders %.2f apart" % (L, (pbs["upperarm.l"].head - pbs["upperarm.r"].head).length))

		def smooth(v, r):
			return [sum(v[max(0, i - r):i + r + 1]) / len(v[max(0, i - r):i + r + 1]) for i in range(n)]
		ys = smooth(ys, 3)  # it slides, it doesn't jump
		ws = [min(1.0, max(0.0, (e - 0.12) / 0.25)) for e in ex]
		ws = smooth([max(ws[max(0, i - 2):i + 3]) for i in range(n)], 4)
		ws = [w_ * w_ * (3.0 - 2.0 * w_) for w_ in ws]
		phi_was = psi_was = None
		for fi, f in enumerate(frames):
			y_grip = ys[fi]
			sc.frame_set(int(f), subframe=f - int(f))
			S = pbs["handslot.r"].matrix.copy()  # (the pack MOVES the slot in the hand in two-handed moves: never the rest spot)
			a_l, b_l, c_l = pbs["upperarm.l"].head.copy(), pbs["lowerarm.l"].head.copy(), pbs["hand.l"].head.copy()
			sih = pbs["hand.r"].matrix.inverted() @ pbs["handslot.r"].matrix  # where the pick sits in the right hand, this frame
			a_r = pbs["upperarm.r"].head.copy()
			loc = S.inverted() @ c_l
			was.append(Vector((loc.x, 0.0, loc.z)).length)
			K = pbs["lowerarm.l"].matrix.inverted() @ pbs["hand.l"].parent.matrix  # forearm -> wrist, as the pack has it
			p0 = S.translation.copy()
			if ws[fi] > 0.001:
				# far out of reach (the whirl: the pack swings a sword one-handed at arm's length). There the pick is
				# carried in a two-handed hold in front of his belly instead: right hand low by his right hip, the
				# handle pointing ahead, a little up and across to his left. His turning body swings it round.
				x = a_l - a_r
				x.z = 0.0
				x.normalize()
				up = Vector((0.0, 0.0, 1.0))
				fwd = x.cross(up)
				mid = (a_l + a_r) * 0.5
				Pr = mid + fwd * HOLD_2H[0] + up * HOLD_2H[1] + x * HOLD_2H[2]
				D = (fwd * HOLD_2H[3] + up * HOLD_2H[4] + x * HOLD_2H[5]).normalized()
				Sq = S.to_quaternion()
				Rq = (Sq @ Vector((0.0, 1.0, 0.0))).rotation_difference(D) @ Sq
				S = Matrix.LocRotScale(S.translation.lerp(Pr, ws[fi]), Sq.slerp(Rq, ws[fi]), S.to_scale())
			T = S @ Vector((0.0, y_grip, 0.0))
			far = (T - a_l).length - ((b_l - a_l).length + (c_l - b_l).length - 0.03)
			if far > 0:  # still too far for the left arm: the right hand comes in toward the left shoulder
				S = Matrix.Translation((a_l - T).normalized() * far) @ S
			q = {}
			if far > 0 or ws[fi] > 0.001:
				wr = pbs["wrist.r"]
				Kr = wr.matrix.inverted() @ pbs["hand.r"].matrix
				Mw = S @ sih.inverted() @ Kr.inverted()
				Mu, Ml, w1 = reach("r", wr.head.copy(), Mw.translation.copy())
				Mw.translation = w1
				if ws[fi] > 0.001:  # the right elbow: down, out to his right and a little back
					axr = (w1 - a_r).normalized()
					e = Ml.translation - a_r
					e = e - axr * e.dot(axr)
					pole = -up * 1.0 - x * 0.7 - fwd * 0.3
					pole = pole - axr * pole.dot(axr)
					if e.length > 1e-4 and pole.length > 1e-4:
						ang = e.angle(pole) * (1.0 if e.cross(pole).dot(axr) > 0 else -1.0)
						Rp = about(a_r, Quaternion(axr, ang * ws[fi]))
						Mu, Ml = Rp @ Mu, Rp @ Ml
				S = Mw @ Kr @ sih
				q["upperarm.r"] = ((pbs["upperarm.r"].parent.matrix @ rel["upperarm.r"]).inverted() @ Mu).to_quaternion()
				q["lowerarm.r"] = ((Mu @ rel["lowerarm.r"]).inverted() @ Ml).to_quaternion()
				q["wrist.r"] = ((Ml @ rel["wrist.r"]).inverted() @ Mw).to_quaternion()
			else:
				for bn in ("upperarm.r", "lowerarm.r", "wrist.r"):
					q[bn] = pbs[bn].rotation_quaternion.copy()
			pulls.append((S.translation - p0).length)
			ax = (S.to_3x3() @ Vector((0.0, 1.0, 0.0))).normalized()
			nr = (S @ sih.inverted()).to_3x3() @ palm_r
			nr = (nr - ax * nr.dot(ax)).normalized()
			def hand_at(deg):
				G = Matrix.Rotation(math.radians(deg), 4, "Y")
				if grip_y < 0:
					G = Matrix.Rotation(math.pi, 4, "X") @ G
				return S @ Matrix.Translation((0.0, y_grip, 0.0)) @ G @ slot_l.inverted()
			best = None
			for k in range(120):  # the turn round the handle that sets the left palm dead against the right one
				nl = hand_at(k * 3.0).to_3x3() @ palm_l
				nl = (nl - ax * nl.dot(ax)).normalized()
				if best is None or same * nl.dot(nr) > best[0]:
					best = (same * nl.dot(nr), k * 3.0)
			deg0 = best[1]
			best = None
			for dk in range(-5, 6):  # up to 50 degrees either side of that, and the elbow swung round, to where the
				H = hand_at(deg0 + dk * 10.0)  # wrist bends least (a twist of the forearm is free)
				Mu0, Ml0, c2 = reach("l", c_l, H.translation)
				for k in range(-10, 11):
					psi = k * 0.15
					Rp = about(a_l, Quaternion((c2 - a_l).normalized(), psi))
					Mu, Ml = Rp @ Mu0, Rp @ Ml0
					qh = ((Ml @ K @ rel["hand.l"]).inverted() @ H).to_quaternion()
					tw = Quaternion((qh.w, 0.0, qh.y, 0.0))
					if tw.magnitude > 1e-6:
						tw.normalize()
						sw = qh @ tw.inverted()
					else:
						sw = qh
					bend = 2.0 * math.acos(min(1.0, abs(sw.w)))
					score = (bend + 20.0 * (c2 - H.translation).length + 0.15 * abs(psi) + 0.004 * abs(dk * 10.0)
						+ (0.0 if psi_was is None else 0.5 * abs(psi - psi_was) + 0.01 * abs(dk * 10.0 - phi_was)))
					if best is None or score < best[0]:
						best = (score, psi, Mu, Ml, qh, bend, dk * 10.0)
			_s, psi_was, Mu, Ml, q["hand.l"], bend, phi_was = best
			bends.append(math.degrees(bend))
			q["upperarm.l"] = ((pbs["upperarm.l"].parent.matrix @ rel["upperarm.l"]).inverted() @ Mu).to_quaternion()
			q["lowerarm.l"] = ((Mu @ rel["lowerarm.l"]).inverted() @ Ml).to_quaternion()
			for bn in rel:
				if vals[bn] and vals[bn][-1].dot(q[bn]) < 0:
					q[bn] = -q[bn]
				vals[bn].append(q[bn])
		for bn, qs in vals.items():
			fcs = _quat_keys(act, bn)
			for fc in fcs:
				fc.keyframe_points.clear()
			for f, q in zip(frames, qs):
				for i, fc in enumerate(fcs):
					fc.keyframe_points.insert(f, q[i], options={"FAST"})
			for fc in fcs:
				fc.update()
		act.update_tag()
		miss = []
		for f in frames:
			sc.frame_set(int(f), subframe=f - int(f))
			loc = pbs["handslot.r"].matrix.inverted() @ (pbs["hand.l"].matrix @ slot_l).translation
			miss.append(Vector((loc.x, 0.0, loc.z)).length)
		print("GRIP slide", name, "%.2f-%.2f" % (min(ys), max(ys)))
		print("GRIP %s: left hand was %.2f-%.2f m off the haft, now its grip is %.2f-%.2f m from its spot; wrist bent %.0f-%.0f deg; right hand moved up to %.2f m (%d of %d frames)"
			% (name, min(was), max(was), min(miss), max(miss), min(bends), max(bends), max(pulls), sum(p_ > 0.001 for p_ in pulls), len(frames)))
	ad.action = act_was
	ad.use_nla = nla_was


# F1362, the Tunnel Rat (owner: "the small guy should hit from right to left, like swing horizontally"): the same arm
# solver as the Lost Miner's chop, on a FLAT circle round his right shoulder. It starts behind his right side, sweeps
# across his front at shoulder height (the hit, straight ahead) and stops out in front of his left side; the shovel's
# flat face leads all the way (a whack). Angles: 0 = straight out to his right, 90 = straight ahead.
SIDE_SWING = dict(
	# round 2 (owner: "his hand needs to be straight when he's attacking, it's bent in the wrist a lot and in the
	# elbow... the thin part of the shovel is going to hit you"): measured at rest, his forearm points along
	# (0.682, 0.623, 0.384) in the hand slot's axes. The swing keeps that same hold: the handle 48 degrees ahead of
	# the arm (cock < 0 = ahead), the hand moving along -(0.871, 0, 0.491), so the wrist stays as it is when he stands.
	# The shovel is turned in his hand (tool()) so its edge lies along that line: the thin edge leads.
	lead_vec=(-0.871, 0.0, -0.491), lead_sign=float(os.environ.get("RAT_LEAD", 0)) or 1.0,
	e1=(-1.0, 0.0, 0.06), e2=(0.0, -1.0, -0.10), arc_r=0.63, cock=-48.0, roll_forearm=True, reach_max=0.588,
	# round 3 (owner: "make his swing further back and then all the way across his body, right now he's swinging but
	# then he's poking it"): wound up with the arm behind him (-85) and the shovel cocked back a little more, then
	# through the hit and on across his chest until the shovel points out to his left (arm 135, handle about 195).
	# (round 2: th_top -40, th_back -55, th_end 100: it stopped pointing straight ahead and the way home pushed it forward: a poke)
	th_lift=20.0, th_top=-70.0, th_back=-85.0, th_hit=50.0, th_end=135.0, cock_back=-25.0, cock_end=-60.0,
	lift_off=(-0.40, -0.10, -0.22),  # the first lift key, from his shoulder: out to his right, hand still low
	pole_out=(-0.25, 0.30, -0.92), pole_lift=(-0.35, 0.55, -0.75),  # the elbow points down and a bit back
	twist=(-38.0, 34.0), lean=(-3.0, 9.0), follow=6.0,
	hold_keys=(1.0, 2.0, 3.0, 4.5, 6.0), return_keys=((8.0, (0.30, -0.36, -0.14), 0.0), (10.0, (0.08, -0.42, -0.26), 0.5), (11.5, (-0.10, -0.40, -0.28), 0.88)))


def _diagonal_chop(arm, name="1H_Melee_Attack_Chop", impact=0.57, plan=None):
	"""F1362 round 4 (owner: "a bigger swing, diagonal from top-left to top-right, aimed at my head, not off to his
	right side"): the right arm is led by a hand target along a big arc: wound up over his LEFT shoulder, across his
	front at the player's head height at the hit (impact s, creature_rig.gd), out high to his right, back to the move's
	last pose; the chest twists with it. Solved with a temporary IK, baked into the arm's keys, the IK thrown away."""
	act = bpy.data.actions.get(name)
	if not act:
		return
	ad = arm.animation_data or arm.animation_data_create()
	ad.action = act
	# (round 6) the pack's moves also sit in NLA tracks: played together they blended into every frame_set here, so the
	# lantern hold and the step read a mixed pose (they did nothing); only this move plays while it's rebuilt
	nla_was = ad.use_nla
	ad.use_nla = False
	sc = bpy.context.scene
	fps = float(sc.render.fps)
	f_end = float(act.frame_range[1])
	f_hit = impact * fps
	pbs = arm.pose.bones
	chain = ["upperarm.r", "lowerarm.r", "wrist.r", "hand.r"]
	hb, sb = arm.data.bones["hand.r"], arm.data.bones["handslot.r"]
	slot_in_hand = hb.matrix_local.inverted() @ sb.matrix_local

	def slot_at(f):
		sc.frame_set(int(f), subframe=f - int(f))
		return (pbs["hand.r"].matrix @ slot_in_hand).copy()
	S0, S1 = slot_at(0.0), slot_at(f_end)
	if os.environ.get("CHOP_DEBUG"):
		sc.frame_set(0)
		_fd = (pbs["wrist.r"].head - pbs["lowerarm.r"].head).normalized()
		print("CHOPGRIP forearm in slot axes", [round(v, 3) for v in S0.to_3x3().transposed() @ _fd], "lengths", [round((pbs[b_].tail - pbs[b_].head).length, 3) for b_ in chain], "shoulder to slot", round((S0.translation - pbs["upperarm.r"].head).length, 3))
		print("CHOPBODY", {bn: [round(v, 2) for v in pbs[bn].head] for bn in ("chest", "neck", "head", "upperarm.r", "upperarm.l", "spine") if bn in pbs})
	# which way the pick's point faces, in the slot's own axes: the way the hand moves at the old chop's hit
	a, b = slot_at(f_hit - 1.5), slot_at(f_hit + 1.5)
	mv = (b.translation - a.translation).normalized()
	R0 = a.to_3x3()
	pt_local = R0.transposed() @ mv
	pt_local.y = 0.0  # (square to the handle)
	pt_local.normalize()
	# F1362 round 8: that guess was 45 degrees off (measured on the built pick: its head lies along the slot's X, both
	# ends sharp, the handle along Y). Every round before this the head was twisted half sideways in his hand: the
	# owner's "his wrist is rotated in a weird way, he's not using the end of the pickaxe"
	pt_local = Vector((-1.0, 0.0, 0.0))
	plan = plan or {}
	lead_axis = plan.get("lead", "x")
	# F1362 round 8 (owner: "he raises it to the top right, then without rotating puts it to the bottom left with a
	# straight arm... from the right shoulder to the left leg diagonally, with the pointy thing forward"): ONE flat
	# circle round his right shoulder, arm straight. It starts high out to his right, passes straight ahead on his
	# middle line (the hit), and ends low in front of his left leg. The pick keeps one fixed angle to the arm all the
	# way (handle leaning back from the arm, in the same flat circle), so the point always leads and nothing twists.
	SH = Vector((-0.23, -0.12, 1.08))  # his right shoulder (body space: front -Y, his left +X)
	if plan:  # (measured: the Rat's hunch puts his shoulder somewhere else)
		sc.frame_set(0)
		SH = pbs["upperarm.r"].head.copy()
	e1 = Vector(plan.get("e1", (-0.55, 0.10, 0.83))).normalized()  # the top: high, out to his right, a touch back
	e2 = Vector(plan.get("e2", (0.40, -1.0, 0.0))).normalized()  # the hit: straight ahead, in toward his middle line
	e2 = (e2 - e1 * e2.dot(e1)).normalized()
	ARC_R = plan.get("arc_r", 0.60)  # (the arm's full reach is 0.66: all but straight)
	COCK = math.radians(plan.get("cock", 35.0))  # the handle leans this far back from the arm, the whole swing

	def arc_dir(deg):
		a_ = math.radians(deg)
		return e1 * math.cos(a_) + e2 * math.sin(a_)

	def on_arc(deg):
		return SH + arc_dir(deg) * ARC_R
	TH_TOP, TH_BACK, TH_HIT, TH_END = -4.0, -14.0, 92.0, 165.0  # (round 9, owner: "even more past his left leg, even more diagonally")
	if plan:
		TH_TOP, TH_BACK, TH_HIT, TH_END = plan["th_top"], plan["th_back"], plan["th_hit"], plan["th_end"]
	TH_LIFT = plan.get("th_lift", 165.0)  # where the tool's turn starts as he lifts it
	FOLLOW = plan.get("follow", 3.5)  # frames from the hit to the end of the follow-through
	f_up, f_go = f_hit * 0.55, f_hit * 0.74  # wound up; then a slow creep further back before the fast chop

	def theta(f):  # where on the circle the arm is
		if f <= f_up:  # lifting: the pick comes up through the same circle backwards (forward-low, up, back): never out sideways
			return TH_LIFT + (TH_TOP - TH_LIFT) * smooth(f / f_up)
		if f <= f_go:
			return TH_TOP + (TH_BACK - TH_TOP) * smooth((f - f_up) / (f_go - f_up))
		if f <= f_hit:
			t_ = (f - f_go) / (f_hit - f_go)
			return TH_BACK + (TH_HIT - TH_BACK) * t_ * t_  # the chop speeds up all the way down
		t_ = min(1.0, (f - f_hit) / FOLLOW)
		return TH_HIT + (TH_END - TH_HIT) * (1 - (1 - t_) ** 2)  # through the hit, slowing to a stop low at his left leg
	keys = [(0.0, S0.translation, None),
		(f_hit * 0.27, (SH + Vector(plan["lift_off"])) if plan else Vector((-0.50, -0.26, 1.00)), None),  # lifted up his right side
		(f_up, on_arc(TH_TOP), None)]
	for t_ in (0.5, 1.0):
		keys.append((f_up + (f_go - f_up) * t_, on_arc(theta(f_up + (f_go - f_up) * t_)), None))
	for t_ in (0.3, 0.55, 0.75, 0.9, 1.0):
		keys.append((f_go + (f_hit - f_go) * t_, on_arc(theta(f_go + (f_hit - f_go) * t_)), None))
	for df in plan.get("hold_keys", (1.0, 2.0, 3.5, 6.5)):  # (held low: the pick bit in)
		keys.append((f_hit + df, on_arc(theta(f_hit + df)), None))
	for df, off, w in plan.get("return_keys", ()):  # (the Rat: back round his front to his side, never through his own chest; w = how far home)
		keys.append((f_hit + df, (SH + Vector(off)).lerp(S1.translation, w), None))
	keys.append((f_end, S1.translation, None))

	def pos(f):
		ts = [k[0] for k in keys]
		i = max(0, min(len(keys) - 2, next((j for j in range(len(ts) - 1) if ts[j] <= f <= ts[j + 1]), len(ts) - 2)))
		p0, p1 = keys[max(0, i - 1)][1], keys[i][1]
		p2, p3 = keys[i + 1][1], keys[min(len(keys) - 1, i + 2)][1]
		t = (f - ts[i]) / max(1e-6, ts[i + 1] - ts[i])
		t2, t3 = t * t, t * t * t  # Catmull-Rom through the keys
		return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)

	def orient(f):
		th = theta(f)
		ck = math.degrees(COCK)
		if "cock_back" in plan:  # (the Rat, round 3: cocked back in the wind-up, leading more at the end of the sweep)
			if th < TH_HIT:
				ck += (plan["cock_back"] - ck) * smooth(min(1.0, (TH_HIT - th) / (TH_HIT - TH_BACK)))
			else:
				ck += (plan["cock_end"] - ck) * smooth(min(1.0, (th - TH_HIT) / (TH_END - TH_HIT)))
		th -= ck
		h = arc_dir(th)  # the handle: the arm's line leaned back along the same circle
		v = arc_dir(th + 90.0)  # the point: square to the handle, facing the way the swing goes
		pl = pt_local
		# slot axes in body space: Y = h; the local point axis (pl.x, 0, pl.z) must map to v
		zb = v.cross(h)  # completes a right-handed frame with (v, h)
		# local x axis = pl.x * v' ... solve: point = pl.x * X + pl.z * Z, with X, Z square to h
		Xs = v * pl.x - zb * pl.z
		Zs = v * pl.z + zb * pl.x
		return Matrix((Xs, h, Zs)).transposed()

	# (round 8b, owner: "before he lifts he rotates his wrist 180 degrees, and again after the hit... he can hit with
	# the side that is pointing down"): the head has two sharp ends; lead with whichever end needs the smaller turn of
	# the hand from how he holds the pick at rest
	turn_of = {}
	def lead_vec(sgn):
		if "lead_vec" in plan:
			return Vector(plan["lead_vec"]).normalized() * sgn
		return Vector((0.0, 0.0, sgn)) if lead_axis == "z" else Vector((sgn, 0.0, 0.0))
	for sgn in (-1.0, 1.0):
		pt_local = lead_vec(sgn)
		# (the Rat: compared where the wind-up is reached, not at rest, his lift turns the tool a long way anyway)
		turn_of[sgn] = 2 * math.acos(min(1.0, abs(S0.to_quaternion().dot(orient(f_up if plan else 0.0).to_quaternion()))))
	pt_local = lead_vec(plan.get("lead_sign") or min(turn_of, key=turn_of.get))
	print("CHOP leading end %+d: hand turns from rest %s deg" % (pt_local.x + pt_local.z, {int(k): round(math.degrees(v)) for k, v in turn_of.items()}))
	# blend: designed orientation in the middle, the move's own at both ends
	def slot_target(f):
		w = smooth(min(1.0, f / (f_hit * 0.2))) * smooth(min(1.0, (f_end - f) / (f_end - f_hit - 5.0)))
		q0 = (S0 if f < f_hit else S1).to_quaternion()
		qd = orient(f).to_quaternion()
		q = q0.slerp(qd, w)
		pp = pos(f)
		return Matrix.Translation(pp) @ q.to_matrix().to_4x4()

	# the chest's twist: toward his left winding up, toward his right after the hit
	def twist(f):
		up = smooth(min(1.0, f / (f_hit * 0.74))) * (1 - smooth((f - f_hit * 0.74) / (f_hit * 0.26)))
		down = smooth((f - f_hit + 1.0) / 4.0) * (1 - smooth((f - f_hit - 6.5) / (f_end - f_hit - 6.5)))
		tw = plan.get("twist", (-22.0, 16.0))
		return math.radians(tw[0]) * up + math.radians(tw[1]) * down  # (round 6: cocked to his right, then into the chop)

	# (round 6, owner: "when he's attacking he should move forward a little"): he leans back a touch winding up, then
	# throws his body forward into the chop and steps 10 cm in, back to his place by the move's end
	def into(f):
		return smooth((f - f_hit * 0.7) / (f_hit * 0.3 + 1.0)) * (1 - smooth((f - f_hit - 6.5) / (f_end - f_hit - 6.5)))

	def lean(f):
		back = smooth(min(1.0, f / (f_hit * 0.6))) * (1 - smooth((f - f_hit * 0.6) / (f_hit * 0.4)))
		ln = plan.get("lean", (-6.0, 14.0))
		return math.radians(ln[0]) * back + math.radians(ln[1]) * into(f)

	frames = [float(f) for f in range(int(f_end) + 1)] + ([f_end] if f_end % 1 else [])
	hip_path = 'pose.bones["hips"].location'
	hfc = {fc.array_index: fc for fc in _action_fcurves(act) if fc.data_path == hip_path}
	if len(hfc) == 3:
		# (forward in the room turned into the hips' own axes)
		Mh = (arm.matrix_world.to_3x3().normalized() @ arm.data.bones["hips"].matrix_local.to_3x3()).inverted()
		hv = [(f, [hfc[i].evaluate(f) for i in range(3)]) for f in frames]
		for fc in hfc.values():  # (round 6: REPLACE only hit keys exactly on a whole frame, the pack's sit a hair off: nothing was written)
			fc.keyframe_points.clear()
		for f, v in hv:
			off = Mh @ Vector((0.0, -0.10, -0.03)) * into(f)
			for i in range(3):
				hfc[i].keyframe_points.insert(f, v[i] + off[i], options={"FAST"})
		for fc in hfc.values():
			fc.update()
		act.update_tag()
	else:
		print("CHOP no hips location keys: no step forward")
	# (round 6, owner: "his left arm shouldn't jiggle"): the lantern arm keeps the move's first pose, with only 15% of the
	# old chop's swinging left in it
	for bn in ("upperarm.l", "lowerarm.l", "wrist.l", "hand.l"):
		fcs = _quat_keys(act, bn)
		if not fcs:
			continue
		q0 = Quaternion([fc.evaluate(0.0) for fc in fcs])
		vals = []
		for f in frames:
			q = Quaternion([fc.evaluate(f) for fc in fcs])
			if q.dot(q0) < 0:
				q = -q
			w = 0.85 * smooth(min(1.0, f / 3.0)) * smooth(min(1.0, (f_end - f) / 3.0))
			q = q.slerp(q0, w)
			vals.append(q)
		for fc in fcs:  # (round 6: REPLACE only hit keys exactly on a whole frame, the pack's sit a hair off: nothing was written)
			fc.keyframe_points.clear()
		for f, q in zip(frames, vals):
			for i, fc in enumerate(fcs):
				fc.keyframe_points.insert(f, q[i], options={"FAST"})
		for fc in fcs:
			fc.update()
	act.update_tag()
	for bn, share in (("spine", 0.4), ("chest", 0.6)):
		fcs = _quat_keys(act, bn)
		if not fcs:
			continue
		M = arm.data.bones[bn].matrix_local.to_3x3()
		vals = []
		for f in frames:
			L = (M.inverted() @ Matrix.Rotation(twist(f) * share, 3, "Z") @ Matrix.Rotation(lean(f) * share, 3, "X") @ M).to_quaternion()
			vals.append(L @ Quaternion([fc.evaluate(f) for fc in fcs]))
		for fc in fcs:  # (round 6: REPLACE only hit keys exactly on a whole frame, the pack's sit a hair off: nothing was written)
			fc.keyframe_points.clear()
		for f, q in zip(frames, vals):
			for i, fc in enumerate(fcs):
				fc.keyframe_points.insert(f, q[i], options={"FAST"})
		for fc in fcs:
			fc.update()
	act.update_tag()
	# (round 6) the lantern arm hangs still in the room: the upper arm keeps its first-frame direction in body space
	# whatever the chest and hips do (turning with them swung the lantern back 25 cm at the hit)
	fcs = _quat_keys(act, "upperarm.l")
	if fcs:
		ub = pbs["upperarm.l"]
		rr = ub.parent.bone.matrix_local.inverted() @ ub.bone.matrix_local
		sc.frame_set(0)
		R0 = ub.matrix.to_3x3().copy()
		vals = []
		for f in frames:
			sc.frame_set(int(f), subframe=f - int(f))
			q = ub.rotation_quaternion.copy()
			qs = ((ub.parent.matrix @ rr).to_3x3().inverted() @ R0).to_quaternion()
			if qs.dot(q) < 0:
				qs = -qs
			vals.append(q.slerp(qs, 0.85 * smooth(min(1.0, f / 3.0)) * smooth(min(1.0, (f_end - f) / 3.0))))
		for fc in fcs:  # (round 6: REPLACE only hit keys exactly on a whole frame, the pack's sit a hair off: nothing was written)
			fc.keyframe_points.clear()
		for f, q in zip(frames, vals):
			for i, fc in enumerate(fcs):
				fc.keyframe_points.insert(f, q[i], options={"FAST"})
		for fc in fcs:
			fc.update()
		act.update_tag()
		worst, hips_go = 0.0, []
		for f in frames:
			sc.frame_set(int(f), subframe=f - int(f))
			worst = max(worst, math.degrees(R0.to_quaternion().rotation_difference(ub.matrix.to_3x3().to_quaternion()).angle))
			hips_go.append(round(pbs["hips"].head.y, 2))
		print("CHOP lantern upper arm turns at most %.0f deg in the room, hips go forward at most %.2f m" % (worst, -min(hips_go)))
	# a small solver of our own (Blender's IK slid the pack's loose shoulder 30 cm): turn the upper arm and the forearm
	# step by step until the hand's root is on its spot, swing the elbow down and out, then give the hand its exact turn
	rest_rel = {bn: pbs[bn].parent.bone.matrix_local.inverted() @ pbs[bn].bone.matrix_local for bn in chain}
	hand_of_slot = slot_in_hand.inverted()
	pole_out = Vector(plan.get("pole_out", (-0.7, 0.2, -0.7))).normalized()  # (round 6) the elbow out to his right and down all through the chop

	pole_lift = Vector(plan.get("pole_lift", (-0.5, 0.75, -0.45))).normalized()  # lifting it: the elbow back (pointing down-out flipped it at frame 2)

	def pole_at(f):
		w = smooth((f - f_up) / (f_go - f_up + 1.5))  # (turns out slowly while he holds the wind-up)
		return pole_lift.lerp(pole_out, w).normalized()
	baked = {bn: [] for bn in chain}

	def fk(C, basis):
		out, par = {}, C
		for bn in chain:
			par = par @ rest_rel[bn] @ basis[bn]
			out[bn] = par
		return out

	def rot_basis(basis, bn, par_pose, R):  # turn bone bn by R (body space) about its own root
		cur = fk_par[bn] @ rest_rel[bn] @ basis[bn]
		new_rot = R @ cur.to_3x3()
		local = (fk_par[bn] @ rest_rel[bn]).to_3x3().inverted() @ new_rot
		basis[bn] = Matrix.Translation(basis[bn].to_translation()) @ local.to_4x4()

	# F1362 round 5 (owner: "the arm goes into his body and just does circles"): every frame starts from the arm's OWN
	# last frame, never from the old chop's pose, so each step is the smallest turn; starting from the old pose gave
	# the upper arm and forearm a different roll every frame (30-88 degrees of spin between frames, measured in Godot)
	prev_basis = None
	dbg = {"turn": 0.0, "clear": 9.0}
	for f in frames:
		sc.frame_set(int(f), subframe=f - int(f))
		C = pbs["chest"].matrix.copy()
		basis = {bn: Matrix.Translation(pbs[bn].location) @ pbs[bn].rotation_quaternion.to_matrix().to_4x4() for bn in chain}
		if prev_basis is None:
			hold_hand = basis["hand.r"].to_3x3()  # how the hand sits on the forearm as he stands
		if prev_basis is not None:
			for bn in ("upperarm.r", "lowerarm.r", "hand.r"):
				basis[bn] = Matrix.Translation(basis[bn].to_translation()) @ prev_basis[bn].to_3x3().to_4x4()
		Hm = slot_target(f) @ hand_of_slot
		# (round 8) the circle rides on his real shoulder: the lean and the step moved the shoulder off the circle's
		# middle, so the "straight" arm bent again low in the chop
		sh = fk(C, basis)["upperarm.r"].translation
		ride = smooth(min(1.0, f / f_up)) * smooth(min(1.0, (f_end - f) / (f_end - f_hit - 5.0)))
		Hm = Matrix.Translation((sh - SH) * ride) @ Hm
		goal = Hm.translation
		# never past 94% of the arm's full reach (0.66 m, measured): a dead-straight arm has no elbow side, and the
		# elbow step then spun the upper arm ~170 degrees a frame (frames 9-13 in round 5's first try)
		sh = fk(C, basis)["upperarm.r"].translation
		REACH = plan.get("reach_max", 0.62)
		if (goal - sh).length > REACH:
			goal = sh + (goal - sh).normalized() * REACH
		for _ in range(40):
			for bn in ("lowerarm.r", "upperarm.r"):
				P = fk(C, basis)
				fk_par = {"upperarm.r": C, "lowerarm.r": P["upperarm.r"], "wrist.r": P["lowerarm.r"], "hand.r": P["wrist.r"]}
				piv = P[bn].translation
				e = P["hand.r"].translation - piv
				g = goal - piv
				if e.length < 1e-6 or g.length < 1e-6:
					continue
				rot_basis(basis, bn, None, e.rotation_difference(g).to_matrix())
		# the elbow: turn the whole arm round the shoulder-hand line toward the pole
		P = fk(C, basis)
		sh, el, hd = P["upperarm.r"].translation, P["lowerarm.r"].translation, P["hand.r"].translation
		ax = (hd - sh).normalized()
		ce = (el - sh) - ax * (el - sh).dot(ax)
		pole = pole_at(f)
		cp = pole - ax * pole.dot(ax)
		if ce.length > 1e-4 and cp.length > 1e-4:
			ang = ce.angle(cp) * min(1.0, ce.length / 0.05)  # (softly less as the arm straightens)
			if ce.cross(cp).dot(ax) < 0:
				ang = -ang
			fk_par = {"upperarm.r": C}
			rot_basis(basis, "upperarm.r", None, Matrix.Rotation(ang, 3, ax))
		if plan.get("roll_forearm"):
			# (the Rat, round 2, owner: "bent in the wrist a lot"): the forearm rolls about its own line (as a real
			# forearm does) until the hand sits on it as near as it can to how he holds the shovel standing; before
			# this the hand alone made up the whole turn, up to 178 degrees
			P = fk(C, basis)
			ax = (P["hand.r"].translation - P["lowerarm.r"].translation).normalized()
			want = Hm.to_3x3() @ hold_hand.inverted() @ (P["wrist.r"] @ rest_rel["hand.r"]).to_3x3().inverted()
			qd = want.to_quaternion()
			phi = 2 * math.atan2(Vector((qd.x, qd.y, qd.z)).dot(ax), qd.w)
			fk_par = {"lowerarm.r": P["upperarm.r"]}
			rot_basis(basis, "lowerarm.r", None, Matrix.Rotation(phi, 3, ax))
		# the hand's own turn, exactly
		P = fk(C, basis)
		par = P["wrist.r"] @ rest_rel["hand.r"]
		local = par.to_3x3().inverted() @ Hm.to_3x3()
		basis["hand.r"] = Matrix.Translation(basis["hand.r"].to_translation()) @ local.to_4x4()
		dbg["wrist"] = max(dbg.get("wrist", 0.0), math.degrees(((hold_hand.inverted() @ basis["hand.r"].to_3x3()) if plan.get("roll_forearm") else basis["hand.r"]).to_quaternion().angle)) if f_up <= f <= f_hit + FOLLOW else dbg.get("wrist", 0.0)
		turns = [0, 0, 0]
		if prev_basis is not None:
			turns = [round(math.degrees(2 * math.acos(min(1.0, abs(prev_basis[bn].to_quaternion().dot(basis[bn].to_quaternion())))))) for bn in ("upperarm.r", "lowerarm.r", "hand.r")]
			dbg["turn"] = max([dbg["turn"]] + [math.degrees(2 * math.acos(min(1.0, abs(prev_basis[bn].to_quaternion().dot(
				basis[bn].to_quaternion()))))) for bn in ("upperarm.r", "lowerarm.r", "hand.r")])
		prev_basis = {bn: basis[bn].copy() for bn in chain}
		# how close the elbow and the forearm's middle come to the body's middle line (chest space, front-back + sideways)
		P = fk(C, basis)
		Ci = C.inverted()
		hc = pbs["head"].matrix @ Vector((0, 0.14, 0))  # the skull's middle
		for pt in (P["lowerarm.r"].translation, (P["lowerarm.r"].translation + P["hand.r"].translation) * 0.5):
			lp = Ci @ pt
			dbg["clear"] = min(dbg["clear"], Vector((lp.x, lp.z)).length)
		for pt in (P["lowerarm.r"].translation, (P["lowerarm.r"].translation + P["hand.r"].translation) * 0.5, P["hand.r"].translation):
			dbg["head"] = min(dbg.get("head", 9.0), (pt - hc).length)
		if os.environ.get("CHOP_DEBUG"):
			el, hd = Ci @ P["lowerarm.r"].translation, Ci @ P["hand.r"].translation
			print("CHOPDBG f=%.0f elbow(%.2f,%.2f,%.2f) hand(%.2f,%.2f,%.2f) miss=%.3f turns %s reach %.2f wrist %.0f" % (f, *el, *hd, (P["hand.r"].translation - goal).length, turns, (P["hand.r"].translation - P["upperarm.r"].translation).length, math.degrees(((hold_hand.inverted() @ basis["hand.r"].to_3x3()) if plan.get("roll_forearm") else basis["hand.r"]).to_quaternion().angle)))
		for bn in chain:
			baked[bn].append(basis[bn].to_quaternion())
	print("CHOP biggest turn in one frame: %.0f deg, elbow/forearm closest to the body's middle: %.2f m, arm closest to the skull's middle: %.2f m" % (dbg["turn"], dbg["clear"], dbg["head"]))
	print("CHOP the wrist bends at most %.0f deg from straight during the swing" % dbg.get("wrist", 0.0))
	Mh = slot_target(f_hit).to_3x3()
	print("CHOP at the hit: point faces (%.2f,%.2f,%.2f), handle (%.2f,%.2f,%.2f), hand at height %.2f" % (*(Mh @ pt_local), *Mh.col[1], pos(f_hit).z))
	for bn in chain:
		fcs = _quat_keys(act, bn)
		if not fcs:
			continue
		for fc in fcs:
			fc.keyframe_points.clear()
		prev = None
		for f, q in zip(frames, baked[bn]):
			if prev is not None and q.dot(prev) < 0:
				q = -q
			prev = q
			for i, fc in enumerate(fcs):
				fc.keyframe_points.insert(f, q[i], options={"FAST"})
		for fc in fcs:
			fc.update()
	act.update_tag()
	sc.frame_set(0)
	ad.use_nla = nla_was


def smooth(t):
	t = max(0.0, min(1.0, t))
	return t * t * (3 - 2 * t)


def _old_body(arm, meshes, cfg, name):
	"""the pack body repainted, with the old head, beard and helmet (kinds not rebuilt yet)"""
	for o in meshes:
		repaint(o, cfg)
	head = next(o for o in meshes if o.name.endswith("_Head"))
	jaw = next(o for o in meshes if o.name.endswith("_Jaw"))
	hlo, hhi = bounds([head])
	jlo, jhi = bounds([jaw])
	body = next(o for o in meshes if o.name.endswith("_Body"))
	b = beard(jlo, jhi, bounds([body])[0].y, cfg)
	skin_to(b, arm, "head")
	eyes = next((o for o in meshes if o.name.endswith("_Eyes")), None)
	crack_skull(head, eyes, cfg, name, hhi.z - (0.42 if cfg["helmet"] not in SHALLOW else 0.36) * HK)
	hm, glow = helmet(hlo, hhi, cfg["helmet"])
	if hm:
		skin_to(hm, arm, "head")
	if glow:
		skin_to(glow, arm, "head")


def build(name, look):
	cfg = dict(CREATURES[name])
	over = cfg["looks"][look]
	for k, v in over.items():
		cfg[k] = {**cfg[k], **v} if isinstance(v, dict) else v
	global HEAD_SCALE, HK
	HEAD_SCALE = tuple(a * cfg.get("head_k", 1.0) for a in HEAD_BASE)
	HK = sum(HEAD_SCALE) / 3
	rng.seed(sum(map(ord, name)))  # every look gets the same beard and helmet shape
	kit.reset()
	_mats.clear()
	bpy.ops.import_scene.gltf(filepath=str(PACK / f"{cfg['src']}.glb"))
	for o in list(bpy.data.objects):
		if o.name.startswith("Icosphere") or o.name in cfg["drop"] or (o.name.endswith("_Cloak") and not cfg.get("poncho")):  # (owner, Nov 22: only the Rat keeps his poncho)
			bpy.data.objects.remove(o)
	arm = bpy.data.objects["Rig"]
	arm.data.pose_position = "POSE"
	meshes = [o for o in bpy.data.objects if o.type == "MESH"]
	for o in meshes:
		if o.parent_type == "BONE":
			unparent_bone(o, arm)
	reshape(arm, meshes, cfg)
	slim(arm, meshes)
	if cfg.get("arms_in"):  # F1362 round 4: arms closer to the body, a big diagonal chop (before the body: the lantern hangs from the new Idle)
		_arms_in(arm, cfg["arms_in"])
	if cfg.get("diagonal_chop"):
		_diagonal_chop(arm)
	if cfg.get("side_swing"):
		_diagonal_chop(arm, plan=SIDE_SWING)
	if cfg.get("new_body"):  # F1362: the whole body hand-built bone by bone (skeleton_body.py)
		import skeleton_body
		skeleton_body.build(arm, meshes, cfg, sys.modules[__name__], name)
	else:
		_old_body(arm, meshes, cfg, name)
	t = tool(cfg["tool"])
	if cfg.get("grip"):  # the owner's grip from the Orrin page's sliders (F1040): hand y up the handle, then tip x, turn, lean z
		gy, gx, gt, gz = cfg["grip"]
		t.data.transform(Matrix.Rotation(math.radians(gx), 4, "X") @ Matrix.Rotation(math.radians(gt), 4, "Y")
			@ Matrix.Rotation(math.radians(gz), 4, "Z") @ Matrix.Translation((0, -gy, 0)))
	slot = arm.data.bones["handslot.r"]
	place(t, arm.matrix_world @ slot.matrix_local)
	skin_to(t, arm, "handslot.r")
	if cfg.get("apron"):
		apron(arm, meshes, cfg)
	if cfg.get("shield"):
		sh = shield(cfg["shield"])
		# strapped to the forearm, not the hand: the forearm's z points out-left-forward in every move (probed), the
		# hand socket turns every way (and grips the axe in the two-handed moves: the board went through the handle)
		place(sh, arm.matrix_world @ arm.data.bones["lowerarm.l"].matrix_local @ Matrix.Translation((0, 0.14, 0.0)))
		skin_to(sh, arm, "lowerarm.l")
	# dwarf size: the whole rig scaled (moves keep working: the scale sits on the rig, not in the bones)
	lo, hi = bounds([o for o in bpy.data.objects if o.type == "MESH" and o.name != "tool"])
	s = cfg["height"] / (hi.z - lo.z)
	arm.scale = (s, s, s)
	# keep only the moves we use
	for a in list(bpy.data.actions):
		if a.name not in KEEP:
			bpy.data.actions.remove(a)
	_blend_walk_into_spin()  # F684: add leg stepping motion to the WHIRL window
	if cfg.get("two_hand_grip"):  # F1362, the Foreman: the left hand stays on the haft in his two-handed moves
		_left_hand_on_haft(arm, cfg["two_hand_grip"])  # (the LAST change to the moves: anything after it moves the hands apart again)
	arm.animation_data.action = bpy.data.actions.get("Idle")
	OUT.mkdir(parents=True, exist_ok=True)
	bpy.ops.object.select_all(action="SELECT")
	out = OUT / (f"{name}_{look}.glb" if look else f"{name}.glb")
	bpy.ops.export_scene.gltf(filepath=str(out), export_format="GLB", use_selection=True, export_yup=True,
		export_animation_mode="ACTIONS", export_image_format="JPEG", export_image_quality=85, export_apply=False)
	glb_jpeg_clean.clean(str(out))  # (else the game shows them plain white: Nov 20)
	print("SAVED", out, "scale", round(s, 3), "actions", len(bpy.data.actions))


if __name__ == "__main__":
	(OUT / "_tex").mkdir(parents=True, exist_ok=True)
	skeleton_gear.TEX_OUT[0] = OUT / "_tex"
	for n in CREATURES:
		if ONLY and n not in ONLY:
			continue
		for look in CREATURES[n]["looks"]:
			build(n, look)
