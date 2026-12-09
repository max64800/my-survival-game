# F1314 (owner, Dec 10: "each dun needs a bigger and more grand entrance... different from wood to stone to brick"):
# the grand fronts of the small (wood) and medium (stone) dungeons, round their round door at (x0, 0, z0), facing +z.
# The big (brick) ones are built in their own make_*.py (Cinderhold's F1292 front). The rock hole each stands in is the
# map's `porch` (DungeonMap: wood 6 x 4.6 m, stone 9 x 6 m). The way to the door stays clear: nothing within 1.8 m of
# its middle line (RUIN-RULES 3.2), nothing over it (3.3).
#   wood:  dungeon/entrance_wood_grand.glb  (posts at +-2.85, a lantern hook on each at (+-2.85, 3.2, +0.72))
#   stone: dungeon/entrance_stone_grand.glb (pillars at +-3.55, their caps' tops at y 4.7; jambs to +-2.38)
FRAME = {"wood": "dungeon/entrance_wood_grand.glb", "stone": "dungeon/entrance_stone_grand.glb"}
PATH = 1.8  # (half the clear way to the door)

# Each dungeon's twist: (model, dx, dz, yaw, scale, extra) in front of its door; extra may hold "flame" (a real fire,
# the plan's "fires") or "y" (stands that high, not on the floor) or "label".
BOWL = "decor/th_brazier_grand.glb"
BOWL_TOP = {BOWL: 1.0, "decor/brazier.glb": 0.62}  # (where the fire sits, x the scale)
TWISTS = {
	# wood: lanterns on the hooks, then each mine's own things
	"moss": [("decor/mg_lantern_post.glb", -2.2, 2.4, 0, 1.0, {}), ("decor/mg_lantern_post.glb", 2.2, 2.4, 0, 1.0, {}),
		("decor/crossed_pickaxes.glb", -2.15, 0.15, 0, 1.0, {"y": 1.9})],
	"lamp": [("decor/lw_signal_lamp_post.glb", -2.3, 2.6, 0, 1.0, {}), ("decor/lw_signal_lamp_post.glb", 2.3, 2.6, 0, 1.0, {}),
		("decor/lw_oil_barrel_tap.glb", -2.3, 1.0, 90, 1.0, {}), ("decor/crate_stack.glb", 2.3, 1.0, 15, 1.0, {})],
	"rails": [("decor/rail_track.glb", 0.0, 0.8 + i, 0, 1.0, {}) for i in range(4)] + [
		("decor/mine_cart.glb", 2.3, 1.9, 8, 1.0, {}), ("decor/mp_tool_barrel.glb", -2.3, 1.2, 0, 1.0, {}),
		("decor/crossed_pickaxes.glb", -2.15, 0.15, 0, 1.0, {"y": 1.9})],
	"roots": [("decor/column_rootwrapped.glb", -2.3, 2.4, 0, 1.0, {}), ("decor/column_rootwrapped.glb", 2.3, 2.4, 180, 1.0, {}),
		("decor/mp_bell_frame.glb", 2.3, 0.9, 0, 1.0, {})],
	# stone: fire bowls, then each one's own things
	"tomb": [("decor/kd_king_statue.glb", -3.55, 1.6, 0, 0.6, {"label": "Hald Ironbrow, in stone"}),
		("decor/kd_king_statue.glb", 3.55, 1.6, 0, 0.6, {"label": "Hald Ironbrow, in stone"}),
		(BOWL, -2.3, 2.8, 0, 1.1, {"flame": 0.88}), (BOWL, 2.3, 2.8, 0, 1.1, {"flame": 0.88})],
	"graves": [("decor/qb_cairn_grave.glb", -3.5, 2.1, 0, 1.0, {}), ("decor/qb_cairn_grave.glb", 3.5, 2.1, 0, 1.0, {}),
		("decor/brazier.glb", -2.4, 1.0, 0, 1.0, {"flame": 0.45}), ("decor/brazier.glb", 2.4, 1.0, 0, 1.0, {"flame": 0.45}),
		("decor/stone_lantern.glb", -2.4, 2.6, 0, 1.0, {}), ("decor/stone_lantern.glb", 2.4, 2.6, 0, 1.0, {})],
	"vault": [("decor/bv_guard_post.glb", -2.6, 2.3, 0, 1.0, {}), ("decor/bv_guard_post.glb", 2.6, 2.3, 0, 1.0, {}),
		(BOWL, -3.7, 1.3, 0, 1.1, {"flame": 0.88}), (BOWL, 3.7, 1.3, 0, 1.1, {"flame": 0.88}),
		("decor/bv_coin_cart.glb", 3.4, 3.4, 15, 1.0, {})],
	"shields": [("decor/hs_tower_shields_chained.glb", -3.5, 1.4, 0, 1.0, {}), ("decor/hs_tower_shields_chained.glb", 3.5, 1.4, 0, 1.0, {}),
		("decor/hm_shield_spears.glb", -2.3, 0.9, 0, 1.0, {}), ("decor/hm_shield_spears.glb", 2.3, 0.9, 0, 1.0, {}),
		(BOWL, -2.4, 2.5, 0, 1.1, {"flame": 0.88}), (BOWL, 2.4, 2.5, 0, 1.1, {"flame": 0.88})],
	"watch": [(BOWL, -3.55, 0.33, 0, 1.0, {"flame": 0.8, "y": 4.705}), (BOWL, 3.55, 0.33, 0, 1.0, {"flame": 0.8, "y": 4.705}),
		("decor/vo_vigil_candles.glb", -3.4, 1.3, 0, 1.0, {}), ("decor/vo_vigil_candles.glb", 3.4, 1.3, 0, 1.0, {}),
		("decor/stone_lantern.glb", -2.3, 2.0, 0, 1.0, {}), ("decor/stone_lantern.glb", 2.3, 2.0, 0, 1.0, {})],
}
KIND = {"moss": "wood", "lamp": "wood", "rails": "wood", "roots": "wood",
	"tomb": "stone", "graves": "stone", "vault": "stone", "shields": "stone", "watch": "stone"}


def build(prop, lights, twist, x0, z0):
	"""Place the frame and its twist through the make script's own prop(); lanterns and lamp posts add lights."""
	kind = KIND[twist]
	prop(FRAME[kind], x0, 0.0, z0, 0.0, label="")
	if kind == "wood":
		for s in (-1, 1):   # a lantern on each post's hook (its ring is 1.53 m above its foot)
			prop("decor/hanging_lantern.glb", x0 + s * 2.85, 3.2 - 1.53, z0 + 0.72, 0.0)
			lights.append([round(x0 + s * 2.85, 2), 1.9, round(z0 + 0.9, 2)])
	for model, dx, dz, yaw, sc, ex in TWISTS[twist]:
		assert dx == 0.0 and model == "decor/rail_track.glb" or abs(dx) >= PATH, (twist, model)   # (the way in stays clear)
		extra = {k: v for k, v in ex.items() if k == "flame"}
		prop(model, x0 + dx, ex.get("y", 0.0), z0 + dz, float(yaw), sc, label=ex.get("label", ""), **extra)
		if "lamp_post" in model:
			lights.append([round(x0 + dx, 2), 1.6, round(z0 + dz, 2)])


def fires(props):
	"""The plan's "fires" (DungeonBuild): [x, y, z, size] over each bowl with a flame (as Cinderhold's FIRES)."""
	return [[p["pos"][0], round(p["pos"][1] + BOWL_TOP.get(p["model"], 1.0) * p["scale"], 2), p["pos"][2], p["flame"]]
		for p in props if "flame" in p]
