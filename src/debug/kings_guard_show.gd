class_name KingsGuardShow
extends Node
## The King's Guard looks show (F985, owner Nov 29). Dev only, launched with `kingsguard`.
## A flat floor high above the cave, you, and the four guards (src/combat/kings_guard.gd) standing in a row 4 m in
## front of you, each one's weapon name on a sign over his head, so you can walk round them and see they are your size.
## `guardshots=<folder>`: robots save pictures (front, from the side, close-ups), then quit.
## `guardexport=<folder>`: save each guard with his moves as a 3D file (guard<N>.gltf) for the owner's 3D page, then quit.

const ORIGIN := Vector3(0.0, 400.0, 0.0)
const GAP := 1.3  ## m between the guards
const NAMES := {1: "Shield + Mace", 2: "Sword", 3: "Two-handed Axe", 4: "Spear"}

var _main: Node
var _guards: Array[KingsGuard] = []
var _shots := ""
var _export := ""
var _poses := ""  ## guardposes=<dir>: robots' pictures of each guard in the middle of every move (round 3)
var _probe := false  ## guardprobe=1 (with guardexport): measure each hold (KingsGuardProbe), print it, save nothing
var _probe_now := {}  # guard -> the move to measure him in at his next skeleton update
var _probed := {}  # "guard move" -> [probe, ...]
const ShieldProbe := preload("res://src/debug/kings_guard_shield_probe.gd")
var _shield := false  ## guardshield=1: print guard 1's armour inside his shield (KingsGuardShieldProbe), then quit


func _ready() -> void:
	_main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("guardshots="):
			_shots = a.trim_prefix("guardshots=")
		if a.begins_with("guardexport="):
			_export = a.trim_prefix("guardexport=")
		if a == "guardprobe=1":
			_probe = true
		if a.begins_with("guardposes="):
			_poses = a.trim_prefix("guardposes=")
		if a == "guardshield=1":
			_shield = true
	_run.call_deferred()


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 180.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	_build_floor()
	var dwarf: Dwarf = _main.dwarf
	dwarf.global_position = ORIGIN + Vector3(-3.0 * GAP, 0.4, 4.0)
	dwarf.velocity = Vector3.ZERO
	dwarf._yaw = 0.0
	dwarf._pitch = 0.0
	dwarf.model.rotation.y = 0.0
	var ps = _main.authority.get_player(_main.authority.local_peer_id())
	if ps:
		ps.bed_pos = dwarf.global_position
	var amb: Ambience = _main.get_node_or_null("Ambience")
	if amb:
		amb.set_dev_bright(true)
	for i in 4:
		var g := KingsGuard.new(i + 1)
		add_child(g)
		g.global_position = ORIGIN + Vector3((i - 1.5) * GAP, 0.0, 0.0)
		g.rotation.y = PI  # (the dwarf model looks down its -Z: turned round to face you)
		_guards.append(g)
		var sign := Label3D.new()
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sign.font_size = 28
		sign.outline_size = 8
		sign.modulate = Color(0.95, 0.75, 0.55)
		sign.text = "%d
%s" % [i + 1, NAMES[i + 1]]
		add_child(sign)
		sign.global_position = g.global_position + Vector3(0.0, 1.75, 0.0)
	_main.hud.show_toast("The King's Guard: looks only (they don't move or fight yet). Walk round them.", 8.0)
	print("KINGS_GUARD_SHOW ready")
	if _shots != "":
		_take_shots.call_deferred()
	elif _export != "":
		_save_moves.call_deferred()
	elif _poses != "":
		_pose_shots.call_deferred()
	elif _shield:
		_shield_probe.call_deferred()


## guardshield=1 (round 7): guard 1's armour inside or in front of his shield, standing and blocking.
func _shield_probe() -> void:
	await get_tree().create_timer(3.0).timeout
	ShieldProbe.probe(_guards[0], "idle")
	_guards[0].dm.set_pose(true, false, true)
	await get_tree().create_timer(1.5).timeout
	ShieldProbe.probe(_guards[0], "block")
	get_tree().quit()


func _cam(from: Vector3, at: Vector3, fov := 40.0) -> void:
	var cam := get_node_or_null("ShowCam") as Camera3D
	if cam == null:
		cam = Camera3D.new()
		cam.name = "ShowCam"
		add_child(cam)
	cam.fov = fov
	cam.global_position = ORIGIN + from
	cam.look_at(ORIGIN + at)
	cam.make_current()


