class_name KingsGuard
extends Node3D
## The King's Guard (F985, owner Nov 29; concept assets/concepts/kings_guard/kings_guard_v1.png). LOOKS ONLY for now:
## no fight brain, no dungeon placing yet. The Iron King's old guards: dwarves our own size (DwarfModel: the dwarf's
## own body, skeleton and moves), in the king's armour, rusted and broken through thousands of years, a dried-out
## dwarf inside (dark leathery skin seen through the holes). Each guard has his own damage and his own weapon:
##   1 shield + mace   2 sword   3 two-handed axe   4 spear
## Armour: tools/asset_forge/builds/kings_guard.py (assets/characters/dwarf/armor_kingsguard<N>_plate.glb).
## Weapons: tools/asset_forge/builds/kings_guard_weapons.py (assets/models/items/kingsguard_<weapon>.glb), swapped in
## over the dwarf's bronze stand-ins (same layout), which give the moves their hand poses, like the Iron King's.

const PLATE := "res://assets/characters/dwarf/armor_kingsguard%d_plate.glb"
const SLOTS := ["head", "chest", "legs", "feet"]
const GT := "res://assets/textures/kings_guard/"
## guard -> [held stand-in, shield stand-in, own held model, own shield model]
const ARMS := {
	1: ["mace_bronze", "shield_bronze", "kingsguard_mace", "kingsguard_shield"],
	2: ["sword_bronze", "", "kingsguard_sword", ""],
	3: ["axe_2h_bronze", "", "kingsguard_greataxe", ""],
	# (round 4, owner Nov 30: "hold it exactly like the player, in one hand": the player's spear, not round 3's
	# two-handed great-maul hold, which wiggled)
	4: ["spear_bronze", "", "kingsguard_spear", ""],
}

## (round 4, owner Nov 30: round 3's 0.5 rad / 7 cm left it "much too far off his arm": back in snug to the forearm)
const SHIELD_TILT := 0.16  ## rad, the shield's top tipped out from his forearm (round his hand, SHIELD_PIVOT up it)
const SHIELD_PIVOT := 0.34  ## m up the shield from its bottom rim: where his hand holds it
const SHIELD_OUT := 0.0  ## m, the shield pushed out off his forearm

## Each guard's own moves (round 3, owner Nov 29, on the 3D page). attacks: weapon -> [[light hits, in combo order],
## heavy] (DwarfRig.ATTACKS names, read before the player's); walks: false = he only runs; blocks: raises his shield;
## combo: his light hits always come as one 1-2-3 chain; pause: seconds he waits after combo hit 1, 2..; stance: his great-weapon stance (DwarfRig.great_stance);
## keep: extra room between his handle and his skin (his plate is thick: DwarfFist.keep_extra); room: m more of the
## handle kept off him (DwarfFist.keep_room_more).
const MOVES := {
	# shield + mace: only Attack 1 and Attack 3 of the mace's four, as one combo (round 4), and his shield up to block
	1: {attacks = {"mace": [["mace_1", "mace_3"], "smash"]}, walks = false, blocks = true, combo = true},
	# sword: the sword's three hits as one combo, never blocks
	# (round 6, owner Nov 30: round 5's pause after hit 1 and the ease back to his ready pose are gone: each hit
	# starts where the last one ended, the page's combo runs them back to back)
	2: {attacks = {"sword": [["ual_1", "ual_2", "ual_3"], "ual_heavy"]}, walks = false, blocks = false, combo = true},
	# two-handed axe: exactly the player's great axe (round 5, owner Nov 30: "we already have this animation on the
	# playable dwarf, just copy it"): his ready hold, the chop, and the spin for the heavy. Round 3's own stance, the
	# maul's side swing and 6 cm of extra handle room lifted his hands to his shoulders and 15-27 cm behind his chest
	# in the wind-up (measured against a bare dwarf with the player's moves); the player's keep their hands in front.
	# (round 7, owner Nov 30: "the axe handle goes through his helmet" in the wind-up and the spin charge: the axe
	# stands up behind his head, and only the handle's lower 75 cm was kept off his body. room: 50 cm more of it.)
	3: {attacks = {"axe_2h": [["great_chop"], "great_spin"]}, walks = true, blocks = false, room = 0.5},
	# spear: exactly the player's spear (round 4, owner Nov 30): one hand, two thrusts and the spin (DwarfRig.ATTACKS)
	4: {attacks = {"spear": [["stab", "stab", "ual_heavy"], "stab"]}, walks = true, blocks = false},
}

