extends SceneTree
## F789 (fair hitboxes): how far every blow REALLY reaches in the game, next to how far it LOOKS like it reaches.
## Builds the dwarf with each weapon and every creature (like tools/hitbox_preview.gd), plays each swing and follows
## its hit box (HitShapes) frame by frame while it strikes.
##   looks  = how far in front the hit box gets + how far the victim's body sticks out toward it
##   game   = the distance the fight code allows (centre to centre)
##   extra  = game - looks: plus = the blow reaches further than it looks, minus = shorter.
##   godot --audio-driver Dummy --path . --script res://tools/reach_measure.gd -- claude=reach_measure [out=<file.json>] [write=1]
## write=1 also rewrites src/combat/fair_reach_table.gd (what FairReach judges blows by): run it again after a
## weapon, swing or creature model changes.

const CONE := 45.0  ## degrees either side of straight ahead that count as "in front"

var out := "user://reach_measure.json"
var write := false
const TABLE := "res://src/combat/fair_reach_table.gd"
const SQUASH := 1.15  ## a creature without a skeleton stretches forward this much as it bites (Monster.show_tell)
var stage: Node3D
var rows: Array = []
var bodies := {}  ## creature kind -> how far its body sticks out in front (m)
var dwarf_body := 0.0


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
		elif a == "write=1":
			write = true
	_run.call_deferred()


func _run() -> void:
	create_timer(420.0, true, false, true).timeout.connect(func() -> void:
		print("REACH gave up: took too long (a script error?)")
		quit(1))  # (a script error stops the run without closing the game)
	await process_frame
	# --- the dwarf's own body (what a creature has to touch) ----------------
	var dm := await _dwarf("")
	dwarf_body = _front(dm.hit_shapes, true, [], dm.global_position)
	print("REACH dwarf body sticks out %.2f m in front" % dwarf_body)
	# --- every creature's body ----------------------------------------------
	for kind: String in Monsters.LIST.keys():
		var c := await _creature(kind)
		bodies[kind] = _front(c[1], true, [], (c[0] as Node3D).global_position)
	# --- the dwarf's weapons -------------------------------------------------
	for w in [["sword", "sword_copper"], ["axe", "axe_copper"], ["mace", "mace_copper"], ["spear", "spear_copper"],
			["axe_2h", "axe_2h_copper"], ["mace_2h", "mace_2h_copper"], ["pickaxe", "pickaxe_copper"]]:
		for step in Combat.WEAPONS[w[0]].combo.size():
			await _dwarf_swing(w[0], w[1], false, step)
		await _dwarf_swing(w[0], w[1], true, 0)
	# --- every creature attack ----------------------------------------------
	for kind: String in Monsters.LIST.keys():
		var d: Dictionary = Monsters.LIST[kind]
		for atk: Dictionary in d.get("attacks", []):
			if int(atk.get("damage", 0)) <= 0 or atk.has("bolt") or atk.has("ring") or atk.has("pour") or atk.has("slam") or atk.get("spit", false):
				continue  # (thrown, waves, floods: not a reach)
			await _creature_attack(kind, d, atk)
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify({dwarf_body = dwarf_body, bodies = bodies, rows = rows}, "  "))
	f.close()
	if write:
		_write_table()
	print("REACH done: %d rows in %s" % [rows.size(), ProjectSettings.globalize_path(out)])
	quit()


func _clear() -> void:
	if stage:
		stage.queue_free()
		await process_frame
	stage = Node3D.new()
	root.add_child(stage)


func _dwarf(item: String) -> DwarfModel:
	await _clear()
	var dm := DwarfModel.new()
	dm.art = "dwarf"
	stage.add_child(dm)
	for i in 4:
		await process_frame
	dm.set_held(item)
	for i in 6:
		await process_frame
	dm.hit_shapes.sync()
	return dm