## Robots: the row from the front (with you beside them), from the side, from behind, and each one's head close up.
func _take_shots() -> void:
	_main.hud.visible = false
	await get_tree().create_timer(2.0).timeout
	var dwarf: Dwarf = _main.dwarf
	dwarf.global_position = ORIGIN + Vector3(-2.5 * GAP - 0.2, 0.4, 0.0)
	dwarf.model.rotation.y = PI  # (facing the camera too)
	await get_tree().create_timer(1.0).timeout
	var views := [["row_front", Vector3(-0.6, 1.1, 5.2), Vector3(-0.6, 0.65, 0.0), 45.0],
		["row_side", Vector3(4.5, 1.2, 3.4), Vector3(0.0, 0.65, 0.0), 45.0],
		["row_back", Vector3(0.0, 1.2, -4.6), Vector3(0.0, 0.65, 0.0), 45.0]]
	for i in 4:
		var x := (i - 1.5) * GAP
		views.append(["head%d" % (i + 1), Vector3(x + 0.25, 1.15, 1.25), Vector3(x, 0.95, 0.0), 35.0])
		views.append(["body%d" % (i + 1), Vector3(x + 0.5, 0.9, 2.2), Vector3(x, 0.62, 0.0), 40.0])
	for v in views:
		_cam(v[1], v[2], v[3])
		await get_tree().create_timer(0.4).timeout
		DirAccess.make_dir_recursive_absolute(_shots)
		get_viewport().get_texture().get_image().save_png(_shots.path_join(String(v[0]) + ".png"))
	print("KINGS_GUARD_SHOTS done")
	get_tree().quit()


## The 3D page, round 2 (owner Nov 29: "one by one as a drop-down… see their animations"): each guard saved on his
## own (guard<N>.gltf) with his skeleton and his moves. The moves are recorded here in the game, bone by bone, while
## he does them (his moves are mixed live by the dwarf's AnimationTree and code, so there is no ready clip to save).
const FPS := 30.0
var _rec := {}  # guard -> {move name -> [[bone poses per frame]]}


func _save_moves() -> void:
	await get_tree().create_timer(2.0).timeout
	# Each guard only his own moves (round 3, KingsGuard.MOVES): a guard a move isn't his stands still and is skipped.
	await _record("Idle", 3.0, func(dm: DwarfModel, _g: int) -> void: dm.set_motion(0.0, true, false), true)
	var walk := func(dm: DwarfModel, g: int) -> bool:
		dm.set_motion(Dwarf.WALK_SPEED if _moves(g).walks else 0.0, true, false)
		return _moves(g).walks
	await _record("Walk", 2.0, walk, true)
	await _record("Run", 1.6, func(dm: DwarfModel, _g: int) -> void: dm.set_motion(Dwarf.RUN_SPEED, true, false), true)
	for step in 3:
		await _record("Attack %d" % (step + 1), 0.0, func(dm: DwarfModel, g: int) -> void:
			if step < _lights(g) and not _moves(g).get("combo", false):
				dm.attack(_secs(g, false, step), false, step))
	# the sword guard's hits as one combo: each hit starts the moment the one before it ends, from its very last pose
	# (round 6, owner Nov 30: no pause and no easing back to his ready pose between hits: hit 1 ends where hit 2
	# starts). _wait: how long his hit still runs (keeps the recording going; a hit's own end timer can come late).
	var done := {}
	var age := {}
	_wait.clear()
	var combo := func(dm: DwarfModel, g: int) -> void:
		if not _moves(g).get("combo", false):
			return
		var dt := get_process_delta_time()
		_wait[g] = maxf(float(_wait.get(g, 0.0)) - dt, 0.0)
		age[g] = float(age.get(g, 0.0)) + dt
		var n: int = done.get(g, 0)
		if n >= _lights(g):
			return
		var rig := dm.dwarf_rig
		if n > 0 and _wait[g] > 0.0 and not (age[g] > 0.15 and rig.one_move != "" and rig.one_t >= COMBO_NEXT_AT):
			return
		var secs := _secs(g, false, n)
		if n == 1:  # (round 7, owner Nov 30: "his sword is in his body before hit 2": hit 2's own low wind-up, after hit 1
			rig.one_skip = COMBO_SKIP_2  # ended with the sword raised. Hit 2 starts from its raised part instead.)
		dm.attack(secs, false, n)
		_wait[g] = secs
		age[g] = 0.0
		done[g] = n + 1
	await _record("Combo 1-2-3", 0.0, combo, true)
	await _record("Heavy attack", 0.0, func(dm: DwarfModel, g: int) -> void:
		var w := _weapon(g)
		if Combat.has_heavy(w, 2):
			dm.attack(_secs(g, true, 0), true, 0))
	await _record("Block", 2.0, func(dm: DwarfModel, g: int) -> bool:
		dm.set_pose(_moves(g).blocks, false, g == 1)
		return _moves(g).blocks)
	if _probe:
		_print_probes()
		get_tree().quit()
		return
	DirAccess.make_dir_recursive_absolute(_export)
	for g in _guards:
		var err := _save_guard(g)
		print("GUARD_EXPORT ", g.guard, " ", err)
	get_tree().quit()


