extends TestCase


class TrapRoom extends DungeonBuild:
	func _ready() -> void:
		set_physics_process(false)
		mine = MineTraps.new()
		mine.db = self
		add_child(mine)

	func _break(_id: int) -> void:
		pass


class TestHost extends GameAuthority:
	var hurt_ids := []

	func _ready() -> void:
		set_physics_process(false)
		set_process(false)

	func hurt(peer_id: int, _amount: float, _buildup: Dictionary = {}) -> void:
		hurt_ids.append(peer_id)

	func tell(_peer_id: int, _text: String) -> void:
		pass


func test_spikes_survive_departures_during_delay() -> void:
	var db := TrapRoom.new()
	var host := TestHost.new()
	tree.root.add_child(db)
	tree.root.add_child(host)
	db.things[10] = {kind = "chest_spikes", xform = Transform3D.IDENTITY}
	for pid in [1, 2, 3]:
		var ps := GameAuthority.PlayerState.new()
		ps.node = Node3D.new()
		host.add_child(ps.node)
		host.players[pid] = ps
	db.mine._fire_spikes(10, host)
	host.players[2].node.free()
	host.players.erase(3)
	await tree.create_timer(0.25).timeout
	check_eq(host.hurt_ids, [1], "only a player still on the floor takes damage")
	db.mine._fire_spikes(10, host)
	host.free()
	await tree.create_timer(0.25).timeout
	db.free()


func test_traps_added_after_first_query() -> void:
	var db := TrapRoom.new()
	tree.root.add_child(db)
	var mine := db.mine
	check_eq(mine.spikes_near(Vector3.ZERO), -1, "empty room")
	db.things[1] = {kind = "door"}
	db.things[2] = {kind = "chest_spikes", centre = Vector3.ZERO, prop = {group = "south"}}
	check_eq(mine.spikes_near(Vector3.ZERO), 2, "query before physics")
	db.things[3] = {kind = "chest_spikes", centre = Vector3.RIGHT, prop = {group = "south"}}
	db.things[4] = {kind = "chest_spikes", centre = Vector3.LEFT, prop = {group = "north"}}
	db.things[5] = {kind = "press", xform = Transform3D.IDENTITY, press_t = 0.0}
	mine._clock = MineTraps.PRESS_WAIT + MineTraps.PRESS_SLAM * 0.9
	check(mine.press_creature(Vector3.ZERO), "new press affects creatures")
	check(not mine.press_creature(Vector3.RIGHT * 10), "outside the press")
	check_eq(mine.spike_group(2), [2, 3], "original order and group isolation")
	check_eq(mine._host_ids, [2, 3, 4, 5], "door excluded from player checks")
	db.free()


func test_swing_frame_matches_original_contacts() -> void:
	var mine := MineTraps.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var checked := 0
	var changed := 0
	for sw: Dictionary in MineTraps.SWINGS.values():
		var xf := Transform3D(Basis(Vector3.UP, 1.14).scaled(Vector3.ONE * 1.2), Vector3(-121, 5, 243))
		var th := {sw = sw, xform = xf}
		for deg in [-55.0, -12.0, 0.0, 12.0, 55.0]:
			var center := mine.ball_at(th, deg)
			var frame := mine._swing_frame(th, deg)
			for i in 200:
				var mid := center + Vector3(rng.randf_range(-2, 2), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
				var extra := 0.2 if i % 2 else 0.0
				var expected := mid.distance_to(center) < float(sw.hit) + extra
				if sw.has("half"):
					var pivot: Vector3 = sw.pivot
					var q := xf.affine_inverse() * mid
					var off := pivot + Basis(Vector3.RIGHT, deg_to_rad(-deg)) * (q - pivot) - (sw.ball as Vector3)
					expected = absf(off.x) < float(sw.half) + extra and Vector2(off.y, off.z).length() < float(sw.hit) + extra
				if expected != MineTraps._swing_contact(frame, mid, sw.hit, sw.get("half", -1), extra):
					changed += 1
				checked += 1
	print("SWING contacts ", checked, " changed ", changed)
	check_eq(changed, 0, "same player and creature contact results")
	mine.free()


func test_queries_across_dungeon_plans() -> void:
	var db := TrapRoom.new()
	tree.root.add_child(db)
	var mine := db.mine
	var wires := 0
	var spikes := 0
	var expected_movers := []
	for index in DungeonMap.MAPS.size():
		var map: Dictionary = DungeonMap.MAPS[index]
		var d := DungeonMap.place(map, Vector3(250 * index, 0, 0), 1, 0.0)
		var first := db.things.size()
		for p in DungeonBuild.load_plan(map.id).props:
			var kind := DungeonBuild.thing_kind(p)
			if kind == "":
				continue
			var t := DungeonBuild._xform(d, p.pos, float(p.yaw), float(p.get("scale", 1)), 0)
			var id := db.things.size()
			db.things[id] = {kind = kind, prop = p, xform = t, centre = t.origin}
			if kind in MineTraps.MOVERS:
				expected_movers.append(id)
		mine._ensure_ids()
		check_eq(mine._ids, expected_movers, "all original movers in order after " + map.id)
		for i in range(first, db.things.size()):
			var th: Dictionary = db.things[i]
			if th.kind in ["tripwire", "plate"]:
				var closest := -1
				var reach := 4.5 + float(th.prop.get("stretch", 0.0)) * 0.5 if th.kind == "tripwire" else 6.0
				for j in db.things:
					var obj: Dictionary = db.things[j]
					var dist: float = obj.centre.distance_to(th.centre)
					if obj.kind == "dart_wall" and dist < reach:
						closest = j
						reach = dist
				check_eq(mine._dart_of(i), closest, "same dart wall for " + map.id)
				wires += 1
			if th.kind == "chest_spikes":
				var first_hit := -1
				for j in db.things:
					if db.things[j].kind == "chest_spikes" and db.things[j].centre.distance_to(th.centre) < 2.5:
						first_hit = j
						break
				check_eq(mine.spikes_near(th.centre), first_hit, "same spike floor for " + map.id)
				spikes += 1
	print("TRAP wires and plates ", wires, " spike floors ", spikes, " triggers ", mine._host_ids.size())
	check(wires > 0 and spikes > 0, "both query types covered")
	db.free()
