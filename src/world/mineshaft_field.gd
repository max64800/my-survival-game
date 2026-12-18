class_name MineshaftField
extends Node3D
## Old mineshafts (owner, Nov 29, F983): about 1 in 4 room-to-room tunnels were dug out by old dwarves (CaveMaker
## kind MINE: flat floor, straight walls). This puts their timber in: a frame (two posts and a cap) every ~4 m,
## some cracked, now and then one fallen; old junk against the walls; now and then a cart or scuttle to search
## (LootProps); and the ladder shafts (CaveMaker.shafts) with root wood ladders you climb like Old Pell's.
## Everything comes from the world seed, so every player gets the same mineshafts (co-op: nothing to send).
## Frames keep out of rooms, places, ruins, dungeon rock and bridges (placement rule, owner Nov 17).

static var instance: MineshaftField
static var _memo := {}  ## F1146: worked out on the loading helper (5.4 s on the Mac), start_game only reads it
static var _memo_lock := Mutex.new()

const EVERY := 4.0  ## m between frames
const JUNK_EVERY := 12.0
const FRAME := "dungeon/mine_frame.glb"
const CRACKED := "dungeon/mine_frame_cracked.glb"
const FALLEN := "dungeon/mine_frame_fallen.glb"
const COLLAR := "dungeon/shaft_collar.glb"
const LADDER := "build/ladder__plank_root.glb"
const RING := "dungeon/shaft_ring.glb"  ## (F1121) a 3 m set of corner posts and beams, stacked up each ladder shaft
const RING_EVERY := 3.0
const JUNK := ["dungeon/junk_pickaxe_broken.glb", "dungeon/junk_shovel_bent.glb", "dungeon/junk_lantern.glb",
	"decor/timber_stack.glb", "decor/pit_bucket.glb", "dungeon/junk_beam_snapped.glb", "decor/coal_pile_shovel.glb"]
const LOOT := ["decor/hw_ingot_cart.glb", "decor/ef_coal_scuttle.glb"]
const LOOT_SHARE := 0.35  ## mineshafts with something to search
const SEE := 70.0  ## m: farther away the timber isn't drawn
const FLOOR_SLACK := 4.5  ## m the real floor may lie below the planned one
const WALL_REACH := 3.3  ## m from the middle: a wall farther out than this = an opening, no frame
const CEIL_MAX := 4.6  ## m: a higher ceiling = an opening, no frame
const FRAME_TALL := 3.2  ## m: the frame model's height (posts + cap)
## What you bump into, in each model's own metres: [centre, size].
const BOXES := {
	FRAME: [[Vector3(-1.55, 1.5, 0), Vector3(0.4, 3.0, 0.4)], [Vector3(1.55, 1.5, 0), Vector3(0.4, 3.0, 0.4)]],
	CRACKED: [[Vector3(-1.55, 1.5, 0), Vector3(0.4, 3.0, 0.4)], [Vector3(1.55, 1.5, 0), Vector3(0.45, 3.0, 0.45)]],
	FALLEN: [[Vector3(-1.55, 1.5, 0), Vector3(0.4, 3.0, 0.4)], [Vector3(1.5, 0.2, 1.5), Vector3(0.45, 0.4, 2.3)]],
	# the rim's logs on three sides; the ladder's side (-z) is left open so you can step onto the ladder
	COLLAR: [[Vector3(-1.2, 0.2, 0), Vector3(0.4, 0.4, 2.8)], [Vector3(1.2, 0.2, 0), Vector3(0.4, 0.4, 2.8)],
		[Vector3(0, 0.2, 1.2), Vector3(2.8, 0.4, 0.4)]],
}

var ladders := PackedVector3Array()  ## the foot of each shaft's ladder
var ladder_tall := PackedFloat32Array()
var ladder_mid := PackedVector3Array()  ## the middle of each shaft, at the ladder's foot
var placed := 0


func _init() -> void:
	instance = self


func _exit_tree() -> void:
	if instance == self:
		instance = null


## Are we on a shaft's ladder (Dwarf._ladder_here)? Anywhere in the 2 x 2 m shaft counts: its bumpy walls nudged
## the dwarf sideways off a narrow ladder halfway up (and falling in, you grab on and slide down slowly).
func ladder_at(pos: Vector3) -> bool:
	for i in ladders.size():
		var dd := pos - ladder_mid[i]
		if Vector2(dd.x, dd.z).length() < CaveMaker.SHAFT_HALF * 1.3 and dd.y > -0.5 and dd.y < ladder_tall[i] + 0.3:
			return true
	return false


