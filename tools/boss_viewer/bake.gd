extends SceneTree
## Capture the same Monster, game animation player and final modifiers as a dungeon.
## Run with --fixed-fps 60. See README.md for the isolated export command.
const FPS := 60
const DT := 1.0 / FPS
const BOSSES := ["foreman", "bell_ringer", "forge_foreman", "master_of_works", "gearmaster", "smeltwarden"]

var folder: String
var sk: Skeleton3D
var pose := PackedFloat32Array()
var checks := PackedFloat32Array()
var sample_count := 0

func _initialize() -> void:
	call_deferred("_bake")

func _bake() -> void:
	var args := OS.get_cmdline_user_args()
	folder = args[0]
	for id in BOSSES:
		if args.size() > 1 and not args.has(id):
			continue
		var data := Monsters.info(id)
		var record := {"id":id, "name":data.name, "fps":FPS, "moves":[]}
		var actions: Array = data.attacks.duplicate()
		# Lead with the direct overhead hit, then show the entire spinning combo.
		if String(actions[0].anim).ends_with("Spin"):
			actions.push_front(actions.pop_at(1))
		actions.append_array([{"name":"Guard"}, {"name":"Walk"}, {"name":"Run"}])
		for attack in actions:
			await _move(record, attack)
		var dest := FileAccess.open(folder.path_join(id + ".json"), FileAccess.WRITE)
		dest.store_string(JSON.stringify(record))
		dest.close()
		print(id, " saved ", record.moves.size(), " moves")
	quit()

func _move(record: Dictionary, attack: Dictionary) -> void:
	var m := Monster.new()
	# Seed 500 gives exactly the normal size for this species.
	m.setup(500, record.id, false, Vector3.ZERO)
	m.state = Monster.State.CHASE
	root.add_child(m)
	m.set_process(false)
	m.model.rotation.y = PI
	m.rig.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	sk = m.rig.skel
	var speed := 0.0
	if attack.name == "Run": speed = m.data.run
	if attack.name == "Walk": speed = m.data.walk
	var marks := []
	var next := attack
	var end := 0
	while next.has("tell"):
		end += roundi(next.tell * FPS)
		marks.append(end)
		next = next.get("follow", {})
	var duration := end + 114 if end else 150
	var file_id: String = record.id + "-" + str(record.moves.size())
	var out := FileAccess.open(folder.path_join(file_id + ".bin"), FileAccess.WRITE)
	var meta := {"name":attack.name, "marks":marks, "frames":duration + 1, "file":file_id}
	var follow := false
	next = attack
	var start := 0
	var motion = m.relics.motion
	assert(motion.kind == record.id and not motion.contacts.is_empty())
	var tip: Vector3 = motion.contacts[-1]  # Sharp pick and striking faces are local +X.
	meta.tip = [tip.x, tip.y, tip.z]
	sk.skeleton_updated.connect(_capture.bind(tip))
	if record.moves.is_empty():
		var names := []
		for i in sk.get_bone_count():
			names.append(String(sk.get_bone_name(i)))
		record.bones = names
		record.scale = sk.global_basis.get_scale().y
		record.hidden = []
		for mesh in sk.find_children("*", "MeshInstance3D", true, false):
			if not mesh.visible: record.hidden.append(String(mesh.name))
		print(record.id, " ", sk.global_transform, " bones ", names.size(), " hidden ", record.hidden)
		_geometry(record)
	await process_frame
	for frame in range(-36, duration + 1):
		if frame == start + 1 and next.has("tell"):
			m.state = Monster.State.ATTACK
			m.show_tell(next.tell, attack.name, null, follow)
			start += roundi(next.tell * FPS)
			next = next.get("follow", {})
			follow = follow or next.has("whirl_speed")
		if end and frame > end:
			m.state = Monster.State.RECOVER
		m.position.z += speed * DT
		m._process(DT)
		m.rig.ap.advance(DT)
		var stamp := sample_count
		await process_frame
		if frame >= 0:
			assert(sample_count > stamp, "Missing final pose at " + file_id + " " + str(frame))
			out.store_buffer(pose.to_byte_array())
			out.store_buffer(checks.to_byte_array())
	out.close()
	record.moves.append(meta)
	m.free()
	await process_frame

func _capture(tip: Vector3) -> void:
	sample_count += 1
	pose.clear()
	for i in sk.get_bone_count():
		var p := sk.get_bone_pose_position(i)
		var r := sk.get_bone_pose_rotation(i).normalized()
		var s := sk.get_bone_pose_scale(i)
		pose.append_array(PackedFloat32Array([p.x,p.y,p.z,r.x,r.y,r.z,r.w,s.x,s.y,s.z]))
	var right := sk.get_bone_global_pose(sk.find_bone("handslot.r"))
	var left := sk.get_bone_global_pose(sk.find_bone("handslot.l"))
	checks.clear()
	# Include the model's vertical jump, but keep motion on the spot for orbiting.
	checks.append(sk.global_position.y)
	for v: Vector3 in [left.origin, right.origin, right * tip, sk.get_bone_global_pose(sk.find_bone("head")).origin]:
		var world := sk.global_basis * v
		checks.append_array(PackedFloat32Array([world.x,world.y+sk.global_position.y,world.z]))

# Export the actual refined surfaces. Read the original materials from the source GLB.
func _geometry(record: Dictionary) -> void:
	var out := FileAccess.open(folder.path_join(record.id + ".mesh"), FileAccess.WRITE)
	record.parts = {}
	for mesh: MeshInstance3D in sk.find_children("*", "MeshInstance3D", true, false):
		if not mesh.visible or not mesh.skin:
			continue
		var joints := []
		for i in mesh.skin.get_bind_count():
			joints.append(String(mesh.skin.get_bind_name(i)))
		var parts := []
		for i in mesh.mesh.get_surface_count():
			var a := mesh.mesh.surface_get_arrays(i)
			var part := {"material":mesh.mesh.surface_get_material(i).resource_name}
			for field in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS, Mesh.ARRAY_INDEX]:
				if a[field] == null: continue
				var data: PackedByteArray = a[field].to_byte_array()
				part[str(field)] = [out.get_position(), data.size()]
				out.store_buffer(data)
			parts.append(part)
		record.parts[String(mesh.name)] = {"joints":joints, "surfaces":parts}
	out.close()