func _creature(kind: String) -> Array:
	await _clear()
	var d: Dictionary = Monsters.LIST[kind]
	var holder := Node3D.new()
	stage.add_child(holder)
	var model := MonsterModel.build(String(d.get("shape", kind)), d.get("color", Color.GRAY), float(d.get("size", 1.0)), false, kind, 1)
	holder.add_child(model)
	for i in 3:
		await process_frame
	var hs := HitShapes.for_monster(model, kind, d)
	for i in 4:
		await process_frame
	var rig := CreatureRig.find(model)
	if rig and rig.ap and rig.ap.has_animation("Idle") and not d.get("ghost", false):
		rig.ap.play("Idle")
		await process_frame
	hs.sync()
	return [holder, hs, rig]


## How far in front (-Z, the way they all face) the named parts get: the farthest point within the cone,
## measured flat from `o`. hurt = the body bubbles instead (names ignored).
func _front(hs: HitShapes, hurt: bool, names: Array, o: Vector3) -> float:
	var best := 0.0
	if hs == null:
		return best
	hs.sync()
	for p: HitShapes.Part in hs.parts:
		if p.hurt != hurt or (not hurt and not p.name in names) or not is_instance_valid(p.area) or p.shape.shape == null:
			continue
		for q: Vector3 in _points(p):
			var flat := Vector2(q.x - o.x, q.z - o.z)
			if flat.length() < 0.001:
				continue
			var ang := rad_to_deg(flat.angle_to(Vector2(0, -1)))
			if absf(ang) <= CONE:
				best = maxf(best, flat.length())
	return best


## Points on the surface of a part (enough to find its far edge).
func _points(p: HitShapes.Part) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var seg := HitShapes._seg(p)
	if not seg.is_empty():
		var r: float = seg[2]
		for i in 9:
			var c: Vector3 = (seg[0] as Vector3).lerp(seg[1], i / 8.0)
			for k in 16:
				var a := TAU * k / 16.0
				pts.append(c + Vector3(cos(a), 0, sin(a)) * r)
		return pts
	var t := p.area.global_transform
	var h := HitShapes._half(p)
	for x in [-1, 1]:
		for y in [-1, 1]:
			for z in [-1, 1]:
				pts.append(t * (h * Vector3(x, y, z)))
	return pts


func _dwarf_swing(w: String, item: String, heavy: bool, step: int) -> void:
	var dm := await _dwarf(item)
	var dur: float = Combat.WEAPONS[w].heavy_speed if heavy else Combat.WEAPONS[w].light_speed
	dur = maxf(dur, 0.6)
	var part := "slam" if (w == "mace_2h" and heavy) else "weapon"
	if dm.hit_shapes.get_part("weapon") == null:
		print("REACH %s: no weapon box" % w)
		return
	dm.attack(dur, heavy, step)
	var t0 := Time.get_ticks_msec()
	var best := 0.0
	var best_any := 0.0
	while Time.get_ticks_msec() - t0 < dur * 1000.0:
		await process_frame
		var at := (Time.get_ticks_msec() - t0) / 1000.0 / dur
		var f := _front(dm.hit_shapes, false, [part], dm.global_position)
		best_any = maxf(best_any, f)
		if at >= 0.25 and at <= 0.6:  # the strike (DwarfModel.attack lights the box 0.25-0.55)
			best = maxf(best, f)
	var reach: float = Combat.WEAPONS[w].reach + 0.5
	if w == "mace_2h" and heavy:
		reach = 2.5
		best = HitShapes.SLAM_RADIUS
	var row := {who = "dwarf", w = w, heavy = heavy, what = "%s %s" % [w, "heavy" if heavy else "hit %d" % (step + 1)], tip = best, tip_any = best_any, per = {}}
	# Against each creature: the game hits within reach + size*0.4 (DwarfFight._impact), it looks like a hit within
	# tip + that creature's body.
	for kind: String in bodies:
		var game := reach + float(Monsters.LIST[kind].get("size", 1.0)) * 0.4
		row.per[kind] = [snappedf(game, 0.01), snappedf(best + float(bodies[kind]), 0.01)]
	rows.append(row)
	var ex := []
	for kind: String in row.per:
		ex.append(row.per[kind][0] - row.per[kind][1])
	ex.sort()
	print("REACH %-22s tip %.2f m (whole swing %.2f) | extra vs creatures: least %+.2f, middle %+.2f, most %+.2f" % [row.what, best, best_any, ex[0], ex[ex.size() / 2], ex[-1]])