const LADDER_OVER := 1.2  ## m the ladder stands over the top floor (F1121: was 2-4 m, into the ceiling)


## How far (m) to set a shaft's ladder off its wall so no rock pokes through it (F1121): the cave's 1 m blocks round a
## turned shaft's wall bulge in by up to half a block. 0 where the wall is clean.
static func _ladder_inset(maker: CaveMaker, bottom: Vector3, top: Vector3, z: Vector3) -> float:
	var side := Vector3.UP.cross(z)
	var best := 0.0
	var least := 1 << 30
	for inset: float in [0.0, 0.15, 0.3, 0.45, 0.6]:
		var base := bottom - z * (CaveMaker.SHAFT_HALF - 0.12 - inset)
		var hits := 0
		var y := 0.5
		while y < top.y - bottom.y + LADDER_OVER:
			for s: float in [-0.3, 0.0, 0.3]:
				for dz: float in [-0.08, 0.08]:
					if maker.sdf_at(base + Vector3.UP * y + side * s + z * dz) <= 0.0:
						hits += 1
			y += 0.5
		if hits == 0:
			return inset
		if hits < least:
			least = hits
			best = inset
	return best


## Where everything goes (no nodes; the tests read it). {runs: [{model: [Transform3D]}], loot: [[key, model, xform]],
## ladders: [[foot, tall, [Transform3D], shaft bottom middle]], collars: [Transform3D], rings: [Transform3D]}
static func plan(maker: CaveMaker) -> Dictionary:
	var key := "%d/%d/%d" % [maker.get_instance_id(), maker.seed, maker.made_layout]
	_memo_lock.lock()
	var had: Variant = _memo.get(key)
	_memo_lock.unlock()
	if had != null:
		return (had as Dictionary).duplicate(true)
	var made := _plan_fresh(maker)
	_memo_lock.lock()
	if _memo.size() > 4:
		_memo.clear()
	_memo[key] = made
	_memo_lock.unlock()
	return made.duplicate(true)


