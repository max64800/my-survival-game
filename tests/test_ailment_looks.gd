extends TestCase
## F461: you can see poison, fire and frost on a creature or another dwarf, on every computer.


## A stand-in body: a 1 m box to put the looks on.
func _body() -> Node3D:
	var b := Node3D.new()
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.8, 1.0, 0.8)
	mi.mesh = box
	mi.position = Vector3.UP * 0.5
	b.add_child(mi)
	tree.root.add_child(b)
	return b


func test_looks_follow_the_ailments() -> void:
	var a := Ailments.new()
	check(AilmentLooks.looks_of(a).is_empty(), "nothing on it: no looks")
	a.add("poison", 200)
	check_eq(AilmentLooks.looks_of(a), {"poison": 2}, "2 poison stacks")
	a.add("burn", 100)
	check_eq(AilmentLooks.looks_of(a), {"poison": 2, "burn": 1}, "burning too")
	for i in 5:
		a.add("chill", 100)
	check(AilmentLooks.looks_of(a).has("frozen"), "5 chill stacks: frozen")
	check(not AilmentLooks.looks_of(a).has("burn"), "frost put the fire out")


func test_flames_ice_and_bubbles_go_on_and_come_off() -> void:
	var b := _body()
	var l := AilmentLooks.apply(b, {"burn": 1})
	check(l != null and l._parts.has("burn") and l._parts.burn[1] is Fire, "burning: small flames on it")
	check_near(l._box.size.y, 1.0, 0.05, "it measured the body (1 m tall)")
	AilmentLooks.apply(b, {"chill": 2})
	await tree.process_frame
	check(not l._parts.has("burn"), "the fire went out")
	var crust: Node3D = l._parts.frost[1]
	check_eq(crust.find_children("*", "MeshInstance3D", false, false).size(), 6, "2 chill stacks: 6 ice shards")
	var mi: MeshInstance3D = b.get_child(0)
	check(mi.material_overlay == l._tint, "a cold tint on its body")
	var chill_a := l._tint.albedo_color.a
	AilmentLooks.apply(b, {"frozen": 1})
	await tree.process_frame
	crust = l._parts.frost[1]
	check(crust.find_children("*", "MeshInstance3D", false, false).size() > 6, "frozen: a thick ice crust")
	check(l._tint.albedo_color.a > chill_a, "frozen is icier than chilled")
	mi.material_overlay = null  # a hit flash took the slot...
	l._process(AilmentLooks.TINT_EVERY + 0.01)
	check(mi.material_overlay == l._tint, "...the frost tint comes back after it")
	AilmentLooks.apply(b, {"poison": 3})
	await tree.process_frame
	check(l._parts.has("poison") and not l._parts.has("frost"), "poisoned: green bubbles, the ice is gone")
	check(mi.material_overlay == l._tint and l._tint.albedo_color.g > l._tint.albedo_color.b, "the cold tint turned sickly green")
	var many: int = l._parts.poison[1].get_child(0).amount
	AilmentLooks.apply(b, {"poison": 1})
	check(l._parts.poison[1].get_child(0).amount < many, "fewer bubbles with fewer stacks")
	AilmentLooks.apply(b, {})
	await tree.process_frame
	check(b.get_node_or_null(AilmentLooks.NODE_NAME) == null and mi.material_overlay == null, "all gone: the looks and the tint are taken off")
	b.queue_free()


func test_network_looks_are_cleaned() -> void:
	check_eq(AilmentLooks.clean({"poison": 99, "burn": 1, "lava": 3, "chill": -2}), {"poison": 3, "burn": 1, "chill": 1},
		"a friend's computer can't send odd kinds or huge stacks")


