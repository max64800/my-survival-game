class_name IronKingShow
extends Node
## The Iron King's moves test (F981, owner Nov 28: "moves test first"). Dev only, launched with `ironking`.
## A flat floor high above the cave, you, and the Iron King (src/combat/iron_king.gd) 7 m in front of you. He turns
## to face you, walks up if you are far, and does his attacks in turn, each one's name on a sign over his head:
## His fight brain (IronKingBrain) runs here as if this computer were the host, through all 3 phases (his health is
## made to drop after each attack), then he rises again. Every blow is telegraphed (owner Nov 29): wind-up, hold, a
## green shape on the floor filling up, then the blow; a message says if it would have hit you. No harm yet.
## `ironshots=<folder>`: robots save 3 pictures per attack for one round, then quit.
## `ironhits`: robots: you stand still in front of him for one round (his real weapon hits or misses you), then quit.
## `ironmovie`: a side camera, you hidden, one round of attacks, then quit (with --write-movie: the owner's slow-mo
## page; prints IRON_MOVIE <attack> <frame> so the page can jump to each attack).

const ORIGIN := Vector3(0.0, 400.0, 0.0)
const PHASE_NAMES := ["The King's Guard", "The Greataxe", "Sword and Ghost Rage"]
## How much of his health each attack takes off in the show (so every phase comes round: about 6 attacks in phase 1,
## 6 in phase 2, then phase 3 with a Fade and Rush every few blows).
const DROP := {IronKingBrain.Phase.GUARD: 0.07, IronKingBrain.Phase.AXE: 0.06, IronKingBrain.Phase.RAGE: 0.03}

var _main: Node
var _king: IronKing
var _brain := IronKingBrain.new()
var _sign: Label3D
var _count := 0
var _rounds := 0
var _shots := ""
var _movie := false
var _cam: Camera3D  ## the movie camera; with `ironshots` too it follows him close from his right (the pictures)
var _hits := false
var _anim := ""  ## `ironanim=<folder>`: record every attack into a 3D file with animations (IronKingAnimExport), then quit
var _back := false  ## `ironback`: with `ironshots`, the pictures are taken from behind him (to check the cloak)
var _export := ""  ## `ironexport=<folder>`: save him as a 3D file (iron_king.gltf) for the owner's 3D page, then quit


func _ready() -> void:
	_main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("ironshots="):
			_shots = a.trim_prefix("ironshots=")
		if a.begins_with("ironexport="):
			_export = a.trim_prefix("ironexport=")
		if a == "ironmovie":
			_movie = true
		if a == "ironhits":
			_hits = true
		if a == "ironback":
			_back = true
		if a.begins_with("ironanim="):
			_anim = a.trim_prefix("ironanim=")
		if a.begins_with("ironhealth="):  # (robots: start lower down, e.g. ironhealth=0.4 = the sword phase)
			_brain.health = float(a.trim_prefix("ironhealth="))
	_run.call_deferred()


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 180.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	_build_floor()
	var dwarf: Dwarf = _main.dwarf
	dwarf.global_position = ORIGIN + Vector3(0.0, 0.4, 8.0)
	dwarf.velocity = Vector3.ZERO
	dwarf._yaw = 0.0
	dwarf._pitch = 0.0
	dwarf.model.rotation.y = 0.0
	if _shots != "" or _movie:  # (robots: the pictures are of him, not of you)
		dwarf.model.visible = false
	if _movie:  # (from the side, a little in front, so you see the swings from the wind-up to the blow)
		var cam := Camera3D.new()
		add_child(cam)
		cam.fov = 55.0
		cam.global_position = ORIGIN + Vector3(7.5, 2.4, 6.5)
		cam.look_at(ORIGIN + Vector3(0.0, 1.4, 3.2))
		cam.make_current()
		_cam = cam
		_main.hud.visible = false
	var ps = _main.authority.get_player(_main.authority.local_peer_id())
	if ps:
		ps.bed_pos = dwarf.global_position
	var amb: Ambience = _main.get_node_or_null("Ambience")
	if amb:
		amb.set_dev_bright(true)
	_king = IronKing.new()
	add_child(_king)
	_king.global_position = ORIGIN + Vector3(0.0, 0.0, 1.0)
	_king.twists = not "ironplain" in OS.get_cmdline_user_args()
	_king.struck.connect(_on_struck)
	_king.hit.connect(_on_hit)
	_sign = Label3D.new()
	_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sign.font_size = 96
	_sign.outline_size = 18
	_sign.modulate = Color(0.75, 1.0, 0.8)
	_sign.no_depth_test = true
	add_child(_sign)
	_main.hud.show_toast("The Iron King's fight (no harm yet). Watch his wind-up, then get out of the way before the blow lands!", 9.0)
	print("IRON_KING_SHOW ready")
	if _export != "":
		_save_3d.call_deferred()
	if _anim != "":
		set_process(false)
		await get_tree().create_timer(1.5).timeout
		var rec := IronKingAnimExport.new()
		rec.king = _king
		rec.out_dir = _anim
		add_child(rec)
		rec.run()


