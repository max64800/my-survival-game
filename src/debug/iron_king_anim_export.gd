class_name IronKingAnimExport
extends Node
## Records the Iron King doing every attack (F981) into one 3D file with animations, for the owner's 3D page
## ("I want to turn him around in 3D and press a button so he does any attack", Nov 29). Dev only:
##   ... -- claude=ironking_anim ironking ironanim=<folder>   (best with --fixed-fps 30: every frame = 1/30 s)
## Like tools/asset_forge/dwarf_moves_export.gd it records the real game frame by frame: every bone, every stiff
## piece (weapons, the shield halves), when each piece shows, his glow lights and each blow's floor warning.
## Out: <folder>/iron_king_moves.gltf (+ .bin + textures) and <folder>/iron_king_moves.json (the page's extras).

const FPS := 30.0
const TAIL := 0.4  ## seconds kept after each move (he settles)
## [clip name, move ("phase" = a phase change), phase, what the page calls it]
const CLIPS := [
	["bash", "bash", IronKingBrain.Phase.GUARD, "Shield Bash"],
	["slam", "slam", IronKingBrain.Phase.GUARD, "Hammer Slam"],
	["charge", "charge", IronKingBrain.Phase.GUARD, "Shield Charge"],
	["break", "phase", IronKingBrain.Phase.BROKEN, "The Shield Breaks"],
	["chop", "chop", IronKingBrain.Phase.BROKEN, "Axe Chop"],
	["spin", "spin", IronKingBrain.Phase.BROKEN, "Axe Spin"],
	["rage", "phase", IronKingBrain.Phase.RAGE, "Rage Begins"],
	["ragechop", "chop", IronKingBrain.Phase.RAGE, "Rage Chop"],
	["ragespin", "spin", IronKingBrain.Phase.RAGE, "Rage Spin"],
	["rush", "rush", IronKingBrain.Phase.RAGE, "Fade and Rush"],
]

var king: IronKing
var out_dir := ""
var _k0: Transform3D  ## where he stands for every clip (no scale: the file is in real metres)
var _rigid := {}  ## instance id -> {name, mesh, mats}
var _skinned := {}  ## instance id -> {name, mesh, skin, mats, sk}
var _skels := {}  ## instance id -> {name, sk (the Skeleton3D), bones: [names], parents, rests}
var _clips := []  ## recorded clips: {name, label, frames: [{sk: {id: [xf, poses]}, rigid: {id: xf}, vis: {name: bool}, lights}], order, marker}


func run() -> void:
	_k0 = Transform3D(Basis(), king.global_position)
	for c: Array in CLIPS:
		await _settle()
		_clips.append(await _record(c))
		print("IRON_ANIM recorded ", c[0], " ", _clips[-1].frames.size(), " frames")
	_export()


## Back on his spot, facing -Z, standing still for a moment (not recorded).
func _settle() -> void:
	for f in 40:
		king.global_position = _k0.origin
		king.rotation.y = 0.0
		if king.busy <= 0.0:
			king.walk(0.0)
		await get_tree().process_frame


func _record(c: Array) -> Dictionary:
	var brain := IronKingBrain.new()
	brain.phase = c[2]
	var me: Vector3 = _k0.origin
	var o: Dictionary
	if c[1] == "phase":
		o = {uid = 1, what = "phase", phase = c[2], pos = me, yaw = 0.0}
	else:
		var want: Array = IronKingBrain.MOVES[c[1]].want
		o = brain.order(c[1], me, me + Vector3(0, 0, -(float(want[0]) + float(want[1])) * 0.5))
	king.play(o)
	var secs := IronKingBrain.length(o) + TAIL
	var frames := []
	var n := int(ceil(secs * FPS))
	for f in n:
		# (right after the skeleton's modifiers ran: outside that moment the bones read back without the foot
		#  planting and the other fixes, and he floated 1 m up with squashed legs. Same as dwarf_moves_export.gd)
		await king.dm.dwarf_rig.skeleton.skeleton_updated
		if king.busy <= 0.0:
			king.walk(0.0)
		frames.append(_sample())
	var info := {name = c[0], label = c[3], frames = frames, length = n / FPS}
	var oo := {}
	for k in ["what", "phase", "windup", "hold", "strike", "recover", "fade", "rings", "yaw"]:
		if o.has(k):
			oo[k] = o[k]
	info.order = oo
	if c[1] != "phase":
		var mk := IronKingBrain.marker(o)
		var m2 := {}
		for k in mk:
			var v = mk[k]
			if v is Vector3:
				var l: Vector3 = _k0.affine_inverse() * v
				v = [l.x, l.y, l.z]
			elif v is Vector2:
				v = [v.x, v.y]
			m2[k] = v
		info.marker = m2
		var rs: Vector3 = _k0.affine_inverse() * IronKingBrain.ring_spot(o)
		info.ring = [rs.x, rs.z, IronKingBrain.RING_RADIUS, IronKingBrain.RING_TIME]
	return info


