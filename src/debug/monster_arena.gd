class_name MonsterArena
extends Node
## The Monster Arena (owner, Nov 23): a dev-only test place. A flat grey floor high above the cave with ONE of every
## creature standing still on it (they don't walk or attack, but you can hit, stun and kill them). F10 opens a little
## menu: "Reset" brings every creature back at full health (and clears the stone bodies of dead ones),
## "Fight back" lets them fight you for real, "Heal me" refills you.
## Dev builds only (DevMenu.enabled()): the start-menu button never shows in the game players get.
## F1306 (owner, Dec 9): the menu's right half summons ONE creature of any kind to fight you one-on-one (the grid is
## cleared first; "Back to the grid" brings everyone back), and a gear picker puts any weapon, shield or armour on you.

const ORIGIN := Vector3(0.0, 400.0, 0.0)  ## the middle of the floor
const SIZE := Vector2(72.0, 100.0)        ## floor width (x) and depth (z) (F1306: bigger, 48 creatures no longer fit on 64 x 44)
const COLUMNS := 8
const SPACING := 7.0
const ARENA_PACK := 900000                ## the pack number all arena creatures share (no cave room has it)

var _main: Node
var _mgr: MonsterManager
var _spots := {}     ## kind -> Vector3 (where its dummy stands)
var _uids := {}      ## kind -> uid of the one alive now (or missing)
var _fight_back := false
var _panel: PanelContainer
var _fight_button: Button
var _hp_slider: HSlider
var _hp_lock: CheckButton
var _hp_label: Label
var _god_button: Button
var _solo := ""      ## F1306: the kind summoned to fight one-on-one ("" = the grid of standing creatures)
var _enemy_list: ItemList
var _summon_label: Label
var _weapon_type: OptionButton
var _weapon_tier: OptionButton
var _shield_pick: OptionButton
var _armour_pick: OptionButton

## F1306 gear picker. Weapons in hotbar order (keys 2-7), every one made in each tier.
const WEAPON_TYPES := [["Sword", "sword"], ["Mace", "mace"], ["Spear", "spear"], ["Crossbow", "crossbow"],
	["Great axe", "axe_2h"], ["Great maul", "mace_2h"]]
const TIERS := [["Stone", "stone"], ["Copper", "copper"], ["Bronze", "bronze"], ["Silver", "silver"]]
const SHIELDS := [["No shield", ""], ["Wooden", "shield_stone"], ["Shell", "shield_shell"], ["Copper", "shield_copper"],
	["Bronze", "shield_bronze"], ["Silver", "shield_silver"]]
const ARMOURS := [["No armour", {}],
	["Leather", {head = "cap_leather", chest = "tunic_leather", legs = "trousers_leather", feet = "boots_leather"}],
	["Studded", {head = "cap_studded", chest = "jerkin_studded", legs = "leggings_studded", feet = "boots_studded"}],
	["Shell", {head = "helm_shell", chest = "plate_shell", legs = "greaves_shell", feet = "boots_shell"}],
	["Copper", {head = "helm_copper", chest = "mail_copper", legs = "greaves_copper", feet = "boots_copper"}],
	["Bronze", {head = "helm_bronze", chest = "mail_bronze", legs = "greaves_bronze", feet = "boots_bronze"}]]
const SOLO_SPOT := Vector3(0.0, 0.0, -2.0)  ## where a summoned creature appears (the dwarf is put 10 m in front of it)


## Where each creature kind stands: a grid, nearest the player first, in the order of Monsters.LIST.
static func layout(kinds: Array) -> Dictionary:
	var out := {}
	for i in kinds.size():
		var col := i % COLUMNS
		var row := i / COLUMNS
		var x := (float(col) - float(COLUMNS - 1) * 0.5) * SPACING
		out[kinds[i]] = ORIGIN + Vector3(x, 0.0, -4.0 - float(row) * SPACING)
	return out


func _ready() -> void:
	_main = get_parent()
	_run.call_deferred()


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 180.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	var auth: GameAuthority = _main.authority
	_mgr = auth.monsters
	_build_floor()
	var ps := auth.get_player(auth.local_peer_id())
	if ps:  # the same copper gear as the dungeon test
		var gear = load("res://src/debug/dungeon_test_start.gd")
		var inv: Inventory = ps.inventory
		for slot in gear.WEAR:
			inv.slots[Inventory.equip_index(slot)] = {id = gear.WEAR[slot], count = 1}
		for i in Inventory.HOTBAR_SIZE:
			inv.slots[i] = {id = gear.HOTBAR[i][0], count = gear.HOTBAR[i][1]} if i < gear.HOTBAR.size() else {}
		inv.hand_slots_out()  # the worn pickaxe, sword and shield sit in the hotbar/bag with the worn mark (F825)
		for it in gear.BAG:
			inv.add(it[0], it[1])
		inv.changed.emit()
		ps.fuel = GameAuthority.MAX_FUEL
		give_all_food()  # (owner, Nov 23: every food and drink to try, and every recipe known)
	if ps:
		ps.bed_pos = ORIGIN + Vector3(0.0, 0.4, 8.0)  # if you die here you wake up here, not in the dungeon
	var dwarf: Dwarf = _main.dwarf
	dwarf.global_position = ORIGIN + Vector3(0.0, 0.4, 8.0)
	dwarf.velocity = Vector3.ZERO
	dwarf._yaw = 0.0  # looking toward -z, at the creatures
	dwarf._pitch = 0.0
	dwarf.model.rotation.y = 0.0
	var amb: Ambience = _main.get_node_or_null("Ambience")
	if amb:
		amb.set_dev_bright(true)  # no cave dark or fog up here
	_build_menu()
	if "irontrial" in OS.get_cmdline_user_args():
		_start_trial(ps)
		return
	reset_all()
	_main.hud.show_toast("Monster Arena: F10 = menu · F11 = reset everyone.", 6.0)
	print("MONSTER_ARENA ready: %d creatures" % _uids.size())
	for arg in OS.get_cmdline_user_args():  # robots: wait, check nobody walked off, kill one, reset, one picture, quit
		if arg.begins_with("summonall="):  # F1306: summon every kind in turn, check it shows up and comes for you
			await _summon_all_check(arg.trim_prefix("summonall="))
			get_tree().quit()
			return
		if arg == "wardenfight":  # F1315: summon the Chain Warden, log his moves and every hit/dodge for 25 s
			await _warden_fight_check()
			get_tree().quit()
			return
		if arg == "monstericons":  # F1312: a picture of every creature for the menu's cards
			await _make_icons()
			get_tree().quit()
			return
		if arg.begins_with("golemshots="):  # F1308/F1311: side pictures of the Forge Golem's slam and his death
			await _golem_shots(arg.trim_prefix("golemshots="))
			get_tree().quit()
			return
		if arg.begins_with("dwarfails="):  # F1279/F1294: close-ups of our own dwarf chilled, frozen and burning
			await _dwarf_ailment_shots(arg.trim_prefix("dwarfails="))
			get_tree().quit()
			return
		if arg.begins_with("ailshots="):  # F461: close-up pictures of a burning, a frozen and a poisoned creature
			await _ailment_shots(arg.trim_prefix("ailshots="))
			get_tree().quit()
			return
		if arg.begins_with("guarddeath="):  # F1235: pictures of a King's Guard as he dies and turns to stone
			await _guard_death_shots(arg.trim_prefix("guarddeath="))
			get_tree().quit()
			return
		if arg.begins_with("shots="):
			await get_tree().create_timer(6.0).timeout
			var moved := 0
			for kind in _uids:
				var m: Monster = _mgr.monsters.get(_uids[kind])
				if m == null:
					print("MONSTER_ARENA missing: ", kind)
				elif Vector2(m.global_position.x - _spots[kind].x, m.global_position.z - _spots[kind].z).length() > 0.5 or m.global_position.y < ORIGIN.y - 1.0:
					moved += 1
					print("MONSTER_ARENA moved/fell: ", kind, " ", m.global_position)
			print("MONSTER_ARENA after 6 s: %d of %d moved or fell" % [moved, _uids.size()])
			var fps: GameAuthority.PlayerState = _main.authority.get_player(_main.authority.local_peer_id())
			var kinds := 0
			for sl in fps.inventory.slots:
				kinds += 1 if Foods.DISHES.has(sl.get("id", "")) else 0
			print("MONSTER_ARENA food kinds in bag: %d of %d" % [kinds, Foods.DISHES.size()])
			var victim: Monster = _mgr.monsters.get(_uids["rock_beetle"])
			_mgr._kill(victim, _main.authority.local_peer_id())
			await get_tree().create_timer(1.0).timeout
			print("MONSTER_ARENA beetle alive after kill: ", _mgr.monsters.has(_uids["rock_beetle"]), ", statues: ", _mgr.statues.size())
			reset_all()
			await get_tree().create_timer(1.0).timeout
			print("MONSTER_ARENA after reset: beetle alive ", _mgr.monsters.has(_uids["rock_beetle"]), ", statues: ", _mgr.statues.size())
			if "lowhp" in OS.get_cmdline_user_args():  # (the screen-edge look at low health, bigger window)
				_main.authority.get_player(_main.authority.local_peer_id()).vitals.health = 45.0
				await get_tree().create_timer(2.5).timeout
			await RenderingServer.frame_post_draw
			print("MONSTER_ARENA shot ", _main.take_screenshot(arg.trim_prefix("shots=").path_join("monster_arena.png")))
			get_tree().quit()