## The 3D page: only what you can see (hidden stand-ins and the dwarf's own beard are left out), standing still.
func _save_3d() -> void:
	set_process(false)
	await get_tree().create_timer(1.5).timeout
	# frozen in his standing pose: every visible mesh baked (skin applied) and moved under one plain root
	var root := Node3D.new()
	root.name = "IronKing"
	add_child(root)
	var inv := _king.global_transform.affine_inverse()
	for n in _king.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var out := MeshInstance3D.new()
		out.name = mi.name
		out.mesh = mi.bake_mesh_from_current_skeleton_pose() if mi.skin != null else mi.mesh
		for i in mi.get_surface_override_material_count():
			# (his ghost body is painted by material_override, which the 3D file doesn't keep: it came out plain grey)
			var m: Material = mi.material_override if mi.material_override else mi.get_active_material(i)
			if m and m.has_meta("page_look"):  # (a shader the 3D file can't keep: its plain stand-in)
				m = m.get_meta("page_look")
			if m:
				out.set_surface_override_material(i, m)
		root.add_child(out)
		out.transform = inv * mi.global_transform
	# a plain dwarf (you) standing 2.3 m to his right, to see his size (owner Nov 28: "put a dwarf so I can compare")
	var me: Node3D = _main.dwarf.model
	var beside := Transform3D(_king.global_basis.orthonormalized().scaled_local(me.global_basis.get_scale()), _king.global_position + _king.global_basis.x.normalized() * -2.3)
	for n in me.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var out := MeshInstance3D.new()
		out.name = "dwarf_" + mi.name
		out.mesh = mi.bake_mesh_from_current_skeleton_pose() if mi.skin != null else mi.mesh
		for i in mi.get_surface_override_material_count():
			var m: Material = mi.material_override if mi.material_override else mi.get_active_material(i)
			if m:
				out.set_surface_override_material(i, m)
		root.add_child(out)
		out.transform = inv * beside * me.global_transform.affine_inverse() * mi.global_transform
	DirAccess.make_dir_recursive_absolute(_export)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_scene(root, st)
	if err == OK:
		err = doc.write_to_filesystem(st, _export.path_join("iron_king.gltf"))
	print("IRON_EXPORT ", err)
	get_tree().quit()