func test_host_tells_everyone_about_a_burning_creature_and_a_poisoned_friend() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	var world := World.new()
	root.add_child(world)
	world.setup(42)
	var auth := GameAuthority.new()
	auth.world = world
	auth.drops_root = Node3D.new()
	root.add_child(auth.drops_root)
	auth.stations_root = Node3D.new()
	root.add_child(auth.stations_root)
	root.add_child(auth)
	var me := Node3D.new()
	root.add_child(me)
	me.global_position = world.maker.cavern_spawn
	auth.add_player(1, me)
	var friend := _body()
	friend.reparent(root)
	auth.add_player(7, friend)
	var uid: int = auth.monsters._next_uid
	auth.monsters._ev_spawn(uid, "cave_spider", me.global_position + Vector3(3, 0.3, 0), false, 0)
	var m: Monster = auth.monsters.get_monster(uid)
	check(m != null, "a creature to set on fire")
	if m:
		m.add_buildup("burn", Ailments.FULL)
		auth.monsters.monster_ailments(m)
		var l := m.get_node_or_null(AilmentLooks.NODE_NAME) as AilmentLooks
		check(l != null and l.looks == {"burn": 1}, "the host sent it: the creature burns on every computer")
		m.ailments.clear()
		auth.monsters.monster_ailments(m)
		await tree.process_frame
		check(m.get_node_or_null(AilmentLooks.NODE_NAME) == null, "the fire is out on every computer too")
	auth.monsters._ev_dwarf_ailments(7, {"poison": 2, "burn": 1})
	var fl := friend.get_node_or_null(AilmentLooks.NODE_NAME) as AilmentLooks
	check(fl != null and fl.looks == {"burn": 1}, "a burning friend shows flames (no poison bubbles on dwarves: F1208)")
	auth.monsters._ev_dwarf_ailments(1, {"burn": 1})
	check(me.get_node_or_null(AilmentLooks.NODE_NAME) != null, "our own dwarf burns too (the camera is behind him)")
	root.queue_free()


## F1208 (owner, Dec 8): no poison bubbles on a dwarf; fire and frost still show, and creatures keep their poison look.
func test_dwarves_show_no_poison_bubbles() -> void:
	check_eq(MonsterManager.dwarf_looks({"poison": 3}), {}, "poison alone: nothing on the dwarf")
	check_eq(MonsterManager.dwarf_looks({"poison": 2, "burn": 1}), {"burn": 1}, "burning still shows")
	check_eq(AilmentLooks.clean({"poison": 2}), {"poison": 2}, "(creatures keep it)")


## F1279 (owner, Dec 8: the icicles round you need a new look; you picked hanging icicles): on a dwarf's bones they hang
## straight down from his shoulders, arms, helmet and back, stuck to those bones so they move along with him.
func test_icicles_hang_off_a_dwarfs_bones() -> void:
	var g := KingsGuard.new(3)
	tree.root.add_child(g)
	for i in 3:
		await tree.process_frame
	var l := AilmentLooks.apply(g, {"chill": 2})
	await tree.process_frame
	var crust: Node3D = l._parts.frost[1]
	var ice: Array = crust.find_children("*", "MeshInstance3D", true, false)
	check_eq(ice.size(), 6, "2 chill stacks: 6 icicles")
	var on_bones := 0
	var down := 0
	for mi: MeshInstance3D in ice:
		if mi.get_parent() is BoneAttachment3D:
			on_bones += 1
		var att := mi.get_parent() as BoneAttachment3D
		var sk: Skeleton3D = g.find_children("*", "Skeleton3D", true, false)[0]
		var standing := AilmentLooks._pose_built(sk, sk.find_bone(att.bone_name)) * mi.transform
		if standing.basis.y.normalized().dot(Vector3.UP) > 0.9:
			down += 1  # (its tip is its -Y: straight down when he stands, a little tilted)
	check_eq(on_bones, 6, "each stuck to a bone")
	check_eq(down, 6, "each hangs down when he stands")
	AilmentLooks.apply(g, {"frozen": 1})
	await tree.process_frame
	check(l._parts.frost[1].find_children("*", "MeshInstance3D", true, false).size() >= 20, "frozen: a thick fringe")
	g.free()


func test_a_burning_dwarf_has_flames_on_his_body() -> void:
	# F1294: flames sit on his back, shoulders and arms and stay upright, not one fire at his feet.
	var g := KingsGuard.new(3)
	tree.root.add_child(g)
	for i in 3:
		await tree.process_frame
	var l := AilmentLooks.apply(g, {"burn": 1})
	await tree.process_frame
	await tree.process_frame
	var fires: Array = l._parts.burn[1].find_children("*", "Fire", true, false)
	check(fires.size() >= 6, "flames in several spots (got %d)" % fires.size())
	var bones := {}
	var upright := 0
	for f: Node3D in fires:
		if f.get_parent() is BoneAttachment3D:
			bones[(f.get_parent() as BoneAttachment3D).bone_name] = true
		if f.global_basis.y.normalized().dot(Vector3.UP) > 0.99:
			upright += 1
	check(bones.size() >= 4, "on at least 4 different bones (got %d)" % bones.size())
	check_eq(upright, fires.size(), "every flame burns straight up")
	g.free()