## Robots (F1306): every kind is summoned in turn (healed each time) and watched for 3 s: it must be there, on the floor,
## and fighting (it came closer, or it hurt/swung at us). Then pictures of two bosses in gear picked from the menu.
func _warden_fight_check() -> void:
	var m := summon("chain_warden")
	if m == null:
		print("WARDEN_FIGHT not made")
		return
	_mgr.defended.connect(func(r: Dictionary) -> void:
		print("WARDEN_FIGHT %.1fs %s %s dmg %.0f" % [Time.get_ticks_msec() / 1000.0, r.get("result", "?"), r.get("name", ""), float(r.get("damage", 0.0))]))
	var last := ""
	for i in 250:  # 25 s
		await get_tree().create_timer(0.1).timeout
		if not is_instance_valid(m):
			break
		var now := "%s %s" % [Monster.State.keys()[m.state], String(m._attack.get("name", ""))]
		if now != last:
			print("WARDEN_FIGHT %.1fs %s (%.1f m)" % [Time.get_ticks_msec() / 1000.0, now, m.global_position.distance_to(_main.dwarf.global_position)])
			last = now
	print("WARDEN_FIGHT done, dwarf hp %s" % str(_main.authority.get_player(_main.authority.local_peer_id()).get("hp")))


func _summon_all_check(dir: String) -> void:
	var bad := 0
	for kind in Monsters.LIST:
		var m := summon(kind)
		if m == null:
			print("SUMMON_ALL ", kind, ": NOT MADE")
			bad += 1
			continue
		var d0: float = m.global_position.distance_to(_main.dwarf.global_position)
		await get_tree().create_timer(3.0).timeout
		if not is_instance_valid(m) or not _mgr.monsters.has(_uids.get(kind, -1)):
			print("SUMMON_ALL ", kind, ": GONE")
			bad += 1
			continue
		var d1: float = m.global_position.distance_to(_main.dwarf.global_position)
		var fell := m.global_position.y < ORIGIN.y - 1.0
		var ok := not m.dummy and not fell and (d1 < d0 - 0.5 or m.state != Monster.State.IDLE)
		bad += 0 if ok else 1
		print("SUMMON_ALL %s: %s (%.1f m -> %.1f m, state %s%s)" % [kind, "ok" if ok else "STILL", d0, d1,
			Monster.State.keys()[m.state], ", FELL" if fell else ""])
	print("SUMMON_ALL done: %d of %d not fighting" % [bad, Monsters.LIST.size()])
	_weapon_tier.select(3)
	_weapon_type.select(4)
	_gear_changed("weapon")
	_shield_pick.select(0)
	_gear_changed("shield")
	_armour_pick.select(4)
	_gear_changed("armour")
	var inv: Inventory = _main.authority.get_player(_main.authority.local_peer_id()).inventory
	print("SUMMON_ALL gear: weapon %s, shield '%s', chest %s" % [inv.equipped("weapon"), inv.equipped("shield"), inv.equipped("chest")])
	for kind in ["iron_king", "forge_golem"]:
		summon(kind)
		await get_tree().create_timer(2.5).timeout
		await RenderingServer.frame_post_draw
		print("SUMMON_ALL shot ", _main.take_screenshot(dir.path_join("summon_%s.png" % kind)))
	_panel.visible = true
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	print("SUMMON_ALL shot ", _main.take_screenshot(dir.path_join("summon_menu.png")))


## Robots (F1235): kill King's Guard 2 and take a picture of his body now and then while he falls and turns to stone.
func _guard_death_shots(dir: String) -> void:
	await get_tree().create_timer(4.0).timeout
	var m: Monster = _mgr.monsters.get(_uids.get("kings_guard_2", -1))
	if m == null:
		print("GUARD_DEATH no guard")
		return
	m.global_position = ORIGIN + Vector3(3.0, 0.3, 2.0)  # (onto the floor near you: the back rows stand past its edge)
	m.velocity = Vector3.ZERO
	await get_tree().create_timer(1.5).timeout
	var at := m.global_position
	var cam := Camera3D.new()
	cam.fov = 50.0
	add_child(cam)
	cam.global_position = at + Vector3(-1.6, 1.6, 2.6)
	cam.look_at(at + Vector3.UP * 0.4)
	cam.make_current()
	await RenderingServer.frame_post_draw
	print("GUARD_DEATH alive: ", _main.take_screenshot(dir.path_join("guard_0_alive.png")))
	var parent := m.get_parent()
	_mgr._kill(m, _main.authority.local_peer_id())
	var t := 0.0
	for when in [0.05, 0.2, 0.4, 0.9, 1.5, 4.0, 10.0, 24.0]:
		await get_tree().create_timer(when - t).timeout
		t = when
		cam.make_current()
		await RenderingServer.frame_post_draw
		for c: Node3D in parent.find_children("Corpse", "StaticBody3D", false, false):
			print("GUARD_DEATH %.1f s: body's hips at %s (he died at %s)" % [when, Statue._hips(c, c.global_position), at])
		print("GUARD_DEATH %.1f s: %s" % [when, _main.take_screenshot(dir.path_join("guard_%04.1f.png" % when))])


const ICON_DIR := "res://assets/ui/monster_icons"
const ICON_PX := 160