const COMBO_SKIP := 0.3  ## share of combo hit 2 skipped (its low wind-up through his body; the page's COMBO_SKIP_2)

var guard := 1  ## his weapon and moves (ARMS, MOVES): 1-4
## his armour file (PLATE): 1-4 = the guard's own, 5 = the Crucible Captain's (red cape, fan crest), 6 = the Watch
## Captain's (blue-black cape, horns) (F988 step 4, owner Dec 4). Monsters.LIST "look", else his guard.
var look := 1
var dm: DwarfModel
var cape: HairSwing  ## his cape's swing (round 8), for checks: cape.biggest_swing


## How long one of his moves lasts at its own speed (the page's timing): step = his combo hit, heavy = his heavy.
static func move_seconds(g: int, heavy: bool, step: int) -> float:
	var w := Combat.weapon_of(ARMS[g][0])
	var wd: Dictionary = Combat.WEAPONS.get(w, Combat.WEAPONS.fists)
	return DwarfRig.attack_seconds(w, heavy, step, wd.get("heavy_speed" if heavy else "light_speed", 0.6), MOVES[g].attacks)


## The enemy's body (MonsterModel.build, shape "kings_guard"): a holder facing -Z like every monster, the guard inside.
static func build_model(kind: String, size: float) -> Node3D:
	var holder := Node3D.new()
	holder.name = "Model"
	holder.set_meta("kings_guard_model", true)
	holder.set_meta("eye_mat", StandardMaterial3D.new())
	holder.scale = Vector3.ONE * size
	var d: Dictionary = Monsters.LIST.get(kind, {})
	var g := KingsGuard.new(d.get("guard", 1), d.get("look", 0))
	holder.add_child(g)
	return holder


func _init(which := 1, p_look := 0) -> void:
	guard = clampi(which, 1, 4)
	look = p_look if p_look in [5, 6] else guard
	name = "KingsGuard%d" % look
	dm = DwarfModel.new()
	dm.player_motion = false
	dm.name = "Guard"
	add_child(dm)
	dm.ready.connect(_dress, CONNECT_ONE_SHOT)


func _dress() -> void:
	var rig := dm.dwarf_rig
	if rig == null or not ResourceLoader.exists(PLATE % look):
		return
	var before := {}  # (the armour's meshes are moved onto the skeleton when he puts it on: the new ones are the armour)
	for mi: MeshInstance3D in dm.find_children("*", "MeshInstance3D", true, false):
		before[mi] = true
	# His own armour file (all four pieces in one), put on like a hand-built set; set_wear then does the rest the
	# usual way: hides the bare head under the helmet's head, the bare hands under the gauntlets, and stands him on
	# his boot soles. (No new item: the guards' armour is never the player's.)
	cape = _swing_cape(rig)  # (before the cape is put on: it binds to these bones)
	var ids := []
	for slot: String in SLOTS:
		var made: Node3D = rig._wear_built_armor(slot, PLATE % look)
		if made:
			var id := "armor_%s_kingsguard" % slot
			rig._worn[id] = made
			ids.append(id)
	rig.set_wear(ids)
	var dry := _skin_mat(GT + "dried_torso_col.jpg")
	var dry_tile := _tile_mat(GT + "dried_skin_tile_col.png", 3.0)
	var rag := _tile_mat(GT + "guard_apron_col.png", 2.0)
	for mi: MeshInstance3D in dm.find_children("*", "MeshInstance3D", true, false):
		if rig.grip.is_ancestor_of(mi) or rig.shield_grip.is_ancestor_of(mi) or not mi.visible:
			continue
		var nm := String(mi.name)
		if not before.has(mi):
			# (round 4, owner Nov 30: "his hands go behind him": the handle's keep-out guard counted his helmet, shoulder
			# plates and cape as body AND added MOVES.keep for the plate on top, so the lift over his shoulder was shoved
			# round behind his neck. It keeps clear of his own dried body and his helmet only (the bare head is hidden
			# under it); keep is the plate's thickness.)
			# (round 6, owner Nov 30: guard 3's axe "goes into his body" in his swings and the spin: measured, the handle
			# sat 7-14 cm inside his breastplate. His breastplate counts too; his shoulders and cape still don't.)
			# (round 7, owner Nov 30: "got WORSE, hands back inside his body": counting the breastplate pushed his hands
			# behind him again, as in round 4. Undone: only his dried body and his helmet count.)
			if not nm.begins_with("armor_head"):
				mi.set_meta("keep_skip", true)
		if before.has(mi):
			# the dwarf's own body: only seen through the holes. His beard, brows and beard rings are under the helmet's
			# thin grey beard; his feet are inside the iron sabatons.
			if nm.contains("beard") or nm.contains("ring") or nm.contains("brow") or nm.contains("foot") or nm.contains("hair"):
				mi.visible = false
			elif guard == 3 and (nm.contains("torso") or nm.contains("shirt") or nm.contains("hand")):
				# (round 2, owner Nov 29: his bare right arm "looks just white, like a white hand": dried thin and dark)
				_thin_arm(mi, rig.skeleton, ARM_BONES, ARM_THIN, ARM_DARK)
				mi.material_override = _skin_mat(GT + "dried_torso_col.jpg") if not nm.contains("shirt") else _tile_mat(GT + "dried_skin_tile_col.png", 3.0)
				mi.material_override.vertex_color_use_as_albedo = true
			elif nm.contains("eye"):
				mi.material_override = _flat(Color(0.02, 0.016, 0.012))  # (dried-out: dark hollows)
			elif nm.contains("torso") and guard == 2:
				# (round 4, owner Nov 30: with no beard, "the pale dried neck lump under his skull doesn't join his head
				# and is too big for the skeleton": the dwarf's thick neck filled his open collar. Dried thin and dark.)
				_thin_neck(mi, NECK_THIN, NECK_DARK)
				mi.material_override = _skin_mat(GT + "dried_torso_col.jpg")
				mi.material_override.vertex_color_use_as_albedo = true
			elif nm.contains("torso"):
				mi.material_override = dry
			elif nm.contains("shirt"):
				mi.material_override = dry_tile  # (his shirt rotted away long ago: skin where it was)
			elif nm.contains("pants") or nm.contains("shorts"):
				mi.material_override = rag
		elif nm.begins_with("armor_head_hair"):
			mi.material_override = _skin_mat(GT + "dried_head_col.jpg")  # (his face, seen where the helmet broke)
	_arm.call_deferred()