func _process(delta: float) -> void:
	if _king == null or _king.dm.dwarf_rig == null or not is_processing():
		return
	var me: Vector3 = _main.dwarf.global_position
	var to := (me - _king.global_position) * Vector3(1, 0, 1)
	_sign.global_position = _king.global_position + Vector3(0.0, 3.4, 0.0)
	# (the moves test plays the host: in the real fight the host's brain sends these orders to everyone)
	if _cam and _shots != "":
		var k := _king.global_transform.basis.orthonormalized()
		var side := (k.z * 7.5 + k.x * 2.0) if _back else (k.x * 7.5 - k.z * 2.5)  # (he is twice a dwarf's size)
		_cam.global_position = _king.global_position + side + Vector3.UP * 2.4
		_cam.look_at(_king.global_position + Vector3.UP * 1.5)
	_hands_probe()
	var o := _brain.think(delta, _king.global_position, me)
	if not o.is_empty():
		if _hands_what != "":
			print("IRON_HANDS %s fists in his body: worst %.1f cm (%s)" % [_hands_what, _hands_worst * 100.0, _hands_at])
			print("IRON_CHEST %s fist inside his chest: worst %.1f cm dwarf size (%s)" % [_hands_what, _fist_worst * 100.0, _fist_at])
			_fist_worst = 0.0
		_hands_what = String(o.what) if _king.weapons == "axe" or String(IronKingBrain.MOVES.get(o.what, {}).get("arms", "")) == "axe" else ""
		_hands_worst = 0.0
		_hands_at = ""
		_king.play(o)
		_count += 1
		var nm := "Phase %d: %s" % [int(o.phase) + 1, PHASE_NAMES[int(o.phase)]] if o.what == "phase" else String(IronKingBrain.MOVES[o.what].name)
		_sign.text = "%s\n%d%%" % [nm, roundi(_brain.health * 100.0)]
		if o.what != "phase":
			_brain.health -= DROP[_brain.phase]  # (pretend you hit him back: the phases come round)
			if _shots != "":
				_snap(o)
		elif _shots != "":
			_snap_fade("%02d_phase" % _count, IronKingBrain.CHANGE_TIME * 0.75)
		if _movie:
			print("IRON_MOVIE %s %d" % [o.what, Engine.get_frames_drawn()])
		return
	if _king.busy > 0.0:  # (turns only between blows: a blow you can see coming must not follow you round)
		_king.walk(0.0)
		return
	if _brain.health <= 0.05:  # the end of a round: he rises again and starts over at phase 1
		_brain.reset()
		_king.revive()
		_rounds += 1
		_main.hud.show_toast("The Iron King rises again: phase 1.", 4.0)
		if _shots != "" or _movie or _hits:
			print("IRON_MOVIE end %d" % Engine.get_frames_drawn())
			get_tree().quit()
		return
	_face(to if _brain.step >= 0 else -to, delta)
	var speed := _brain.walk_speed() * float(_brain.step)
	_king.walk(absf(speed))
	if to.length() > 0.1:
		_king.global_position += to.normalized() * speed * delta


var _hands_what := ""
var _hands_worst := 0.0
var _hands_at := ""
var _hands_t := 0.0
var _fist_worst := 0.0
var _fist_at := ""


## F1301 (robots): how deep either fist sits inside his body or head bubble (HitShapes "body"/"head"), worst per move.
func _hands_probe() -> void:
	if _hands_what == "" or _king.dm.hit_shapes == null:
		return
	var sk: Skeleton3D = _king.dm.dwarf_rig.skeleton if "skeleton" in _king.dm.dwarf_rig else null
	if sk == null:
		return
	_hands_t += get_process_delta_time()
	if _king.stage in [IronKing.Stage.WINDUP, IronKing.Stage.HOLD, IronKing.Stage.STRIKE] and _hands_t > 0.1:
		_hands_t = 0.0
		var line := "IRON_FISTS %s st%d %.2f" % [_hands_what, _king.stage, _king._left]
		for f: Vector3 in _king.arms.fists:
			line += "  side %.2f up %.2f fwd %.2f" % [f.x, f.y, f.z]
		line += "  push %.2f" % _king.arms.haft_push
		for f: Vector3 in _king.arms.fists:  # (in his chest: behind its front and inside its sides, at its height)
			if f.y < IronKingArms.CHEST_UP and f.y > -IronKingArms.CHEST_DOWN:
				var dep := minf(IronKingArms.HAFT_FRONT - f.z, IronKingArms.CHEST_HALF - absf(f.x))
				if dep > _fist_worst:
					_fist_worst = dep
					_fist_at = "%s st%d" % [_hands_what, _king.stage]
		print(line)
	for n: String in ["body", "head"]:
		var p := _king.dm.hit_shapes.get_part(n)
		if p == null or not p.read:
			continue
		for s: String in ["hand_l", "hand_r"]:
			var b := sk.find_bone(s)
			if b < 0:
				continue
			var h := sk.global_transform * sk.get_bone_global_pose(b).origin
			var q := Geometry3D.get_closest_point_to_segment(h, p.pa, p.pb)
			var dep := float(p.r) + 0.06 * IronKing.SIZE - h.distance_to(q)  # (a fist is about 6 cm round)
			if dep > _hands_worst:
				_hands_worst = dep
				_hands_at = "%s in %s, stage %d, %.2f s left" % [s, n, _king.stage, _king._left]


