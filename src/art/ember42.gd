extends Node3D
## Local visual experiment. All positions in this study are for the original layout 31.
const TOWER := Vector3(5.799026, -41.51268, 53.41805)
const ROOT := Vector3(-12.36257, -42.06005, 74.84485)
const DOOR := TOWER + Vector3(0, 1, 3.7321)
var material: ShaderMaterial
var room: Dictionary
var enabled := true
var original_title: String
var door: Node3D
var hearth: Node3D
var grove: Node3D
var trees: Node
var title_time := 0.0

static func accepts(sd: int, layout: int, dungeon: bool, center: Vector3) -> bool:
	return sd == 42 and layout == 31 and not dungeon and center.distance_to(TOWER + Vector3(0,6.8,9)) < 0.05

func setup(world: World, pillars: RootPillars) -> void:
	name = "Ember42"
	material = world._rock_mat
	material.set_shader_parameter("ember_tracks",preload("res://assets/models/ember/trail.res"))
	material.set_shader_parameter("ember_beds",preload("res://assets/models/ember/beds.res"))
	room = world.maker.rooms[0]
	trees = pillars
	world.add_child(self)
	original_title = ProjectSettings.get_setting("application/config/name")
	hearth = Node3D.new()
	add_child(hearth)
	hearth.visible = false
	# A low key through the threshold and a weaker reflection from the broken gallery.
	_light(hearth, TOWER + Vector3(-0.62,2.02,2.88), Color("ffac5c"), 3.8, 5.7, true)
	_light(hearth, TOWER + Vector3(1.45,4.32,1.78), Color("f7b875"), 1.32, 3.75)
	grove = Node3D.new()
	add_child(grove)
	# Rake the existing bark from the side. Leave the front to the dwarf's lantern.
	_light(grove, ROOT + Vector3(2.7,3.35,3.15), Color("ffbf78"), 2.65, 7.1, true)
	_light(grove, ROOT + Vector3(-0.5,2.2,-4.18), Color("a9e3ad"), 1.3, 5.1)
	_landscape(world)
	get_tree().node_added.connect(_watch)
	_apply(true)

func _watch(n: Node) -> void:
	if n is Monster: _track.call_deferred(n)
	if n is PieceNode and not n.ghost and n.piece in ["doorway","pillar"]:
		_locate.call_deferred(n)

func _locate(n: Node3D) -> void:
	if not is_instance_valid(n) or not n.is_inside_tree() or n.family != "cut_stone": return
	if n.piece == "doorway" and n.global_position.distance_to(DOOR) < .15:
		door = n
	elif n.piece == "pillar":
		var offset := n.global_position - TOWER
		if absf(absf(offset.x)-2.6967)>.025 or absf(offset.z-2.6967)>.025 or absf(offset.y-1.)>.025: return
		var face := Detail.relief(self,"warden0" if offset.x<0 else "warden1",1,24.)
		face.global_position = n.global_position
		face.rotation.y = signf(offset.x)*PI*.25
		n.tree_exiting.connect(face.queue_free,CONNECT_ONE_SHOT)

func _light(holder: Node3D, at: Vector3, tint: Color, energy: float, radius: float, shadows := false) -> void:
	var l := OmniLight3D.new()
	holder.add_child(l)
	l.global_position = at
	l.light_color = tint
	l.light_energy = energy
	l.omni_range = radius
	l.omni_attenuation = 1.65
	l.light_volumetric_fog_energy = 0.23
	l.shadow_enabled = shadows and GraphicsSettings.preset not in ["potato","low"]
	l.shadow_normal_bias = 0.032
	l.light_size = 0.18 if l.shadow_enabled else 0.0
	l.distance_fade_enabled = true
	l.distance_fade_begin = 24.0
	l.distance_fade_length = 6.0
	l.distance_fade_shadow = 19.0

func _apply(on: bool) -> void:
	enabled = on
	if is_inside_tree():
		_creatures()
		_depth(0.)
	visible = on
	material.set_shader_parameter("ember_center", room.center)
	material.set_shader_parameter("ember_extent", room.radii if on else Vector3.ZERO)
	RenderingServer.global_shader_parameter_set("ember_keep", Vector4(TOWER.x,TOWER.y,TOWER.z,1.0) if on else Vector4.ZERO)

func _process(delta: float) -> void:
	_depth(delta)
	refresh -= delta
	if refresh <= 0:
		Detail.collect()
		_creatures()
		refresh = .21
	hearth.visible = is_instance_valid(door) and door.is_inside_tree()
	var tree: Dictionary = trees._trees.get(2, {})
	grove.visible = tree.get("stage", "") == "tree" and tree.bottom.distance_to(ROOT) < 0.05
	if title_time > 0:
		title_time -= delta
		if title_time <= 0: DisplayServer.window_set_title(original_title)

