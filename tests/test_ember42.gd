extends TestCase
const E = preload("res://src/art/ember42.gd")

func test_opening_only() -> void:
	var center := Vector3(5.799026,-34.71268,62.41805)
	check(E.accepts(42,31,false,center),"original opening")
	check(not E.accepts(43,31,false,center),"other seed")
	check(not E.accepts(42,30,false,center),"old layout")
	check(not E.accepts(42,31,true,center),"dungeon")
	check(not E.accepts(42,31,false,center+Vector3.RIGHT*20),"other cave")

func test_materials() -> void:
	for key in ["art/see_through","art/see_through_merged","world/terrain"]:
		var shader := load("res://src/"+key+".gdshader") as Shader
		check(not shader.get_shader_uniform_list().is_empty(),key)
	var m := ShaderMaterial.new()
	m.shader = load("res://src/world/terrain.gdshader")
	var trial := E.new()
	trial.room = {center=E.TOWER, radii=Vector3(27,12,31)}
	trial.material = m
	trial._apply(true)
	check_eq(m.get_shader_parameter("ember_extent"),trial.room.radii,"pilot turns on")
	trial._apply(false)
	check_eq(m.get_shader_parameter("ember_extent"),Vector3.ZERO,"pilot turns off")
	check_eq(m.get_shader_parameter("star_brightness"),null,"no brightness override")
	trial.free()

func test_both_plants_and_clear_approach() -> void:
	var trial := E.new()
	var row := []
	var patch := {xforms=[row],nodes=[]}
	for x in range(-24,21):
		for z in range(40,86):
			row.append(Transform3D(Basis.IDENTITY,Vector3(x,-41,z)))
	trial.undergrowth(patch,[1.0,26.0])
	check_eq(patch.nodes.size(),2,"both bed types")
	var overlap := 0
	for item in patch.nodes:
		var mesh: Mesh = item.multimesh.mesh
		check(mesh.get_aabb().position.y < -0.04,"below-ground stems")
		check(mesh.get_aabb().end.y < 0.55,"clear sight lines")
		for i in item.multimesh.instance_count:
			var p: Vector3 = item.multimesh.get_instance_transform(i).origin
			var t := p-E.TOWER
			var r := p-E.ROOT
			if (t.z>0 and absf(t.x)<3.15) or (r.x>0 and absf(r.z+0.38*r.x)<2.0): overlap += 1
			if Vector2(t.x,t.z).length() < 6.8: overlap += 1
	check_eq(overlap,0,"clear steps, tower and walk to tree")
	trial.free()

func test_no_undergrowth_when_ground_is_cleared() -> void:
	var trial := E.new()
	var patch := {xforms=[[]],nodes=[]}
	trial.undergrowth(patch,[1.0,26.0])
	check(patch.nodes.is_empty(),"no tufts remain over removed ground")
	trial.free()

func test_articulated_enemies_preserve_every_original_surface() -> void:
	for kind in ["rock_beetle","rock_snail","cave_bat"]:
		var data: Dictionary = Monsters.LIST[kind]
		for index in 4:
			var model := MonsterModel.build(data.shape,data.color,data.size,false,kind,index)
			tree.root.add_child(model)
			var parts: Array = E.Detail.fit(model,kind)
			var label: String = kind+str(index)
			check_eq(parts.size(),7 if kind=="cave_bat" else 1,"moving sections "+label)
			var eyes: Material = model.get_meta("eye_mat")
			E.Detail.dress(parts,true)
			for row in parts:
				check_eq(row[0].mesh,row[2],"new surface "+label)
				var section: MeshInstance3D = row[0]
				for i in section.mesh.get_surface_count():
					check(section.get_active_material(i)!=null,"missing paint "+label)
					check_eq(section.mesh.surface_get_array_len(i),row[1].surface_get_array_len(i),"UV correspondence "+label)
			check_eq(eyes,model.get_meta("eye_mat"),"attack eye cue "+label)
			E.Detail.dress(parts,false)
			for row in parts:
				check_eq(row[0].mesh,row[1],"restore original "+label)
				for i in row[3].size():
					check_eq(row[0].get_surface_override_material(i),row[3][i],"original material "+label)
			model.free()

func test_masonry_clearance_and_arch() -> void:
	var arch := E.Detail.mesh("sundial")
	var min_radius := INF
	var min_y := INF
	for p in arch.get_faces():
		min_radius = minf(min_radius,Vector2(p.x,p.y-.70).length())
		min_y = minf(min_y,p.y)
	check(min_radius>.78,"round opening obstructed")
	check(min_y>0.,"step surface obstructed")
	for i in 4:
		var bounds := E.Detail.mesh("karst"+str(i)).get_aabb()
		check(bounds.end.y>.4 and bounds.position.y> -3.5,"pendants intersect ceiling and leave passage")
	var tex: Texture2D = load("res://assets/models/ember/beds.res")
	check_eq(tex.get_width(),1024,"height map resolution")
	check(tex.get_image().has_mipmaps(),"terrain filtering")