## One frame: every skeleton's place and bone poses, every stiff piece's place, what shows, the glow lights.
func _sample() -> Dictionary:
	var fr := {sk = {}, rigid = {}, vis = {}, lights = []}
	var inv := _k0.affine_inverse()
	var roots: Array[Node] = [king]
	for h in king._halves:
		if is_instance_valid(h):
			roots.append(h)
	for r in roots:
		for n in r.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh == null or king.marks.is_ancestor_of(mi):
				continue
			var id := mi.get_instance_id()
			var skel: Skeleton3D = mi.get_node_or_null(mi.skeleton) as Skeleton3D if mi.skin != null else null
			if skel != null:
				if not _skinned.has(id):
					_skinned[id] = {name = "s%d_%s" % [_skinned.size(), mi.name], mesh = mi.mesh, skin = mi.skin, mats = _mats(mi), sk = skel.get_instance_id()}
				var sid := skel.get_instance_id()
				if not _skels.has(sid):
					var bones := []
					var parents := []
					var rests := []
					for i in skel.get_bone_count():
						bones.append(skel.get_bone_name(i))
						parents.append(skel.get_bone_parent(i))
						rests.append(skel.get_bone_rest(i))
					_skels[sid] = {name = "k%d" % _skels.size(), bones = bones, parents = parents, rests = rests}
				if not fr.sk.has(sid):
					var poses := []
					for i in skel.get_bone_count():
						poses.append([skel.get_bone_pose_position(i), skel.get_bone_pose_rotation(i), skel.get_bone_pose_scale(i)])
					fr.sk[sid] = [inv * skel.global_transform, poses]
				fr.vis[_skinned[id].name] = mi.is_visible_in_tree()
			else:
				if not _rigid.has(id):
					_rigid[id] = {name = "r%d_%s" % [_rigid.size(), mi.name], mesh = mi.mesh, mats = _mats(mi)}
				fr.rigid[id] = inv * mi.global_transform
				fr.vis[_rigid[id].name] = mi.is_visible_in_tree()
	for l: OmniLight3D in [king._glow, king._shield_glow, king._body_glow]:
		var p: Vector3 = inv * l.global_position if l.is_inside_tree() else Vector3.ZERO
		fr.lights.append([snappedf(l.light_energy, 0.01), snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)])
	return fr


## The materials the 3D file can keep (as the look page's export: material_override, the page's stand-ins).
func _mats(mi: MeshInstance3D) -> Array:
	var out := []
	for i in mi.mesh.get_surface_count():
		var m: Material = mi.material_override if mi.material_override else mi.get_active_material(i)
		if m and m.has_meta("page_look"):
			m = m.get_meta("page_look")
		if m is ShaderMaterial and (m as ShaderMaterial).shader == IronKing._CUT:  # (a broken shield half: its paint)
			var sm := StandardMaterial3D.new()
			sm.albedo_texture = m.get_shader_parameter("tex")
			sm.albedo_color = m.get_shader_parameter("tint")
			sm.metallic = 0.4
			sm.roughness = 0.6
			m = sm
		out.append(m)
	return out