static func _plan_fresh(maker: CaveMaker) -> Dictionary:
	var runs: Array = []
	var loot: Array = []
	for run: Vector3i in maker.mine_runs:
		var out := {}
		var dist := EVERY * 0.5
		var junk_at := JUNK_EVERY * 0.5
		var n := 0
		var last_fallen := false
		var total := 0.0
		for k in range(run.x, run.y):
			var sg: Dictionary = maker.segments[k]
			total += Vector2(sg.b.x - sg.a.x, sg.b.z - sg.a.z).length()
		var loot_at := total * 0.5 if maker._hash01(Vector3i(run.z, 77, 9833)) < LOOT_SHARE else -1.0
		var walked := 0.0
		for k in range(run.x, run.y):
			var sg: Dictionary = maker.segments[k]
			var a: Vector3 = sg.a
			var b: Vector3 = sg.b
			var flat := Vector2(b.x - a.x, b.z - a.z)
			var length := flat.length()
			if length < 0.01:
				continue
			var along := Vector3(flat.x, 0.0, flat.y) / length
			var side := Vector3.UP.cross(along)
			while dist <= walked + length:
				var p := a.lerp(b, (dist - walked) / length)
				var fl := _floor(maker, p, k)
				var tall := _frame_fits(maker, fl, side, run) if fl != Vector3.INF else 0.0
				if tall > 0.0:
					var roll := maker._hash01(Vector3i(run.z, n, 9832))
					var model := FRAME
					if roll < 0.1 and not last_fallen:
						model = FALLEN
					elif roll < 0.3:
						model = CRACKED
					last_fallen = model == FALLEN
					var flip := maker._hash01(Vector3i(run.z, n, 9834)) < 0.5
					var z := -along if flip else along
					_add(out, model, Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP * tall, z), fl))
				n += 1
				dist += EVERY
			while junk_at <= walked + length:
				var p := a.lerp(b, (junk_at - walked) / length)
				var h := maker._hash01(Vector3i(run.z, int(junk_at), 9835))
				var w := -1.0 if maker._hash01(Vector3i(run.z, int(junk_at), 9836)) < 0.5 else 1.0
				if h < 0.5 or (loot_at >= 0.0 and absf(junk_at - loot_at) < JUNK_EVERY * 0.5):
					var q := p + side * w * 1.05
					var fl := _floor(maker, q, k)
					if fl != Vector3.INF and _spot_free(maker, fl, run) and maker.in_mineshaft(fl + Vector3.UP, 0.0):
						var yaw := maker._hash01(Vector3i(run.z, int(junk_at), 9837)) * TAU
						var xf := Transform3D(Basis(Vector3.UP, yaw), fl)
						if loot_at >= 0.0 and absf(junk_at - loot_at) < JUNK_EVERY * 0.5:
							var lm: String = LOOT[int(h * 100.0) % LOOT.size()]
							loot.append(["m:%d" % run.z, lm, Transform3D(Basis(Vector3.UP, atan2(along.x, along.z)), fl)])
							loot_at = -1.0
						else:
							_add(out, JUNK[int(h * 1000.0) % JUNK.size()], xf)
				junk_at += JUNK_EVERY
			walked += length
		runs.append(out)
	var lads: Array = []
	var collars: Array = []
	var rings: Array = []
	for sh in maker.shafts:
		var dir: Vector2 = sh.dir
		var z := Vector3(dir.x, 0.0, dir.y)
		var basis := Basis(Vector3.UP.cross(z), Vector3.UP, z)
		var bottom: Vector3 = sh.bottom
		var top: Vector3 = sh.top
		# (F1121, owner Dec 2: "some go through the stone, one floats". The ladder now stands on the real floor below (a
		# deep tunnel's floor can lie metres under the planned one), stops 1.2 m over the top floor (it stuck 2-4 m up,
		# into the top tunnel's ceiling), and steps off the wall where the blocky rock bulges into the shaft.)
		var inset := _ladder_inset(maker, bottom, top, z)
		var foot := bottom - z * (CaveMaker.SHAFT_HALF - 0.12 - inset)
		var fl := maker.find_floor(foot.x, foot.z, bottom.y + 1.5)
		if fl != Vector3.INF and fl.y < foot.y and fl.y > foot.y - 8.0:
			foot.y = fl.y
		var n := ceili((top.y + LADDER_OVER - foot.y) / 2.0)
		var low := Vector3(foot.x, top.y + LADDER_OVER - 2.0 * n, foot.z)  # (the lowest piece sinks into the floor)
		var pieces: Array = []
		for i in n:
			pieces.append(Transform3D(basis, low + Vector3.UP * 2.0 * i))
		lads.append([foot, top.y - foot.y + 2.0, pieces, bottom])  # (you can climb on to 2 m over the top floor)
		collars.append(Transform3D(basis, top))
		# (F1121, owner: "posts and beams round the tall ladders as they go up": a timber set every 3 m, from the floor
		# below to just under the top floor)
		var ry := foot.y
		while ry + RING_EVERY <= top.y + 0.1:
			rings.append(Transform3D(basis, Vector3(bottom.x, ry, bottom.z)))
			ry += RING_EVERY
	return {runs = runs, loot = loot, ladders = lads, collars = collars, rings = rings}


## The floor under p in mineshaft piece k (INF: a hole, or a drop: no frame there). The soft blend between tunnel
## pieces can dig the real floor a little below the planned one, so we look for it from inside the tunnel.
static func _floor(maker: CaveMaker, p: Vector3, k: int) -> Vector3:
	var want := maker.mine_floor(p, k)
	var start := want + 1.5
	if maker.sdf_at(Vector3(p.x, start, p.z)) <= 0.0:
		return Vector3.INF
	var fl := maker.find_floor(p.x, p.z, start)
	if fl.y < want - FLOOR_SLACK:
		return Vector3.INF
	return fl


## How tall the frame at fl is made (its posts reach the real ceiling), or 0 when it doesn't fit: both walls rock
## close beside the posts (not where another tunnel or a room opens), a ceiling not too high, nothing built.
static func _frame_fits(maker: CaveMaker, fl: Vector3, side: Vector3, run: Vector3i) -> float:
	if not _spot_free(maker, fl, run):
		return 0.0
	var up := fl + Vector3.UP * 1.5
	for w in [-1.0, 1.0]:
		var hit := false
		var x := CaveMaker.MINE_HALF - 0.5
		while x <= WALL_REACH:
			if maker.sdf_at(up + side * w * x) <= 0.0:
				hit = true
				break
			x += 0.4
		if not hit:
			return 0.0
	var y := 2.0
	while y <= CEIL_MAX:
		if maker.sdf_at(fl + Vector3.UP * y) <= 0.0:
			return clampf((y - 0.05) / FRAME_TALL, 0.85, 1.4)
		y += 0.25
	return 0.0