## F1312: the picture for a creature's card in the menu (null if the robot hasn't made one yet).
static func icon_for(kind: String) -> Texture2D:
	var path := ICON_DIR.path_join(kind + ".png")
	if ResourceLoader.exists(path):
		return load(path)
	var img := Image.load_from_file(ProjectSettings.globalize_path(path)) if FileAccess.file_exists(path) else null
	return ImageTexture.create_from_image(img) if img != null else null


## Robots (F1312, owner Dec 9: "the monster arena should have pictures of every enemy instead of just text"): each
## creature alone on the floor, standing still, photographed 3/4 from the front on a see-through background.
const ICON_LAYER := 1 << 19  ## the picture layer: only the creature being photographed is on it


func _make_icons() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ICON_DIR))
	var vp := SubViewport.new()
	vp.size = Vector2i(ICON_PX * 2, ICON_PX * 2)
	vp.transparent_bg = true
	vp.world_3d = get_viewport().world_3d
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var cam := Camera3D.new()
	cam.fov = 30.0
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.8, 0.75)
	env.ambient_light_energy = 1.5
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	cam.environment = env
	cam.cull_mask = ICON_LAYER  # (only the creature being photographed: no cave walls, old creatures or name tags)
	vp.add_child(cam)
	var key := DirectionalLight3D.new()
	key.light_cull_mask = ICON_LAYER
	key.light_energy = 2.2
	key.rotation = Vector3(deg_to_rad(-40.0), deg_to_rad(150.0), 0.0)
	vp.add_child(key)
	var made := 0
	for kind in Monsters.LIST:
		var m := summon(kind)
		if m == null:
			print("MONSTER_ICON %s: no creature" % kind)
			continue
		m.dummy = true
		await get_tree().create_timer(1.2).timeout
		m.global_position = ORIGIN + SOLO_SPOT + Vector3.UP * (2.0 if m.data.get("flies", false) else 0.0)
		m.velocity = Vector3.ZERO
		m.model.rotation.y = 0.0
		await get_tree().create_timer(0.4).timeout
		var box := AABB()
		var first := true
		for vi: VisualInstance3D in m.model.find_children("*", "VisualInstance3D", true, false):
			if not vi.is_visible_in_tree() or vi is Light3D or vi is GPUParticles3D or vi is CPUParticles3D:
				continue
			if vi is Label3D:
				continue
			vi.layers = ICON_LAYER
			if not vi is MeshInstance3D:  # (frame by the body only: shadows/decals/rings are bigger than he is)
				continue
			var b: AABB = vi.global_transform * vi.get_aabb()
			box = b if first else box.merge(b)
			first = false
		if first:
			box = AABB(m.global_position, Vector3.ONE)
		var mid := box.get_center()
		var r := maxf(0.3, maxf(box.size.y, maxf(box.size.x, box.size.z)) * 0.62)
		var dir := Vector3(0.35, 0.25, -1.0).normalized()  # (a little from the side of the front: he faces -Z)
		cam.global_position = mid + dir * r / tan(deg_to_rad(cam.fov * 0.5)) * 1.02
		cam.look_at(mid)
		cam.current = true
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		var used := img.get_used_rect()  # (trim the empty see-through edges, keep him square and centred)
		if used.size.x > 4 and used.size.y > 4:
			var side := int(maxf(used.size.x, used.size.y) * 1.08)
			var sq := Image.create_empty(side, side, false, img.get_format())
			sq.blit_rect(img, used, Vector2i((side - used.size.x) / 2, (side - used.size.y) / 2))
			img = sq
		img.resize(ICON_PX, ICON_PX, Image.INTERPOLATE_LANCZOS)
		var err := img.save_png(ProjectSettings.globalize_path(ICON_DIR.path_join(kind + ".png")))
		made += 1 if err == OK else 0
		for vi: VisualInstance3D in m.model.find_children("*", "VisualInstance3D", true, false):
			vi.layers = 1  # (off the picture layer: it mustn't show up behind the next creature)
		print("MONSTER_ICON %s: %s" % [kind, "ok" if err == OK else "error %d" % err])
	print("MONSTER_ICON done: %d of %d" % [made, Monsters.LIST.size()])


## Robots (F1308/F1311): the Forge Golem from the side, like his 3D page: his slam at the page's key times, then his
## death (he falls back, then turns to stone).
func _golem_shots(dir: String) -> void:
	var m := summon("forge_golem")
	await get_tree().create_timer(2.0).timeout
	m.dummy = true
	m.global_position = ORIGIN + SOLO_SPOT
	m.velocity = Vector3.ZERO
	m.model.rotation.y = 0.0
	var rig := m.rig as GolemRig
	var cam := Camera3D.new()
	cam.fov = 50.0
	add_child(cam)
	var at := m.global_position
	cam.global_position = at + Vector3(-10.0, 2.2, 0.0)
	cam.look_at(at + Vector3.UP * 1.4)
	cam.make_current()
	await get_tree().create_timer(1.0).timeout
	rig._mv = ""
	rig.attack("fg_slam", 2.2)
	# F1311: and the slam's floor effects, landing when his fists do (`golemhigh` = look down from above at them)
	get_tree().create_timer(2.2, false, true).timeout.connect(_mgr.golem_quake.bind(m.uid, MonsterManager.golem_attack(m, "Two-Fist Slam"), 0.0))
	var high := "golemhigh" in OS.get_cmdline_user_args()
	var t := 0.0
	for when in ([2.25, 2.45, 2.9, 3.3, 3.9] if high else [0.75, 1.5, 1.95, 2.2, 2.45, 3.1]):
		await get_tree().create_timer(when - t).timeout
		t = when
		if high:
			cam.global_position = at + Vector3(0.0, 13.0, -1.0)
			cam.look_at(at + Vector3(0.0, 0.0, -1.01), Vector3.FORWARD)
		await RenderingServer.frame_post_draw
		print("GOLEM_SHOT slam %.2f s: %s (dip %.2f, bx %.2f)" % [when, _main.take_screenshot(dir.path_join("slam_%04.2f.png" % when)), rig._last.dip, rig._last.bx])
	await get_tree().create_timer(2.5).timeout
	_mgr._kill(m, _main.authority.local_peer_id())
	t = 0.0
	for when in [0.5, 1.0, 1.6, 4.0]:
		await get_tree().create_timer(when - t).timeout
		t = when
		cam.make_current()
		await RenderingServer.frame_post_draw
		print("GOLEM_SHOT death %.1f s: %s" % [when, _main.take_screenshot(dir.path_join("death_%03.1f.png" % when))])


## Robots (F461): set three creatures on fire, freeze one, poison one (through the host, like a real fight), then a
## close-up picture of each.
func _ailment_shots(dir: String) -> void:
	await get_tree().create_timer(4.0).timeout
	var kinds: Array = _uids.keys().slice(1, 4)
	var how := [["burn", 100.0, "burning"], ["chill", 500.0, "frozen"], ["poison", 300.0, "poisoned"]]
	var cam := Camera3D.new()
	cam.fov = 50.0
	add_child(cam)
	for i in kinds.size():
		var m: Monster = _mgr.monsters.get(_uids[kinds[i]])
		if m == null:
			continue
		m.add_buildup(how[i][0], how[i][1])
		_mgr.monster_ailments(m)
		var h := float(m.data.get("height", 1.2)) * float(m.data.size)
		var at := m.global_position + Vector3.UP * h * 0.5
		cam.global_position = at + Vector3(0.6, 0.5 + h * 0.3, 1.6 + h * 1.2)
		cam.look_at(at)
		cam.make_current()
		await get_tree().create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		print("MONSTER_ARENA ailment %s on %s: %s" % [how[i][2], kinds[i], _main.take_screenshot(dir.path_join("ail_%s.png" % how[i][2]))])