func _input(e: InputEvent) -> void:
	if comparing: return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_BRACKETRIGHT:
		get_viewport().set_input_as_handled()
		_pair()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_BRACKETLEFT:
		_apply(not enabled)
		get_viewport().set_input_as_handled()
		title_time = 3.0
		DisplayServer.window_set_title("Seed 42   /   " + ("Ember" if enabled else "Original"))

func _exit_tree() -> void:
	enabled = false
	if material: material.set_shader_parameter("ember_extent",Vector3.ZERO)
	RenderingServer.global_shader_parameter_set("ember_keep",Vector4.ZERO)
	if title_time > 0: DisplayServer.window_set_title(original_title)

var comparing := false
func _pair() -> void:
	if comparing or DisplayServer.get_name() == "headless": return
	var dest := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("ember_shots="): dest = arg.trim_prefix("ember_shots=")
	if dest.is_empty(): return
	var folder := dest.path_join(Time.get_datetime_string_from_system().replace(":", "-")+"-"+str(Time.get_ticks_msec()))
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		push_error("Could not create comparison folder")
		return
	comparing = true
	var was_on := enabled
	var tree := get_tree()
	var paused := tree.paused
	tree.paused = true
	var ok := true
	for setting in [false,true]:
		_apply(setting)
		for i in 10: await RenderingServer.frame_post_draw
		var filename := "After.png" if setting else "Before.png"
		var shot := get_viewport().get_texture().get_image()
		if not shot or shot.save_png(folder.path_join(filename)) != OK: ok = false
	_apply(was_on)
	tree.paused = paused
	comparing = false
	title_time = 3.0
	DisplayServer.window_set_title("Saved comparison in Captures" if ok else "Capture failed")

# Borrow a subset of real mushroom sites, including their no-build, path and tree checks.
# Each patch owns its extra two batches, so the original digging and building callbacks
# remove the plants and rebuild from the remaining ground. Keep the dwarf's sight line clear.
const FOLIAGE := [preload("res://assets/models/cave/Bracken.res"),preload("res://assets/models/cave/Hartstongue.res")]

func undergrowth(pt: Dictionary, share: Array) -> void:
	var beds := [[],[]]
	var cells := {}
	for row in pt.xforms:
		for xf: Transform3D in row:
			var p := xf.origin
			if p.y > -38.8 or p.y < -43 or xf.basis.y.normalized().y < 0.92: continue
			var t := Vector2(p.x-TOWER.x,p.z-TOWER.z)
			var r := Vector2(p.x-ROOT.x,p.z-ROOT.z)
			var bank := r.length() > 4.5 and r.length() < 8.1
			var edge := t.length() > 6.8 and t.length() < 11.5
			if not bank and not edge: continue
			if (t.y > 0 and absf(t.x) < 3.15) or (r.x > 0 and absf(r.y+0.38*r.x) < 2.0): continue
			var cell := Vector2i(floori(p.x),floori(p.z))
			if cells.has(cell) or abs(hash(cell)) % 10 > 6: continue
			if sin(p.x*0.87+p.z*0.29)+cos(p.z*1.36-p.x*0.52) < -0.27: continue
			cells[cell]=true
			var species := 0 if (bank != (abs(hash(cell)) % 5 == 1)) else 1
			xf.basis = xf.basis.orthonormalized().scaled(Vector3.ONE * clampf(xf.basis.get_scale().x*0.59,0.65,1.18))
			beds[species].append(xf)
	for k in 2:
		var bed: Array = beds[k]
		if bed.is_empty() or share[0] <= 0: continue
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = FOLIAGE[k]
		batch.instance_count = bed.size()
		for i in bed.size(): batch.set_instance_transform(i,bed[i])
		batch.visible_instance_count = int(ceil(bed.size()*share[0]))
		var plants := MultiMeshInstance3D.new()
		plants.multimesh = batch
		plants.visibility_range_end = minf(20.0,share[1])
		plants.visibility_range_end_margin = 1.0
		plants.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if share[0]>.6 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(plants)
		pt.nodes.append(plants)
		# Keep dormant until the voxel collider is present. Large world batches can
		# finish long after the hero reaches this tiny bed, so give it a local queue.
		plants.visible = false
		nursery.append([plants,bed,0,0])

