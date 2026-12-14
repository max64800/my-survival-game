extends SceneTree
# Sample the live arm modifier over the imported character's own clips.
func _initialize():
	call_deferred("bake")

func bake():
	var model = load("res://assets/models/creatures/vault_captain.glb").instantiate()
	root.add_child(model)
	var sk = model.find_children("*","Skeleton3D",true,false)[0]
	var ap = model.find_child("AnimationPlayer",true,false)
	var guard = ShieldArm.new()
	assert(guard.setup(ap, sk))
	sk.add_child(guard)
	assert(guard.front_guard())
	var bones = []
	var names = []
	for i in sk.get_bone_count():
		var name = sk.get_bone_name(i)
		if not name.contains("IK") and not name.begins_with("control"):
			bones.append(i)
			names.append(name)
	var moves = []
	for spec in [["Guard","Idle_Combat",0,1],["Walk","Walking_D_Skeletons",0.05,1.96],["Run","Running_A",1,1.61],["Shield Charge","Running_A",1,1.61],["Axe Chop","1H_Melee_Attack_Chop",0,0.57/0.9],["Shield Sweep","2H_Melee_Attack_Spin",0,0.8/0.97]]:
		var charge = spec[0]=="Shield Charge"
		var duration = 1.8 if charge else ap.get_animation(spec[1]).length/spec[3]
		var count = ceili(duration*60)
		var frames = PackedFloat32Array()
		for f in range(count+1):
			var t = duration*f/count
			var clip = spec[1]
			var pos = t*spec[3]
			guard.brace = spec[2]
			ap.stop()
			sk.reset_bone_poses()
			if charge:
				# The Captain starts running after 40% of the 1.2 second tell.
				guard.brace = smoothstep(0.0,0.2,t)*(1-smoothstep(1.2,1.55,t))
				var weight = smoothstep(0.42,0.58,t)*(1-smoothstep(1.2,1.38,t))
				ap.play("Idle_Combat")
				ap.seek(t*(1-smoothstep(1.4,1.8,t)),true)
				var idle = []
				for i in bones:
					idle.append(sk.get_bone_pose(i))
				ap.play(clip)
				ap.seek(fposmod((t-0.48)*2.2,ap.get_animation(clip).length),true)
				for j in bones.size():
					var i = bones[j]
					sk.set_bone_pose(i,idle[j].interpolate_with(sk.get_bone_pose(i),weight))
			else:
				ap.play(clip)
				ap.seek(pos,true)
			guard._guard_pose(sk)
			for i in bones:
				var p = sk.get_bone_pose_position(i)
				var q = sk.get_bone_pose_rotation(i)
				var s = sk.get_bone_pose_scale(i)
				frames.append_array(PackedFloat32Array([p.x,p.y,p.z,q.x,q.y,q.z,q.w,s.x,s.y,s.z]))
		print(spec[0]," ",duration," ",count)
		moves.append({"name":spec[0],"count":count,"duration":duration,"data":Marshalls.raw_to_base64(frames.to_byte_array())})
	var file = FileAccess.open("res://tools/captain_viewer/poses.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"names":names,"moves":moves}))
	file.close()
	quit()