## Robots (F1279, F1294): our own dwarf chilled (3 stacks), frozen and burning, a picture from the front and the back.
func _dwarf_ailment_shots(dir: String) -> void:
	await get_tree().create_timer(3.0).timeout
	var me: Node3D = _mgr.player_node(_main.authority.local_peer_id())
	var cam := Camera3D.new()
	cam.fov = 40.0
	add_child(cam)
	for look: Array in [[{"chill": 3}, "chilled"], [{"frozen": 1}, "frozen"], [{"burn": 1}, "burning"]]:
		AilmentLooks.apply(me, {})
		await get_tree().process_frame
		AilmentLooks.apply(me, look[0])
		await get_tree().create_timer(1.0).timeout
		var lk := me.get_node_or_null(AilmentLooks.NODE_NAME)
		if lk and "verbose" in OS.get_cmdline_user_args():
			for ice: Node in lk.find_children("*", "MeshInstance3D", true, false):
				var p: Vector3 = (ice as Node3D).global_position - me.global_position
				print("ICE %s %s on %s" % [look[1], str(p.snapped(Vector3.ONE * 0.01)), ice.get_parent().name])
		var fwd: Vector3 = -me.global_basis.z
		var model = me.get("model")
		if model is Node3D:
			fwd = (model as Node3D).global_basis.z
		var at := me.global_position + Vector3.UP * 0.75
		for side: Array in [[1.0, "front"], [-1.0, "back"]]:
			var view: Vector3 = (fwd * float(side[0])).rotated(Vector3.UP, 0.5)
			cam.global_position = at + view * 4.2 + Vector3.UP * 0.6
			cam.look_at(at)
			cam.make_current()
			await get_tree().create_timer(0.4).timeout
			await RenderingServer.frame_post_draw
			print("MONSTER_ARENA dwarf %s %s: %s" % [look[1], side[1], _main.take_screenshot(dir.path_join("dwarf_%s_%s.png" % [look[1], side[1]]))])
	AilmentLooks.apply(me, {})
	# F1300: fresh, then exhausted (hunched, panting), seen from the side.
	var v: Vitals = me.call("_vitals") if me.has_method("_vitals") else null
	var side_fwd: Vector3 = (me.get("model") as Node3D).global_basis.z if me.get("model") is Node3D else -me.global_basis.z
	for st: Array in [[false, "fresh"], [true, "tired"]]:
		if v:
			v.exhausted = st[0]
			v.stamina = 0.0 if st[0] else v.max_stamina()
		await get_tree().create_timer(1.5).timeout
		var at2 := me.global_position + Vector3.UP * 0.75
		cam.global_position = at2 + side_fwd.rotated(Vector3.UP, PI * 0.5) * 4.2 + Vector3.UP * 0.4
		cam.look_at(at2)
		cam.make_current()
		await RenderingServer.frame_post_draw
		print("MONSTER_ARENA dwarf %s: %s" % [st[1], _main.take_screenshot(dir.path_join("dwarf_%s_side.png" % st[1]))])
	if v:
		v.exhausted = false


func _build_floor() -> void:
	var body := StaticBody3D.new()
	body.name = "ArenaFloor"
	body.collision_layer = World.TERRAIN_LAYER
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(SIZE.x, 2.0, SIZE.y)
	shape.shape = box
	shape.position = Vector3(0.0, -1.0, 0.0)  # the top of the slab is exactly at ORIGIN.y
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = box.size
	mesh.mesh = bm
	mesh.position = shape.position
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.45, 0.47)
	mat.roughness = 1.0
	mesh.material_override = mat
	if "irontrial" in OS.get_cmdline_user_args():
		var stone:=ShaderMaterial.new()
		stone.shader=preload("res://src/debug/trial_floor.gdshader")
		stone.set_shader_parameter("rock",preload("res://assets/textures/kit/greystone_b.png"))
		mesh.material_override=stone
	body.add_child(mesh)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-60.0, 20.0, 0.0)
	sun.light_energy = 1.1
	body.add_child(sun)
	add_child(body)
	body.global_position = ORIGIN


func _build_menu() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.position = Vector2(20.0, 20.0)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.1, 0.04, 0.12, 0.95)  # purple: clearly a dev thing
	bg.set_corner_radius_all(10)
	bg.set_content_margin_all(14)
	_panel.add_theme_stylebox_override("panel", bg)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 24)
	_panel.add_child(cols)
	var v := VBoxContainer.new()
	cols.add_child(v)
	var title := Label.new()
	title.text = "Monster Arena  ·  F10 to close  ·  F11 = quick reset"
	title.add_theme_font_size_override("font_size", 20)
	v.add_child(title)
	for e in [["Back to the grid: every creature, full health, in place", reset_all],
			["Heal me", heal_me], ["Teleport back to the start", to_start],
			["Refill all food and drinks (5 of each in the bag)", give_all_food]]:
		var b := Button.new()
		b.text = e[0]
		b.custom_minimum_size = Vector2(380, 40)
		b.pressed.connect(e[1])
		v.add_child(b)
	_fight_button = Button.new()
	_fight_button.custom_minimum_size = Vector2(380, 40)
	_fight_button.pressed.connect(toggle_fight_back)
	v.add_child(_fight_button)
	_update_fight_text()
	v.add_child(HSeparator.new())
	var look := Label.new()
	look.text = "Screen looks (nothing hurts you)"
	look.add_theme_font_size_override("font_size", 18)
	v.add_child(look)
	_god_button = Button.new()
	_god_button.custom_minimum_size = Vector2(380, 40)
	_god_button.pressed.connect(toggle_god)
	v.add_child(_god_button)
	_update_god_text()
	_hp_label = Label.new()
	v.add_child(_hp_label)
	_hp_slider = HSlider.new()
	_hp_slider.min_value = 1.0
	_hp_slider.max_value = 100.0
	_hp_slider.step = 1.0
	_hp_slider.value = 100.0
	_hp_slider.custom_minimum_size = Vector2(380, 24)
	_hp_slider.value_changed.connect(func(val): _hp_lock.button_pressed = true; _on_hp_slider(val))  # (moving it holds your health there)
	v.add_child(_hp_slider)
	_hp_lock = CheckButton.new()
	_hp_lock.text = "Holding my health at the slider (moving it turns this on)"
	_hp_lock.toggled.connect(func(_on): _on_hp_slider(_hp_slider.value))
	v.add_child(_hp_lock)
	_on_hp_slider(100.0)
	var row := HBoxContainer.new()
	v.add_child(row)
	for e in [["No look", ""], ["Poison", "poison"], ["Burn", "burn"], ["Chill", "chill"]]:
		var sb := Button.new()
		sb.text = e[0]
		sb.custom_minimum_size = Vector2(90, 36)
		sb.pressed.connect(func(): _main.hud.edge_fake = e[1])
		row.add_child(sb)
	var row2 := HBoxContainer.new()
	v.add_child(row2)
	for e in [["Small hit", 15.0], ["Big hit", 50.0]]:
		var hb := Button.new()
		hb.text = e[0] + " (look only)"
		hb.custom_minimum_size = Vector2(185, 36)
		hb.pressed.connect(func(): _main.hud._on_hurt(e[1]))
		row2.add_child(hb)
	_build_summon_column(cols)
	_panel.visible = false
	_panel.add_to_group("cursor_menu")  # F1313: a click on the game behind the menu no longer grabs the mouse (main.menu_wants_cursor)
	layer.add_child(_panel)
	# A little how-to on the right side that is always there (owner, Nov 23).
	var help := PanelContainer.new()
	help.anchor_left = 1.0
	help.anchor_right = 1.0
	help.offset_left = -20.0
	help.offset_right = -20.0
	help.offset_top = 70.0
	help.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	help.add_theme_stylebox_override("panel", bg)
	var hv := VBoxContainer.new()
	help.add_child(hv)
	var ht := Label.new()
	ht.text = "How the Arena works"
	ht.add_theme_font_size_override("font_size", 20)
	hv.add_child(ht)
	var tips := Label.new()
	tips.text = "Creatures stand still. Hit them, kill them.

