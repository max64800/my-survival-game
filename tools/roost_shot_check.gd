extends SceneTree
## F1366 (owner, Dec 12: 3 bolts at a hanging bat missed, the 4th hit): many real crossbow shots at the real sleeping
## bats in a world, from different distances and sides, each aimed at the middle of the bat's picture (like a player).
## Counts what each shot's line touched first, and whether the bat got hurt.
##   godot --audio-driver Dummy --path . --script res://tools/roost_shot_check.gd -- claude=bat_bolts seed=42
var main: Node
const DISTS := [3.0, 5.0, 8.0, 12.0, 16.0]
const SIDES := 8
const MAX_BATS := 12


func _init() -> void:
	main = (load("res://src/main.tscn") as PackedScene).instantiate()
	main.set("_saving", false)
	root.add_child.call_deferred(main)
	_run.call_deferred()


## The middle of the bat as you see it: the middle of the box round all its shown parts.
static func picture_box(b: Monster) -> AABB:
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in b.model.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree():
			continue
		var g := mi.global_transform * mi.get_aabb()
		box = g if first else box.merge(g)
		first = false
	return box


func _run() -> void:
	while not main.call("is_ready_to_play"):
		await process_frame
	for i in 120:
		await physics_frame
	var auth := GameAuthority.instance
	var ps: GameAuthority.PlayerState = auth.get_player(auth.local_peer_id())
	var dwarf: Dwarf = ps.node
	var mm: MonsterManager = auth.monsters
	var maker: CaveMaker = auth.world.maker
	ps.inventory.add_worn("crossbow_stone")  # (weapons are worn and drawn now, not picked from the hotbar)
	ps.weapon_drawn = true
	ps.inventory.add("bolt_stone", 999)
	for i in Inventory.HOTBAR_SIZE:
		if ps.inventory.get_slot(i).get("id", "") == "crossbow_stone":
			auth.request_select_slot(auth.local_peer_id(), i)
	print("RSC in hand: ", ps.selected_item())
	# Visit the caves one by one so their bats are there, keep each sleeping bat's hanging spot.
	var anchors := {}  # uid -> where it hangs
	for room in maker.rooms:
		if anchors.size() >= MAX_BATS:
			break
		dwarf.global_position = maker.find_floor(room.center.x, room.center.z, room.center.y) + Vector3.UP * 0.5
		for i in 90:
			await physics_frame
		for uid in mm.monsters:
			var m: Monster = mm.monsters[uid]
			if is_instance_valid(m) and m.data.get("roosts", false) and m.state == Monster.State.SLEEP and not anchors.has(uid):
				if anchors.size() < MAX_BATS:
					anchors[uid] = m.global_position
	print("RSC sleeping bats found: %d" % anchors.size())
	var tally := {shots = 0, hurt = 0, line_bat = 0, rock = 0, other = 0, nothing = 0, hidden = 0, wrong_bat = 0}
	var miss_lines := []
	for uid in anchors:
		var b: Monster = mm.get_monster(uid)
		if b == null:
			continue
		var anchor: Vector3 = anchors[uid]
		await _rehang(mm, anchors)
		var pic := picture_box(b)
		var cap := b._body_shape.global_position
		var h: float = (b._body_shape.shape as CapsuleShape3D).height
		print("RSC bat %d: feet %s | picture box %s .. %s (middle %s) | body capsule middle %s, %.2f m tall, r %.2f" % [uid,
			anchor.snapped(Vector3.ONE * 0.01), pic.position.snapped(Vector3.ONE * 0.01), pic.end.snapped(Vector3.ONE * 0.01),
			pic.get_center().snapped(Vector3.ONE * 0.01), cap.snapped(Vector3.ONE * 0.01), h, (b._body_shape.shape as CapsuleShape3D).radius])
		for d in DISTS:
			for k in SIDES:
				var a := k * TAU / SIDES + float(uid % 7) * 0.3
				var fl := maker.find_floor(anchor.x + cos(a) * d, anchor.z + sin(a) * d, anchor.y)
				if fl == Vector3.INF or maker.sdf_at(fl + Vector3.UP) <= 0.0 or anchor.y - fl.y > 25.0 or anchor.y - fl.y < 1.0:
					continue
				dwarf.global_position = fl + Vector3.UP * 0.2
				dwarf.velocity = Vector3.ZERO
				for i in 20:
					await physics_frame
				await _rehang(mm, anchors)
				b = mm.get_monster(uid)
				if b == null:
					break
				var target := picture_box(b).get_center()
				var cam := dwarf.camera
				# Can the player see the bat's middle at all from here? (rock in between: not a fair shot)
				var see := PhysicsRayQueryParameters3D.create(cam.global_position, target, World.TERRAIN_LAYER)
				if not dwarf.get_world_3d().direct_space_state.intersect_ray(see).is_empty():
					tally.hidden += 1
					continue
				cam.look_at(target)
				var q := PhysicsRayQueryParameters3D.create(cam.global_position, cam.global_position - cam.global_basis.z * Combat.BOLT_MAX)
				q.collision_mask = DwarfFight.BOLT_MASK
				q.exclude = [dwarf.get_rid()]
				var hit := dwarf.get_world_3d().direct_space_state.intersect_ray(q)
				var c: Object = hit.get("collider")
				var hit_uid := MonsterManager.uid_of(c)
				var what := "nothing"
				if hit_uid == uid:
					what = "line_bat"
				elif hit_uid >= 0:
					what = "wrong_bat"
				elif c is CollisionObject3D and ((c as CollisionObject3D).collision_layer & World.TERRAIN_LAYER) != 0:
					what = "rock"
				elif c != null:
					what = "other:%s:%s" % [c.get_class(), (c as Node).name if c is Node else ""]
				else:
					var rq := PhysicsRayQueryParameters3D.create(q.from, q.to, World.TERRAIN_LAYER)
					what = "nothing" if dwarf.get_world_3d().direct_space_state.intersect_ray(rq).is_empty() else "rock"
				if c != null and what.begins_with("other") and c.get_class().contains("Voxel"):
					what = "rock"
				tally[what] = tally.get(what, 0) + 1
				var hp0 := b.hp
				dwarf.fight.reload_left = 0.0
				dwarf.fight.loaded = true
				dwarf.fight._shoot(true)
				for i in 2:
					await physics_frame
				var hurt := is_instance_valid(b) and b.hp < hp0
				tally.shots += 1
				if hurt:
					tally.hurt += 1
				else:
					var p: Vector3 = hit.get("position", Vector3.INF)
					miss_lines.append("RSC MISS bat %d d=%.0f side %d: cam %s aim %s | line first touches %s (%s) at %s, %.1f m from the aim point" % [uid, d, k,
						cam.global_position.snapped(Vector3.ONE * 0.1), target.snapped(Vector3.ONE * 0.01), str(c), what,
						p.snapped(Vector3.ONE * 0.01), p.distance_to(target) if p.is_finite() else -1.0])
	for l in miss_lines.slice(0, 40):
		print(l)
	print("RSC TALLY ", tally)
	print("RSC_END")
	quit()


## Every found bat back on its hook, asleep, with lots of health (so one bolt never kills it and every shot is fair).
func _rehang(mm: MonsterManager, anchors: Dictionary) -> void:
	for uid in anchors:
		var m: Monster = mm.get_monster(uid)
		if m == null or not is_instance_valid(m):
			continue
		m.hp = 100000.0
		m.state = Monster.State.SLEEP
		m.target_peer = 0
		m.velocity = Vector3.ZERO
		m.global_position = anchors[uid]
	for i in 3:
		await process_frame
	for uid in anchors:
		var m: Monster = mm.get_monster(uid)
		if m and is_instance_valid(m):
			m.global_position = anchors[uid]
	await physics_frame
