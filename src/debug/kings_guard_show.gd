class_name KingsGuardShow
extends Node
## The King's Guard looks show (F985, owner Nov 29). Dev only, launched with `kingsguard`.
## A flat floor high above the cave, you, and the four guards (src/combat/kings_guard.gd) standing in a row 4 m in
## front of you, each one's weapon name on a sign over his head, so you can walk round them and see they are your size.
## `guardshots=<folder>`: robots save pictures (front, from the side, close-ups), then quit.
## `guardexport=<folder>`: save them and a plain dwarf as a 3D file (kings_guard.gltf) for the owner's 3D page, then quit.

const ORIGIN := Vector3(0.0, 400.0, 0.0)
const GAP := 1.3  ## m between the guards
const NAMES := {1: "Shield + Mace", 2: "Sword", 3: "Two-handed Axe", 4: "Spear"}

var _main: Node
var _guards: Array[KingsGuard] = []
var _shots := ""
var _export := ""


func _ready() -> void:
	_main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("guardshots="):
			_shots = a.trim_prefix("guardshots=")
		if a.begins_with("guardexport="):
			_export = a.trim_prefix("guardexport=")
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
		_save_3d.call_deferred()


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


## The 3D page: only what you can see, standing still (skins baked), the guards in their row and a plain dwarf
## (you) beside them to compare their size.
func _save_3d() -> void:
	await get_tree().create_timer(2.0).timeout
	var root := Node3D.new()
	root.name = "KingsGuard"
	add_child(root)
	var inv := Transform3D(Basis(), ORIGIN).affine_inverse()
	var whos: Array[Node3D] = []
	for g in _guards:
		whos.append(g)
	var me: Node3D = _main.dwarf.model
	var beside := Transform3D(me.global_basis.orthonormalized().scaled_local(me.global_basis.get_scale()), ORIGIN + Vector3(-2.5 * GAP - 0.2, 0.0, 0.0))
	for who in whos + [me]:
		for n in who.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if not mi.is_visible_in_tree() or mi.mesh == null:
				continue
			var out := MeshInstance3D.new()
			out.name = ("dwarf_" if who == me else String(who.name) + "_") + mi.name
			out.mesh = mi.bake_mesh_from_current_skeleton_pose() if mi.skin != null else mi.mesh
			for i in mi.get_surface_override_material_count():
				var m: Material = mi.material_override if mi.material_override else mi.get_active_material(i)
				if m:
					out.set_surface_override_material(i, m)
			root.add_child(out)
			var place := mi.global_transform
			if who == me:
				place = beside * me.global_transform.affine_inverse() * mi.global_transform
			out.transform = inv * place
	DirAccess.make_dir_recursive_absolute(_export)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_scene(root, st)
	if err == OK:
		err = doc.write_to_filesystem(st, _export.path_join("kings_guard.gltf"))
	print("GUARD_EXPORT ", err)
	get_tree().quit()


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