All dead? Bring them back:
  1. Press F10 (the mouse appears)
  2. Click \"Back to the grid\"
  3. Press F10 again to keep playing

Quick way: press F11 = reset at once
(after a Summon: F11 = summon it again).

Fight one creature (F10, right side):
  pick it in the list, click Summon
  (or double-click its name).
  Pick your weapon, shield, armour there too.

In the menu you can also:
  · Heal me (refill health)
  · Fight back ON (they attack you)
  · Teleport back to the start"
	hv.add_child(tips)
	layer.add_child(help)
	help.visible=not ("irontrial" in OS.get_cmdline_user_args())


func _unhandled_input(event: InputEvent) -> void:
	if _panel == null:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		if _trial:
			_trial_reset()
		elif _solo != "":
			summon(_solo)
			_main.hud.show_toast("%s is back: fight!" % Monsters.LIST[_solo].name, 2.0)
		else:
			reset_all()
			_main.hud.show_toast("Arena reset: everyone is back.", 2.0)
		get_viewport().set_input_as_handled()
		return
	var open_key: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F10
	var close_key: bool = _panel.visible and event.is_action_pressed("pause")
	if open_key or close_key:
		_panel.visible = not _panel.visible
		Controls.set_captured(not _panel.visible)
		get_viewport().set_input_as_handled()


func _update_fight_text() -> void:
	_fight_button.text = "Fight back: %s (click to switch)" % ("ON, they attack you" if _fight_back else "OFF, they stand still")


## Every creature comes back at full health, standing in its place. Stone bodies of the dead go too.
func reset_all() -> void:
	clear_all()
	_solo = ""
	var kinds := Monsters.LIST.keys()
	_spots = layout(kinds)
	for kind in kinds:
		_spawn(kind)
	_heal_everyone()
	_update_summon_text()


## Everyone goes (sinking away, no stone body), and the stone bodies of the dead too: an empty floor.
func clear_all() -> void:
	for kind in _uids:
		if _mgr.monsters.has(_uids[kind]):
			_mgr._ev_remove.rpc(_uids[kind], -1)  # (sinks away: no stone body)
	_uids.clear()
	for id in _mgr.statues.keys():
		_mgr.statues.erase(id)
		_mgr._ev_statue_gone.rpc(id, false)


## F1306: the floor is cleared, the dwarf goes back to the start, and ONE creature of this kind appears 10 m in front of
## him, fighting for real (whatever "Fight back" says). Returns the creature (null if it couldn't be made).
func summon(kind: String) -> Monster:
	if not Monsters.LIST.has(kind):
		return null
	clear_all()
	_solo = kind
	if _main.dwarf.dev_god:  # (in god mode every creature leaves you alone: MonsterManager, F9)
		toggle_god()
		_main.hud.show_toast("God mode is off: creatures ignore you in god mode.", 3.0)
	heal_me()
	to_start()
	_spots = {kind: ORIGIN + SOLO_SPOT}
	_spawn(kind, true)
	_update_summon_text()
	return _mgr.monsters.get(_uids.get(kind, -1))


func summon_again() -> void:
	if _solo != "":
		summon(_solo)


func _clear_pressed() -> void:
	clear_all()
	_update_summon_text()


func _update_summon_text() -> void:
	if _summon_label == null:
		return
	if _solo == "":
		_summon_label.text = "Now: the grid (everyone stands still)" if not _uids.is_empty() else "Now: empty floor"
	else:
		_summon_label.text = "Now fighting: %s" % Monsters.LIST[_solo].name


func _spawn(kind: String, fights := false) -> void:
	var uid := _mgr._next_uid
	_mgr._next_uid += 1
	var pos: Vector3 = _spots[kind]
	if Monsters.LIST[kind].get("flies", false):
		pos.y += 1.6  # a flyer hangs in the air
	_mgr._ev_spawn.rpc(uid, kind, pos + Vector3.UP * 0.3, false, ARENA_PACK)
	var m: Monster = _mgr.monsters.get(uid)
	if m == null:
		return
	m.dummy = not (_fight_back or fights)
	if _trial and m.dummy:
		m.tough=m.tough.duplicate()
		m.tough.hp=maxf(1.,900./m.max_hp())*float(m.tough.get("hp",1.))
		m.hp=m.max_hp()
	m.state = Monster.State.IDLE  # (not asleep or lying: they stand and wait)
	if m.rig != null and m.data.get("rises", false):
		m.rig.rise()  # (the skeletons start as a pile of bones: they stand up, then wait)
	_uids[kind] = uid
	if fights:
		m.alert(_main.authority.local_peer_id())
	var tag := Label3D.new()
	tag.text = String(Monsters.LIST[kind].name)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.pixel_size = 0.006
	tag.font_size = 48
	tag.outline_size = 12
	tag.position = Vector3(0.0, float(m.data.get("height", 1.2)) * float(m.data.size) + 0.9, 0.0)
	m.add_child(tag)


func toggle_fight_back() -> void:
	_fight_back = not _fight_back
	for kind in _uids:
		var m: Monster = _mgr.monsters.get(_uids[kind])
		if m and kind != _solo:  # (a summoned one always fights)
			m.dummy = not _fight_back
			if _fight_back:
				m.alert(_main.authority.local_peer_id())
	_update_fight_text()


func _heal_everyone() -> void:
	heal_me()


## Every food and drink, 5 of each, in the bag (26 kinds fit next to the gear), and every food recipe known
## (owner, Nov 23). Old food in the bag is thrown out first so a refill never runs out of room.
func give_all_food() -> void:
	var auth: GameAuthority = _main.authority
	var ps := auth.get_player(auth.local_peer_id())
	if ps == null:
		return
	var inv: Inventory = ps.inventory
	for i in inv.slots.size():
		if Foods.DISHES.has(inv.slots[i].get("id", "")):
			inv.slots[i] = {}
	var left := 0
	for id in Foods.DISHES:
		left += inv.add(id, 5)
	inv.changed.emit()
	var learned: Array = auth.world_state.get("learned", [])
	for r in Recipes.LIST:
		if not Foods.DISHES.has(String(Recipes.LIST[r].output)):
			continue
		var u = Recipes.LIST[r].unlock
		if u is String:
			if not learned.has(r):
				learned.append(r)
		else:
			for item in u:
				ps.seen[item] = true
	auth.world_state["learned"] = learned
	_main.hud.show_toast("Every food and drink is in your bag (5 of each)%s; every cooking recipe is known." % ("" if left == 0 else ", %d didn't fit" % left), 4.0)