## Round 8 (owner, Nov 30: "the capes and beards should fly a little, swinging as they move"). His cape has its own
## chains of swing bones (kings_guard.py cape_swing: "cloth_cape_<c>_<k>", shoulder blades to hem). They join his
## skeleton like the body's hair bones, and swing like the player's back hair (HairSwing, kind "cape"): each joint
## rides the part of his back under it (spine and hips; never his legs or arms, round 5) and trails behind as he moves,
## lifting off but never sinking into him. His beard needs nothing new: it rides the dwarf's own braid bones, which
## already swing. Returns the swing (null if his armour has no cape bones).
func _swing_cape(rig: DwarfRig) -> HairSwing:
	var src: Node = (load(PLATE % look) as PackedScene).instantiate()
	var built := {}
	var chains := rig._add_swing_bones(src, rig._bind_poses, rig._model_to_skel, built)
	src.free()
	if chains.is_empty():
		return null
	var body: Node = (load(rig.body_path()) as PackedScene).instantiate()
	var under := rig._hair_on_shirt(body, built, rig._model_to_skel)  # (the body point under each joint: what carries it)
	body.free()
	var sk := rig.skeleton
	var hips := sk.find_bone("pelvis")
	var rests := {}
	for chain: String in under:
		for spot: Dictionary in under[chain]:
			var ws := {}
			for b: int in spot.weights:
				var bn := sk.get_bone_name(b)
				var to := hips if bn.begins_with("thigh") or bn.begins_with("calf") or bn.begins_with("foot") or bn.begins_with("ball") else b
				ws[to] = float(ws.get(to, 0.0)) + float(spot.weights[b])
			spot.weights = ws
			for b: int in ws:
				rests[b] = rig._bind_poses[b]
	var heights := {}
	for chain: String in built:
		heights[chain] = (built[chain] as Array).map(func(at: Vector3) -> float: return at.y)
	var head := sk.find_bone(rig._even.get("Head", "Head"))
	var swing := HairSwing.new()
	swing.name = "CapeSwing"
	sk.add_child(swing)
	swing.setup(chains, [], head, rig._bind_poses[head], heights, under, rests)
	return swing


func _arm() -> void:
	var a: Array = ARMS[guard]
	var m: Dictionary = MOVES[guard]
	dm.dwarf_rig.attacks = m.attacks
	dm.dwarf_rig.great_stance = m.get("stance", {})
	dm.dwarf_rig.fist.keep_extra = m.get("keep", 0.0)
	dm.dwarf_rig.fist.keep_room_more = m.get("room", 0.0)
	dm.set_held(a[0])
	dm.set_shield(a[1])
	# (next frame, once his held things are built; a signal, not an await: a guard freed at once just drops it)
	get_tree().process_frame.connect(_arm_models, CONNECT_ONE_SHOT)