var nursery := []
func _root_bed() -> void:
	if nursery.is_empty() or not stone_world.terrain: return
	var job: Array = nursery.pop_front()
	if not is_instance_valid(job[0]) or job[0].is_queued_for_deletion(): return
	var plants: MultiMeshInstance3D = job[0]
	var bed: Array = job[1]
	var space := get_world_3d().direct_space_state
	var count := 0
	var missing := false
	for i in range(job[2],bed.size()):
		var xf: Transform3D = bed[i]
		if not stone_world.is_ready_at(xf.origin,2.0):
			missing = true
			break
		var fl := GroundSnap.floor_at(space,xf.origin,1.16,1.75)
		if fl == Vector3.INF:
			if job[3]<36:
				missing = true
				break
			xf.basis = Basis.IDENTITY.scaled(Vector3.ZERO)
		else:
			xf.origin.y = fl.y - .033
		plants.multimesh.set_instance_transform(i,xf)
		bed[i] = xf
		job[2] += 1
		count += 1
		if count==8: break
	if job[2]<bed.size():
		if missing: job[3]+=1
		nursery.append(job)
	else:
		if "embercheck" in OS.get_cmdline_user_args(): plants.set_meta("settled",bed)
		plants.visible = true

const Detail = preload("res://src/art/ember_detail.gd")
var dancers := {}
var refresh := 0.0
var pendants := []
var bark := {}
var sites := []
var stone_world: World
var carving: Node3D
var atmosphere: Ambience
var mood := 0.0
var probe_id := 0

func _landscape(world: World) -> void:
	stone_world = world
	Detail.prime()
	atmosphere = world.get_parent().get_node_or_null("Ambience") as Ambience
	carving = Detail.relief(hearth,"sundial",1,26.0)
	carving.global_position = DOOR
	world.changed.connect(_cut)
	world.ground_taken.connect(_cut)
	# Two broken ribbons of calcite along the sides. Clear centre preserves the ceiling stars.
	for i in 20:
		var bank := -1.0 if i < 10 else 1.0
		var k := i%10
		var p := TOWER + Vector3(bank*(7.5+2.5*sin(k*.76+bank)),4.7,-6.0+2.92*k)
		if p.distance_to(ROOT)>7.4:
			sites.append([p,i,0])

func _cut(center: Vector3,radius: float) -> void:
	for m in pendants.duplicate():
		if not is_instance_valid(m):
			pendants.erase(m)
		elif (m.global_transform*m.get_aabb()).grow(radius+.68).has_point(center):
			pendants.erase(m)
			m.queue_free()

func _vault(point: Vector3,i: int) -> bool:
	var query := PhysicsRayQueryParameters3D.create(point,point+Vector3.UP*19.0,World.TERRAIN_LAYER)
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(query)
	if hit.is_empty(): return false
	if hit.collider != stone_world.terrain and not hit.collider is VoxelTerrain: return true
	var at: Vector3 = hit.position
	var normal: Vector3 = hit.normal
	if normal.y > -.69 or at.y < TOWER.y+10.0: return true
	for trunk in trees.trunks():
		var diff := Vector2(at.x-trunk.p.x,at.z-trunk.p.z)
		if diff.length() < trunk.r + 2.4: return true
	# Check the entire hanging cluster has a ceiling behind it.
	var size := .78+.29*(.5+.5*sin(i*12.1))
	for offset in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var side: Vector3 = at + offset*size
		query.from = side-Vector3.UP*1.6
		query.to = side+Vector3.UP*1.5
		var edge := space.intersect_ray(query)
		if edge.is_empty() or edge.collider != hit.collider or edge.position.y > at.y+.96: return true
	var pendant := Detail.relief(self,"karst"+str(i%4),0,38.)
	pendant.global_position = at+Vector3.UP*.69
	pendant.rotation.y = 1.42+.42*sin(i*7.3)
	pendant.scale = Vector3(size,size*(1.+.45*cos(i*4.31)),size)
	pendants.append(pendant)
	return true

