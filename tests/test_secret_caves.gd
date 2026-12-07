extends TestCase
## Secret tunnels with loot (owner, Dec 4, F108, layout 25): about 4 cracked walls per world, a stone plug that takes
## 3 hits and then falls all at once, a short way behind it to a hidden cave with an old chest or ore.
## Worlds take about a minute to plan, so each seed is made once and shared.

const SEEDS := [42, 7]
static var _made := {}


func _maker(sd: int) -> CaveMaker:
	if CaveMaker.layout < 25:
		return null
	if not _made.has(sd):
		_made[sd] = CaveMaker.new(sd)
	return _made[sd]


## Owner's choice: about 4 per world, a mix of chests and ore.
func test_about_four_cracked_walls_per_world() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var kinds := {}
		for sc in m.secrets:
			kinds[sc.reward] = int(kinds.get(sc.reward, 0)) + 1
		print("        seed %d: %d cracked walls %s" % [sd, m.secrets.size(), kinds])
		check(m.secrets.size() >= 3 and m.secrets.size() <= SecretCaves.COUNT, "seed %d: 3-4 cracked walls (got %d)" % [sd, m.secrets.size()])
		check(kinds.has("chest") and kinds.has("ore"), "seed %d: some chests and some ore (%s)" % [sd, kinds])
		for a in m.secrets:
			for b in m.secrets:
				if a.id < b.id:
					check((a.door as Vector3).distance_to(b.door) >= SecretCaves.APART, "seed %d: cracked walls %d and %d far apart" % [sd, a.id, b.id])


## The plug is plain rock (3 hits with a stone pickaxe), with open tunnel in front and an open way behind it.
func test_the_plug_is_rock_and_the_way_behind_is_open() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		for sc in m.secrets:
			var dir: Vector3 = sc.dir
			var fy: float = sc.floor_y
			var door: Vector3 = sc.door
			var at := Vector3(door.x, fy + SecretCaves.DOOR_Y, door.z)
			check(m.sdf_at(sc.plug_c) < 0.0, "seed %d wall %d: the plug is rock" % [sd, sc.id])
			check(m.sdf_at(at - dir * 1.2) > 0.0, "seed %d wall %d: you can stand in front of it" % [sd, sc.id])
			var mat := m.material_at(Vector3i((sc.plug_c as Vector3).round()))
			check(mat == Mat.STONE or mat == Mat.SPORESTONE, "seed %d wall %d: the plug is plain rock (got %s)" % [sd, sc.id, Mat.NAMES.get(mat, mat)])
			check_eq(Mat.hits_needed(Mat.STONE, Items.dig_power("pickaxe_stone")), 3, "stone takes 3 hits with a stone pickaxe")
			# the way: open at chest height from just behind the plug to the hidden cave
			var ta: Vector3 = sc.ta
			var tb: Vector3 = sc.tb
			var shut := 0
			for k in 11:
				var q := ta.lerp(tb, k / 10.0)
				q.y = lerpf(fy, float(sc.room_floor), k / 10.0) + 1.1
				if m.sdf_at(q) <= 0.0:
					shut += 1
			check(shut == 0, "seed %d wall %d: the way behind is open (%d spots of rock)" % [sd, sc.id, shut])
			var rc: Vector3 = sc.room_c
			check(m.sdf_at(Vector3(rc.x, float(sc.room_floor) + 1.2, rc.z)) > 0.0, "seed %d wall %d: the hidden cave is open" % [sd, sc.id])


## No gap round the plug: the hidden cave can't be seen or reached from the tunnel until the wall is broken.
func test_no_way_round_the_plug() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		for sc in m.secrets:
			var dir: Vector3 = sc.dir
			var side := dir.cross(Vector3.UP).normalized()
			var leaks := 0
			for ax in [0.0, 0.6, 1.2]:  # (the plug's inner part: its front 0.3 m may be air where the wall bulges)
				for ang in 12:
					var o := side.rotated(dir, ang * TAU / 12.0)
					for rad in [0.0, 1.0, 2.0, 3.0]:
						var q: Vector3 = (sc.plug_c as Vector3) + dir * (ax - 0.3) + o * rad
						if m.sdf_at(q) > 0.0:
							leaks += 1
			check(leaks == 0, "seed %d wall %d: solid all round the plug (%d air spots)" % [sd, sc.id, leaks])


## Placement rule: every cracked wall and hidden cave keeps clear of ruins, dungeons, the old road, mineshafts,
## bridges, the start hall and its tunnel.
func test_cracked_walls_keep_clear_of_built_things() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		for sc in m.secrets:
			var spots: Array[Vector3] = [sc.door, sc.plug_c, sc.ta, (sc.ta as Vector3).lerp(sc.tb, 0.5), sc.tb, sc.room_c]
			for q in spots:
				var hit := ""
				for z in m.reserved:
					var c: Vector3 = z.pos
					if q.y > c.y - 1.5 and q.y < c.y + float(z.h) + 6.0 and Vector2(q.x - c.x, q.z - c.z).length() < float(z.r) + 3.0:
						hit = "a ruin's ground"
				for d in m.dungeons:
					if DungeonMap.covers(d, q, 4.0):
						hit = "a dungeon"
				if m.on_trail(q, 1.5):
					hit = "the old road"
				if m.in_mineshaft(q, 2.0):
					hit = "a mineshaft"
				if m.on_bridge(q, 2.0):
					hit = "a bridge"
				if m.in_start_safe(q):
					hit = "the start"
				for p in m.pois:
					if (p.pos as Vector3).distance_to(q) < 8.0:
						hit = "a place (%s)" % p.type
				check(hit == "", "seed %d wall %d: %s is clear of %s" % [sd, sc.id, q, hit])


## Things the world grows (boulders, roots, crystals) keep off the face and the way: is_reserved says so.
func test_growers_keep_off_the_face_and_the_way() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		for sc in m.secrets:
			var dir: Vector3 = sc.dir
			var door: Vector3 = sc.door
			var front := Vector3(door.x, float(sc.floor_y) + 0.2, door.z) - dir * 1.2
			check(m.is_reserved(front), "seed %d wall %d: nothing grows in front of the face" % [sd, sc.id])
			check(m.is_reserved((sc.ta as Vector3).lerp(sc.tb, 0.5)), "seed %d wall %d: nothing grows on the way" % [sd, sc.id])
			check(m.is_reserved(SecretCaves.chest_spot(sc) + Vector3.UP * 0.3, 0.3), "seed %d wall %d: nothing grows on the chest's spot" % [sd, sc.id])