func _arm_models() -> void:
	var a: Array = ARMS[guard]
	_swap_model(dm.dwarf_rig.grip, a[2])
	if a[3] != "":
		_swap_model(dm.dwarf_rig.shield_grip, a[3])


## Like the Iron King's: his own model goes exactly where the stand-in's model sits (same layout), the stand-in hidden.
func _swap_model(g: Node3D, id: String) -> void:
	for old: Node in g.find_children("*", "Node3D", true, false):
		if not old.scene_file_path.ends_with(".glb") or old.has_meta("guard_own") or not (old as Node3D).visible:
			continue
		var own := Look.forged("items", id)
		if own == null:
			return
		own.transform = (old as Node3D).transform
		if id == "kingsguard_shield":
			# (round 2, owner Nov 29: its top rim sat inside his shoulder plate, the Iron King's old problem: the
			# shield's top tips out away from his arm. Round 5, owner Nov 30: "too far from his hand": tipped round
			# its bottom rim by 0.4 and pushed 3 cm out, it stood 27 cm off his hand (the player's sits 6 cm off).
			# Now it tips a little round his hand, so it stays on his forearm and only the top leans out.)
			var up := Vector3(0, SHIELD_PIVOT, 0)
			own.transform *= Transform3D(Basis.IDENTITY, up + Vector3(0, 0, SHIELD_OUT)) \
				* Transform3D(Basis(Vector3.RIGHT, SHIELD_TILT), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -up)
		own.set_meta("guard_own", true)
		old.get_parent().add_child(own)
		for mi: MeshInstance3D in own.find_children("*", "MeshInstance3D", true, false):
			mi.layers = DwarfModel.VISUAL_LAYER
		(old as Node3D).visible = false  # (hidden, not freed: freeing it mid-frame left the renderer null materials)
		return


## (the last one only ends the line: round 6, owner Nov 30, "his hand floats above the handle": the points that follow
## hand_r were pulled in too, so his palm shrank 4 cm toward his wrist, off the fist the axe sits in. His hand keeps
## its size now; only his arm is dried thin.)
const ARM_BONES := ["upperarm_r", "lowerarm_r", "hand_r"]
const ARM_THIN := 0.62  ## the bare arm's skin pulled in to this much of its thickness (dried to the bone)
const ARM_DARK := 0.55  ## and painted this much darker
const NECK_THIN := 0.35  ## his neck pulled in to this much of the dwarf's
const NECK_DARK := 0.18  ## and darker, like his skull
## (round 6, owner Nov 30: squeezed thin but left as tall, it stood up under his skull as "a pale neck spike": it is
## pressed down too, to this much of its height, a short dark stub. Round 7, owner Nov 30: 0.3 pressed it so short he
## had "no neck", an empty pale gap under his skull: 0.6)
const NECK_SHORT := 0.6
## (round 5, owner Nov 30: "his neck still needs work". Round 4 thinned the points that follow his neck bones, but the
## pale lump under his jaw is the top of the dwarf's torso, which follows only his chest: nothing changed. Now the
## torso's top is found by height instead.)
const NECK_CUT := 0.08  ## the top this much of the torso's height is his neck stub
const NECK_BLEND := 0.03  ## and the squeeze fades in over this much below it (no step at the collar)
const NECK_WIDE := 0.2  ## points further out than this much of the torso's width are his shoulders: left alone