func _creature_attack(kind: String, d: Dictionary, atk: Dictionary) -> void:
	var c := await _creature(kind)
	var holder: Node3D = c[0]
	var hs: HitShapes = c[1]
	var rig: CreatureRig = c[2]
	var part: String = HitShapes.ATTACK_PART.get(atk.name, "weapon")
	var tell := float(atk.get("tell", 0.8))
	var best := 0.0
	var how := "still"
	if hs.get_part(part) == null:
		how = "no '%s' box" % part
	elif rig:
		how = "swing"
		rig.attack(String(atk.get("anim", "1H_Melee_Attack_Chop")), tell, false, false)
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < (tell + 0.25) * 1000.0:
			await process_frame
			best = maxf(best, _front(hs, false, [part], holder.global_position))
	else:
		best = _front(hs, false, [part], holder.global_position)
	var reach := float(atk.get("reach", 1.5))
	if atk.get("lunge", false):
		reach = float(atk.get("lunge_reach", float(d.get("size", 1.0)) * 0.6 + 0.8))
		how += " +lunge"
	if atk.get("dive", false):
		how += " +dive"
	var game := reach + 0.8  # MonsterManager._in_reach (before F789)
	var looks := best + dwarf_body
	# Judged by FairReach: a plain swing (not a charge, leap, dive or splash) of a skeleton creature whose weapon box was
	# found. Bugs and snails (no skeleton: "still") keep the old rule: their jaw boxes measured shorter than their own
	# bodies, so the numbers can't be trusted.
	var fair: bool = how == "swing" and not (atk.get("lunge", false) or atk.get("dive", false) or atk.has("leap") or atk.has("splash")) and best > 0.3
	var tip := best * (SQUASH if how == "still" else 1.0)
	rows.append({who = kind, what = atk.name, reach = reach, part = part, how = how, tip = tip, game = game, looks = looks, fair = fair})
	print("REACH %-16s %-20s %-14s tip %.2f | game %.2f looks %.2f extra %+.2f" % [kind, atk.name, how, best, game, looks, game - looks])


## FairReachTable: the measured distances, as GDScript (no file to load at run time).
func _write_table() -> void:
	var weapon := {}
	var heavy := {}
	var attack := {}
	for r: Dictionary in rows:
		if r.who == "dwarf":
			if r.w == "mace_2h" and r.heavy:
				continue  # (the ground slam is a zone round him, not a reach)
			var t: Dictionary = heavy if r.heavy else weapon
			t[r.w] = maxf(float(t.get(r.w, 0.0)), float(r.tip))  # (a combo's hits: its longest)
		elif r.fair:
			attack[r.who + "|" + r.what] = r.tip
	var txt := "class_name FairReachTable
## Written by tools/reach_measure.gd (write=1), F789: how far each blow's hit box really gets in front of
"
	txt += "## the one swinging (m, flat from its middle), measured from the swings themselves. Don't edit: measure again.

"
	txt += "const DWARF_BODY := %.2f  ## how far the dwarf's body sticks out in front
" % dwarf_body
	txt += "const WEAPON := %s  ## the dwarf's light swings (a combo's longest hit)
" % _dict(weapon)
	txt += "const HEAVY := %s
" % _dict(heavy)
	txt += "const BODY := %s  ## how far each creature's body sticks out in front
" % _dict(bodies)
	txt += "const ATTACK := %s  ## creature|attack -> its weapon's (or jaws') reach
" % _dict(attack)
	var f := FileAccess.open(TABLE, FileAccess.WRITE)
	f.store_string(txt)
	f.close()
	print("REACH wrote %s (%d attacks)" % [TABLE, attack.size()])


func _dict(d: Dictionary) -> String:
	var keys := d.keys()
	keys.sort()
	var parts := []
	for k in keys:
		parts.append("
	%s: %.2f," % [JSON.stringify(k), float(d[k])])
	return "{" + "".join(parts) + "
}"