func _bark_mount(id: int,tree: Dictionary) -> void:
	var holder := Node3D.new()
	add_child(holder)
	bark[id] = holder
	var space := get_world_3d().direct_space_state
	var body: StaticBody3D = tree.body
	for j in range(12):
		var theta := float(j)*2.39+id*.87
		var dir := Vector3(cos(theta),0,sin(theta))
		var anchor: Vector3 = tree.bottom.lerp(tree.top,.22+.047*j)
		var query := PhysicsRayQueryParameters3D.create(anchor+dir*tree.width*.62,anchor,World.TERRAIN_LAYER)
		var hit := space.intersect_ray(query)
		if hit.is_empty() or hit.collider != body: continue
		if absf(hit.normal.y)>.63: continue
		var plant := Detail.relief(holder, "weeper" if (j>5 and id!=1) or id==0 else "conk"+str(id%2),2,21.)
		plant.global_position = hit.position
		plant.rotation.y = atan2(dir.x,dir.z)
		plant.scale *= .82+.29*cos(j*.71)
	# Only grow branches off the upper bark. Trace out from each fork so a rock
	# face, a pillar or the next trunk cannot occupy the heart of the new canopy.
	var placed := 0
	for j in range(18):
		if placed >= (2 if GraphicsSettings.preset in ["potato","low"] else 4): break
		var theta := id*1.16+j*2.39996
		var dir := Vector3(cos(theta),0,sin(theta))
		var axis: Vector3 = tree.bottom.lerp(tree.top,.46+.215*(.5+.5*cos(4.044*j)))
		var q := PhysicsRayQueryParameters3D.create(axis+dir*tree.width*.68,axis,World.TERRAIN_LAYER)
		var hit := space.intersect_ray(q)
		if hit.is_empty() or hit.collider!=body or hit.normal.dot(dir)<.73: continue
		var pt: Vector3 = hit.position
		var size := .81+.235*sin(theta*4.5)
		if pt.y<tree.bottom.y+3.5+size*2. or pt.y>tree.top.y-2.2: continue
		var clear := true
		for flank in [-.78,0.,.78]:
			var tip: Vector3 = pt+(dir*2.26+Vector3.UP*.87+dir.cross(Vector3.UP)*flank)*size
			q.from = pt+dir*.16
			q.to = tip
			if not space.intersect_ray(q).is_empty():
				clear = false
				break
			q.from = tip-Vector3.UP*2.4
			q.to = tip+Vector3.UP*1.2
			if not space.intersect_ray(q).is_empty():
				clear = false
				break
		if not clear: continue
		var arm := Detail.relief(holder,"bough"+str(id),2,29.)
		arm.global_position = pt-dir*.06-Vector3.UP*.14
		arm.rotation.y = atan2(dir.x,dir.z)
		arm.scale = Vector3.ONE*size
		placed+=1
	if holder.get_child_count()==0:
		holder.queue_free()
		bark.erase(id)

func _physics_process(_dt: float) -> void:
	if not enabled or not is_instance_valid(trees) or not is_instance_valid(stone_world): return
	probe_id += 1
	_root_bed()
	if probe_id%6==0:
		var id := floori(probe_id/6.)%3
		var tree: Dictionary = trees._trees.get(id,{})
		if tree.get("stage","")=="tree" and tree.bottom.distance_to(room.center) < 35.0:
			if not bark.has(id): _bark_mount(id,tree)
		elif bark.has(id):
			bark[id].queue_free()
			bark.erase(id)
	if sites.is_empty() or not stone_world.terrain or probe_id%3!=0: return
	var site: Array = sites.pop_front()
	var p: Vector3 = site[0]
	if not stone_world.is_ready_at(p+Vector3.UP*8,5):
		sites.append(site)
	elif not _vault(p,site[1]) and site[2]<48:
		site[2]+=1
		sites.append(site)

func _track(actor: Monster) -> void:
	if not is_instance_valid(actor) or not MonsterModel.CREATURE_ART.has(actor.kind) or not actor.model: return
	dancers[actor.get_instance_id()] = [actor,[],false]

func _creatures() -> void:
	var camera := get_viewport().get_camera_3d()
	for id in dancers.keys():
		var entry: Array = dancers[id]
		if not is_instance_valid(entry[0]) or not entry[0].is_inside_tree() or not is_instance_valid(entry[0].model):
			dancers.erase(id)
			continue
		var actor: Monster = entry[0]
		var pos := actor.global_position
		var near := camera == null or camera.global_position.distance_to(pos) < (18. if entry[2] else 15.)
		var on: bool = enabled and near and ((pos-room.center)/room.radii).length()<1.
		if on==entry[2]: continue
		if entry[1].is_empty():
			entry[1]=Detail.fit(actor.model, MonsterModel.CREATURE_ART[actor.kind])
		Detail.dress(entry[1],on)
		entry[2]=on

func _depth(dt: float) -> void:
	if not is_instance_valid(atmosphere) or not atmosphere.env: return
	var cam := get_viewport().get_camera_3d()
	if not cam: return
	var factor := 1.0-smoothstep(.78,1.02,((cam.global_position-room.center)/room.radii).length())
	if not enabled or atmosphere.dev_bright: factor = 0.0
	mood = move_toward(mood,factor,dt*2.4) if dt>0 else factor
	var env := atmosphere.env
	env.fog_density = lerpf(.012,.0155,mood) if env.volumetric_fog_enabled else lerpf(.02,.023,mood)
	env.volumetric_fog_density = lerpf(.022,.026,mood)
	env.volumetric_fog_anisotropy = lerpf(.5,.61,mood)
	env.ssao_radius = lerpf(1.2,.87,mood)
	env.ssao_intensity = lerpf(1.8,2.22,mood)
