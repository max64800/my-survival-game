extends SceneTree
const Gear=preload("res://src/art/tier_gear.gd")
const DEST="res://assets/icons/equipment/"

func _initialize() -> void:
	run.call_deferred()

# Foreshorten long shafts for the hotbar, leaving the head at full scale.
func icon_mesh(mesh:ArrayMesh,kind:String) -> ArrayMesh:
	var a:=mesh.surface_get_arrays(0)
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	if kind in ["spear","mace_2h","axe_2h","pickaxe","axe","mace","sword"]:
		var long:=kind in ["spear","mace_2h","axe_2h"]
		var neck:=.79 if kind=="axe_2h" else (.99 if long else (.18 if kind=="sword" else .36))
		for i in v.size():
			var p:=v[i]
			p.y-=minf(p.y,neck)*(.68 if long else .35)
			if kind=="sword":p.y*=.985
			if v[i].y<neck:p.x*=1.18 if kind!="axe" else 1.
			v[i]=p
	a[Mesh.ARRAY_VERTEX]=v
	var result:=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	result.surface_set_material(0,mesh.surface_get_material(0))
	return result

func run() -> void:
	var path:=OS.get_environment("ICON_OUT")
	DirAccess.make_dir_recursive_absolute(path)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	var vp:=SubViewport.new()
	vp.size=Vector2i(896,896)
	vp.transparent_bg=true
	vp.own_world_3d=true
	vp.msaa_3d=Viewport.MSAA_4X
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam:=Camera3D.new()
	vp.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d5e2ff")
	env.ambient_light_energy=.81
	cam.environment=env
	for i in 2:
		var light:=DirectionalLight3D.new()
		light.light_color=Color("ffe6cf" if i==0 else "b7d9ff")
		light.light_energy=2.85 if i==0 else 3.25
		light.rotation_degrees=Vector3(-40,-34,0) if i==0 else Vector3(-27,121,0)
		light.shadow_enabled=i==0
		light.directional_shadow_max_distance=10.
		vp.add_child(light)
	for kind:String in Gear.TYPES:
		var selected:=OS.get_environment("GEAR_KIND")
		if not selected.is_empty() and kind!=selected: continue
		if OS.get_environment("EDGE_ONLY")=="1" and kind not in ["pickaxe","axe","axe_2h"]: continue
		for tier:String in Gear.tiers(kind):
			var id:=kind+"_"+tier
			var obj:=Gear.make(id)
			var mi:=obj.get_child(0) as MeshInstance3D
			mi.mesh=icon_mesh(mi.mesh,kind)
			vp.add_child(obj)
			if kind!="shield":obj.rotation.z=-.74 if kind!="axe" else -.46
			if kind=="crossbow":obj.rotate_x(-.63)
			var box:=mi.global_transform*mi.get_aabb()
			var center:=box.get_center()
			cam.position=center+Vector3(1.1,.85,5.)
			cam.look_at(center)
			var extent:=cam.global_transform.affine_inverse()*box
			cam.size=maxf(extent.size.x,extent.size.y)*1.03
			await process_frame
			await RenderingServer.frame_post_draw
			var img:=vp.get_texture().get_image()
			var rect:=img.get_used_rect()
			assert(rect.has_area() and rect.position.x>0 and rect.position.y>0 and rect.end.x<896 and rect.end.y<896,id)
			img=img.get_region(rect)
			var scale:=240./maxi(rect.size.x,rect.size.y)
			img.resize(roundi(rect.size.x*scale),roundi(rect.size.y*scale),Image.INTERPOLATE_LANCZOS)
			var canvas:=Image.create_empty(256,256,false,Image.FORMAT_RGBA8)
			var pos:=(Vector2i(256,256)-img.get_size())/2
			var ink:=img.duplicate() as Image
			for y in ink.get_height():
				for x in ink.get_width():
					ink.set_pixel(x,y,Color(.09,.048,.04,ink.get_pixel(x,y).a*.77))
			for i in 12:
				canvas.blend_rect(ink,Rect2i(Vector2i.ZERO,img.get_size()),pos+Vector2i(Vector2.from_angle(TAU*i/12.)*4.)+Vector2i(0,2))
			canvas.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),pos)
			canvas.fix_alpha_edges()
			canvas.save_png(path.path_join(id+".png"))
			canvas.generate_mipmaps()
			var err:=ResourceSaver.save(ImageTexture.create_from_image(canvas),DEST+id+".res",ResourceSaver.FLAG_COMPRESS)
			assert(err==OK)
			obj.free()
	print("ICONS_OK")
	quit()