func heal_me() -> void:
	if _hp_lock != null:
		_hp_lock.button_pressed = false  # (stop holding it at the slider)
		_hp_slider.set_value_no_signal(100.0)
		_hp_label.text = "My health: 100%"
	var auth: GameAuthority = _main.authority
	var ps := auth.get_player(auth.local_peer_id())
	if ps:
		ps.vitals.health = ps.vitals.max_health()


func to_start() -> void:
	var dwarf: Dwarf = _main.dwarf
	dwarf.global_position = ORIGIN + Vector3(0.0, 0.4, 8.0)
	dwarf.velocity = Vector3.ZERO


func toggle_god() -> void:
	var dwarf: Dwarf = _main.dwarf
	dwarf.dev_god = not dwarf.dev_god
	var me = _main.authority.get_player(_main.authority.local_peer_id())
	if me:
		me.vitals.god = dwarf.dev_god
	_update_god_text()


func _update_god_text() -> void:
	_god_button.text = "God mode: %s (click to switch)" % ("ON, nothing hurts" if _main.dwarf.dev_god else "OFF")


func _on_hp_slider(value: float) -> void:
	_hp_label.text = "My health: %d%%" % int(value)
	if _hp_lock.button_pressed:
		_hold_health()


func _hold_health() -> void:
	var ps = _main.authority.get_player(_main.authority.local_peer_id())
	if ps:
		ps.vitals.god = false  # (god mode would refill you at once)
		_main.dwarf.dev_god = false
		_update_god_text()
		ps.vitals.health = ps.vitals.max_health() * _hp_slider.value / 100.0


func _process(_delta: float) -> void:
	if _trial and _panel!=null and not _panel.visible:
		_trial_hint()
		if _side_view and _side_view.current:_track_view()
	if _panel != null and _panel.visible and Controls.captured():
		Controls.set_captured(false)  # F1313: while the menu is open, the mouse pointer always shows
	if _hp_lock != null and _hp_lock.button_pressed:
		_hold_health()


## F1306: the right half of the F10 menu: the creature list with Summon, and the gear picker.
func _build_summon_column(cols: HBoxContainer) -> void:
	var v := VBoxContainer.new()
	cols.add_child(v)
	var t := Label.new()
	t.text = "Fight one creature"
	t.add_theme_font_size_override("font_size", 20)
	v.add_child(t)
	_summon_label = Label.new()
	v.add_child(_summon_label)
	# F1312 (owner, Dec 9: "pictures of every enemy instead of just text"; picked: a grid of picture cards): 4 cards a
	# row, the creature's picture with its name under it; click one to summon it.
	_enemy_list = ItemList.new()
	_enemy_list.custom_minimum_size = Vector2(560, 430)
	_enemy_list.max_columns = 4
	_enemy_list.icon_mode = ItemList.ICON_MODE_TOP
	_enemy_list.fixed_icon_size = Vector2i(104, 104)
	_enemy_list.fixed_column_width = 124
	_enemy_list.same_column_width = true
	_enemy_list.max_text_lines = 2
	_enemy_list.add_theme_font_size_override("font_size", 13)
	for kind in Monsters.LIST:
		var data: Dictionary = Monsters.LIST[kind]
		var extra := " (boss)" if data.get("boss", false) or data.get("golem", false) else ""
		var i := _enemy_list.add_item(String(data.name) + extra, icon_for(kind))
		_enemy_list.set_item_metadata(i, kind)
		_enemy_list.set_item_tooltip(i, "Click to fight %s alone" % data.name)
	_enemy_list.item_clicked.connect(func(i, _at, button): if button == MOUSE_BUTTON_LEFT: summon(String(_enemy_list.get_item_metadata(i))))
	v.add_child(_enemy_list)
	var row := HBoxContainer.new()
	v.add_child(row)
	for e in [["Summon again", summon_again], ["Clear floor", _clear_pressed]]:
		var b := Button.new()
		b.text = e[0]
		b.custom_minimum_size = Vector2(130, 40)
		b.pressed.connect(e[1])
		row.add_child(b)
	v.add_child(HSeparator.new())
	var g := Label.new()
	g.text = "My gear (puts it on at once)"
	g.add_theme_font_size_override("font_size", 18)
	v.add_child(g)
	_weapon_type = _picker(v, "Weapon", WEAPON_TYPES, 0)
	_weapon_tier = _picker(_weapon_type.get_parent() as Control, "", TIERS, 1)
	_shield_pick = _picker(v, "Shield", SHIELDS, 3)
	_armour_pick = _picker(v, "Armour", ARMOURS, 3)
	for ob in [_weapon_type, _weapon_tier]:
		ob.item_selected.connect(func(_i): _gear_changed("weapon"))
	_shield_pick.item_selected.connect(func(_i): _gear_changed("shield"))
	_armour_pick.item_selected.connect(func(_i): _gear_changed("armour"))
	var tip := Label.new()
	tip.text = "The weapon goes in your hand (key 2-7 = the other\nweapons of the same metal). Bolts are in the bag."
	v.add_child(tip)
	_update_summon_text()


## One row: a name and a drop-down list. Returns the drop-down (its parent is the row).
func _picker(parent: Control, label: String, choices: Array, start: int) -> OptionButton:
	var row: Control = parent
	if label != "":
		row = HBoxContainer.new()
		parent.add_child(row)
		var l := Label.new()
		l.text = label
		l.custom_minimum_size = Vector2(70, 0)
		row.add_child(l)
	var ob := OptionButton.new()
	ob.custom_minimum_size = Vector2(160, 36)
	for c in choices:
		ob.add_item(c[0])
	ob.select(start)
	row.add_child(ob)
	return ob


func _gear_changed(what: String) -> void:
	var ps = _main.authority.get_player(_main.authority.local_peer_id())
	if ps == null:
		return
	var inv: Inventory = ps.inventory
	var said := ""
	match what:
		"weapon":
			var at := put_weapon(inv, WEAPON_TYPES[_weapon_type.selected][1], TIERS[_weapon_tier.selected][1])
			ps.selected_slot = at  # (in your hand right away; the arena is always the host)
			ps.hands_empty = false
			ps.weapon_drawn = false
			said = Items.display_name(inv.get_slot(at).get("id", ""))
		"shield":
			put_shield(inv, SHIELDS[_shield_pick.selected][1])
			said = SHIELDS[_shield_pick.selected][0] + (" shield" if _shield_pick.selected > 0 else "")
		"armour":
			put_armour(inv, ARMOURS[_armour_pick.selected][1])
			said = ARMOURS[_armour_pick.selected][0] + (" armour" if _armour_pick.selected > 0 else "")
	_main.hud.show_toast("Now wearing: " + said, 2.0)