## Each guard's hold per move: the middle and the worst of each measure over his frames (KingsGuardProbe).
func _print_probes() -> void:
	for key: String in _probed:
		var rs: Array = _probed[key]
		var line := "PROBE %s n=%d" % [key, rs.size()]
		for m: String in ["fist_r", "fist_l", "tilt", "hand_r", "hand_near", "inside_skin", "inside_plate", "keep_push", "helm_in", "ball_gap"]:
			var vals: Array[float] = []
			for r: Dictionary in rs:
				var v: Variant = r.get(m, 0.0)
				vals.append((v as Vector2).x if v is Vector2 else float(v))
			vals.sort()
			line += "  %s %.3f/%.3f" % [m, vals[vals.size() / 2], vals[-1]]
		for m: String in ["skin", "plate"]:  # (where the deepest frame's deepest point is: mesh @ height on the weapon)
			var best: Dictionary = rs[0]
			for r: Dictionary in rs:
				if float(r["inside_" + m]) > float(best["inside_" + m]):
					best = r
			line += "  %s_at %s" % [m, best[m + "_where"]]
		print(line)


func _moves(g: int) -> Dictionary:
	return KingsGuard.MOVES[g]


func _lights(g: int) -> int:
	return ((_moves(g).attacks[_weapon(g)] as Array)[0] as Array).size()


## Robots (round 3): each guard alone, from his front-right, standing and at 5 moments of each attack.
func _pose_shots() -> void:
	_main.hud.visible = false
	await get_tree().create_timer(2.0).timeout
	_main.dwarf.global_position = ORIGIN + Vector3(0.0, 0.4, 8.0)
	DirAccess.make_dir_recursive_absolute(_poses)
	var only := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("guards="):
			for c in a.trim_prefix("guards=").split(","):
				only.append(int(c))
	for g in _guards:
		if not only.is_empty() and not g.guard in only:
			continue
		for o in _guards:
			o.visible = o == g
		for c in get_children():
			if c is Label3D:
				c.visible = false
		var x := (g.guard - 1.5 - 1.0) * GAP
		for view in [["f", Vector3(x + 1.3, 1.2, 2.6)], ["s", Vector3(x + 2.9, 1.0, -0.3)], ["b", Vector3(x - 1.2, 1.4, -2.4)]]:
			_cam(view[1], Vector3(x, 0.7, 0.0), 42.0)
			await get_tree().create_timer(0.5).timeout
			await _snap("g%d_%s_idle" % [g.guard, view[0]])
			var hits := []
			for step in _lights(g.guard):
				hits.append([step, false])
			if Combat.has_heavy(_weapon(g.guard), 2):
				hits.append([0, true])
			for hit in hits:
				var step: int = hit[0]
				var secs := _secs(g.guard, hit[1], step)
				for k in 5:
					var at := secs * (0.15 + 0.17 * k)
					g.dm.attack(secs, hit[1], step)
					await get_tree().create_timer(at).timeout
					await _snap("g%d_%s_%s_%d" % [g.guard, view[0], "h" if hit[1] else "a%d" % (step + 1), k])
					await get_tree().create_timer(secs - at + 0.7).timeout
	print("KINGS_GUARD_POSES done")
	get_tree().quit()


func _snap(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_poses.path_join(nm + ".png"))