static func _spot_free(maker: CaveMaker, fl: Vector3, run: Vector3i) -> bool:
	if maker.is_reserved(fl, 2.0) or maker.on_bridge(fl, 2.0) or maker.in_dungeon_stone(fl):
		return false
	var rr: Vector2i = maker.mine_rooms[run.z]
	var mid := fl + Vector3.UP * 1.2
	for r in [rr.x, rr.y]:
		if r >= 0 and maker._room_dist_v2(mid, r) < 2.0:
			return false
	for sh in maker.shafts:
		for e: Vector3 in [sh.top, sh.bottom]:
			if Vector2(fl.x - e.x, fl.z - e.z).length() < CaveMaker.SHAFT_HALF + 2.0 and absf(fl.y - e.y) < 3.0:
				return false
	return true


static func _add(out: Dictionary, model: String, xf: Transform3D) -> void:
	if not out.has(model):
		out[model] = []
	(out[model] as Array).append(xf)


## Puts it all in the world (every computer; the loot through LootProps, which the host checks).
func build(maker: CaveMaker, auth: GameAuthority = null) -> void:
	if maker.mine_runs.is_empty():
		return
	var p := plan(maker)
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER
	body.collision_mask = 0
	body.add_to_group(RuinKit.GROUP)  # (the pickaxe doesn't dig through the timber)
	for out: Dictionary in p.runs:
		for model in out:
			_draw(String(model), out[model], body)
	var collars: Array = p.collars
	_draw(COLLAR, collars, body)
	_draw(RING, p.rings, null)  # (no collision: the corner posts never snag you on the ladder)
	for l in p.ladders:
		ladders.append(l[0])
		ladder_tall.append(float(l[1]))
		ladder_mid.append(Vector3((l[3] as Vector3).x, (l[0] as Vector3).y, (l[3] as Vector3).z))
		_draw(LADDER, l[2], null)
	add_child(body)  # F1146: after its boxes, so they reach the physics at once, not one by one
	if auth != null and auth.loot_props != null:
		for it in p.loot:
			auth.loot_props.place(String(it[0]), String(it[1]), it[2] as Transform3D)
	print("MINESHAFTS: %d runs, %d pieces, %d ladder shafts" % [p.runs.size(), placed, p.ladders.size()])


func _draw(model: String, xforms: Array, body: StaticBody3D) -> void:
	if xforms.is_empty():
		return
	var path := "res://assets/models/" + model
	if not ResourceLoader.exists(path):
		push_warning("MineshaftField: missing model %s" % path)
		return
	var inst := (load(path) as PackedScene).instantiate() as Node3D
	var whole := AABB()
	var first := true
	var cells := DungeonBuild.batch_cells(xforms)
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var rel := DungeonBuild._rel_xform(inst, m)
		for cell: Array in cells:
			# Keep one draw per cell and vary the wreckage without advancing world RNG.
			var variant := 0
			if model==FALLEN:
				var pos := (cell[0] as Transform3D).origin
				variant = hash(Vector3i(pos.round())) & 1
			var look := DungeonBuild.shell_look(model,m,variant)
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = look
			mm.instance_count = cell.size()
			for i in cell.size():
				mm.set_instance_transform(i, (cell[i] as Transform3D) * rel)
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.visibility_range_end = SEE
			mmi.visibility_range_end_margin = 8.0
			add_child(mmi)
		var box := rel * m.get_aabb()
		whole = box if first else whole.merge(box)
		first = false
	inst.free()
	placed += xforms.size()
	if body == null:
		return
	for t in xforms:
		var boxes: Array = BOXES.get(model, [[whole.get_center(), whole.size]])
		for bx in boxes:
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			var tb := (t as Transform3D).basis
			sh.size = (bx[1] as Vector3) * tb.get_scale()  # (a stretched frame: a taller box, never a stretched shape)
			cs.shape = sh
			cs.transform = Transform3D(tb.orthonormalized(), (t as Transform3D) * (bx[0] as Vector3))
			cs.set_meta("surface", "wood")
			body.add_child(cs)
