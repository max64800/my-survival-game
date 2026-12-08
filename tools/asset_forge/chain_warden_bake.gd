extends "res://tools/asset_forge/chain_warden_film.gd"
## Bakes the Chain Warden's film (chain_warden_film.gd, same PLAN) for the owner's 3D look page (owner Dec 9: "not
## videos, an artifact where I can do the clips myself"): the Warden and the target dwarf as .glb models, and every
## frame's bone poses, body places, chain points and glows in one binary file the page replays.
##   godot --audio-driver Dummy --path . --fixed-fps 30 --script res://tools/asset_forge/chain_warden_bake.gd \
##     -- claude=chain_warden_bake out=<folder>
## Writes <out>/warden.glb, dwarf.glb, link.glb, hook.glb, motion.bin (float32 frames) and motion.json (its layout).

const END := 17.5
var _frames := PackedFloat32Array()
var _n := 0
var _exported := false
var _wait := 3
var _sk_w: Skeleton3D
var _sk_d: Skeleton3D
var _final := {}  # skeleton -> its bones' last final places (after the rig's shape modifiers)


func _process(delta: float) -> bool:
	if rig == null or _wait > 0:
		if rig == null:
			rig = CreatureRig.find(holder) as ChainWardenRig
		else:
			_wait -= 1
		return false
	if not _exported:
		_export()
		_exported = true
	if t >= END:
		_save()
		return true
	_stills = -1  # (no still pictures here)
	super._process(delta)
	_record()
	return false


## Both bodies as .glb (the chain and the loops on his arm are drawn by the page from the baked numbers).
func _export() -> void:
	_sk_w = rig.dm.dwarf_rig.skeleton
	_sk_d = dwarf.dwarf_rig.skeleton
	for sk: Skeleton3D in [_sk_w, _sk_d]:
		sk.skeleton_updated.connect(_grab.bind(sk))
	var coil := _sk_w.find_child("ArmCoil", false, false) as BoneAttachment3D
	var loops: Array = []
	if coil:
		var mm := (coil.get_child(0) as MultiMeshInstance3D).multimesh
		for i in mm.instance_count:
			var x := mm.get_instance_transform(i)
			loops.append([x.basis.x.x, x.basis.x.y, x.basis.x.z, x.basis.y.x, x.basis.y.y, x.basis.y.z,
				x.basis.z.x, x.basis.z.y, x.basis.z.z, x.origin.x, x.origin.y, x.origin.z])
		coil.get_parent().remove_child(coil)
	_glb(rig.dm, out + "/warden.glb")
	_glb(dwarf, out + "/dwarf.glb")
	if coil:
		_sk_w.add_child(coil)
	for f: Array in [[WardenChain.LINK, "link"], [WardenChain.HOOK, "hook"]]:
		DirAccess.copy_absolute(ProjectSettings.globalize_path(f[0]), out + "/%s.glb" % f[1])
	var info := {
		"fps": 30, "warden_bones": _names(_sk_w), "dwarf_bones": _names(_sk_d), "points": WardenChain.POINTS,
		"spacing": WardenChain.SPACING, "loops": loops, "glow": [WardenChain.GLOW.r, WardenChain.GLOW.g, WardenChain.GLOW.b],
		"blue": [ChainWardenRig.BLUE.r, ChainWardenRig.BLUE.g, ChainWardenRig.BLUE.b],
		"clips": [["Standing", 0.0, 2.0], ["Sweep right to left", 1.9, 4.8], ["Sweep left to right", 4.8, 7.6],
			["Hook throw: caught and dragged", 7.7, 11.8], ["Hook throw: dodged, he stumbles", 12.3, 17.4]],
	}
	var f := FileAccess.open(out + "/motion.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(info))


## One body to .glb: only what shows (hidden parts and the animation players set aside meanwhile), each part's own
## look kept, pictures as small WebP.
func _glb(body: Node3D, path: String) -> void:
	var aside: Array = []
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree():
			aside.append([mi, mi.get_parent()])
		elif mi.material_override:
			for s in mi.mesh.get_surface_count():
				mi.set_surface_override_material(s, mi.material_override)
			mi.material_override = null
	for n: Node in body.find_children("*", "AnimationTree", true, false) + body.find_children("*", "AnimationPlayer", true, false):
		aside.append([n, n.get_parent()])
	for a: Array in aside:
		(a[1] as Node).remove_child(a[0])
	var keep := body.transform
	body.transform = Transform3D.IDENTITY
	var doc := GLTFDocument.new()
	doc.image_format = "Lossy WebP"
	doc.lossy_quality = 0.8
	var state := GLTFState.new()
	var err := doc.append_from_scene(body, state)
	if err == OK:
		err = doc.write_to_filesystem(state, path)
	print("export %s: %s" % [path.get_file(), error_string(err)])
	body.transform = keep
	for a: Array in aside:
		(a[1] as Node).add_child(a[0])


static func _names(sk: Skeleton3D) -> Array:
	var a := []
	for i in sk.get_bone_count():
		a.append(sk.get_bone_name(i))
	return a


## One frame: each body's place (12), every bone's final place (12 each, caught after the skeleton's modifiers ran), the 18 chain points, the hook's glow
## (alpha) and the blue stumble light.
func _record() -> void:
	_xf(rig.dm.global_transform)
	_bones(_sk_w)
	_xf(dwarf.global_transform)
	_bones(_sk_d)
	var ch := rig.warden.chain
	for p in ch._pts:
		_frames.append_array([p.x, p.y, p.z])
	_frames.append(ch._overlay.albedo_color.a)
	_frames.append(rig._blue.light_energy if rig._blue and is_instance_valid(rig._blue) else 0.0)
	_n += 1


func _xf(x: Transform3D) -> void:
	_frames.append_array([x.basis.x.x, x.basis.x.y, x.basis.x.z, x.basis.y.x, x.basis.y.y, x.basis.y.z,
		x.basis.z.x, x.basis.z.y, x.basis.z.z, x.origin.x, x.origin.y, x.origin.z])


## Every bone's final place in the world (12 floats), so the page sets each bone straight from the game.
func _bones(sk: Skeleton3D) -> void:
	var got: Array = _final.get(sk, [])
	for i in sk.get_bone_count():
		_xf(got[i] if i < got.size() else sk.global_transform * sk.get_bone_global_pose(i))


## The final pose only exists while the skeleton updates (its modifiers squash the human skeleton into dwarf shape and
## the plain pose is put back afterwards), so it is copied here, as BoneAttachment3D does.
func _grab(sk: Skeleton3D) -> void:
	var a := []
	for i in sk.get_bone_count():
		a.append(sk.global_transform * sk.get_bone_global_pose(i))
	_final[sk] = a


func _save() -> void:
	var f := FileAccess.open(out + "/motion.bin", FileAccess.WRITE)
	f.store_buffer(_frames.to_byte_array())
	print("baked %d frames, %d floats each" % [_n, _frames.size() / maxi(1, _n)])