func _weapon(g: int) -> String:
	return Combat.weapon_of(KingsGuard.ARMS[g][0])


func _secs(g: int, heavy: bool, step: int) -> float:
	var w := _weapon(g)
	var wd: Dictionary = Combat.WEAPONS.get(w, Combat.WEAPONS.fists)
	return DwarfRig.attack_seconds(w, heavy, step, wd.get("heavy_speed" if heavy else "light_speed", 0.6), _moves(g).attacks)


## Starts the move on every guard (`start` once, or every frame with `each`), records each one's bones for `secs`
## (0 = as long as his swing lasts), then lets him settle back. A guard the move isn't his (no heavy, no shield) is skipped.
## Each guard's bones as his skin shows them: read when the skeleton says its helpers are done (the dwarf's short legs,
## even head, fist and shield arm are SkeletonModifier3Ds that run last; read any earlier, the bones are human-sized).
var _last := {}
var _held := {}  # guard -> {held mesh -> its place on its hand bone this frame} (the grip moves every frame)
var _recw := {}  # guard -> {move name -> [those, per frame]}
const COMBO_NEXT_AT := 0.85  ## share of a combo hit played when the next one starts (before he eases back)
const COMBO_SKIP_2 := 0.3  ## share of combo hit 2 skipped (its low wind-up through his body)
var _wait := {}  # guard -> seconds still to wait before his next combo hit (KingsGuard.MOVES pause): still recording


func _keep_bones(g: KingsGuard) -> void:
	var sk := g.dm.dwarf_rig.skeleton
	var f := []
	for b in sk.get_bone_count():
		var gp := sk.get_bone_global_pose(b)
		var p := sk.get_bone_parent(b)
		var loc := (sk.get_bone_global_pose(p).affine_inverse() * gp) if p >= 0 else gp
		f.append([loc.origin, loc.basis.get_rotation_quaternion(), loc.basis.get_scale()])
	_last[g] = f
	if _probe_now.has(g):
		var key := "%d %s" % [g.guard, _probe_now[g]]
		_probe_now.erase(g)
		var r := KingsGuardProbe.probe(g)
		if not r.is_empty():
			if not _probed.has(key):
				_probed[key] = []
			_probed[key].append(r)
	# (each held mesh by its own place up to its bone holder: the fist sets the grip just before this, and the
	# global places aren't worked out again yet)
	var w := {}
	for mi in _hand_meshes(g):
		var xf := Transform3D.IDENTITY
		var n: Node = mi
		while n and not n is BoneAttachment3D:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		# (round 6, owner Nov 30: "the shaft floats above his fist" in the spear's thrusts: hung on his hand bone, the
		# page's Blender step hangs it from the bone's far end, and as his hand bone stretched in the thrust the spear
		# slid 6-7 cm off his fist. Each held mesh is kept by its own place in the world instead: under the body it
		# would take on the body's squash, which a 3D file can't keep on a turned part.)
		if n:
			xf = sk.global_transform * sk.get_bone_global_pose((n as BoneAttachment3D).bone_idx) * xf
		w[mi] = xf
	_held[g] = w


## Every visible mesh in the guard's hands (weapon, shield), each with the bone holder it hangs from.
func _hand_meshes(g: KingsGuard) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for n in g.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.skin != null or mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var up := mi.get_parent()
		while up and up != g and not up is BoneAttachment3D:
			up = up.get_parent()
		if up is BoneAttachment3D:
			out.append(mi)
	return out