## F1306: hotbar keys 2-7 get the six weapons of this metal, and the one of this type is worn. Returns its slot.
static func put_weapon(inv: Inventory, type: String, tier: String) -> int:
	var at := -1
	for i in WEAPON_TYPES.size():
		var slot := 1 + i
		inv.slots[slot] = {id = "%s_%s" % [WEAPON_TYPES[i][1], tier], count = 1}
		if WEAPON_TYPES[i][1] == type:
			at = slot
	for j in Inventory.EQUIP_START:  # (no other weapon keeps a worn mark)
		if j != at and inv.slots[j].get("worn", false) and Inventory.equip_slot_for(inv.slots[j].get("id", "")) == "weapon":
			inv.slots[j].erase("worn")
	inv.slots[Inventory.equip_index("weapon")] = {}
	if at >= 0:
		inv.set_worn(at, true)
	inv.changed.emit()
	return at


## F1306: every shield you carry goes, then this one is put on ("" = no shield).
static func put_shield(inv: Inventory, id: String) -> void:
	for j in Inventory.EQUIP_START:
		if Inventory.equip_slot_for(inv.slots[j].get("id", "")) == "shield":
			inv.slots[j] = {}
	inv.slots[Inventory.equip_index("shield")] = {}
	if id != "":
		inv.add_worn(id)
	inv.changed.emit()


## F1306: head, chest, legs and feet get this set ({} = nothing on).
static func put_armour(inv: Inventory, pieces: Dictionary) -> void:
	for part in ["head", "chest", "legs", "feet"]:
		inv.slots[Inventory.equip_index(part)] = {id = pieces[part], count = 1} if pieces.has(part) else {}
	inv.changed.emit()

# Isolated "arenatest irontrial" session. No inventory or world writes outside it.
var _trial:=false
var _guide:Label
var _side_view:Camera3D
const TRIAL_BAR=["sword_bronze","mace_bronze","spear_bronze","axe_2h_silver","mace_2h_silver","crossbow_bronze","shield_bronze","axe_bronze","pickaxe_silver"]

func _start_trial(ps:GameAuthority.PlayerState) -> void:
	_trial=true
	ps.vitals.practice_stamina=true
	ps.vitals.exhausted=false
	var inv:=ps.inventory
	for slot in ["shield","weapon","pickaxe"]:
		inv.slots[Inventory.equip_index(slot)]={}
	for i in Inventory.HOTBAR_SIZE:
		inv.slots[i]={id=TRIAL_BAR[i],count=1}
	inv.set_worn(6,true)
	inv.set_worn(8,true)
	inv.set_worn(0,true)
	ps.lantern_stowed=true
	ps.hands_empty=false
	ps.selected_slot=0
	ps.weapon_drawn=false
	inv.changed.emit()
	var layer:=CanvasLayer.new()
	layer.layer=6
	add_child(layer)
	_guide=Label.new()
	layer.add_child(_guide)
	_guide.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_guide.offset_top=123.
	_guide.offset_bottom=181.
	_guide.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_guide.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_guide.add_theme_font_size_override("font_size",16)
	_guide.add_theme_color_override("font_color",Color("f3d19b"))
	_guide.add_theme_constant_override("outline_size",6)
	for i in 8:
		var lamp:=OmniLight3D.new()
		lamp.position=ORIGIN+Vector3(0,2.8,4)+Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+.5)/8.)*7.4
		lamp.light_color=Color("ffb065") if i%2 else Color("90bbde")
		lamp.light_energy=3.
		lamp.omni_range=7.6
		add_child(lamp)
	_trial_reset()
	var output:=OS.get_environment("STRIKE_CHECK")
	if output.is_empty():
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,false)
		Controls.robot=false
		get_window().grab_focus()
	Controls.set_captured(true)
	print("IRON_TRIAL_READY ",ps.selected_item(),"  bolts ",inv.count_of("bolt_metal"))
	if not output.is_empty():
		await _check_trial(ps,output)
		get_tree().quit()

func _input(event:InputEvent) -> void:
	if not _trial or _panel.visible or not Controls.captured():return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F2:
		_toggle_view()
		get_viewport().set_input_as_handled()
		return
	for i in Inventory.HOTBAR_SIZE:
		if event.is_action_pressed("hotbar_%d"%(i+1)):
			var ps:GameAuthority.PlayerState=_main.authority.get_player(_main.authority.local_peer_id())
			_select_trial(ps,i)
			get_viewport().set_input_as_handled()
			return

func _toggle_view() -> void:
	var unit:Dwarf=_main.dwarf
	if not _side_view:
		_side_view=Camera3D.new()
		_side_view.fov=43.
		_side_view.cull_mask=unit.camera.cull_mask
		add_child(_side_view)
	if _side_view.current:
		unit.camera.make_current()
	else:
		_track_view()
		_side_view.make_current()

var _trial_camera:=Vector3(4.95,1.04,-1.67)

func _track_view() -> void:
	var unit:Dwarf=_main.dwarf
	var center:=unit.global_position+Vector3.UP*.58
	var frame:=Basis(Vector3.UP,unit._yaw)
	_side_view.global_position=center+frame*_trial_camera
	_side_view.look_at(center+frame*Vector3.FORWARD*.49)

func _select_trial(ps:GameAuthority.PlayerState,i:int) -> void:
	ps.inventory.set_worn(i,true)
	ps.selected_slot=i
	ps.hands_empty=false
	ps.weapon_drawn=false

func _trial_reset() -> void:
	clear_all()
	_solo=""
	_fight_back=false
	_update_fight_text()
	to_start()
	_main.dwarf._yaw=0.
	_main.dwarf._pitch=-.24
	_main.dwarf.model.rotation.y=0.
	heal_me()
	var ps:GameAuthority.PlayerState=_main.authority.get_player(_main.authority.local_peer_id())
	ps.vitals.stamina=ps.vitals.max_stamina()
	_spots={"rock_beetle":ORIGIN+Vector3(0,0,6.22),"rock_snail":ORIGIN+Vector3(-1.75,0,7.15),"cave_bat":ORIGIN+Vector3(4,0,1)}
	for kind:String in _spots:
		_spawn(kind)
	_update_summon_text()

func _trial_hint() -> void:
	var f:DwarfFight=_main.dwarf.fight
	var hint:="LMB  Combo     RMB  Guard / parry     Guard + LMB  Shield bash"
	if f.is_crossbow():
		hint="RMB  Aim     LMB  Fire     R  Reload while stationary"
	elif f.has_heavy():
		hint="LMB  Combo     RMB  Heavy     Middle mouse  Guard"
	elif f.tool_blocks():
		hint="LMB  Tool strike     RMB  Guard"
	_guide.text=hint+"\nCtrl  Dodge     F2  Side view     F10  Enemies     F11  Reset     Unlimited stamina"