## His real weapon decides (owner Nov 29): `hit` when it touched you during the swing; a blow that lands without it
## missed. Every computer judges its own player from the same order (here: you).
var _hit_uid := -1


func _on_hit(o: Dictionary, who: HitShapes) -> void:
	var dwarf: Dwarf = _main.dwarf
	if who != (dwarf.model.hit_shapes if dwarf.model else null):
		return
	_hit_uid = int(o.uid)
	var m: Dictionary = IronKingBrain.MOVES[o.what]
	var text := ""
	if dwarf.has_method("is_invulnerable") and dwarf.is_invulnerable():
		text = "You rolled through it!"
	else:
		text = "HIT! %d %s%s" % [int(m.damage), m.type, " (can't be blocked)" if IronKingBrain.unblockable(o.what) else ""]
	_main.hud.show_toast("%s  (%s)" % [text, m.name], 2.5)
	print("IRON_STRUCK %s %s (%.2f s into the blow)" % [o.what, text, float(o.strike) - _king._left])


func _on_struck(o: Dictionary) -> void:
	await get_tree().create_timer(IronKing.JUDGE_PAST + 0.02).timeout
	if _hit_uid != int(o.uid):
		var m: Dictionary = IronKingBrain.MOVES[o.what]
		_main.hud.show_toast("Missed you!  (%s)" % m.name, 2.0)
		print("IRON_STRUCK %s Missed you!" % o.what)


func _face(dir: Vector3, delta: float) -> void:
	if dir.length() > 0.1:
		_king.rotation.y = lerp_angle(_king.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, delta * 4.0))


## Robots: three pictures per attack (the wind-up, the held top of it, the blow).
func _snap(o: Dictionary) -> void:
	var n := _count
	var f := float(o.get("fade", 0.0))
	if f > 0.0:
		_snap_fade("%02d_%s" % [n, o.what], f)
	await get_tree().create_timer(f + float(o.windup) * 0.7).timeout
	_save("%02d_%s_a_windup.png" % [n, o.what])
	await get_tree().create_timer(float(o.windup) * 0.3 + float(o.hold) * 0.8).timeout
	_save("%02d_%s_b_hold.png" % [n, o.what])
	await get_tree().create_timer(float(o.hold) * 0.2 + float(o.strike)).timeout
	_save("%02d_%s_c_blow.png" % [n, o.what])
	if o.what == "spin":  # (owner Nov 30: "at the very end of the spin his axe faces the wrong way")
		for i in 4:
			await get_tree().create_timer(0.12).timeout
			_save("%02d_%s_d_after%d.png" % [n, o.what, i])


func _save(file: String) -> void:
	DirAccess.make_dir_recursive_absolute(_shots)
	get_viewport().get_texture().get_image().save_png(_shots.path_join(file))


func _build_floor() -> void:
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(40.0, 2.0, 40.0)
	shape.shape = box
	shape.position = Vector3(0.0, -1.0, 0.0)
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = box.size
	mesh.mesh = bm
	mesh.position = shape.position
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.36, 0.35, 0.34)
	mat.roughness = 1.0
	mesh.material_override = mat
	body.add_child(mesh)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, 30.0, 0.0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	body.add_child(sun)
	add_child(body)
	body.global_position = ORIGIN


## Robots: the ghost dissolve (IronKingFade): going, gone (the dots flying), gathering again.
func _snap_fade(file: String, secs: float) -> void:
	var at := 0.0
	for share: float in [0.22, 0.5, 0.82]:
		await get_tree().create_timer(secs * share - at).timeout
		at = secs * share
		_save("%s_fade%d.png" % [file, roundi(share * 100.0)])