func _export() -> void:
	# pieces never shown in any clip (hidden stand-ins) are left out of the file
	var shown := {}
	for c: Dictionary in _clips:
		for fr: Dictionary in c.frames:
			for nm in fr.vis:
				if fr.vis[nm]:
					shown[nm] = true
	for d: Dictionary in [_skinned, _rigid]:
		for id in d.keys():
			if not shown.has(d[id].name):
				d.erase(id)
	var scene := Node3D.new()
	scene.name = "IronKingMoves"
	var sk_nodes := {}
	for sid in _skels:
		var s: Dictionary = _skels[sid]
		var move := Node3D.new()
		move.name = s.name + "_at"
		scene.add_child(move)
		var sk := Skeleton3D.new()
		sk.name = s.name
		move.add_child(sk)
		for b in s.bones:
			sk.add_bone(b)
		for i in s.bones.size():
			sk.set_bone_parent(i, s.parents[i])
			sk.set_bone_rest(i, s.rests[i])
		sk.reset_bone_poses()
		sk_nodes[sid] = sk
	for id in _skinned:
		var d: Dictionary = _skinned[id]
		var m2 := MeshInstance3D.new()
		m2.name = d.name
		m2.mesh = d.mesh
		m2.skin = d.skin
		for i in d.mats.size():
			if d.mats[i]:
				m2.set_surface_override_material(i, d.mats[i])
		sk_nodes[d.sk].add_child(m2)
		m2.skeleton = NodePath("..")
	for id in _rigid:
		var d: Dictionary = _rigid[id]
		var m2 := MeshInstance3D.new()
		m2.name = d.name
		m2.mesh = d.mesh
		for i in d.mats.size():
			if d.mats[i]:
				m2.set_surface_override_material(i, d.mats[i])
		scene.add_child(m2)
	var lib := AnimationLibrary.new()
	var extras := {fps = FPS, clips = []}
	for c: Dictionary in _clips:
		lib.add_animation(c.name, _animation(c))
		var vis := {}  # piece name -> [[frame, shown], ...] only where it changes
		for fi in c.frames.size():
			var fv: Dictionary = c.frames[fi].vis
			for nm in _all_names():
				var on: bool = fv.get(nm, false)
				if not vis.has(nm):
					vis[nm] = [[fi, on]]
				elif vis[nm][-1][1] != on:
					vis[nm].append([fi, on])
		var lights := []
		for fr: Dictionary in c.frames:
			lights.append(fr.lights)
		var e := {name = c.name, label = c.label, length = c.length, order = c.order, vis = vis, lights = lights}
		if c.has("marker"):
			e.marker = c.marker
			e.ring = c.ring
		extras.clips.append(e)
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	scene.add_child(player)
	player.add_animation_library("", lib)
	_own(scene, scene)
	add_child(scene)
	scene.visible = false
	DirAccess.make_dir_recursive_absolute(out_dir)
	var doc := GLTFDocument.new()
	doc.image_format = "JPEG"
	doc.lossy_quality = 0.8
	var st := GLTFState.new()
	var err := doc.append_from_scene(scene, st)
	if err == OK:
		err = doc.write_to_filesystem(st, out_dir.path_join("iron_king_moves.gltf"))
	var f := FileAccess.open(out_dir.path_join("iron_king_moves.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(extras))
	f.close()
	print("IRON_ANIM export err=", err, " skeletons=", _skels.size(), " skinned=", _skinned.size(), " rigid=", _rigid.size())
	get_tree().quit()


func _all_names() -> Array:
	var names := []
	for id in _skinned:
		names.append(_skinned[id].name)
	for id in _rigid:
		names.append(_rigid[id].name)
	return names


func _animation(c: Dictionary) -> Animation:
	var anim := Animation.new()
	anim.length = c.length
	anim.loop_mode = Animation.LOOP_NONE
	var frames: Array = c.frames
	for sid in _skels:
		var s: Dictionary = _skels[sid]
		var at := _node_tracks(anim, NodePath(s.name + "_at"))
		var bt := []
		for b in s.bones:
			bt.append(_node_tracks(anim, NodePath("%s_at/%s:%s" % [s.name, s.name, b])))
		var last = null
		for fi in frames.size():
			var got = frames[fi].sk.get(sid, last)
			if got == null:
				got = _first_sk(sid)
			last = got
			var t := fi / FPS
			_key(anim, at, t, got[0])
			for i in bt.size():
				var p: Array = got[1][i]
				anim.position_track_insert_key(bt[i][0], t, p[0])
				anim.rotation_track_insert_key(bt[i][1], t, p[1])
				anim.scale_track_insert_key(bt[i][2], t, p[2])
	for id in _rigid:
		var tr := _node_tracks(anim, NodePath(_rigid[id].name))
		var last = null
		for fi in frames.size():
			var xf = frames[fi].rigid.get(id, last)
			if xf == null:
				xf = _first_rigid(id)
			if xf != last or fi == 0 or fi == frames.size() - 1:
				_key(anim, tr, fi / FPS, xf)
			last = xf
	return anim


func _node_tracks(anim: Animation, path: NodePath) -> Array:
	var out := []
	for type in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
		var i := anim.add_track(type)
		anim.track_set_path(i, path)
		out.append(i)
	return out


func _key(anim: Animation, tr: Array, t: float, xf: Transform3D) -> void:
	anim.position_track_insert_key(tr[0], t, xf.origin)
	anim.rotation_track_insert_key(tr[1], t, xf.basis.get_rotation_quaternion())
	anim.scale_track_insert_key(tr[2], t, xf.basis.get_scale())


func _first_sk(sid: int) -> Array:
	for c: Dictionary in _clips:
		for fr: Dictionary in c.frames:
			if fr.sk.has(sid):
				return fr.sk[sid]
	return [Transform3D(), []]


func _first_rigid(id: int) -> Transform3D:
	for c: Dictionary in _clips:
		for fr: Dictionary in c.frames:
			if fr.rigid.has(id):
				return fr.rigid[id]
	return Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.ZERO)  # (never seen: tiny, and hidden)


func _own(n: Node, owner_node: Node) -> void:
	for c in n.get_children():
		c.owner = owner_node
		_own(c, owner_node)
