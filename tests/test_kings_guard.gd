extends TestCase
## The King's Guard (F985). Round 8 (owner, Nov 30): "the capes and beards should fly a little, swinging as they
## move", on every guard; guard 4's cape was glued flat to his back.


## Every guard's cape has its own swing bones, carried by his back (never his legs: round 5), and it swings when he
## moves; his beard rides the dwarf's swinging braid bones.
func test_capes_and_beards_swing() -> void:
	for g in [1, 4]:
		var holder := Node3D.new()
		tree.root.add_child(holder)
		var kg := KingsGuard.new(g)
		holder.add_child(kg)
		for i in 3:
			await tree.process_frame
		var rig := kg.dm.dwarf_rig
		check(kg.cape != null, "guard %d's cape swings (CapeSwing on his skeleton)" % g)
		if kg.cape == null:
			holder.free()
			continue
		check(kg.cape._chains.size() == 5, "guard %d: 5 chains down his cape (%d)" % [g, kg.cape._chains.size()])
		var legs := 0
		for ch: Dictionary in kg.cape._chains:
			check(ch.kind == HairSwing.KINDS.cape, "a cape chain swings as a cape")
			check(not (ch.under as Array).is_empty(), "each cape joint rides his back under it")
			for spot: Dictionary in ch.under:
				for b: int in spot.weights:
					if rig.skeleton.get_bone_name(b).begins_with("thigh") or rig.skeleton.get_bone_name(b).begins_with("calf"):
						legs += 1
		check(legs == 0, "guard %d's cape is never carried by his legs (round 5: it stuck to his leg)" % g)
		var cloak: MeshInstance3D = null
		var beard: MeshInstance3D = null
		for mi: MeshInstance3D in rig.skeleton.find_children("armor_chest_cloak*", "MeshInstance3D", false, false):
			cloak = mi
		for mi: MeshInstance3D in rig.skeleton.find_children("armor_head_beard*", "MeshInstance3D", false, false):
			if not String(mi.name).contains("ring"):
				beard = mi
		check(cloak != null and _binds(cloak, "cloth_cape_"), "guard %d's cloak is bound to its cape bones" % g)
		check(beard != null and _binds(beard, "hair_braid_"), "guard %d's beard is bound to the swinging braid bones" % g)
		var lift := 0.0
		var t := 0.0
		while t < 1.4:  # (run forward at his running speed for 0.7 s, then stop; by real time: headless frames are short)
			await tree.process_frame
			var dt := kg.get_process_delta_time()
			holder.position.z -= Dwarf.RUN_SPEED * dt if t < 0.7 else 0.0
			t += dt
			for ch: Dictionary in kg.cape._chains:
				if not (ch.was as Array).is_empty():
					lift = maxf(lift, ((ch.p as Array)[-1] as Vector3).distance_to((ch.was as Array)[-1]))
		check(kg.cape.biggest_swing > 3.0, "guard %d's cape swings when he moves (%.1f degrees)" % [g, kg.cape.biggest_swing])
		check(lift > 0.02 and lift < 0.3, "guard %d's hem flies a little, not wildly (%.1f cm)" % [g, lift * 100.0])
		check(kg.cape.biggest_fold <= HairSwing.KINDS.cape.bend + 8.0, "guard %d's cape never folds over (%.1f degrees)" % [g, kg.cape.biggest_fold])
		holder.free()


func _binds(mi: MeshInstance3D, prefix: String) -> bool:
	if mi.skin == null:
		return false
	for b in mi.skin.get_bind_count():
		if String(mi.skin.get_bind_name(b)).begins_with(prefix):
			return true
	return false