## Guard 3's bare right arm (his shoulder plate and glove are gone), and guard 2's neck: pull its skin in toward the
## line of `bone_names` (to `thin` of its thickness; the last bone only ends the line) and darken it (`dark`), dried out, thinner than a living dwarf's.
## Works on the mesh's own copy, weighted by how much each point follows those bones (so it blends smoothly into the
## body).
static func _thin_arm(mi: MeshInstance3D, sk: Skeleton3D, bone_names: Array, thin: float, dark: float) -> void:
	var src := mi.mesh as ArrayMesh
	if src == null or mi.skin == null or sk == null:
		return
	var skin := mi.skin
	var bind_arm := {}  # skin bind index -> true for the arm bones
	var line: Array[Vector3] = []  # the arm's bone line, shoulder to hand, in the mesh's own space
	for bn: String in bone_names:
		for b in skin.get_bind_count():
			var nm := skin.get_bind_name(b)
			if nm == &"" and skin.get_bind_bone(b) >= 0:
				nm = sk.get_bone_name(skin.get_bind_bone(b))
			if nm == bn:
				if bn != bone_names[-1]:
					bind_arm[b] = true
				line.append(skin.get_bind_pose(b).affine_inverse().origin)
				break
	if line.size() < 2:
		return
	var out := ArrayMesh.new()
	out.blend_shape_mode = src.blend_shape_mode
	for i in src.get_blend_shape_count():
		out.add_blend_shape(src.get_blend_shape_name(i))
	for s in src.get_surface_count():
		var arr := src.surface_get_arrays(s)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var cols := PackedColorArray()
		cols.resize(vs.size())
		cols.fill(Color.WHITE)
		if vs.size() > 0 and bones.size() >= vs.size():
			var per := bones.size() / vs.size()
			for v in vs.size():
				var w := 0.0
				for k in per:
					if bind_arm.has(bones[v * per + k]):
						w += wts[v * per + k]
				if w <= 0.01:
					continue
				var p := vs[v]
				var best := p
				var bd := INF
				for j in line.size() - 1:
					var q := Geometry3D.get_closest_point_to_segment(p, line[j], line[j + 1])
					if p.distance_squared_to(q) < bd:
						bd = p.distance_squared_to(q)
						best = q
				vs[v] = p.lerp(best, (1.0 - thin) * w)
				cols[v] = Color.WHITE.lerp(Color(dark, dark * 0.95, dark * 0.9), w)
		arr[Mesh.ARRAY_VERTEX] = vs
		arr[Mesh.ARRAY_COLOR] = cols
		var flags := src.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), arr, src.surface_get_blend_shape_arrays(s), {}, flags)
		out.surface_set_material(s, src.surface_get_material(s))
	mi.mesh = out


## Guard 2's neck: the top NECK_CUT of the torso (the dwarf's thick neck stub) squeezed toward its middle line to
## `thin` of its width and darkened to `dark`, fading in over NECK_BLEND so it joins his chest smoothly.
static func _thin_neck(mi: MeshInstance3D, thin: float, dark: float) -> void:
	var src := mi.mesh as ArrayMesh
	if src == null:
		return
	var box := src.get_aabb()
	var y1 := box.end.y - NECK_CUT * box.size.y  # (the squeeze is full from here up)
	var y0 := y1 - NECK_BLEND * box.size.y
	var out := ArrayMesh.new()
	out.blend_shape_mode = src.blend_shape_mode
	for i in src.get_blend_shape_count():
		out.add_blend_shape(src.get_blend_shape_name(i))
	for s in src.get_surface_count():
		var arr := src.surface_get_arrays(s)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var cols := PackedColorArray()
		cols.resize(vs.size())
		cols.fill(Color.WHITE)
		var reach := NECK_WIDE * box.size.x
		var mid := Vector2.ZERO  # (the stub's middle line, x and z)
		var n := 0
		for p in vs:
			if p.y > y1:
				mid += Vector2(p.x, p.z)
				n += 1
		if n > 0:
			mid /= n
			for v in vs.size():
				var p := vs[v]
				if p.y <= y0:
					continue
				var w := smoothstep(y0, y1, p.y) * (1.0 - smoothstep(0.65, 1.0, absf(p.x - mid.x) / reach))
				var k := 1.0 - (1.0 - thin) * w
				var h := lerpf(1.0, NECK_SHORT, w)
				vs[v] = Vector3(mid.x + (p.x - mid.x) * k, y0 + (p.y - y0) * h, mid.y + (p.z - mid.y) * k)
				cols[v] = Color.WHITE.lerp(Color(dark, dark * 0.95, dark * 0.9), w)
		arr[Mesh.ARRAY_VERTEX] = vs
		arr[Mesh.ARRAY_COLOR] = cols
		var flags := src.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), arr, src.surface_get_blend_shape_arrays(s), {}, flags)
		out.surface_set_material(s, src.surface_get_material(s))
	mi.mesh = out


## Dried skin painted on with the body's own picture map (the textures are the dwarf's own skin pictures, dried out).
static func _skin_mat(path: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.roughness = 0.95
	return m


## A repeating picture wrapped on from three sides (for parts whose own picture map doesn't fit it).
static func _tile_mat(path: String, per_m: float) -> StandardMaterial3D:
	var m := _skin_mat(path)
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * per_m
	return m


static func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	return m