## Starts the move on every guard (`start` once, or every frame with `each`), records each one's bones for `secs`
## (0 = as long as his swing lasts), then lets him settle back. `start` returning false = not his move: he's skipped.
func _record(move: String, secs: float, start: Callable, each := false) -> void:
	for g in _guards:
		if not _last.has(g):
			_last[g] = []
			g.dm.dwarf_rig.skeleton.skeleton_updated.connect(_keep_bones.bind(g))
	var who: Array[KingsGuard] = []
	var his := {}
	for g in _guards:
		var r: Variant = start.call(g.dm, g.guard)
		his[g] = not r is bool or r
	await get_tree().process_frame
	for g in _guards:
		if his[g] and (secs > 0.0 or g.dm.swinging):
			who.append(g)
	var t := 0.0
	var dt := 1.0 / FPS
	var next := 0.0
	while true:
		var busy := false
		for g in who:
			if secs > 0.0 or g.dm.swinging or _wait.get(g.guard, 0.0) > 0.0:
				busy = true
		if (secs > 0.0 and t > secs) or (secs <= 0.0 and (not busy or t > 8.0)):
			break
		if t >= next:
			next += dt
			for g in who:
				var f: Array = _last.get(g, [])
				if f.is_empty():
					continue
				if not _rec.has(g):
					_rec[g] = {}
					_recw[g] = {}
				if not _rec[g].has(move):
					_rec[g][move] = []
					_recw[g][move] = []
				_rec[g][move].append(f)
				if _probe and g.guard > 1 and _rec[g][move].size() % 4 == 1:
					_probe_now[g] = move
				_recw[g][move].append(_held.get(g, {}))
		await get_tree().process_frame
		t += get_process_delta_time()
		if each:
			for g in _guards:
				start.call(g.dm, g.guard)
		else:  # (standing still, told every frame as the game does: told once after the run, the great weapons
			for g in _guards:  # stayed on his shoulder in one hand for every swing after it)
				g.dm.set_motion(0.0, true, false)
	for g in _guards:
		g.dm.set_pose(false, false, false)
	var rest := 0.0
	while rest < 1.0:
		for g in _guards:
			g.dm.set_motion(0.0, true, false)
		await get_tree().process_frame
		rest += get_process_delta_time()


## A skinned mesh reshaped to sit on the skeleton's rest pose, its bone numbers turned into the skeleton's own:
## the 3D file writer rebuilds every skin from the rest pose, and the dwarf's own body was bound to another pose
## (it came out half a metre too high, his head sunk in his chest). Each point goes where Godot's skinning puts it
## at rest: the weighted sum of (bone rest * bind) * point. (Face blend shapes are left out: not needed on a page.)
static func _to_rest(src: ArrayMesh, skin: Skin, sk: Skeleton3D) -> ArrayMesh:
	var to_bone := PackedInt32Array()
	var mats: Array[Transform3D] = []
	for b in skin.get_bind_count():
		var bone := skin.get_bind_bone(b)
		if skin.get_bind_name(b) != &"":
			bone = sk.find_bone(skin.get_bind_name(b))
		bone = maxi(bone, 0)
		to_bone.append(bone)
		mats.append(sk.get_bone_global_rest(bone) * skin.get_bind_pose(b))
	var out := ArrayMesh.new()
	for s in src.get_surface_count():
		var arr := src.surface_get_arrays(s)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		if vs.size() > 0 and bones.size() >= vs.size():
			var per := bones.size() / vs.size()
			for v in vs.size():
				var p := Vector3.ZERO
				var n := Vector3.ZERO
				for k in per:
					var w := wts[v * per + k]
					if w <= 0.0:
						continue
					var bi := bones[v * per + k]
					var t: Transform3D = mats[bi] if bi < mats.size() else Transform3D.IDENTITY
					p += t * vs[v] * w
					if ns.size() == vs.size():
						n += t.basis * ns[v] * w
					bones[v * per + k] = to_bone[bi] if bi < to_bone.size() else 0
				vs[v] = p
				if ns.size() == vs.size():
					ns[v] = n.normalized()
		arr[Mesh.ARRAY_VERTEX] = vs
		if ns.size() == vs.size():
			arr[Mesh.ARRAY_NORMAL] = ns
		arr[Mesh.ARRAY_TANGENT] = null
		arr[Mesh.ARRAY_BONES] = bones
		var flags: int = src.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), arr, [], {}, flags)
		out.surface_set_material(s, src.surface_get_material(s))
	return out