func _check_trial(ps:GameAuthority.PlayerState,path:String) -> void:
	DirAccess.make_dir_recursive_absolute(path)
	await get_tree().create_timer(1.).timeout
	var unit:Dwarf=_main.dwarf
	var rig:DwarfRig=unit.model.dwarf_rig
	_toggle_view()
	if OS.get_environment("POSE_STUDY")=="1":
		await _study_motion(ps,path)
		return
	for i in TRIAL_BAR.size():
		_select_trial(ps,i)
		await get_tree().create_timer(.26).timeout
		var f:=unit.fight
		print("CHECK ",i," ",f.item()," ",rig.tool_look)
		if f.item()!=TRIAL_BAR[i]:push_error("Wrong trial weapon "+str(i))
		if i in [0,1,3,4,8]:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(path.path_join("rest%d.png"%i))
		if i==5:
			f.loaded=false
			f.start_reload()
		elif i>=7:unit.model.swing(.62)
		elif i==6:f._shield_bash()
		else:f._attack(false)
		await get_tree().create_timer((f.reload_total if i==5 else rig.style.duration_sec)*.4).timeout
		print("PHASE ",i," ",rig.style.weapon," ",rig.style.phase," ",rig.style.weight," reload ",f.reload_left)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path.path_join(str(i)+".png"))
		await get_tree().create_timer((f.reload_total if i==5 else rig.style.duration_sec)*.63+.15).timeout
		if i==5 and not f.loaded: push_error("Crossbow reload failed")
	clear_all()
	for i in [0,1,2,3,4]:
		to_start()
		unit.global_position.x+=6.
		_trial_camera=Vector3(-2.55,1.25,-3.75)
		_select_trial(ps,i)
		await get_tree().create_timer(.25).timeout
		var f:=unit.fight
		var total:=Combat.combo_hits(f.weapon(),f.tier())
		var last_side:=0.
		for j in total+(1 if f.has_heavy() or i==0 else 0):
			assert(ps.vitals.stamina>=ps.vitals.max_stamina()-.01)
			var before:=unit.global_position
			f._attack(j==total and f.has_heavy())
			var secs:=rig.style.duration_sec
			var sample:bool=j<2 or i==2 or j>=total
			if sample:
				await get_tree().create_timer(secs*rig.style.contact*.57).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(path.path_join("load%d_%d.png"%[i,j]))
			await get_tree().create_timer(secs*rig.style.contact*(.43 if sample else 1.)).timeout
			print("CHAIN ",f.weapon()," ",j," ",rig.style.step," ",rig.style.phase," ",rig.style.heavy)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(path.path_join("%d_%d.png"%[i,j]))
			if sample:
				await get_tree().create_timer(secs*.175).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(path.path_join("end%d_%d.png"%[i,j]))
			await get_tree().create_timer(secs*(1.-rig.style.contact-(.175 if sample else 0.))+.05).timeout
			var moved:=unit.global_position-before
			print("STEP_DELTA ",i," ",j," ",moved)
			if -moved.z<.2:push_error("Strike didn't step")
			if i!=2 and last_side*moved.x>=0. and j>0:push_error("Repeated attack side")
			last_side=moved.x
	# Probe a grounded target outside the old frontal cone. The third
	# spear attack must leave the same target unharmed behind the player.
	for slot in [0,1,2]:
		_trial_reset()
		_select_trial(ps,slot)
		await get_tree().create_timer(.38).timeout
		var target:Monster=_mgr.monsters[_uids["rock_beetle"]]
		var hp:=target.hp
		var offset:=Vector3.RIGHT.rotated(Vector3.UP,deg_to_rad(19.))*1.37
		target.global_position=unit.global_position+offset
		unit.fight._impact(false,0,false)
		print("FLANK ",slot," damage ",hp-target.hp)
		if target.hp>=hp:push_error("No flank hit for slot "+str(slot))
		if slot==2:
			hp=target.hp
			target.global_position=unit.global_position+Vector3.BACK*1.4
			unit.fight._impact(false,2,false)
			print("BEHIND spear damage ",hp-target.hp)
			if target.hp<hp:push_error("Spear finisher hit behind")
	_trial_reset()
	_trial_camera=Vector3(-2.3,1.2,3.45)
	_select_trial(ps,3)
	await get_tree().create_timer(.4).timeout
	var m:Monster=_mgr.monsters[_uids["rock_beetle"]]
	var start:=m.global_position
	unit.fight._attack(true)
	for j in 8:
		await get_tree().create_timer(rig.style.duration_sec*.12).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path.path_join("rear%d.png"%j))
	var pushed:=start.distance_to(m.global_position)
	print("PUSH ",pushed," HP ",m.hp,"/",m.max_hp())
	if pushed<.3:push_error("Sweep failed to move beetle")
	clear_all()
	for i in [0,8,3]:
		to_start()
		unit.global_position.x+=6.
		_select_trial(ps,i)
		_trial_camera=Vector3(3.8,.48,1.95)
		await get_tree().create_timer(.35).timeout
		unit.bot_move=Vector2.UP
		for j in 7:
			unit.bot_run=j>=2 and j<6
			await get_tree().create_timer(.135).timeout
			await RenderingServer.frame_post_draw
			print("CARRY ",i," ",j," ",rig.move_speed," ",rig._carry," ",ps.vitals.stamina)
			get_viewport().get_texture().get_image().save_png(path.path_join("run%d_%d.png"%[i,j]))
		unit.bot_move=Vector2.ZERO
		unit.bot_run=false
		if i==0:
			_trial_camera=Vector3(.25,.73,3.66)
			unit.fight._attack(false)
			await get_tree().create_timer(.25).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(path.path_join("sword_back.png"))
			await get_tree().create_timer(.65).timeout
	print("TRIAL_CHECK_OK")

func _study_motion(ps:GameAuthority.PlayerState,path:String) -> void:
	clear_all()
	var unit:Dwarf=_main.dwarf
	var rig:DwarfRig=unit.model.dwarf_rig
	unit.global_position.x+=8.
	_side_view.fov=42.
	_select_trial(ps,0)
	await get_tree().create_timer(.8).timeout
	var sk:=rig.skeleton
	var reference:=rig._model_to_skel.affine_inverse()
	for bone in ["Head","spine_03","upperarm_l","lowerarm_l","hand_l","upperarm_r","lowerarm_r","hand_r"]:
		var p:Vector3=reference*rig._bind_poses[sk.find_bone(bone)].origin
		print("BIND ",bone," ",p)
	for part in sk.find_children("*","MeshInstance3D",true,false):
		if part.visible and ("head" in part.name or "torso" in part.name or "chest" in part.name):
			print("SHAPE ",part.name," ",part.mesh.get_aabb())
	var views:=[Vector3(3.25,.27,0.),Vector3(-3.,.46,-1.25),Vector3(.0,.30,-3.7),Vector3(1.86,.42,2.9),Vector3(0,.4,3.35)]
	for i in views.size():
		_trial_camera=views[i]
		await get_tree().create_timer(.13).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path.path_join("idle%d.png"%i))
	_trial_camera=Vector3(-2.66,.81,-2.94)
	for slot in [0,1,2]:
		_select_trial(ps,slot)
		await get_tree().create_timer(.38).timeout
		for j in 3:
			unit.fight._attack(false)
			var seconds:=rig.style.duration_sec
			for f in 6:
				await get_tree().create_timer(seconds*.135).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(path.path_join("act%d_%d_%d.png"%[slot,j,f]))
			await get_tree().create_timer(seconds*.20+.06).timeout
	_select_trial(ps,0)
	await get_tree().create_timer(.85).timeout
	_trial_camera=Vector3(4.3,.28,.12)
	var start:=unit.global_position
	unit.bot_dodge=true
	for i in 17:
		await get_tree().create_timer(.046).timeout
		await RenderingServer.frame_post_draw
		print("TUMBLE ",i," ",unit.fight._dodge_t," travel ",start.distance_to(unit.global_position))
		get_viewport().get_texture().get_image().save_png(path.path_join("roll%d.png"%i))
	if absf(start.distance_to(unit.global_position)-3.)>.10:
		push_error("Short roll travel outside tolerance")
	print("STUDY_DONE")
