extends TestCase


func test_centered_guard_preserves_attack_and_recovery() -> void:
	for kind in ["prop_warden", "halfhelm"]:
		var m: Monster = MonsterManager.MONSTER_SCRIPT.new()
		m.setup(1, kind, false, Vector3.ZERO, "")
		tree.root.add_child(m)
		var rig := m.rig
		if rig == null or rig.shield == null or not rig.shield._shield_only:
			check(false, kind + " has a centred shield")
			m.free()
			continue
		check(not rig.shield.is_front_guard(), kind + " keeps its own guard timing")
		rig.lower_shield(0.5)
		check_eq(rig.shield_lowered(), kind == "halfhelm", "only Halfhelm has a recovery opening")
		var sk := rig.skel
		var lower := sk.find_bone("lowerarm.l")
		var right := sk.find_bone("wrist.r")
		var hips := sk.find_bone("hips")
		var mesh := sk.find_child("shield", false, false) as MeshInstance3D
		var mid := mesh.mesh.get_aabb().get_center()
		var closest := INF
		var widest := 0.0
		for attack in m.data.attacks:
			var clip := String(attack.get("anim", ""))
			if not rig.ap.has_animation(clip):
				continue
			rig.ap.play(clip)
			for frame in 121:
				rig.ap.seek(rig.ap.current_animation_length * frame / 120.0, true)
				var wrist := sk.get_bone_global_pose(right)
				rig.shield._guard_pose(sk)
				check(wrist.is_equal_approx(sk.get_bone_global_pose(right)), kind + " attack hand unchanged")
				var pose := sk.get_bone_global_pose(lower) * sk.get_bone_global_rest(lower).affine_inverse()
				var offset := pose * mid - sk.get_bone_global_pose(hips).origin
				# During a sweep the torso turns a full circle relative to the feet.
				if clip == "2H_Melee_Attack_Spin":
					var chest := sk.get_bone_global_pose(rig.shield._parent).basis.orthonormalized()
					var front := (chest * rig.shield._chest_rest.inverse()).z.slide(Vector3.UP).normalized()
					offset = Vector3(offset.dot(Vector3.UP.cross(front)), offset.y, offset.dot(front))
				closest = minf(closest, offset.z)
				widest = maxf(widest, absf(offset.x))
		print("GUARD ", kind, " clearance ", closest, " lateral ", widest)
		check(is_finite(closest) and closest > 0.25, kind + " shield ahead of the belt")
		check(widest < mesh.mesh.get_aabb().size.x * 0.5, kind + " shield covers torso centre")
		m.free()