## One guard as a 3D file: a copy of his skeleton, his skinned body and armour on it, his weapon and shield on the
## hand bones, and his recorded moves as animations.
func _save_guard(g: KingsGuard) -> int:
	var sk := g.dm.dwarf_rig.skeleton
	var root := Node3D.new()
	root.name = "Guard%d" % g.guard
	add_child(root)
	var base := Transform3D(g.global_basis, g.global_position).affine_inverse()  # (standing at 0, facing you)
	var copy := Skeleton3D.new()
	copy.name = "Skeleton"
	for b in sk.get_bone_count():
		copy.add_bone(sk.get_bone_name(b))
	for b in sk.get_bone_count():
		copy.set_bone_parent(b, sk.get_bone_parent(b))
		copy.set_bone_rest(b, sk.get_bone_rest(b))
	copy.reset_bone_poses()
	var body := Node3D.new()  # (the dwarf's squash and size live here: a skeleton's own scale is lost in the 3D file)
	body.name = "Body"
	root.add_child(body)
	body.transform = base * sk.global_transform
	body.add_child(copy)
	var paths := {}  # held mesh -> its copy's path (its place is animated: the fist lays the great weapons every frame)
	for n in g.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var out := MeshInstance3D.new()
		out.name = String(mi.name)
		out.mesh = _to_rest(mi.mesh as ArrayMesh, mi.skin, sk) if mi.skin != null and mi.mesh is ArrayMesh else mi.mesh
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.material_override if mi.material_override else mi.get_active_material(i)
			if m:
				out.set_surface_override_material(i, m)
		if mi.skin != null:
			out.skin = copy.create_skin_from_rest_transforms()
			copy.add_child(out)
			out.skeleton = out.get_path_to(copy)
			continue
		var ba: BoneAttachment3D = null
		var up := mi.get_parent()
		while up and up != g:
			if up is BoneAttachment3D:
				ba = up
				break
			up = up.get_parent()
		if ba == null:
			root.add_child(out)
			out.transform = base * mi.global_transform
			continue
		out.name = "Held%d_%s" % [paths.size(), mi.name]
		root.add_child(out)  # (its own place in the world, frame by frame: see _keep_bones)
		out.transform = base * mi.global_transform
		paths[mi] = NodePath(out.name)
	var ap := AnimationPlayer.new()
	ap.name = "Moves"
	var lib := AnimationLibrary.new()
	for move: String in _rec.get(g, {}):
		var frames: Array = _rec[g][move]
		var a := Animation.new()
		a.length = maxf((frames.size() - 1) / FPS, 0.1)
		a.loop_mode = Animation.LOOP_LINEAR if move in ["Idle", "Walk", "Run"] else Animation.LOOP_NONE
		for b in sk.get_bone_count():
			var path := NodePath("Body/Skeleton:" + sk.get_bone_name(b))
			# (every bone gets its place: the dwarf's build sets many bones off their rest place for good, and a bone
			# left without a place track snapped back to rest: legs lifted, head sunk into the chest)
			var moved_s := false
			for f: Array in frames:
				moved_s = moved_s or not f[b][2].is_equal_approx(Vector3.ONE)
			var tr := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(tr, path)
			var tp := a.add_track(Animation.TYPE_POSITION_3D)
			a.track_set_path(tp, path)
			var ts := -1
			if moved_s:
				ts = a.add_track(Animation.TYPE_SCALE_3D)
				a.track_set_path(ts, path)
			for i in frames.size():
				var f: Array = frames[i][b]
				a.rotation_track_insert_key(tr, i / FPS, f[1])
				if tp >= 0:
					a.position_track_insert_key(tp, i / FPS, f[0])
				if ts >= 0:
					a.scale_track_insert_key(ts, i / FPS, f[2])
		var held: Array = _recw[g][move]
		for mi in paths:
			var tr := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(tr, paths[mi])
			var tp := a.add_track(Animation.TYPE_POSITION_3D)
			a.track_set_path(tp, paths[mi])
			var ts := a.add_track(Animation.TYPE_SCALE_3D)
			a.track_set_path(ts, paths[mi])
			for i in held.size():
				var xf: Transform3D = base * (held[i] as Dictionary).get(mi, mi.global_transform)
				a.rotation_track_insert_key(tr, i / FPS, xf.basis.get_rotation_quaternion())
				a.position_track_insert_key(tp, i / FPS, xf.origin)
				a.scale_track_insert_key(ts, i / FPS, xf.basis.get_scale())
		lib.add_animation(move, a)
	ap.add_animation_library("", lib)
	root.add_child(ap)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_scene(root, st)
	if err == OK:
		err = doc.write_to_filesystem(st, _export.path_join("guard%d.gltf" % g.guard))
	root.queue_free()
	return err


func _build_floor() -> void:
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30.0, 2.0, 30.0)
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
	sun.rotation_degrees = Vector3(-50.0, 25.0, 0.0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	body.add_child(sun)
	add_child(body)
	body.global_position = ORIGIN
