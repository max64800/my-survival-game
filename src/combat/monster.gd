class_name Monster
extends CharacterBody3D
## One monster. On the host it thinks (states from combat doc 5.1); on other computers it
## just copies the position the host sends ("puppet").
##
## Idle → Wander → Alert → Chase → Attack (tell → hit) → Recover → Chase …
## Stunned (stun meter full) · Return (gave up: walks home, heals) · Sleep (Rustwights)

enum State { IDLE, WANDER, ALERT, CHASE, ATTACK, RECOVER, STUNNED, RETURN, SLEEP, FLEE }

const MONSTER_LAYER := 64
const RECOVER_TIME := 0.7

var uid := 0
var kind := "rock_snail"
var leader := false
var variant := ""  ## crystal colour ("" = normal), combat doc 7
var pack_id := 0
var hp := 30.0
var state := State.IDLE
var dummy := false  ## the Monster Arena's stand-still mode: no walking, no attacks; hits, stun and death still work
var home := Vector3.ZERO
## A dungeon creature's dungeon and room (owner, Nov 20: "the pack came out and crushed me in the hallway"): it never
## steps out of its room, gives up when you leave it, and never walks under a crusher.
## Lampwick Drift (owner, Nov 20: "if I aggro them from another room, they go to me"): its map says chase_out, and
## there a woken creature follows you anywhere in the dungeon (only a long way from home does it give up).
## dungeon_wake: more rooms where seeing you wakes it (the rats above the carts wake when you come into the junction).
var dungeon := {}
var dungeon_room := ""
var dungeon_wake: Array = []
var target_peer := 0
var stun := StunMeter.new()
## A dungeon's own toughness for this one (its plan's creature "tough": {hp, stun} multipliers; Orrin's skeletons, F1037).
var tough := {}
var boosted := false  ## a living pack leader is near
var data: Dictionary
var model: Node3D
var hit_shapes: HitShapes  ## hurt bubbles + what it hits with (HitShapes)
const Relics = preload("res://src/art/enemy_relics.gd")
var relics: Relics
var rig: CreatureRig  ## only looks: a creature that moves by a skeleton (null: one that moves by named parts)
var _rise_pending := false  ## host: it started getting up; tell everyone (think)
var _timer := 0.0
var _leap_to := Vector3.INF  ## where a Hammerfall leap lands (the target's spot when it began)
const CHARGE_DAZE := 3.0  ## seconds a monster stands catching its breath after a pounce (F111; not a real daze)
const CHARGE_STARS := 2.5  ## s a creature is really dazed (stars) after every charge, hit or miss (owner F471);
## a creature's own `charge_stars` wins (beetles 5 s: owner F1334, Dec 11, "very hard to deal with multiple beetles")
const WOBBLY := 0.7  ## F594 step 2: stun meter this full = it sways and sweats (F1228) (one more good hit stuns it)
const CHARGE_AIM := 0.45   ## rad: a target this far off its nose is still charged at; farther, it runs where it looks
const CHARGE_GRIP := 80.0  ## m/s² a charging beetle speeds up (a normal step is 20: the charge died after 2-4 m, F472)
const CHARGE_RUN_PART := 0.6  ## a charge: it rears up for the first 40% of its wind-up, then runs for the last 60%
var _think := 0.0
var _attack: Dictionary = {}
var _wander_to := Vector3.INF
var _no_progress := 0.0
var _best_dist := INF
var _net_pos := Vector3.ZERO
var _net_yaw := 0.0
var _hp_label: Label3D
var _bar_fill: EnemyBar
var _stars: Node3D            ## only looks: the stars that circle a dazed creature's head (owner F449)
var _sweat: Node3D            ## only looks: the dizzy swirl over a nearly stunned (wobbly) creature's head (F1277)
var _bars: Node3D
var _flash := 0.0
var tell_red := false  ## this wind-up can't be parried with a weapon (shield or nothing): the off-screen arrow goes red (HitArrows, F765)
## Rock Snail (data.shell_hide): seconds left hidden in the shell, and how many of its hiding marks (health) it has used.
var shell_left := 0.0
var shell_hits := 0
var shell_shut := false  ## everyone: the snail is hiding right now (hits on it clank)
var _charging := 0.0     ## only looks: seconds of a beetle charge left (red eyes, dust trail)
var _charge_len := 1.0   ## only looks: that charge's wind-up (tell) in seconds
var _dust_t := 0.0
var _flap_was := 0.0
var _move_t := 0.0  ## s until the next walking sound
var _flinch := 0.0       ## only looks: a quick jolt back when hit
var _tell_at := -100.0  ## F1182: the looks clock when the wind-up started (CritterMoves)
var _tell_len := 0.0
var _was_wobbly := false  ## (host) wobbly last tick: when its meter drains below WOBBLY, everyone's sway stops
var _charge_dir := Vector3.ZERO  ## straight_charge: the direction locked when the charge starts
var _crashed := false  ## a wall_crash charge ran into a wall (the Crucible Captain): dazed when it ends
var _alt := INF                  ## swoops: the height this flyer is heading for
var _ceiling := INF              ## swoops: the rock above it (checked 4 times a second; F420)
var _ceiling_check := 0.0
## Bats (F460): circling you before a dive, and the dive itself (host), and its trail (everyone, only looks).
var _orbit_a := 0.0          ## where on its circle round you it is (radians)
var _orbit_r := 5.0          ## how wide it circles
var _orbit_dir := 1.0        ## which way round
var _dive_wait := 99.0       ## seconds of circling before it may dive (99: no circle picked yet)
var _dive_dir := Vector3.ZERO  ## the straight line of this dive (locked when it starts: sidestep it)
var _dive_speed := 13.0
var _dive_out := false       ## flying on and climbing away after a dive
var _trail_left := 0.0       ## only looks: seconds it still leaves a trail
var _trail_pts: Array = []   ## only looks: [position, age, right side] of the trail behind it
var _streak: MeshInstance3D
var _vy := 0.0               ## only looks: how fast it rises or sinks (to tip its nose)
var _rise := 0.0
var _last_pos := Vector3.ZERO
var _body_shape: CollisionShape3D  ## its body (a capsule standing up from its feet)
var _roosted := false  ## the body hangs down from the ceiling (a sleeping bat)
var _speed := 0.0
var _clock := 0.0
var _size := 1.0
var _blink := 8.0
var ailments := Ailments.new()  ## host: burn / chill / poison on this monster (doc 2.6)
var last_hitter := 0
var hit_by := {}  ## host: peer -> clock time of their last hit (Pack Hunters perk)
var _dot_sync := 0.0
var _trail := 10.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var _kd_daze := 0.0  ## finisher knockdown: seconds left frozen on the floor before rising
var _kd_looks := -1.0  ## (looks, everyone) seconds left on the floor; below -0.5 = long up (may stand dazed again)


func setup(p_uid: int, p_kind: String, p_leader: bool, p_home: Vector3, p_variant: String = "", p_tough: Dictionary = {}) -> void:
	uid = p_uid
	tough = p_tough
	kind = p_kind
	leader = p_leader
	home = p_home
	data = Monsters.info(kind)
	variant = p_variant if Monsters.VARIANTS.has(p_variant) and not data.get("no_variant", false) else ""
	hp = max_hp()  # (more players: more health, F532)
	stun = StunMeter.new(data.stun * (Monsters.LEADER.stun if leader else 1.0) * (Monsters.VARIANT_STATS.stun if variant != "" else 1.0) 		* float(tough.get("stun", 1.0)), 3.0)
	stun.grow = STUN_GROW
	stun.never = data.get("no_stun", false)  # (F1307: the Forge Golem)
	if data.get("party_hp", -1.0) >= 0.0:  # (the Iron King: harder to stun with friends too, owner Dec 4)
		stun.max_value *= 1.0 + float(data.party_hp) * (Monsters.party() - 1)
	state = State.SLEEP if data.get("sleeps", false) else State.IDLE
	_timer = randf_range(3.0, 8.0)
	if data.get("ghost", false):
		# Owner, Nov 25 (4th round): "I don't want ghosts to have the stun whatsoever": no hit, parry or blow ever
		# fills a ghost's stun (no stars, no falling apart), so after every mist jump it can swing at once.
		stun.max_value = 1.0e9  # (not INF: a friend's copy multiplies it by 0)
		# "I can bait them and they get stuck on the stairs": the stone stairs are 45-degree slopes, just too steep
		# for a creature's default grip (45): it slid back down. It climbs what a dwarf climbs (Dwarf: 52).
		floor_max_angle = deg_to_rad(52.0)
		floor_snap_length = 0.45


func _ready() -> void:
	collision_layer = MONSTER_LAYER
	collision_mask = World.TERRAIN_LAYER | PieceNode.PIECE_LAYER
	# F1348 (owner Dec 11, Tomb of Hald): two ghosts on the stairs jammed each other in a round doorway and just
	# stood there. Ghosts float through each other (and every other creature); walkers still bump.
	if not data.get("flies", false) and not data.get("ghost", false):
		collision_mask |= MONSTER_LAYER  # walkers bump into each other, never overlap (owner, F233); a bat flock doesn't
	set_meta("monster_uid", uid)
	var s: float = data.size * (Monsters.LEADER.size if leader else 1.0)
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = float(data.get("body_r", 0.35)) * s + 0.1  # (body_r: the Forge Golem's wide body)
	cap.height = maxf(cap.radius * 2.0, float(data.height) * s if data.has("height") else 0.9 * s + 0.3)
	shape.shape = cap
	shape.position = Vector3.UP * cap.height * 0.5
	add_child(shape)
	_body_shape = shape
	# A bat roost is one look per cave (owner, Nov 19: "5 frost ones, or 5 ember ones"); everyone else its own.
	var look_seed := pack_id if pack_id >= MonsterManager.BAT_KEY else -1
	model = MonsterModel.build(data.shape, data.color, s, leader, kind, uid, variant, look_seed)  # uid: same individual for everyone
	_size = s
	add_child(model)
	rig = CreatureRig.find(model)  # (a skeleton creature: it plays its model's own moves)
	hit_shapes = HitShapes.for_monster(model, kind, data)  # hurt bubbles + what it hits with (F9 shows them)
	if rig and data.get("front_shield", false):
		rig.hold_shield()  # (the Prop Warden: his plank shield up in front while he comes at you, F548)
		rig.shield_always = data.get("shield_always", false)  # (F1357: up through his swings too)
		if rig.shield and data.get("shield_front", false):
			rig.shield.front_guard()  # (the Vault Captain: flat in front of his chest, not out at his side: F1387)
		elif rig.shield and kind in ["prop_warden", "halfhelm"]:
			rig.shield.front_guard(true)  # F1388: centre the shield, preserve their own recovery windows.
		if data.get("shield_drops", false):
			rig.shield_rest = float(data.get("recover", RECOVER_TIME))  # (the Vault Captain lowers it after each swing)
	if Relics.supports(kind):
		relics = Relics.new()
		relics.fit(model, kind, data, rig)
		if relics.motion and relics.motion.kind != "":
			rig.trail_axis = relics.motion.axis
	elif rig and data.get("spin_flat", false):
		rig.flat_spin()
	if rig and state == State.SLEEP and data.get("rises", false):
		if not data.get("statue", false):  # (a King's Guard statue faces the way the dungeon set him up: its yaw)
			model.rotation.y = fposmod(float(uid) * 2.39996, TAU)  # (each lies its own way: owner, Nov 20, "all the same direction")
		rig.lie()  # scattered on the floor until someone comes near (F462)
	if variant != "" and not data.get("plain_crest", false):
		# (plain_crest: spiders and bats wear none, owner Dec 1, F1029: "they don't need them, remove"; beetles none either,
		# owner Dec 11, F1330: "they do not look good, like red spikes on top of the beetle")
		# Crystal variants: glowing crystals on the back that light up the cave around them
		# (creatures made from the approved pictures already wear their variant's look).
		var vc: Color = Monsters.VARIANTS[variant].color
		if not model.get_meta("variant_look", false):
			MonsterModel.add_crystals(model, vc)
		var light := OmniLight3D.new()
		GraphicsSettings.cheap_light(light, 30.0)  # off smoothly when far away (owner, Nov 19)
		light.light_color = vc
		light.omni_range = 5.0 + s * 2.0
		light.light_energy = 1.0
		light.position = Vector3.UP * cap.height
		add_child(light)
	_hp_label = Label3D.new()
	_hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_hp_label.position = Vector3.UP * (cap.height + 0.4 - float(data.get("bar_lower", 0.0)))  # (bar_lower: a big body whose head is under its capsule's top, F1016)
	_hp_label.pixel_size = 0.004
	_hp_label.font_size = 32
	_hp_label.outline_size = 8
	_hp_label.no_depth_test = true
	_hp_label.visibility_range_end = 25.0
	add_child(_hp_label)
	# Health bar: a little iron-framed bar that always faces the camera (EnemyBar, F1111). (No stun bar: dazed shows as stars, F449.)
	_bars = Node3D.new()
	_bars.position = _hp_label.position + Vector3.DOWN * 0.18
	add_child(_bars)
	_bar_fill = EnemyBar.new()
	_bars.add_child(_bar_fill)
	_net_pos = global_position
	_update_label()


## Only looks: the snail pulls into its shell (or comes back out). The host decides when.
func show_shell(hidden: bool) -> void:
	MonsterModel.set_shell(model, hidden)
	if hidden and not shell_shut:
		Sfx.play("shell_clunk", global_position, 0.0, _voice())
	shell_shut = hidden


## Only looks: the pile of bones gets up (the host decided; everyone plays it).
func show_rise() -> void:
	_risen = true
	if rig:
		rig.rise()
		# (a dry rattle of bones; F1230, owner Dec 8: it was "dig_soft", a rock hitting dirt, and in a fight it sounded
		# like falling stone over and over)
		Sfx.play("bones_move", global_position, -8.0, 0.85 * _voice())


var _risen := false  ## only looks: it got up (a fighting stance from now on)


func _awake_looks() -> bool:
	return _risen or state in [State.ALERT, State.CHASE, State.ATTACK, State.RECOVER, State.STUNNED]


## Bigger creatures sound deeper.
func _voice() -> float:
	return clampf(1.0 / sqrt(maxf(_size, 0.3)), 0.6, 1.4)


## Only looks: a quick white flash and a little "punch" when something hits us.
func hit_flash() -> void:
	if model == null:
		return
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.albedo_color = Color(1.0, 0.95, 0.85, 0.75)
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = glow
	if rig:
		# A skeleton creature flinches with its own move (owner F464: the pack's flinch plus our white flash).
		rig.hit()
		if relics and rig._busy_kind == "hit":
			relics.hurt_time = 0.0
		var fade := create_tween()
		fade.tween_property(glow, "albedo_color:a", 0.0, 0.16)
		fade.tween_callback(func():
			for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
				if mi.material_overlay == glow:
					mi.material_overlay = null)
		return
	_flinch = 1.0  # jolts back (see _process)
	var base: Vector3 = model.get_meta("base_scale", model.scale)
	model.set_meta("base_scale", base)
	# Squash and stretch (owner, Nov 18, the Disney rules): squashed flat by the blow, it springs up a little too tall,
	# then settles.
	var t := create_tween()
	t.tween_property(model, "scale", base * Vector3(1.16, 0.84, 1.16), 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(model, "scale", base * Vector3(0.94, 1.08, 0.94), 0.08).set_trans(Tween.TRANS_SINE)
	t.tween_property(model, "scale", base, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(glow, "albedo_color:a", 0.0, 0.16)
	t.tween_callback(func():
		for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			if mi.material_overlay == glow:
				mi.material_overlay = null)


## Only looks: the monster is already gone from the game. Its body tips over and sinks into
## the ground in a puff of dust, instead of popping out of existence.
## F1218 (owner, Dec 8, Brassgate: "if I defeat the boss near the wall, sometimes he falls through the wall"): a big
## creature (or a boss) killed with its back to a wall steps out from it first, so its fall, its bones and the stone
## they turn into stay in the room. Every computer does the same from its own copy, before the body stops colliding.
func _step_off_walls() -> void:
	if not is_inside_tree() or data.get("ghost", false) or data.get("flies", false):
		return
	var size := float(data.get("size", 1.0))
	if size < 1.1 and not big_bar():
		return
	var push := wall_clearance(size * 0.6 + 0.7)
	if push.length() > 0.01:
		move_and_collide(push)  # (stops at anything in the way: never into another wall)


## How far to move (flat) so no wall is closer than `reach` around it: one push per wall (by its facing), so a corner
## pushes out of both walls.
func wall_clearance(reach: float) -> Vector3:
	var space := get_world_3d().direct_space_state
	var need := {}  # rounded wall facing -> [facing, how far]
	for h: float in [0.5, 1.2]:
		var from := global_position + Vector3.UP * h
		for i in 16:
			var dir := Vector3(cos(TAU * i / 16.0), 0.0, sin(TAU * i / 16.0))
			var q := PhysicsRayQueryParameters3D.create(from, from + dir * reach)
			q.collision_mask = World.TERRAIN_LAYER
			q.exclude = [get_rid()]
			var hit := space.intersect_ray(q)
			if hit.is_empty():
				continue
			var n: Vector3 = hit.normal
			n.y = 0.0
			if n.length() < 0.7:
				continue  # (a floor or a slope, not a wall)
			n = n.normalized()
			var short: float = reach - (from - (hit.position as Vector3)).dot(n)
			var key := Vector2i(roundi(n.x * 4.0), roundi(n.z * 4.0))
			if short > 0.0 and short > float(need.get(key, [n, 0.0])[1]):
				need[key] = [n, short]
	var push := Vector3.ZERO
	for k in need:
		push += (need[k][0] as Vector3) * float(need[k][1])
	return push.limit_length(reach)


## `statue` >= 0: it turns into that stone statue (owner, Nov 18: everything that dies turns to stone; mine it).
func die_visual(statue := -1) -> void:
	if relics: relics.stop_motion()
	hp = minf(hp, 0.0)  # (dead is dead: the boss bar showed a sliver left after the kill, owner Dec 1)
	_step_off_walls()
	set_physics_process(false)
	set_process(false)
	_set_looks_every(1)  # (F750: its bones play the fall by themselves again, now that _process is off)
	if _stars:  # (owner, Nov 20: the daze stars stayed on the stone corpse)
		_stars.queue_free()
		_stars = null
	if _sweat:
		_sweat.queue_free()
		_sweat = null
	collision_layer = 0
	collision_mask = 0
	for l in find_children("*", "Label3D", true, false):
		l.visible = false
	if _bars:
		_bars.visible = false
	if rig is GhostRig and is_inside_tree():
		Ghost.vanish(self)  # a ghost fades into mist (no bones, no stone); it is gone when the mist is
		return
	if rig is IronKingRig and is_inside_tree():
		(rig as IronKingRig).vanish(self)  # F988: he staggers, breaks into his ghost dots and they drift up and fade
		return
	if rig is KingsGuardRig and is_inside_tree():
		Statue.from_guard(self, model, statue, rig)  # F1052: he topples over and turns to stone (mine him for his scrap)
		queue_free.call_deferred()
		return
	if rig and is_inside_tree():
		# A skeleton falls apart into a pile of bones, then the bones turn to stone (owner F463).
		Statue.from_rig(self, model, statue, rig)
		queue_free.call_deferred()
		return
	if data.get("ash_burst", false) and is_inside_tree():
		Fx.ash_burst(get_parent(), global_position + Vector3.UP * 0.6 * _size, _size)  # F1305: the Soot Moth bursts into ash and embers
		queue_free.call_deferred()
		return
	if data.get("ragdoll", true):  # (every creature, owner Nov 18)
		# It goes limp and falls apart into physics pieces, pushed away from the player (Ragdoll, owner Nov 18).
		var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
		var from := cam.global_position if cam else global_position + Vector3.BACK
		# F602: killed during wind-up (rearing, velocity≈0) → give the ragdoll a small push in the charge direction.
		if state == State.ATTACK and _attack.get("lunge", false) and data.get("straight_charge", false) \
				and velocity.length() < 1.0 and model:
			var fwd := -Basis(Vector3.UP, model.rotation.y).z
			fwd.y = 0.0
			if fwd.length() > 0.1:
				velocity = fwd.normalized() * 2.5
		if Ragdoll.make(self, model, from, velocity, statue):  # (killed in a charge, it flies on)
			queue_free.call_deferred()
			return
	if statue >= 0 and is_inside_tree():  # (no ragdoll: it tips over where it stands and turns to stone there)
		Statue.from_model(self, model, statue)
		queue_free.call_deferred()
		return
	var t := create_tween()
	t.tween_property(model, "rotation:z", deg_to_rad(80.0) * (1.0 if uid % 2 == 0 else -1.0), 0.35) 		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.3)
	t.tween_property(model, "position:y", model.position.y - 0.6, 0.6)
	t.parallel().tween_property(model, "scale", model.scale * 0.3, 0.6)
	t.tween_callback(queue_free)


func max_hp() -> float:
	var auth := GameAuthority.instance
	return Monsters.max_hp(kind, leader, variant, Monsters.party()) * float(tough.get("hp", 1.0)) * (auth.enemy_scale() if auth else 1.0)


## Numbers for damage math.
func stats() -> Dictionary:
	return Monsters.target_stats(kind, leader, variant)


## The attacks it can use.
func attack_options() -> Array:
	if not data.has("rage_at"):
		return data.attacks
	# F1094 (owner, Dec 2): a rage part: under `rage_at` of his health his rage moves (rage_only) join in.
	var raging := hp <= max_hp() * float(data.rage_at)
	return data.attacks.filter(func(a: Dictionary) -> bool: return raging or not a.get("rage_only", false))


func is_alive() -> bool:
	return hp > 0.0


## How strong its hits are right now (leader ×1.3, pack boost +20%).
func damage_mult() -> float:
	return (Monsters.LEADER.damage if leader else 1.0) * (1.0 + (Monsters.PACK_BOOST.damage if boosted else 0.0)) \
		* (Monsters.VARIANT_STATS.damage if variant != "" else 1.0)


# ================================================================== host brain

var _knock := Vector3.ZERO  ## (host) a push from a hit, fading out fast
var _goal := Vector3.INF    ## (host) where it wants to get to, height and all (the dwarf it chases, its home): climbers
var _stop := 0.0            ## (looks) a frozen blink when hit
var _rest := 0.0            ## (host) standing still: seconds until it checks the floor again (speed, owner Nov 19)
var far_dt := 0.0           ## (host) time saved up while it thinks less often, far from every dwarf


## Host: pushed by a hit (speed in m/s, away from the hitter). It slides back and stops quickly.
func knock(push: Vector3) -> void:
	if data.get("ghost", false) or data.get("iron_brain", false):  # (nor the Iron King: a 2.6 m king in iron)
		return  # owner, Nov 25: "make sure I cannot knock away ghosts" (a combo's last blow threw it out of reach)
	_knock = Vector3(push.x, 0.0, push.z)


## Host: the Iron King's fight (F988 step 3; his moves F981). His brain (IronKingBrain) picks each move; the order goes
## to every computer (MonsterManager.king_order), and each plays the same move on its copy of him. While a move plays
## it carries his look (the charge's run, the lunge's step, the Fade and Rush): this body follows his look then, and
## between moves he walks his body at you (or backs off for the charge's run-up) and his look follows it.
var _brain: IronKingBrain


func _king_think(delta: float, target: Node3D, mgr: Node) -> void:
	var r := rig as IronKingRig
	if r == null or r.king == null or not is_instance_valid(r.king):
		_move(delta, Vector3.ZERO, 0.0)
		return
	if r.lying or r.waking():  # (rising off his throne and walking down its steps)
		_move(delta, Vector3.ZERO, 0.0)
		return
	if _brain == null:
		_brain = IronKingBrain.new()
	_brain.health = clampf(hp / maxf(max_hp(), 1.0), 0.0, 1.0)
	var k := r.king
	if k.busy > 0.0 or is_instance_valid(k.fading):
		var gap := (k.global_position - global_position) * Vector3(1, 0, 1)
		if gap.length() > 2.5:  # (he gathered somewhere else: the Fade and Rush, a phase change)
			global_position = Vector3(k.global_position.x, global_position.y, k.global_position.z)
			velocity = Vector3(0, velocity.y, 0)
			_move(delta, Vector3.ZERO, 0.0)
		else:
			_move(delta, gap.normalized() if gap.length() > 0.05 else Vector3.ZERO, minf(gap.length() / maxf(delta, 0.001), 12.0))
		model.rotation.y = k.rotation.y
		return
	var o := _brain.think(delta, global_position, target.global_position)
	if not o.is_empty():
		mgr.king_order(self, king_in_room(o, target.global_position))
		_move(delta, Vector3.ZERO, 0.0)
		return
	var to := (target.global_position - global_position) * Vector3(1, 0, 1)
	_face(target)
	if _brain.step == 0 or to.length() < 0.1:
		_move(delta, Vector3.ZERO, 0.0)
		return
	_move(delta, to.normalized() * float(_brain.step), _brain.walk_speed())


## Host: a move order whose landing spot is outside his hall (a phase change's `to`, the Fade and Rush gathering
## behind you with your back to a wall) comes back on the other side of you instead, or where he stands.
func king_in_room(o: Dictionary, target: Vector3) -> Dictionary:
	if dungeon.is_empty():
		return o
	var key := "to" if o.what == "phase" else ("pos" if o.what == "rush" else "")
	if key == "" or _king_room_ok(o[key]):
		return o
	var spot: Vector3 = o[key]
	var other := target + (target - spot) * Vector3(1, 0, 1)  # (mirrored through you)
	other.y = spot.y
	if not _king_room_ok(other):
		other = global_position
	o[key] = other
	o.yaw = IronKingBrain._yaw_to(other, target) + (IronKingBrain.aim_turn(o.what, float(o.get("run", 0.0))) if o.what != "phase" else 0.0)
	return o


func _king_room_ok(p: Vector3) -> bool:
	# (1.2 m clear of every wall: the room box's own distance, his feet 1.5 m above its floor)
	return DungeonMap.sdf(dungeon, p + Vector3.UP * 1.5) > 1.2 and DungeonMap.space_at(dungeon, p + Vector3.UP) == dungeon_room


## F594 step 3 (owner's pick): only normal creatures are knocked down; elites and bosses only stun. Ghosts never
## (owner Nov 25), flyers and anything up a wall or hiding in its shell neither.
func can_knock_down() -> bool:
	return is_alive() and Monsters.rank(kind, leader, variant) == "normal" and not data.get("ghost", false) and not data.get("no_stun", false) 		and not data.get("flies", false) and not clinging() and shell_left <= 0.0 and _kd_daze <= 0.0


## Host: non-lethal knockdown for `duration` seconds (a skeleton falls apart, a bug lands on its back; then up).
## Returns true if it went down; the caller tells everyone (MonsterManager.knock_down_monster -> show_knockdown).
func start_knockdown(duration: float) -> bool:
	if not can_knock_down():
		return false
	_kd_daze = duration
	if stun.is_stunned():
		stun.stunned_left = maxf(0.01, duration - 0.05)  # (the stun ends as it gets up, not a dazed blink after)
	if _knock.length() > 6.0:
		_knock = _knock.normalized() * 6.0  # keep the direction but cap so player can follow up
	if rig:
		collision_layer = 0  # walk through while on the floor (F651)
	return true


## Everyone (from the host): it is knocked down for `duration` s. A skeleton falls into its bone pile and rises
## (CreatureRig); a bug or anything else flips onto its back, legs up, and rolls back (like the snail, F475).
func show_knockdown(duration: float) -> void:
	_kd_looks = duration
	if rig:
		rig.knock_down()
		# (bones clatter to the floor; not a rock sound: F1230. Ghosts and armoured kings just thud.)
		Sfx.play("bones_move" if data.get("rises", false) and not data.get("ghost", false) else "thud", global_position, -5.0, 0.8 * _voice())
	else:
		_on_back = duration
		_back_len = duration
		Sfx.play("thud", global_position, -2.0, 0.9 * _voice())


## Looks: knocked down (on every computer), for the free hits' reach and the daze pose.
func is_down() -> bool:
	return _kd_looks > 0.0 or _kd_daze > 0.0


## Is `pos` behind it (in the back half-arc it isn't facing)? A hit from there is an earned crit (F594 step 4) and
## finds the Rock Beetle's soft back.
func is_behind(pos: Vector3) -> bool:
	if model == null:
		return false
	var facing := -Basis(Vector3.UP, model.rotation.y).z
	var from := (pos - global_position) * Vector3(1, 0, 1)
	return from.length() > 0.01 and facing.dot(from.normalized()) < -0.25


## Looks: a red outline round the whole creature while it winds up an attack no weapon parries (only a shield).
## For the multi-spin chain: each follow turn calls _red_outline again; a generation counter stops the previous
## timer clearing the outline early (F646).
static var _outline_mat: StandardMaterial3D
var _outline_gen := 0


func _red_outline(seconds: float) -> void:
	if _outline_mat == null:
		_outline_mat = StandardMaterial3D.new()
		_outline_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_outline_mat.albedo_color = Color(1.0, 0.08, 0.04)
		_outline_mat.cull_mode = BaseMaterial3D.CULL_FRONT  # (only the grown back faces show: a rim round it)
		_outline_mat.grow = true
		_outline_mat.grow_amount = 0.05
	_outline_gen += 1
	var gen := _outline_gen
	var meshes: Array = []
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.visible:
			mi.material_overlay = _outline_mat  # apply or re-apply; keeps it on through follow turns
			meshes.append(mi)
	get_tree().create_timer(seconds + 0.1).timeout.connect(func() -> void:
		if gen == _outline_gen:
			_clear_outline(meshes))  # only clear when no newer call has taken over


func _clear_outline(meshes: Array) -> void:
	for mi in meshes:
		if is_instance_valid(mi) and (mi as MeshInstance3D).material_overlay == _outline_mat:
			(mi as MeshInstance3D).material_overlay = null


func clear_red() -> void:
	_outline_gen += 1  # any pending timer sees gen mismatch and skips its clear
	if model == null or _outline_mat == null:
		return
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.material_overlay == _outline_mat:
			mi.material_overlay = null


## Looks: freeze for a blink (the hit "lands").
func hit_stop(seconds: float) -> void:
	_stop = maxf(_stop, seconds)


func think(delta: float, mgr: Node) -> void:
	if _rise_pending:
		_rise_pending = false
		mgr.monster_rise(self)  # everyone sees it get up
	_mgr = mgr
	if not (global_position.is_finite() and velocity.is_finite() and _knock.is_finite()):
		# Safety net (owner F564: the play log had 8,000 "not a number" warnings in 20 s from one creature, which also
		# cost frames): a creature whose place broke goes back home, standing still, instead of flooding the log.
		global_position = home + Vector3.UP * 0.3
		velocity = Vector3.ZERO
		_knock = Vector3.ZERO
		_dive_out = false
		_last_pos = global_position
	if _knock.length() > 0.05 and clinging():
		_knock = Vector3.ZERO  # (a creature on the wall doesn't slide; a hit knocks it off instead: _hurt_monster)
	if _knock.length() > 0.05:
		move_and_collide(_knock * minf(delta, 0.05))  # (walls stop it; a long step can't fling it far)
		_knock = _knock.move_toward(Vector3.ZERO, 14.0 * delta)
	stun.decay_mult = Monsters.PACK_BOOST.decay if boosted else 1.0
	var was_dazed := stun.is_stunned()
	stun.tick(delta)
	if was_dazed and not stun.is_stunned():
		mgr.monster_changed(self)  # the daze wore off: everyone's stars go away (F448: they stayed up until its next hit)
	elif _was_wobbly and not wobbly():
		mgr.monster_changed(self)  # its meter drained below WOBBLY: everyone's sway and sweat stop
	_was_wobbly = wobbly()
	_timer -= delta
	if variant == "green":
		# Blight-crested: leaves a small poison cloud every 10 s (doc 7.1).
		_trail -= delta
		if _trail <= 0.0 and state in [State.CHASE, State.ATTACK, State.RECOVER]:
			_trail = 10.0
			mgr.spawn_cloud(global_position, 2.0, 4.0, 25.0, 0.0)
	var dot := ailments.tick(delta)
	mgr.monster_ailments(self)  # everyone sees its flames / ice / bubbles (F461)
	if dot > 0.0:
		hp -= dot
		_dot_sync -= delta
		if hp <= 0.0:
			mgr._kill(self, last_hitter)
			return
		if _dot_sync <= 0.0:
			_dot_sync = 1.0
			mgr.monster_changed(self)
	if ailments.has("frozen"):
		_move(delta, Vector3.ZERO, 0.0)
		return
	if shell_left > 0.0:
		shell_left -= delta
		_move(delta, Vector3.ZERO, 0.0)
		if shell_left <= 0.0:
			mgr.monster_shell(self, false)  # comes back out
		return
	if _kd_daze > 0.0:
		_kd_daze -= delta
		if _kd_daze <= 0.0 and rig != null and rig.knocked_down:
			rig.get_up()
			collision_layer = MONSTER_LAYER  # walkable again once upright (F651)
			_no_progress = 0.0  # don't give up immediately after getting up
		else:
			velocity = Vector3(0, velocity.y, 0)
			_move(delta, Vector3.ZERO, 0.0)
			return
	if stun.is_stunned():
		if rig != null and not rig.knocked_down and not rig.dead:  # stun start: fall apart (F1205: skeletons too again)
			rig.knock_down()
			collision_layer = 0  # walk through while stunned (F651)
		state = State.STUNNED
		velocity = Vector3(0, velocity.y, 0)
		_move(delta, Vector3.ZERO, 0.0)
		return
	if state == State.STUNNED:
		if rig != null and rig.knocked_down:  # stun ended: get back up
			rig.get_up()
			collision_layer = MONSTER_LAYER  # walkable again once upright (F651)
			_no_progress = 0.0  # don't give up immediately after getting up
		state = State.FLEE if data.get("passive", false) or (data.get("neutral", false) and hp < max_hp() * 0.5) else State.CHASE
		_timer = 6.0
	if dummy:
		state = State.IDLE
		velocity = Vector3(0, velocity.y, 0)
		_move(delta, Vector3.ZERO, 0.0)
		return
	_think -= delta
	if _think <= 0.0:
		_think = 0.3
		_perceive(mgr)
	var target: Node3D = mgr.player_node(target_peer)
	_goal = target.global_position if target and state in [State.CHASE, State.ATTACK, State.RECOVER] \
		else (home if state == State.RETURN else Vector3.INF)
	if clinging() and _cling_think(delta, target, mgr):
		return
	if data.get("swoops", false):
		# Cruise high above you, dive down to bite, climb away again (owner's bat design).
		var ground := target.global_position.y if target else home.y - 2.5
		if state == State.ATTACK:
			_alt = ground + 0.9
		elif state in [State.CHASE, State.ALERT, State.RECOVER]:
			_alt = ground + 3.0
		elif state == State.SLEEP:
			_alt = global_position.y
		else:
			_alt = home.y - 1.5
		# Never aim above the ceiling (owner, Nov 19, F420: "attacking bats bounce off the ceiling"): where the rock
		# is lower than 3 m above you, it cruises just under it.
		if state != State.SLEEP:
			_ceiling_check -= delta
			if is_on_ceiling():
				_ceiling_check = 0.0  # it touched the rock: look again at once (circling, F460, it flies under lower rock)
			if _ceiling_check <= 0.0:
				_ceiling_check = 0.25
				_ceiling = _rock_above()
			_alt = minf(_alt, _ceiling - _body_height() - CEILING_ROOM)
	# Owner, Nov 25 (4th round): "anytime they teleport ... they should always attack": whatever it was doing as it
	# faded (a swing called off, a stagger from your parry), it comes back chasing, and CHASE swings the ambush.
	if data.get("ghost", false) and has_meta("ghost_ambush") and state in [State.ATTACK, State.RECOVER, State.STUNNED, State.ALERT, State.RETURN] and target_peer != 0:
		state = State.CHASE
		_attack = {}
	match state:
		State.SLEEP:
			_move(delta, Vector3.ZERO, 0.0)
			if _roosted:
				_check_roost(delta)
		State.IDLE:
			_move(delta, Vector3.ZERO, 0.0)
			if _timer <= 0.0:
				state = State.WANDER
				var a := randf() * TAU
				_wander_to = home + Vector3(cos(a), 0, sin(a)) * randf_range(3.0, Monsters.WANDER_RADIUS)
				_timer = 6.0
				if mgr.auth.world and mgr.auth.world.maker and mgr.auth.world.maker.in_start_safe(_wander_to):
					state = State.IDLE  # (F1142: it never strolls up to the start tunnel's way out)
					_timer = randf_range(3.0, 8.0)
		State.WANDER:
			var to := _wander_to - global_position
			to.y = 0
			if to.length() < 1.0 or _timer <= 0.0:
				state = State.IDLE
				_timer = randf_range(3.0, 8.0)
			_move(delta, to.normalized(), data.walk)
			if data.get("ghost", false):
				_face_way(to, delta)  # F872: a wandering ghost looks where it drifts
		State.ALERT:
			_face(target)
			_move(delta, Vector3.ZERO, 0.0)
			if _timer <= 0.0:
				state = State.CHASE
				_best_dist = INF
				_no_progress = 0.0
		State.FLEE:
			if target == null or _timer <= 0.0:
				state = State.IDLE
				home = global_position  # its new safe spot
				_timer = randf_range(3.0, 8.0)
				return
			var away := global_position - target.global_position
			away.y = 0
			_move(delta, away.normalized(), data.run)
			if data.get("ghost", false):
				_face_way(away, delta)
		State.CHASE:
			if target == null:
				state = State.RETURN
				return
			if MonsterManager.ignores(target):  # its target took off flying (dev fly): forget them
				state = State.RETURN
				target_peer = 0
				return
			if data.get("iron_brain", false):  # the Iron King fights with his own brain (F988 step 3)
				if not dungeon.is_empty() and DungeonMap.space_at(dungeon, target.global_position + Vector3.UP) != dungeon_room:
					state = State.RETURN  # (you left his hall)
					target_peer = 0
					return
				_king_think(delta, target, mgr)
				return
			var to := target.global_position - global_position
			var dist := Vector2(to.x, to.z).length()
			if variant == "violet" and not data.get("flies", false):
				# (Only walkers blink. A bat blinked onto the floor beside you: it "teleported when it attacked" and got
				# stuck in the floor, owner F564 / F368. A Shift-crested bat fights like any bat.)
				_blink -= delta
				if _blink <= 0.0 and dist < 12.0 and _try_blink(target, to, mgr):
					_blink = Monsters.VARIANTS.violet.blink
					return
			# Gave up? (too far from home, or can't get closer for 10 s)
			if dist < _best_dist - 0.5:
				_best_dist = dist
				_no_progress = 0.0
			else:
				_no_progress += delta
			var gives_up := global_position.distance_to(home) > Monsters.LEASH or _no_progress > Monsters.GIVE_UP
			# F620/F682: dungeon monsters give up when stuck still; bosses get 8 s (not 3) so a door-snag doesn't abandon the fight.
			if data.get("dungeon_only", false) and velocity.length() < 0.1 and _no_progress > (8.0 if data.get("boss", false) else 3.0):
				gives_up = true
			if data.get("stays_in_cave", false):  # (bats, F419: only when you leave their cave)
				gives_up = not mgr.in_cave(self, target.global_position) and not angry()
			if not dungeon.is_empty():
				var at_room := DungeonMap.space_at(dungeon, target.global_position + Vector3.UP)
				if (at_room == "" and not angry()) or (at_room != dungeon_room and not chases_out()):
					gives_up = true  # (you left its room; in Lampwick only when you leave the dungeon)
				if data.get("ghost", false) and chases_out():
					# Owner, Nov 25 (3rd round: "they go up a few stairs, then stop and go back"): a ghost that saw you
					# follows you anywhere in the dungeon, never tiring or snagging; only when you leave the dungeon
					# does it vanish back to its place.
					gives_up = false
					if not DungeonMap.covers(dungeon, target.global_position, 1.0):  # (stairs and doorways still count)
						global_position = home + Vector3.UP * 0.1
						velocity = Vector3.ZERO
						state = State.IDLE
						target_peer = 0
						_timer = randf_range(3.0, 8.0)
						_best_dist = INF
						_no_progress = 0.0
						mgr.monster_changed(self)
						return
			if gives_up:
				state = State.RETURN
				target_peer = 0
				return
			if data.get("swoops", false):
				_circle_and_dive(delta, target, dist, mgr)
				return
			if Ghost.hidden(self):  # F659: a ghost in dots waits where they gather (no moving or swinging unseen)
				_move(delta, Vector3.ZERO, 0.0)
				return
			if mgr.has_method("ghost_owed_jump") and mgr.ghost_owed_jump(self, target):
				return  # (a jump it couldn't make when hit, e.g. you shot from a narrow doorway: it makes it now)
			if Ghost.ambush_due(self):  # F873: it shows again right behind you, facing you, and swings at once
				model.rotation.y = atan2(-to.x, -to.z)
				_start_attack(Ghost.ambush(data), mgr)
				return
			# Far above it (a hole's edge), or it's still clinging to the wall: climb up first, then fight (F236).
			var atk :=_pick_attack(dist, mgr) if to.y < 1.3 and (is_on_floor() or to.y < 0.4) else {}
			if not atk.is_empty() and data.get("ghost", false) and not Ghost.clear_to(self, target.global_position):
				atk = {}  # owner, Nov 25: "he is trying to hit me through the tomb": no swing through stone; it walks round
			if not atk.is_empty() and charge_faces_target(atk, mgr):  # (F1192: turned away, it walks round first)
				_start_attack(atk, mgr)
				return
			if rig != null and rig._busy_kind == "rise" and rig._busy > 0.0:
				_move(delta, Vector3.ZERO, 0.0)  # hold still and face forward while getting up: no direction snap
				return
			var speed: float = data.run * (1.0 + (Monsters.PACK_BOOST.speed if boosted else 0.0)) * Ghost.rush(self)
			to.y = 0
			# F609: stop before running into the player. F1325: not with stone between (Hald stopped 3 m off on the far side
			# of his tomb, where he can't swing, and waited there).
			if data.get("no_push", false) and dist < _no_push_stop() \
					and not (data.get("ghost", false) and not Ghost.clear_to(self, target.global_position)):
				_move(delta, Vector3.ZERO, 0.0)
				_face(target)
			elif (data.get("ghost", false) or chases_out()) and not dungeon.is_empty():
				# F872: through the doorways, room by room. F572/F1020 (owner, Dec 1: "skeletons aggroed but didn't leave
				# that room"): walkers went straight at you, pressed into the wall beside the doorway and gave up after 3 s;
				# every creature that follows you out of its room now finds the doorway like a ghost does.
				var way := Ghost.way_to(self, target.global_position)
				way = Ghost.around(self, way, target.global_position)  # (round a tomb or a pillar in its way)
				_move(delta, way, speed)
				if way.dot(to.normalized()) > 0.95:
					_face(target)
				else:
					_face_way(way, delta)  # (it looks where it walks, never backwards or sideways)
			else:
				_move(delta, to.normalized(), speed)
				_face(target)
		State.ATTACK:
			if _attack.get("dive", false):
				_dive_step(delta)
			elif _charge_dir == Vector3.ZERO and not _attack.has("pour"):
				_face(target)
			if _timer <= 0.0 and _attack.has("cloud"):
				var c: Dictionary = _attack.cloud
				var at := global_position
				if target and c.at == "target":
					at = target.global_position
				elif target and c.at == "between":
					at = global_position.lerp(target.global_position, 0.6)
				mgr.spawn_cloud(at, c.radius, c.time, c.rate, c.get("dps", 0.0))
			if _attack.get("lunge", false) and target and _timer < _attack.tell * CHARGE_RUN_PART:
				# Charges and pounces: rush at the target during the last part of the wind-up.
				var rush := target.global_position - global_position
				rush.y = 0
				var charge_speed := lunge_speed(data, _attack)
				if data.get("straight_charge", false) or _attack.get("straight", false):
					# A charge doesn't steer: sidestep and it thunders past (then its back is open).
					# (`straight` on one attack: the Prop Warden's Shield Charge, F548; he breaks nothing on the way.)
					if _charge_dir == Vector3.ZERO:
						# Locked once, and it faces that way at once: no standing to turn in the middle of its run (F472).
						_charge_dir = charge_line(-Basis(Vector3.UP, model.rotation.y).z, rush)
						model.rotation.y = atan2(-_charge_dir.x, -_charge_dir.z)
					_move(delta, _charge_dir, charge_speed)
					if data.get("straight_charge", false):
						mgr.charge_smash(self, _charge_dir)  # it breaks what it runs into (owner F447)
					if _attack.get("wall_crash", false) and hit_wall_head_on(_charge_dir):
						_crash_into_wall(mgr)
					if data.get("shoves", false):
						shove_aside(_charge_dir)
				elif rush.length() > 1.2:
					_move(delta, rush.normalized(), charge_speed)
				else:
					_move(delta, Vector3.ZERO, 0.0)
			elif _attack.has("leap"):
				_leap_step(delta)  # the Master of the Works' Hammerfall (F984): crouch, then fly to the spot
			elif _attack.has("pour"):
				# The Forge Foreman's Molten Pour (F982): he strides to the great furnace's chain, then hauls on it.
				var at: Dictionary = mgr.pour_info(self)
				var go: Vector3 = ((at.spot as Vector3) - global_position) * Vector3(1, 0, 1) if not at.is_empty() else Vector3.ZERO
				if _timer > POUR_PULL and go.length() > 0.4:
					_move(delta, go.normalized(), float(data.get("run", 3.0)) * POUR_STRIDE)
					_face_way(go, delta)
				else:
					_move(delta, Vector3.ZERO, 0.0)
					if not at.is_empty():
						_face_way(((at.chain as Vector3) - global_position) * Vector3(1, 0, 1), delta)
			elif _attack.has("whirl_speed") and target:
				# The Foreman's whirl (owner, Nov 21: "he should move towards the player, you have to dodge that"):
				# while it keeps spinning he slides after you at about your walking speed.
				var after := target.global_position - global_position
				after.y = 0
				_move(delta, after.normalized() if after.length() > 0.8 else Vector3.ZERO, float(_attack.whirl_speed))
			elif _attack.has("step_in") and target:
				# The Barrow Keeper's combo (owner, Dec 1, F1017: "he just stands there and attacks"): he keeps stepping
				# in after you between the swings, so backing off at a walk doesn't get you out of it.
				var after := target.global_position - global_position
				after.y = 0
				_move(delta, after.normalized() if after.length() > fair_stop(_attack, STEP_IN_STOP) else Vector3.ZERO, float(_attack.step_in))
			elif not _attack.get("dive", false):
				_move(delta, Vector3.ZERO, 0.0)
			if _timer <= 0.0:
				if _attack.has("raise_miners"):
					mgr.finish_raise(self)  # (the Prop Warden's Rally Slam: his fallen miners get up)
				elif data.get("smashes_statues", false):
					mgr.smash_statues_in_reach(self, _attack)  # (the Foreman's swings break fallen miners' stone, owner Nov 20)
				mgr.attack_smash_things(self, _attack)  # F603: break furniture within attack reach
				if _attack.get("front_only", false):
					_golem_tally(mgr)  # (the Forge Golem counts his haymakers that missed)
				if not _then.is_empty():
					start_named(String(_then.pop_front()), mgr, true)  # (F1315: the Chain Warden's string, no rest between)
				elif _attack.has("follow"):
					var f: Dictionary = _attack.follow
					var next := _attack.duplicate()
					for k in f:  # (tell, damage, and anything else the next blow changes; null = drop it, e.g. a warning sound)
						if f[k] == null:
							next.erase(k)
						elif k != "follow":
							next[k] = f[k]
					if f.has("follow"):
						next.follow = f.follow  # chains like Hall Quake's 3 rings
					else:
						next.erase("follow")
					_start_attack(next, mgr)
				else:
					state = State.RECOVER
					_timer = data.get("recover", RECOVER_TIME)
					if rig and data.get("shield_drops", false):
						rig.lower_shield(maxf(_timer, CHARGE_DAZE) if _attack.get("lunge", false) else _timer)
					if _attack.get("lunge", false):
						# After a charge it stands catching its breath: your chance to hit it (F111). It isn't dazed (no
						# stars, no "Dazed!"): the old word here made it say dazed when it wasn't (owner F448).
						_timer = maxf(_timer, CHARGE_DAZE)
						if MonsterManager.is_charge(_attack) and (data.get("straight_charge", false) or _crashed):
							daze_after_charge(mgr)
					_charge_dir = Vector3.ZERO
					if _attack.get("dive", false):
						_timer = DIVE_OUT  # it doesn't stop: on through you and up again
						_dive_out = true
						_wander_to = Vector3.INF
					elif data.get("hit_and_run", false):
						var away: float = data.get("retreat", 3.0)
						_wander_to = global_position - (target.global_position - global_position).normalized() * away if target else home
		State.RECOVER:
			if _dive_out:
				# On through you, slowing from dive speed to its cruise and climbing back up (the height: _alt).
				# (Straight on, no wobble and no stopping to turn: it already faces this way.)
				var k := clampf(1.0 - _timer / DIVE_OUT, 0.0, 1.0)
				var flat := Vector3(_dive_dir.x, 0.0, _dive_dir.z).normalized() * lerpf(_dive_speed, data.run, k)
				velocity = Vector3(flat.x, clampf((_alt - global_position.y) * 3.0, -7.0, 6.0) if _alt != INF else 0.0, flat.z)
				move_and_slide()
				if is_on_ceiling():
					_timer = 0.0  # it flew into sloping rock: stop flying on and circle again, don't grind on it (F1144)
			elif data.get("hit_and_run", false) and _wander_to != Vector3.INF:
				var back := _wander_to - global_position
				back.y = 0
				_move(delta, back.normalized(), data.run * 0.6)
			else:
				_move(delta, Vector3.ZERO, 0.0)
			if _timer <= 0.0:
				state = State.CHASE
				if _dive_out:
					_dive_out = false
					_new_circle(target)
		State.RETURN:
			hp = minf(max_hp(), hp + max_hp() * 0.1 * delta)
			var to := home - global_position
			to.y = 0
			var dist_home := to.length()
			if dist_home < 1.5:
				state = State.IDLE
				_timer = randf_range(3.0, 8.0)
				_best_dist = INF
				_no_progress = 0.0
				mgr.monster_changed(self)
			else:
				if dist_home < _best_dist - 0.5:
					_best_dist = dist_home
					_no_progress = 0.0
				else:
					_no_progress += delta
				# F610/F682: teleport home if stuck; bosses snap faster (2 s) since the player already left. F731: never
				# while a player could see it go or arrive (it looked like skeletons teleporting when you came back).
				if _no_progress > (2.0 if data.get("boss", false) else 5.0) and data.get("dungeon_only", false) 						and not mgr.seen_by_a_player([global_position, home]):
					global_position = home + Vector3.UP * 0.1
					_best_dist = INF
					_no_progress = 0.0
			var home_way := Ghost.way_to(self, home) if data.get("ghost", false) else to.normalized()
			_move(delta, home_way, data.walk)
			if data.get("ghost", false):
				_face_way(home_way, delta)  # F872: it walks home face first


func _perceive(mgr: Node) -> void:
	if state in [State.ALERT, State.CHASE, State.ATTACK, State.RECOVER, State.FLEE]:
		return
	if data.get("passive", false) or data.get("neutral", false):
		return  # animals mind their own business until you hit them
	var found: int = mgr.nearest_noticer(self)
	if found == 0:
		return
	target_peer = found
	mgr.monster_notice(self)  # F792: the one that spots you cries out (its pack-mates stay quiet)
	if state == State.SLEEP and data.get("rises", false):
		_start_rise()
		mgr.alert_pack(self, found)  # (the whole room gets up together)
	elif state == State.SLEEP or state == State.IDLE or state == State.WANDER or state == State.RETURN:
		state = State.ALERT
		_timer = 0.8
		mgr.alert_pack(self, found)


## A pile of bones gets up (F462): it stands still while it rises (ALERT), then runs at you.
func _start_rise() -> void:
	state = State.ALERT
	_timer = RISE_TIME
	_rise_pending = true


## F1084 (owner, Dec 2: "a mace + copper combo stuns them most of the time"): every stun makes this creature's next
## one take 1.5x more (up to 2.25x, StunMeter.GROW_CAP): the first combo still drops a skeleton (the F594 plan), but
## you can't keep it reeling all fight.
const STUN_GROW := 1.5


const RISE_TIME := 1.3  ## s: the getting-up move (Skeletons_Awaken_Floor is 2.29 s, played 1.8x fast: CreatureRig.RISE_SPEED, F1046)


## Woken up by being hit or by a pack-mate.
func alert(peer: int) -> void:
	var hurt := hp < max_hp() * 0.5
	if data.get("passive", false) or (data.get("neutral", false) and hurt):
		if state != State.FLEE:
			target_peer = peer
			state = State.FLEE
			_timer = 6.0
		return
	if state in [State.CHASE, State.ATTACK, State.RECOVER, State.STUNNED]:
		return
	if data.get("rises", false) and (state == State.SLEEP or (state == State.ALERT and _timer > 0.0)):
		target_peer = peer
		if state == State.SLEEP:
			_start_rise()  # hit or called while lying: it gets up first (it can't fight from the floor)
		return
	target_peer = peer
	state = State.CHASE
	_best_dist = INF
	_no_progress = 0.0


## Shift-crested: pops up behind or beside its target (doc 7.1).
func _try_blink(target: Node3D, to: Vector3, mgr: Node) -> bool:
	var maker: CaveMaker = mgr.auth.world.maker
	var dir := Vector3(to.x, 0, to.z).normalized().rotated(Vector3.UP, [0.0, PI / 2.0, -PI / 2.0].pick_random())
	var spot := target.global_position + dir * 2.5
	spot = maker.find_floor(spot.x, spot.z, target.global_position.y + 1.5)
	if maker.sdf_at(spot + Vector3.UP * 0.8) <= 0.3 or absf(spot.y - target.global_position.y) > 2.0:
		return false
	show_tell(0.5)
	global_position = spot + Vector3.UP * 0.2
	velocity = Vector3.ZERO
	return true


## Bats (owner F460): loop round you in a loose, wobbly circle (each bat its own size and way round), then dive
## through you. Only one bat of a pack starts a dive every DIVE_GAP seconds, so they take turns.
var _dive_blocked := 0.0  ## host: seconds a bat ready to dive has had rock between it and you
func _circle_and_dive(delta: float, target: Node3D, dist: float, mgr: Node) -> void:
	if _dive_wait > 50.0:
		_new_circle(target)
	var r := _orbit_r * (1.0 + 0.15 * sin(_clock * 0.7 + uid))  # the circle breathes in and out
	_orbit_a += _orbit_dir * data.run / maxf(r, 1.0) * delta * 0.8
	var want := target.global_position + Vector3(cos(_orbit_a), 0.0, sin(_orbit_a)) * r
	var go := want - global_position
	go.y = 0.0
	_move(delta, go.normalized() if go.length() > 0.3 else Vector3.ZERO, data.run * (1.0 + (Monsters.PACK_BOOST.speed if boosted else 0.0)))
	_dive_wait -= delta
	if _dive_wait <= 0.0 and dist >= DIVE_MIN and dist <= DIVE_MAX:
		# F967 (owner, Nov 28: "bats bob up and down instead of attacking"): rock between it and you used to take the
		# pack's dive turn anyway (no bat dived), and it kept circling the same blocked spot. Now it only takes the turn
		# with a clear line, and after a second blocked it flies a new, tighter circle to find one.
		if not _clear_line(target):
			_dive_blocked += delta
			if _dive_blocked > 1.0:
				_new_circle(target)
				_orbit_r = randf_range(3.2, 4.5)
				_dive_wait = 0.0
				_dive_blocked = 0.0
		elif mgr.may_dive(self):
			_dive_blocked = 0.0
			_start_dive(target, mgr)


## A fresh circle round the target, starting where it is now; a few seconds before its next dive.
func _new_circle(target: Node3D) -> void:
	var off := global_position - (target.global_position if target else home)
	_orbit_a = atan2(off.z, off.x)
	_orbit_r = randf_range(4.0, 6.5)
	_orbit_dir = 1.0 if randf() < 0.5 else -1.0
	_dive_wait = randf_range(1.5, 3.5)


## Nothing (rock, a wall you built) between it and your chest?
func _clear_line(target: Node3D) -> bool:
	var q := PhysicsRayQueryParameters3D.create(global_position, target.global_position + Vector3.UP * 0.9,
		World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## The dive: a straight line at where your chest is right now. Its warning lasts exactly until it gets there, so the
## bite is judged as it passes through you (sidestep and it misses).
func _start_dive(target: Node3D, mgr: Node) -> void:
	var aim := target.global_position + Vector3.UP * 0.9
	var line := aim - global_position
	_dive_dir = line.normalized()
	_dive_speed = float(data.run) * DIVE_SPEED
	var glide: float = minf(DIVE_WIND * float(data.walk), line.length() * 0.5)
	var atk: Dictionary = data.attacks[0].duplicate()
	atk.tell = DIVE_WIND + (line.length() - glide) / _dive_speed
	_start_attack(atk, mgr)


## One step of the dive: a slow glide along its line for a moment, then it shoots down it (through you).
func _dive_step(delta: float) -> void:
	var since: float = _attack.tell - _timer
	velocity = _dive_dir * (float(data.walk) if since < DIVE_WIND else _dive_speed)
	model.rotation.y = atan2(-_dive_dir.x, -_dive_dir.z)
	move_and_slide()
	if is_on_ceiling() and get_slide_collision_count() > 0:
		# Its line runs along sloping rock (F1144): bend it off the rock so it doesn't scrape along it all the way.
		var n := get_slide_collision(0).get_normal()
		_dive_dir = (_dive_dir.slide(n) + n * 0.3).normalized()


## Attack name -> _clock time it may be used again (attacks with `rest`, e.g. the Foreman's spin).
var _rest_until := {}
var raising: Array = []  ## (host) the Prop Warden's Rally Slam: the statue ids he is raising now


## F967 (owner, Nov 28: "beetles get stuck on a rock instead of going over it"): a beetle charged a rock between you,
## was dazed by it, charged it again, for good, and never walked over to climb it. A straight charge needs nothing solid
## in its path at knee height, except what a charge smashes (a boulder, a ruin column).
func _charge_clear(target: Node3D) -> bool:
	if target == null or not is_inside_tree():
		return true
	var up := Vector3.UP * 0.5 * float(data.get("size", 1.0))
	var q := PhysicsRayQueryParameters3D.create(global_position + up, target.global_position + up,
		World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty() or Boulders.id_of(hit.collider) >= 0 or PoiField.column_id_of(hit.collider) >= 0


## F1287 (owner, Dec 8, Cinderhold: "the charging Captain should push the other King's Guards out of his way so he can
## charge through them"): every other creature just in front of him on his run is knocked aside, away from his line
## (it stumbles: its hurt move), so he runs on through. Host only (the knock moves it; everyone sees it move).
const SHOVE_AHEAD := 1.6  ## m in front of his middle that he clears
const SHOVE_WIDE := 1.3   ## m to either side of his line
const SHOVE_SPEED := 7.0  ## m/s sideways (a bit forward too)
var shoved := 0  ## (the tests count them)


func shove_aside(dir: Vector3) -> void:
	var fwd := Vector3(dir.x, 0.0, dir.z).normalized()
	if fwd == Vector3.ZERO or get_parent() == null:
		return
	var side := Vector3(-fwd.z, 0.0, fwd.x)
	var reach := SHOVE_AHEAD + float(data.get("size", 1.0)) * 0.5
	for o in get_parent().get_children():
		var m := o as Monster
		if m == null or m == self or not m.is_alive() or (m.rig and m.rig.lying):
			continue  # (a guard still asleep as a statue stays put)
		var d := m.global_position - global_position
		d.y = 0.0
		var along := d.dot(fwd)
		var off := d.dot(side)
		if along < -0.2 or along > reach or absf(off) > SHOVE_WIDE + float(m.data.get("size", 1.0)) * 0.5:
			continue
		if m._knock.length() > SHOVE_SPEED * 0.5:
			continue  # (already flying out of the way)
		var way := side * (1.0 if off >= 0.0 else -1.0)
		m.knock(way * SHOVE_SPEED + fwd * 2.0)
		if m.rig:
			m.rig.hit()
		shoved += 1


## `mgr` (when given) lets a raise move be picked only while there is a fallen miner to raise.
func _pick_attack(dist: float, mgr: Node = null) -> Dictionary:
	var options := []
	# F1378 (owner, Dec 13: lost miners "hug you and do nothing" after a hit or a knockdown): a short leap
	# (small_lunge) may also start from close up, like the ghosts' (F852). Before, only ghosts could: a Hollow Miner
	# stopped 1.5 m off (no_push), its only move needed over 2 m, so up close it never swung again.
	for a in attack_options():
		if a.has("raise_miners") and (mgr == null or mgr.raisable_statues(self).is_empty()):
			continue
		if a.get("lunge", false) and data.get("straight_charge", false) and mgr != null and target_peer != 0 				and not _charge_clear(mgr.player_node(target_peer)):
			continue  # (rock in the way: it walks over to you and climbs it instead, F967)
		if dist <= FairReach.enemy_start(kind, a, leader) and dist >= a.get("min_reach", 0.0) and (not a.get("lunge", false) or dist > 2.0 or a.get("small_lunge", false)) 				and _clock >= float(_rest_until.get(a.name, 0.0)):
			options.append(a)
	if data.get("golem", false):
		return _golem_pick(options, mgr)
	if options.is_empty():
		return {}
	for a: Dictionary in options:
		if a.get("rage_only", false):
			return a  # (in his rage his slams come first whenever they're ready)
	# F622: prefer a whirl/spin when the player is running fast (the spin chases a moving target).
	if mgr != null and target_peer != 0:
		var tgt: Node3D = mgr.player_node(target_peer)
		if tgt is CharacterBody3D and (tgt as CharacterBody3D).velocity.length() > 4.0:
			var spinners: Array = options.filter(func(a: Dictionary) -> bool: return a.has("whirl_speed"))
			if not spinners.is_empty():
				return spinners[0]
	return options.pick_random()


## The Forge Golem (F1305, owner Dec 9): his haymakers only start when you are in front of him (he turns slowly, so a
## dwarf running round him is safe from them). "If he cannot land one or two hits on you with haymaker, then he just
## does the slam": after GOLEM_MISSES haymakers in a row that missed, or with you behind him for GOLEM_BEHIND s, the
## Two-Fist Slam comes as soon as it is ready. (The host's guess: in reach and in front when the blow lands.)
const GOLEM_MISSES := 2
const GOLEM_BEHIND := 2.0
var _hay_miss := 0
var _behind_since := -1.0


func _golem_pick(options: Array, mgr: Node) -> Dictionary:
	var tgt: Node3D = mgr.player_node(target_peer) if mgr != null and target_peer != 0 else null
	var slam: Array = options.filter(func(a: Dictionary) -> bool: return a.get("slam_only", false))
	var hays: Array = options.filter(func(a: Dictionary) -> bool: return a.get("front_only", false))
	var in_front := tgt != null and not hays.is_empty() and MonsterManager.in_front(self, tgt.global_position, float(hays[0].get("arc", 110.0)))
	if tgt != null and not in_front:
		_behind_since = _clock if _behind_since < 0.0 else _behind_since
	else:
		_behind_since = -1.0
	var fed_up := _hay_miss >= GOLEM_MISSES or (_behind_since >= 0.0 and _clock - _behind_since >= GOLEM_BEHIND)
	if not slam.is_empty() and fed_up:
		_hay_miss = 0
		_behind_since = -1.0
		return slam[0]
	if in_front:
		return hays[0]
	return {}


## Host, as a haymaker lands: did it (probably) hit? Two misses in a row and the slam comes next (_golem_pick).
func _golem_tally(mgr: Node) -> void:
	var tgt: Node3D = mgr.player_node(target_peer) if target_peer != 0 else null
	var landed := tgt != null and (tgt.global_position - global_position).length() <= float(_attack.get("reach", 3.0)) + 0.8 \
			and MonsterManager.in_front(self, tgt.global_position, float(_attack.get("arc", 110.0)))
	_hay_miss = 0 if landed else _hay_miss + 1


## Hammerfall (F984): he lands where the target stood when the wind-up began (no closer than his own reach allows).
func leap_spot(atk: Dictionary, tgt: Node3D) -> Vector3:
	if tgt == null:
		return global_position
	var go := (tgt.global_position - global_position) * Vector3(1, 0, 1)
	var most := float(atk.get("reach", 16.0))
	if go.length() > most:
		go = go.normalized() * most
	return Vector3(global_position.x + go.x, tgt.global_position.y, global_position.z + go.z)


## The Hammerfall leap on the host: still while he crouches, then the last `leap` seconds he flies straight at the spot
## (the high arc is only looks: show_tell -> _leap_look). Walls and pillars stop him short.
func _leap_step(delta: float) -> void:
	var fly := float(_attack.get("leap", 0.9))
	var go := (_leap_to - global_position) * Vector3(1, 0, 1) if _leap_to != Vector3.INF else Vector3.ZERO
	if _timer > fly or go.length() < 0.1:
		_move(delta, Vector3.ZERO, 0.0)
		return
	var v := go / maxf(_timer, delta)
	velocity.x = v.x
	velocity.z = v.z
	velocity.y -= _gravity * delta
	move_and_slide()


## F1315 (the Chain Warden, owner Dec 10): a move's `then` names the moves that come straight after it, with no rest
## in between (his Shove Punch -> Chain 1-2 -> Hook Throw). The ones still to come; a move picked fresh starts its own.
var _then: Array = []


## Host: start the move called `attack_name` now (the next in a `then` string, or the punch after his hook drag).
## in_string: it is part of a string already running (its own `then` isn't started again).
func start_named(attack_name: String, mgr: Node, in_string := false) -> void:
	var atk := MonsterManager.attack_named(self, attack_name)
	if atk.is_empty():
		return
	_start_attack(atk, mgr, in_string)


func _start_attack(atk: Dictionary, mgr: Node, in_string := false) -> void:
	if not in_string:
		_then = Array(atk.get("then", [])).duplicate()
	if rig != null and (rig.knocked_down or (rig._busy_kind == "rise" and rig._busy > 0.0)):
		if String(atk.get("parry", "")) in ["shield", "none"]:
			clear_red()  # F680: abort clears red so the outline doesn't hang with no attack
		return  # never attack while on the floor or still getting up
	if not charge_faces_target(atk, mgr):
		return  # F1192: turn round first (CHASE turns it at its own turn speed), then charge
	if atk.has("rest"):
		_rest_until[atk.name] = _clock + float(atk.rest)
	if atk.has("quiet_after"):
		# No other swing until this long after the blow (F526: a Lost Miner's leap is its only blow, no chop on landing).
		for o: Dictionary in attack_options():
			if o.name != atk.name:
				_rest_until[o.name] = maxf(float(_rest_until.get(o.name, 0.0)), _clock + float(atk.tell) + float(atk.quiet_after))
	# F602: a straight charge never starts half-turned. It used to snap round to face you here, so a beetle with its
	# back to you spun 180 degrees in one frame and charged at once (owner F1192, Dec 8: "they have to turn around").
	# Now it only starts once it already faces you (charge_faces_target); this last small snap lines it up exactly.
	if atk.get("lunge", false) and data.get("straight_charge", false) and target_peer != 0:
		var tgt: Node3D = mgr.player_node(target_peer)
		if tgt != null:
			var to_tgt: Vector3 = (tgt.global_position - global_position) * Vector3(1, 0, 1)
			if to_tgt.length() > 0.1:
				model.rotation.y = atan2(-to_tgt.x, -to_tgt.z)
	if atk.has("leap"):
		_leap_to = leap_spot(atk, mgr.player_node(target_peer))  # (MonsterManager.send_tell sends it to everyone)
	_attack = atk
	_charge_dir = Vector3.ZERO  # a new charge picks its own straight line
	_crashed = false
	state = State.ATTACK
	_timer = atk.tell
	mgr.send_tell(self, atk)
	if atk.has("raise_miners"):
		mgr.start_raise(self, atk)


## F1192: may this attack start with the way it faces now? A straight charge (the beetles) only starts once it faces
## you (within CHARGE_AIM, the same 25 degrees charge_line aims within); turned away (just after its last charge or its daze), it walks round first at its own turn speed.
func charge_faces_target(atk: Dictionary, mgr: Node) -> bool:
	if not (atk.get("lunge", false) and data.get("straight_charge", false)) or target_peer == 0 or mgr == null:
		return true
	var tgt: Node3D = mgr.player_node(target_peer)
	if tgt == null or model == null:
		return true
	var to_tgt: Vector3 = (tgt.global_position - global_position) * Vector3(1, 0, 1)
	if to_tgt.length() < 0.1:
		return true
	return absf(angle_difference(model.rotation.y, atan2(-to_tgt.x, -to_tgt.z))) <= CHARGE_AIM


## Is there a drop deeper than MAX_DROP just ahead (a hole it couldn't climb back out of)?
const MAX_DROP := 1.6


func _drop_ahead(dir: Vector3) -> bool:
	if not is_inside_tree():
		return false
	var ahead := global_position + Vector3(dir.x, 0.0, dir.z).normalized() * (float(data.get("size", 1.0)) * 0.5 + 0.6)
	# F1215 (owner, Dec 8, Brassgate: "they should be able to fly over spikes because they're ghosts"): a ghost sees no
	# drop over its dungeon's spike pit; it floats across (_over_pit keeps it from sinking).
	if data.get("ghost", false) and not dungeon.is_empty() 			and DungeonMap.space_at(dungeon, ahead + Vector3.DOWN * 0.3) in dungeon.map.get("deadly", []):
		return false
	var space := get_world_3d().direct_space_state
	# A wall ahead isn't a drop (F236: in a hole the spot ahead is inside the wall, the floor ray found nothing there,
	# so it stood still and never climbed out).
	var wall := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.4, ahead + Vector3.UP * 0.4)
	wall.collision_mask = World.TERRAIN_LAYER
	if not space.intersect_ray(wall).is_empty():
		return false
	# Owner, Nov 25: "they get stuck on the stairs": walking right up the middle of a steep stair, the wall ray slid
	# along the seam between its two stone slabs and found nothing, and this ray started 0.6 m up, already under the
	# slab that rises ahead: it saw only the floor far below (a "pit"), so it stood at the foot of the stair forever.
	# Now it starts as high as a stair rises over that distance (45 degrees), so it lands on the steps.
	# Owner, Nov 25 (Quiet Barrows, F907: "they can't climb the stairs"): one ray fell through the seam where two floor
	# slabs meet in a doorway, so the Barrow Warden saw a pit there and waited for good. A pit only if three rays a
	# hand apart (across its way) all find nothing. (Dec 1, F1004: walking straight along a seam that runs ACROSS its
	# way, all three fell through it, so a Bearded Shade stood at the top of the Spiral Stair for good: two more rays,
	# a hand ahead and behind.)
	# Dec 2, F572 (5th time, "they don't go out of their room"): where FOUR floor tiles meet, the side rays fell
	# through one seam and the ahead/behind rays through the other, so a Rune Caller saw a pit in the Cells Way and
	# went home. Four slanted rays too: one of them always lands on a tile.
	var up := 0.6 + (float(data.get("size", 1.0)) * 0.5 + 0.6)
	var side := Vector3(-dir.z, 0.0, dir.x).normalized() * 0.15
	var fwd := Vector3(dir.x, 0.0, dir.z).normalized() * 0.15
	for off in [Vector3.ZERO, side, -side, fwd, -fwd, side + fwd, side - fwd, -side + fwd, -side - fwd]:
		var q := PhysicsRayQueryParameters3D.create(ahead + off + Vector3.UP * up, ahead + off + Vector3.DOWN * (MAX_DROP + 0.1))
		q.collision_mask = World.TERRAIN_LAYER
		if not space.intersect_ray(q).is_empty():
			return false
	return true


## Elemental buildup from a bolt (resistance shrinks it).
func add_buildup(kind: String, amount: float) -> void:
	var resist: float = stats().get({"burn": "fire", "chill": "frost", "poison": "poison"}.get(kind, ""), 0.0)
	ailments.add(kind, amount * maxf(0.0, 1.0 - resist))


func chases_out() -> bool:
	if bool(tough.get("keeps_room", data.get("keeps_room", false))):  # (F1270: a plan can say it for one creature)
		return false  # (F1214: the Vault Guard is too big for the doorways: he waits for you in his own room)
	return (not dungeon.is_empty() and bool(dungeon.map.get("chase_out", false))) or angry()


## Hit (owner F572 🔁, Nov 21: "I shot them from another room and they did nothing"): for GRUDGE seconds after a hit it
## follows you out of its room, its dungeon or its bat cave, instead of giving up at once because you stand elsewhere.
const GRUDGE := 15.0
var grudge_until := -1.0  ## (host) its _clock time the grudge ends


func hurt_by_someone() -> void:
	grudge_until = _clock + GRUDGE


## How close you come before it wakes up while lying asleep (a pile of bones, a statue, a ghost). A plan may set it per
## creature (its "tough": {rise_near}; F1086, owner Dec 2: the Molten Hall's guard and shades stood 7-10 m off the
## door and the bridge, and slept through the visit).
## Does this creature show the big iron bar at the top of the screen (BossBar)? Bosses, and mini bosses too (F1091,
## owner Dec 2: "mini bosses get the same health bar as the big bosses").
func big_bar() -> bool:
	return bool(data.get("boss", false)) or bool(data.get("mini_boss", false))


func rise_near() -> float:
	return float(tough.get("rise_near", data.get("rise_near", 4.0)))


const GHOST_SPACE := 1.1  ## m: ghosts closer than this drift apart (F1379)
const GHOST_DRIFT := 1.4  ## m/s: how fast two ghosts right on top of each other drift apart


## F1379 (owner, Dec 13, Brass Vault: "ghosts sometimes end up inside each other"): ghosts float through each other
## (F1348: so two never jam a doorway), but each one keeps a little room of its own: one inside another drifts out,
## gently, the closer the harder. A soft push, not a wall, so two can still pass in a doorway. The push (0..1+).
func _ghost_space() -> Vector3:
	if _mgr == null:
		return Vector3.ZERO
	var push := Vector3.ZERO
	for o in _mgr.monsters.values():
		if o == self or not is_instance_valid(o) or not o.is_alive() or not o.data.get("ghost", false):
			continue
		var away: Vector3 = global_position - o.global_position
		away.y = 0.0
		var d := away.length()
		if d >= GHOST_SPACE or absf(global_position.y - o.global_position.y) > 1.5:
			continue
		if d < 0.05:
			away = Vector3.RIGHT.rotated(Vector3.UP, float(uid) * 2.4)   # right on top of each other: each picks its own way
			d = 0.05
		push += away.normalized() * (1.0 - d / GHOST_SPACE)
	return push.limit_length(1.0)


## A ghost (mist) floats over a deadly pit of its dungeon instead of falling in (F1086, owner Dec 2: "ghosts should
## fly over the pit"): over one, it doesn't sink below the floor it came from.
func _over_pit() -> bool:
	if not data.get("ghost", false) or dungeon.is_empty():
		return false
	return DungeonMap.space_at(dungeon, global_position + Vector3.DOWN * 0.3) in dungeon.map.get("deadly", [])


func angry() -> bool:
	return _clock < grudge_until


## A dungeon creature may step to `p`: still in its own room, not under a crusher. One that already stands outside its
## room (`from`: pushed or slid into a doorway) may walk anywhere but under a crusher, so it can get back in: before,
## every step from a doorway was "out of its room", so it stood there charging and dazing itself over and over (owner,
## Nov 20, F473).
func may_step(p: Vector3, from := Vector3.INF) -> bool:
	if chases_out() and state in [State.CHASE, State.ATTACK, State.RECOVER, State.RETURN]:
		return DungeonMap.space_at(dungeon, p + Vector3.UP * 0.5) != "" and not _crusher_in_way(p)
	var outside_now := from != Vector3.INF and DungeonMap.space_at(dungeon, from + Vector3.UP * 0.5) != dungeon_room
	if not outside_now and DungeonMap.space_at(dungeon, p + Vector3.UP * 0.5) != dungeon_room:
		return false
	return not _crusher_in_way(p)


## Is a crusher in the way at `p`? Not for a ghost: it drifts right through the weight (F1216, owner Dec 8, Brassgate:
## "they get stuck there and they don't want to go to me. They should fly through the crushers because they're ghosts").
func _crusher_in_way(p: Vector3) -> bool:
	if data.get("ghost", false):
		_pass_crushers()
		return false
	return DungeonBuild.instance != null and DungeonBuild.instance.near_crusher(p)


var _crushers_passed := -1  ## how many crusher weights this ghost already floats through
func _pass_crushers() -> void:
	if DungeonBuild.instance == null:
		return
	var bodies: Array = DungeonBuild.instance.crusher_bodies()
	if bodies.size() == _crushers_passed:
		return
	_crushers_passed = bodies.size()
	for b in bodies:
		if is_instance_valid(b):
			add_collision_exception_with(b)


## Owner, Nov 25: "I can bait them and they get stuck on the stairs": at the top of the Grand Stair the hall's floor
## edge is a lip a hand high; a ghost's round feet pressed against it as a wall and it stood there for good. A ghost
## (mist, it barely touches the ground) rises over a low edge when there is room just above it.
const STEP_UP := 0.45
var _wall_push := 0.0  ## host: seconds it has been walking into a wall (a rock too tall to step onto)
const PUSH_CLIMB := 0.8  ## s: a climber walking into rock this long climbs over it, even when you're not above it (F967)
func _step_up(dir: Vector3, height := STEP_UP) -> void:
	var flat := Vector3(dir.x, 0.0, dir.z).normalized() * 0.3
	if test_move(global_transform, Vector3.UP * height):
		return  # a ceiling over it
	var was := global_position
	global_position += Vector3.UP * height
	var hit := move_and_collide(flat, true)
	if hit and hit.get_normal().y < 0.5:
		global_position = was  # a real wall up there too: no step
		return
	global_position += hit.get_travel() if hit else flat
	apply_floor_snap()


func _move(delta: float, dir: Vector3, speed: float) -> void:
	speed *= ailments.speed_mult()
	if clinging():
		_crawl(delta, dir, speed)  # on a wall or ceiling: its feeler keeps it stuck to the rock (F236, F474, F475)
		return
	if data.get("weaves", false) and dir.length() > 0.1 and state != State.ATTACK:
		dir = weave(dir)
	var charging := state == State.ATTACK and _charge_dir != Vector3.ZERO  # (straight on, full grip: F472)
	if data.get("turns_in_place", false) and not charging:
		var turned := _turn_toward(dir, delta)
		dir = turned[0]
		speed *= turned[1]
	if data.get("ghost", false):
		var drift := dir * speed + _ghost_space() * GHOST_DRIFT   # (its own speed: a ghost standing still has speed 0)
		speed = drift.length()
		dir = drift / speed if speed > 0.001 else Vector3.ZERO
	var blocked := false
	if dir.length() > 0.1 and not data.get("flies", false) and is_on_floor() and _drop_ahead(dir):
		blocked = true  # a pit it couldn't climb out of: stop at the edge and find another way (F125)
	if dir.length() > 0.1 and not dungeon.is_empty() and not data.get("flies", false) \
			and not may_step(global_position + Vector3(dir.x, 0, dir.z).normalized() * 0.7, global_position):
		blocked = true  # (a dungeon creature stops at its room's doorway and in front of a crusher)
	if blocked:
		dir = Vector3.ZERO
		velocity.x = 0.0  # it stops right there: a charge used to slide on, out of its room into the doorway (F473)
		velocity.z = 0.0
	if data.get("flies", false):
		velocity = dir * speed
		velocity.y = 0.0
		if data.get("swoops", false) and _alt != INF:
			velocity.y = clampf((_alt - global_position.y) * 3.0, -7.0, 6.0)
	else:
		var grip := CHARGE_GRIP if charging else 20.0
		velocity.x = move_toward(velocity.x, dir.x * speed, grip * delta)
		velocity.z = move_toward(velocity.z, dir.z * speed, grip * delta)
		velocity.y -= _gravity * delta
		if is_on_floor():
			velocity.y = maxf(velocity.y, -0.5)
		elif _over_pit():
			velocity.y = maxf(velocity.y, 0.0)
	# Standing still (owner, Nov 19: 5 FPS, the physics step was too slow): a creature at rest on the floor (or a
	# roosting bat) doesn't ask the physics engine to move it every step; twice a second it checks the floor is still
	# there (a dwarf may have dug it away).
	var resting: bool = dir.length() < 0.1 and _knock.length() <= 0.05 and Vector2(velocity.x, velocity.z).length() < 0.05 		and (is_on_floor() or (data.get("flies", false) and absf(velocity.y) < 0.05))
	if resting:
		_rest -= delta
		if _rest > 0.0:
			return
		_rest = 0.5
	else:
		_rest = 0.0
	move_and_slide()
	var pushing: bool = not data.get("flies", false) and dir.length() > 0.1 and is_on_wall() 		and Vector3(dir.x, 0.0, dir.z).normalized().dot(-get_wall_normal()) > 0.3
	_wall_push = _wall_push + delta if pushing else maxf(0.0, _wall_push - delta * 0.5)  # (touching a wall flickers frame to frame)
	if pushing and is_on_floor():
		# A low lump of rock in its way: it steps up onto it (ghosts over stair lips; F967, owner Nov 28: "beetles get
		# stuck on a rock instead of going over it": walkers pressed against a knee-high rock for good).
		_step_up(dir, STEP_UP if data.get("ghost", false) else STEP_UP * clampf(_size, 0.8, 1.6))
	if global_position.y < CaveMaker.Y_MIN - 20.0:
		global_position = home + Vector3.UP
	if _falling != "" and is_on_floor():
		_landed()
	elif not data.get("flies", false) and dir.length() > 0.1 and is_on_wall():
		_try_cling(dir)


# ================================================================== climbing walls and ceilings (F236, F474, F475)
# The owner's decisions: docs/decisions/2026-11-20-creature-climbing.md. A climber (Monsters.LIST `climbs`: "walls" or
# "all") that clings to rock has `surface` = the way that rock faces (its normal). Its whole body is turned so its feet
# touch the rock; every step a feeler (a ray) finds the rock under its feet again and it slides along it ("stick with
# feelers"; rejected: turning gravity sideways, which jitters on bumpy rock and breaks every "on the floor?" check).
# The host moves it and decides when it lets go; everyone hears which surface it is on (MonsterManager._ev_cling).

var surface := Vector3.ZERO  ## everyone: the way the rock it clings to faces (ZERO: on the floor, as before)
var _mgr: Node               ## host: the manager (set every think)
var _falling := ""           ## host: falling off: "knocked" (a hit: lands on its shell, dazed), "drop" (ambush: bites as it lands), "fall"
var _hiss := 0.0             ## host: an ambush hiss: seconds before it lets go
var _grip_lost := 0.0        ## host: seconds its feeler found no rock (dug away): then it falls
var _feel_wait := 0.0        ## host: sitting still up there: seconds until it feels for the rock again
var _sent_surface := Vector3.ZERO  ## host: the surface everyone last heard about
var _on_back := 0.0          ## looks: seconds it still lies on its shell after being knocked down
var _back_len := 4.0         ## looks: how long this time on its back lasts (FALL_DAZE, or a knockdown's time)
const FLOOR_UP := 0.7        ## a surface this flat (its normal's height) is a floor: walked on, not clung to
const CEILING_DOWN := -0.35  ## a surface facing down more than this is a ceiling
const CLING_SPEED := 0.8     ## a climber moves this part of its floor speed on a wall
const FEEL := 0.9            ## m the feeler reaches into the rock
const HISS_TIME := 0.6       ## s between the ambush hiss and the drop (owner: "a short hiss first so I can dodge")
const AMBUSH_NEAR := 1.8     ## m (flat) from right over you, it hisses and lets go
const WALL_BESIDE := 1.6     ## m: one on a wall this close to you, level with you, steps off to bite (F1360)
const WALL_LEAP := 4.0       ## m (flat): one on a wall (in a side hole) jumps down at you from this close (owner, Dec 1,
                             ## F1000: the Long Barrow's alcove spiders never came out; it was 1.6 m, right under it)
const FALL_DAZE := 4.0       ## s a knocked-down snail lies dazed on its shell (owner)
const UP_HIGH := 0.25        ## part of the snails and spiders that start on a wall or ceiling (owner: "about 1 in 4")
const DROP_BITE_TELL := 0.2  ## s: landing by you, its bite comes this fast (step away while it falls)


func climbs() -> String:
	return String(data.get("climbs", ""))


func clinging() -> bool:
	return surface != Vector3.ZERO


## May a creature that climbs `how` ("", "walls", "all") cling to rock facing `n`?
static func may_cling(how: String, n: Vector3) -> bool:
	if how == "" or n.y >= FLOOR_UP:
		return false
	if n.y < CEILING_DOWN:
		return how == "all"  # a ceiling (the Rock Beetle: walls only, owner)
	return true


## A turn that stands "up" on `n` (feet on the rock).
static func up_on(n: Vector3) -> Basis:
	if n == Vector3.ZERO:
		return Basis.IDENTITY
	n = n.normalized()
	if n.dot(Vector3.UP) < -0.999:
		return Basis(Vector3.RIGHT, PI)
	return Basis(Quaternion(Vector3.UP, n))


## Everyone: turn the body onto the surface it is on (ZERO: upright on the floor).
func apply_surface(n: Vector3) -> void:
	surface = n
	global_transform.basis = up_on(n)
	velocity = Vector3.ZERO


## Host: it takes hold of the rock at `p` (facing `n`).
func cling_to(p: Vector3, n: Vector3, cue := "") -> void:
	_falling = ""
	_grip_lost = 0.0
	global_position = p
	apply_surface(n)
	_tell_surface(cue)


## Host: it lets go of the wall or ceiling (or is knocked off) and falls. `why`: see _falling.
func let_go(why: String) -> void:
	if not clinging():
		return
	var n := surface
	var r := (_body_shape.shape as CapsuleShape3D).radius if _body_shape else 0.4
	# Off the rock first, upright again: under a ceiling a whole body below it, off a wall a body's width out.
	global_position += n * ((_body_height() if n.y < CEILING_DOWN else r) + 0.08)
	apply_surface(Vector3.ZERO)
	_falling = why
	_hiss = 0.0
	_tell_surface("fall")


## Host: knocked off by a hit (owner: any hit on a snail up high knocks it down; it lands dazed on its shell).
func knocked_off() -> void:
	if clinging():
		let_go("knocked" if data.get("falls_dazed", false) else "fall")


func _tell_surface(cue := "") -> void:
	_sent_surface = surface
	if _mgr and _mgr.has_method("monster_cling"):
		_mgr.monster_cling(self, cue)


func _set_surface(n: Vector3) -> void:
	apply_surface(n)
	if _sent_surface == Vector3.ZERO or n.angle_to(_sent_surface) > 0.3:
		_tell_surface()


func _feel(from: Vector3, dir: Vector3, length: float) -> Dictionary:
	if not is_inside_tree():
		return {}
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * length, World.TERRAIN_LAYER)
	return get_world_3d().direct_space_state.intersect_ray(q)


## Host, on the floor, pushing into a wall: a climber takes hold of it. Spiders run along walls whenever one is in the
## way of a chase (owner); snails only climb to get up to you or home (out of holes, up ledges). Beetles never (F1331).
func _try_cling(dir: Vector3) -> void:
	var how := climbs()
	if how == "" or state not in [State.CHASE, State.RETURN]:
		return
	var wn := get_wall_normal()
	if Vector3(dir.x, 0.0, dir.z).normalized().dot(-wn) < 0.3:
		return  # (it brushes along the wall, it isn't walking into it)
	var above := _goal != Vector3.INF and _goal.y > global_position.y + 0.6
	if not above and not (data.get("wall_runner", false) and state == State.CHASE) and _wall_push < PUSH_CLIMB:
		return  # (a rock it can't step onto and has pushed against a while: it climbs over it, F967)
	var hit := _feel(global_position + Vector3.UP * 0.4, -wn, 1.2)
	if hit.is_empty() or not may_cling(how, hit.normal):
		return
	cling_to(hit.position, hit.normal)


## Host: the thinking of a creature on a wall or ceiling. True: done for this step.
func _cling_think(delta: float, target: Node3D, _m: Node) -> bool:
	if not dungeon.is_empty() and DungeonMap.space_at(dungeon, global_position + surface * 0.3) == "":
		# It climbed out over a wall top onto the dungeon's roof (owner, Dec 1, F1001): back home, inside its room.
		let_go("fall")
		global_position = home
		velocity = Vector3.ZERO
		return true
	if _hiss > 0.0:
		_hiss -= delta  # (it holds still and hisses: look up and step aside)
		if _hiss <= 0.0:
			let_go("drop")
		return true
	match state:
		State.CHASE:
			if target == null or MonsterManager.ignores(target):
				return false  # (the floor thinking sends it home)
			var to := target.global_position - global_position
			var d3 := to.length()
			if d3 < _best_dist - 0.5:
				_best_dist = d3
				_no_progress = 0.0
			else:
				_no_progress += delta
			if _no_progress > Monsters.GIVE_UP:
				let_go("fall")  # (it can't get to you along the rock: it drops and tries the floor)
				return true
			var flat := Vector2(to.x, to.z).length()
			var on_ceiling := surface.y < CEILING_DOWN
			if to.y < -0.8 and flat < (AMBUSH_NEAR if on_ceiling else WALL_LEAP):
				if on_ceiling and data.get("ambush", false):
					_hiss = HISS_TIME  # right over you: a short hiss, then it drops on you (owner)
					_tell_surface("hiss")
				else:
					let_go("drop" if data.get("ambush", false) else "fall")
				return true
			# F1360: on a wall or steep slope right beside you, level with you: it steps off and bites (it hugged the rock
			# by you until it gave up, 10 s later)
			if not on_ceiling and d3 < WALL_BESIDE and to.y < 1.0:
				let_go("fall")
				return true
			_move(delta, Vector3(to.x, 0.0, to.z).normalized(), data.run)
			return true
		State.IDLE, State.WANDER, State.SLEEP:
			if state == State.WANDER:
				state = State.IDLE  # (up there it waits; it doesn't wander off along the rock)
			_timer = maxf(_timer, 2.0)
			_move(delta, Vector3.ZERO, 0.0)
			return true
	return false


## Host: one step along the rock toward `dir` (or toward _goal, height and all, when it has one).
func _crawl(delta: float, dir: Vector3, speed: float) -> void:
	var n := surface
	var want := dir
	if _goal != Vector3.INF and dir.length() > 0.1:
		want = _goal - global_position  # (the wall leads up or down to it)
		if absf(n.y) < FLOOR_UP and want.dot(-n) > 0.3:
			want += Vector3.UP * want.length()  # (you're behind this rock, level with it: up and over, F967)
	var t := want - n * want.dot(n)
	if t.length() < 0.05 or speed <= 0.0 or dir.length() < 0.1:
		# Sitting still: twice a second it checks the rock is still there (a dwarf may dig it away).
		_feel_wait -= delta
		if _feel_wait > 0.0:
			return
		_feel_wait = 0.5
		if _feel(global_position + n * 0.3, -n, FEEL).is_empty():
			_grip_lost += 0.5
			if _grip_lost >= 1.0:
				let_go("fall")
		else:
			_grip_lost = 0.0
		return
	_feel_wait = 0.0
	t = t.normalized()
	_face_along(t)
	var step := speed * CLING_SPEED * delta
	var p := global_position
	# A corner going in (the wall meets the ceiling or the floor): rock right ahead along the surface.
	var ahead := _feel(p + n * 0.25, t, step + 0.3)
	if not ahead.is_empty():
		var n2: Vector3 = ahead.normal
		if n2.y >= FLOOR_UP:
			_step_onto_floor(ahead.position + n * ((_body_shape.shape as CapsuleShape3D).radius + 0.05))
		elif may_cling(climbs(), n2):
			global_position = ahead.position
			_set_surface(n2)
		else:
			let_go("fall")  # (a beetle reaching a ceiling can't hold on there)
		return
	if not dungeon.is_empty() and not may_step(p + t * step, p):
		return  # (a dungeon creature keeps to its own room on the walls too)
	p += t * step
	var under := _feel(p + n * 0.4, -n, FEEL)
	if under.is_empty():
		under = _feel(p - n * 0.35, -t, 0.9)  # a corner going out (over a hole's lip): feel round it
	if under.is_empty():
		_grip_lost += delta
		if _grip_lost > 0.6:
			let_go("fall")
		return
	_grip_lost = 0.0
	var n3: Vector3 = under.normal
	if n3.y >= FLOOR_UP:
		_step_onto_floor(under.position - Vector3(n.x, 0.0, n.z) * 0.2)  # over the lip, a little in from the edge
		return
	if not may_cling(climbs(), n3):
		let_go("fall")
		return
	global_position = under.position
	_set_surface(n.lerp(n3.normalized(), minf(1.0, delta * 12.0)).normalized())


func _step_onto_floor(at: Vector3) -> void:
	if not dungeon.is_empty() and _thin_top(at):
		# F1350 (owner Dec 11, Tomb of Hald: "one spider was on top of the stairs"): it ran up a wall with no ceiling
		# over it and sat on the wall's top. A dungeon wall's top is no floor: it lets go and drops back into its room.
		let_go("fall")
		return
	global_position = at + Vector3.UP * 0.05


## Is `at` the top of a thin wall: the ground falls away a metre or more on both sides (front and back, or left and
## right)? A ledge or a stair's lip drops on one side only.
func _thin_top(at: Vector3) -> bool:
	var gone := func(off: Vector3) -> bool: return _feel(at + off + Vector3.UP * 0.3, Vector3.DOWN, 1.3).is_empty()
	return (gone.call(Vector3(0.6, 0, 0)) and gone.call(Vector3(-0.6, 0, 0))) \
		or (gone.call(Vector3(0, 0, 0.6)) and gone.call(Vector3(0, 0, -0.6)))
	apply_surface(Vector3.ZERO)
	_tell_surface()


## Host: it hit the floor after falling.
func _landed() -> void:
	var why := _falling
	_falling = ""
	if why == "knocked":
		# On its shell, dazed with stars (owner F475); everyone sees it lie there.
		stun.value = 0.0
		stun.stunned_left = maxf(stun.stunned_left, FALL_DAZE)
		state = State.STUNNED
		_tell_surface("on_back")
		if _mgr:
			_mgr.monster_changed(self)
	elif why == "drop" and _mgr:
		state = State.CHASE
		_best_dist = INF
		_no_progress = 0.0
		for a: Dictionary in data.get("attacks", []):
			if not a.get("lunge", false) and mgr_target_near(a.reach + 0.5):
				var bite := a.duplicate()
				bite.tell = DROP_BITE_TELL  # landing by you it bites at once (you dodge by stepping away while it falls)
				_start_attack(bite, _mgr)
				break


## How fast a creature rushes in during a charge or a leap (an attack may set its own: the Lost Miner's leap is slower
## than you walk, F593).
static func lunge_speed(d: Dictionary, atk: Dictionary) -> float:
	if atk.has("lunge_speed"):
		return float(atk.lunge_speed)
	return maxf(float(d.run) * 2.0, float(atk.reach) / maxf(float(atk.tell) * 0.6, 0.1))


func mgr_target_near(r: float) -> bool:
	var target: Node3D = _mgr.player_node(target_peer) if _mgr else null
	return target != null and target.global_position.distance_to(global_position) < r


## Its face turns along the rock toward `t` (a world direction along the surface).
func _face_along(t: Vector3) -> void:
	var local := global_transform.basis.inverse() * t
	if Vector2(local.x, local.z).length() > 0.05:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-local.x, -local.z), 0.3)


## Where a snail or spider that starts up high clings near `floor_spot` (its floor spawn spot), or {} if there's no good
## rock: a ceiling high enough to walk under ("all" climbers), else a wall a little above head height. Never over or in
## something built or on its paths (CLAUDE.md placement rule): Monster.high_spot_clear. Planned on the cave's shape
## (the host, at spawn).
static func high_spot(maker: CaveMaker, floor_spot: Vector3, how: String, rng: RandomNumberGenerator) -> Dictionary:
	if how == "":
		return {}
	if maker.is_reserved(floor_spot, HIGH_CLEAR):
		return {}  # (standing on kept-clear ground, e.g. a dungeon's doorway: it stays down; Old Pell's door, seed 7)
	if how == "all" and rng.randf() < 0.6:
		var c := GlowPlacer._march(maker, floor_spot + Vector3.UP * 1.0, Vector3.UP, 9.0)
		if c != Vector3.INF and c.y - floor_spot.y > 2.4:
			var n := GlowPlacer.normal_at(maker, c + Vector3.DOWN * 0.3)
			if may_cling(how, n) and high_spot_clear(maker, c, floor_spot):
				return {pos = c, normal = n}
	for i in 4:
		var a := rng.randf() * TAU
		var from := floor_spot + Vector3.UP * rng.randf_range(1.6, 2.8)
		var w := GlowPlacer._march(maker, from, Vector3(cos(a), 0.0, sin(a)), 8.0)
		if w == Vector3.INF:
			continue
		var n := GlowPlacer.normal_at(maker, w - Vector3(cos(a), 0.0, sin(a)) * 0.3)
		var below := maker.find_floor(w.x + n.x, w.z + n.z, w.y)
		if may_cling(how, n) and w.y - below.y > 1.3 and high_spot_clear(maker, w, below):
			return {pos = w, normal = n}
	return {}


const HIGH_CLEAR := 1.5  ## m it keeps from built ground (the tower, the Outpost, dungeons and their doorways)
const HIGH_POI_CLEAR := 8.0  ## m it keeps from a place (ruins, camps, the great hall: their paths and stairs)


## The placement rule for creatures up high: not in or over something built, not over its paths (the floor below too).
static func high_spot_clear(maker: CaveMaker, at: Vector3, floor_below: Vector3) -> bool:
	for p in [at, floor_below]:
		if maker.is_reserved(p, HIGH_CLEAR) or maker.in_dungeon_stone(p) or not maker._far_from_pois(p, HIGH_POI_CLEAR):
			return false
	return true


## How high the rock is above this flyer (INF: more than 12 m of room).
const CEILING_ROOM := 0.3  ## m a flyer keeps between its back and the ceiling
const DIVE_SPEED := 2.0    ## a dive is this many times its normal flying speed (owner F460: "twice as fast")
const DIVE_WIND := 0.36    ## s it glides slowly along its line before shooting down it (its screech warns you; 0.36: the
							## shortest dive still warns Monsters.MIN_TELL, F743)
const DIVE_OUT := 1.1      ## s it flies on and climbs away after passing through you
const DIVE_MIN := 3.0      ## m: it dives from this far away...
const DIVE_MAX := 11.0     ## ...up to this far
const TRAIL_LIFE := 0.4    ## s a bit of the trail lasts
const TRAIL_TINT := Color(0.9, 0.91, 0.95)  ## the streak of air behind a diving bat: the same pale air for every bat (F563)
## The lowest rock over it: straight up, over the edges of its body and where it will be a moment from now (F1360: one
## line up its middle missed a lump of a sloping ceiling beside it, and a circling bat scraped the rock).
func _rock_above() -> float:
	var space := get_world_3d().direct_space_state
	var r := ((_body_shape.shape as CapsuleShape3D).radius if _body_shape else 0.4) + 0.1
	var ahead := velocity * Vector3(1, 0, 1) * 0.35
	var low := INF
	for off: Vector3 in [Vector3.ZERO, Vector3(r, 0, 0), Vector3(-r, 0, 0), Vector3(0, 0, r), Vector3(0, 0, -r), ahead]:
		var from := global_position + Vector3.UP * 0.2 + off
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.UP * 12.0, World.TERRAIN_LAYER)
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			low = minf(low, float(hit.position.y))
	return low


func _body_height() -> float:
	return (_body_shape.shape as CapsuleShape3D).height if _body_shape else 1.0


## Turn to look the way it walks (ghosts, F872: "they sometimes walk backwards").
func _face_way(dir: Vector3, delta: float) -> void:
	if Vector2(dir.x, dir.z).length() < 0.1:
		return
	if data.get("turns_in_place", false):
		return  # (_move already turns it, at its own slow speed)
	model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, delta * 8.0))


func _face(target: Node3D) -> void:
	if target == null:
		return
	var to := target.global_position - global_position
	if clinging():
		_face_along(to - surface * to.dot(surface))  # (on the rock it turns about its own feet)
		return
	if Vector2(to.x, to.z).length() > 0.1:
		if data.get("turns_in_place", false):
			_turn_toward(to, get_physics_process_delta_time())
		else:
			model.rotation.y = lerp_angle(model.rotation.y, atan2(-to.x, -to.z), 0.25)


## Rock Snails, Rock Beetles and Cave Bats move only forward (owner, Nov 18-19: no sliding sideways or backwards; each
## kind its own turn_speed, the snail slowest).
## The Rock Snail moves only forward (owner, Nov 18: "he can move backwards"): it turns slowly toward where it wants
## to go, hopping in place while it turns (model meta "turning", MonsterModel._snail), and only sets off once it faces
## that way. Returns [the direction it really moves (its own forward, or none), a speed factor].
const TURN_SPEED := 0.9  ## radians a second (about 7 s for a full turn)
const TURN_GO := 0.45    ## radians: it sets off once it faces within this of the way it wants to go


## Bats fly in curves with a bit of randomness (owner, Nov 19: "only forward and backward"): the way it wants to go
## sways slowly from side to side, each bat in its own rhythm.
func weave(dir: Vector3) -> Vector3:
	return dir.rotated(Vector3.UP, sin(_clock * 1.1 + uid * 1.7) * 0.55 + sin(_clock * 2.9 + uid * 0.6) * 0.2)


func _turn_toward(dir: Vector3, delta: float) -> Array:
	var flat := Vector2(dir.x, dir.z)
	if flat.length() < 0.1:
		model.set_meta("turning", false)
		return [Vector3.ZERO, 0.0]
	var want := atan2(-dir.x, -dir.z)
	var diff := angle_difference(model.rotation.y, want)
	model.rotation.y = rotate_toward(model.rotation.y, want, float(data.get("turn_speed", TURN_SPEED)) * delta)
	model.set_meta("turning", absf(diff) > 0.08)
	if absf(diff) > TURN_GO:
		return [Vector3.ZERO, 0.0]  # still turning: hops in place
	var fwd := -Basis(Vector3.UP, model.rotation.y).z
	return [fwd, maxf(0.0, cos(diff))]


# ================================================================== everyone: looks

## A puppet copy follows the host's numbers.
func set_net(pos: Vector3, yaw: float) -> void:
	_net_pos = pos
	_net_yaw = yaw


func puppet_step(delta: float) -> void:
	global_position = global_position.lerp(_net_pos, minf(1.0, delta * 12.0))
	model.rotation.y = lerp_angle(model.rotation.y, _net_yaw, minf(1.0, delta * 12.0))


## The warning before a hit: eyes flash and the body leans in. Each attack can name a sound
## for the warning (warn_sound) and for the moment it lands (land_sound), in Monsters.LIST.
## A beetle's charge also turns its eyes red and kicks up dust.
## `again`: a whirl's next turn (F1094: the follow turns came by the first turn's name, so the body replayed the whole
## spin from its wind-up pose each turn: he stood there red while the turns still hit; now it spins on).
func show_tell(seconds: float, attack_name: String = "", aim: Node3D = null, again := false) -> void:
	_flash = seconds
	# Use the same named follow-up as the referee for the opposite haymaker.
	var atk := MonsterManager.golem_attack(self, attack_name) if data.get("golem", false) else MonsterManager.attack_named(self, attack_name)
	tell_red = String(atk.get("parry", "any")) in ["shield", "none"]
	if String(atk.get("parry", "any")) in ["shield", "none"]:  # ("none" = nothing parries it, F1190)
		_red_outline(seconds)  # (owner, Nov 20: the Foreman's spin can't be parried with a weapon: a red outline says so)
	if atk.get("spit", false):
		# The Rock Snail's spit (owner, Nov 17): he rears up, snaps forward and a gob flies 2-3 m (MonsterModel._snail).
		model.set_meta("spit_t0", _clock + uid * 0.37)  # (the clock MonsterModel.animate gets)
		model.set_meta("spit_len", seconds)
		get_tree().create_timer(seconds).timeout.connect(_spit_fx.bind(aim))
		return
	if atk.has("warn_sound"):  # (it sat after the spit's return since Nov 17, so no monster warned: fixed Nov 30)
		Sfx.play(atk.warn_sound, global_position, 0.0, _voice())
	if atk.has("leap"):
		_leap_look(seconds, float(atk.leap), float(atk.get("leap_high", LEAP_HIGH)))  # the clue: he crouches, his hammer glows, then the high leap
	if atk.has("splash"):
		_ladle_glow(seconds)  # the clue: the metal in his ladle glows brighter and brighter (MonsterManager.ladle_splash)
	if atk.has("bolt"):
		_bolt_glow(seconds, String(atk.get("bolt_look", bolt_look())))  # the clue: a rune lights and grows in his hand (MonsterManager.throw_bolt throws it at the end)
	if atk.has("ring"):
		_ring_warning(seconds, float(atk.ring))  # the clue: a faint bronze ring on the floor, as far as the wave will go
	if atk.has("land_sound"):
		get_tree().create_timer(seconds).timeout.connect(_land_sound.bind(atk.land_sound))
	if atk.get("dive", false):
		_trail_left = seconds + 0.5  # a streak of air behind it while it dives through you and climbs away (F460)
		if data.get("dive_blaze", false):  # F1305: the Soot Moth folds its wings back and its spots blaze until it's through
			_blazing = seconds + 0.3
			model.set_meta("dive_fold", true)
			MonsterModel.set_angry(model, true)
	if atk.get("lunge", false) and data.get("straight_charge", false):
		_charging = seconds + 0.6
		_charge_len = seconds
		MonsterModel.set_angry(model, true)
	var clip := String(atk.get("anim", "1H_Melee_Attack_Chop"))
	var playback := seconds
	if relics:
		if relics.motion and relics.motion.kind != "":
			clip = relics.attack_clip(clip)
			if not again:
				playback = relics.playback_tell(clip, seconds)
		relics.begin(attack_name, clip, seconds)
	if rig:
		rig.attack(clip, playback, String(atk.get("parry", "")) in ["shield", "none"],
			atk.has("whirl_speed") or again)  # its own swing; the blow lands with the hit (a whirl's next turns: no new wind-up)
		return
	if model.has_meta("snail_fringe"):
		model.set_meta("snail_bite",_clock+uid*.37)
		model.set_meta("snail_tell",seconds)
	elif CritterMoves.has_moves(model) or CritterMoves.flaps(model):
		_tell_at = _clock  # F1182: its own wind-up and strike with legs and jaws (CritterMoves.pose), not a squash
		_tell_len = seconds
	else:
		# Squash relative to the monster's own size (leaders are bigger than 1).
		var base: Vector3 = model.get_meta("base_scale", model.scale)
		model.set_meta("base_scale", base)
		var t := create_tween()
		t.tween_property(model, "scale", base * Vector3(1.0, 0.85, 1.15), seconds * 0.8).set_trans(Tween.TRANS_SINE)
		t.tween_property(model, "scale", base * Vector3(1.0, 1.1, 0.9), 0.08)
		t.tween_property(model, "scale", base, 0.2)
	if atk.get("pounce", false) and model.has_meta("forged_root"):
		# A pounce (the Cave Spider): it crouches, then leaps up in an arc while it rushes in, landing as the bite lands.
		var body: Node3D = model.get_meta("forged_root")
		var y0 := 0.0
		var leap := create_tween()
		leap.tween_interval(seconds * 0.4)
		leap.tween_property(body, "position:y", y0 + 0.45, seconds * 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		leap.tween_property(body, "position:y", y0, seconds * 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Only looks: a gob of spit flies from the snail's mouth to the target in a low arc and splats.
## (Whether it hurts is judged by the target's own computer, like every attack: a shield stops it completely.)
func _spit_fx(aim: Node3D) -> void:
	if not is_alive() or not is_inside_tree() or shell_shut:  # F601: shell hides cancel the spit
		return
	Sfx.play("snail_spit", global_position, 0.0, _voice())  # a real recording (CC0, "80 CC0 creature SFX")
	var fwd := -model.global_transform.basis.z.normalized()
	var mouth := global_position + fwd * 0.6 * _size + Vector3.UP * 0.45 * _size
	var to := mouth + fwd * 3.0 + Vector3.DOWN * 0.3
	if aim and is_instance_valid(aim) and aim.global_position.distance_to(global_position) < 5.0:
		to = aim.global_position + Vector3.UP * 0.9
	preload("res://src/art/snail_spit.gd").new().launch(get_parent(),mouth,to)


## A rune bolt's wind-up (the Barrow Keeper, F906): a rune glows in his throwing hand, growing until he throws, with
## a ghostly wail. Only looks (the bolt itself: RuneBolt).
func _bolt_glow(seconds: float, look: String = "") -> void:
	if look == "":
		look = bolt_look()
	if look == "hook":
		return  # (the Chain Warden, F1305: his chain whirls and glows instead, ChainWardenRig.attack)
	if look in ["rune", ""]:
		Sfx.play("warn_ghost", global_position, 0.0, _voice())
	elif look == "slag":
		Sfx.play("beetle_hiss", global_position, 0.0, _voice())
		if tong_lump(true):  # (F1250: a fresh lump in his tongs, glowing hotter until he throws; no second one in his hand)
			_ladle_glow(seconds, "glow_slag")
			return
	var hand: Node3D = null
	if rig != null and rig.get("dm") != null and rig.dm.dwarf_rig != null:
		hand = rig.dm.dwarf_rig.grip
	# A skeleton (the Rune Callers, F980) has no dwarf rig: the rune glows at its right hand's bone instead.
	var skel: Skeleton3D = null
	var bone := -1
	if hand == null and model != null:
		var found := model.find_children("*", "Skeleton3D", true, false)
		if not found.is_empty():
			skel = found[0]
			bone = skel.find_bone("handslot.r")
	var glow := RuneBolt.new()  # (only its looks: no setup, so it never flies)
	glow.color = bolt_color()
	glow.look = look
	glow.set_physics_process(false)
	glow._build()
	# Not a child of the hand (HitShapes would take it for part of the mace): it only follows the hand.
	add_child(glow)
	glow.top_level = true
	var held: WeakRef = weakref(hand) if hand != null else null
	var fallback := Vector3.UP * float(data.get("height", 1.6)) * 0.8
	var t := glow.create_tween()
	t.tween_method(func(k: float) -> void:
		var h: Node3D = held.get_ref() as Node3D if held != null else null
		if h != null and h.is_inside_tree():
			glow.global_position = h.global_position
		elif bone >= 0 and is_instance_valid(skel) and skel.is_inside_tree():
			glow.global_position = skel.global_transform * skel.get_bone_global_pose(bone).origin
		else:
			glow.global_position = global_position + fallback
		glow.scale = Vector3.ONE * lerpf(0.2, 1.2 if look != "roller" else 0.7, k), 0.0, 1.0, maxf(0.05, seconds))
	t.tween_callback(glow.queue_free)


## The Slag Thrower's tongs hold a glowing lump (its own "glow_slag" material, F982). F1250 (owner, Dec 8: "the slag
## they throw follows them when they walk"): the lump stayed in the tongs after he threw it. Now it vanishes when he
## throws and comes back at his next wind-up. Returns false if this model has no lump.
func tong_lump(show: bool) -> bool:
	var found := false
	for g: StandardMaterial3D in (model.get_meta("glow_mats", []) if model != null else []):
		if String(g.resource_name).begins_with("glow_slag"):
			found = true
			g.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED if show else BaseMaterial3D.TRANSPARENCY_ALPHA
			g.albedo_color.a = 1.0 if show else 0.0
	return found


## The Smeltwarden's Ladle Splash wind-up (F984 step 4): the molten metal in his ladle (its "glow_ladle" material)
## glows brighter and brighter until he sweeps it out, then calms again.
func _ladle_glow(seconds: float, prefix: String = "glow_ladle") -> void:
	for g: StandardMaterial3D in (model.get_meta("glow_mats", []) if model != null else []):
		if String(g.resource_name).begins_with(prefix):
			var base := float(g.get_meta("base_energy", 1.0))
			var t := create_tween()
			t.tween_method(func(k: float) -> void: g.set_meta("base_energy", base * (1.0 + 4.0 * k * k)), 0.0, 1.0, maxf(0.05, seconds))
			t.tween_callback(g.set_meta.bind("base_energy", base))


const LEAP_HIGH := 3.0  ## m: how high the Master of the Works flies in his Hammerfall (his hall is 10 m tall)

## Hammerfall's look on every computer (F984): the glow seam in his hammer burns brighter the whole wind-up, he sinks
## into a crouch, then his body flies up in a high arc and comes down at the end (MonsterManager.hammer_land).
func _leap_look(seconds: float, fly: float, high: float = LEAP_HIGH) -> void:
	_ladle_glow(seconds, "glow_hammer")
	if model == null:
		return
	var y0 := model.position.y
	var crouch := maxf(0.05, seconds - fly)
	var t := create_tween()
	t.tween_property(model, "position:y", y0 - 0.2, crouch * 0.8).set_ease(Tween.EASE_OUT)
	t.tween_interval(crouch * 0.2)
	t.tween_method(func(k: float) -> void:
		if is_instance_valid(model):
			model.position.y = y0 - 0.2 * (1.0 - k) + high * sin(PI * k), 0.0, 1.0, maxf(0.05, fly))
	t.tween_callback(func() -> void:
		if is_instance_valid(model):
			model.position.y = y0)


## The Bell-Ringer's bell strike wind-up (F980): a faint bronze ring lights on the floor round him, exactly as far as the
## wave will reach, brightening until the bell rings (MonsterManager.ring_wave). Only looks: get behind a pillar.
func _ring_warning(seconds: float, radius: float) -> void:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = radius - 0.12
	tm.outer_radius = radius
	tm.rings = 64
	tm.ring_segments = 4
	ring.mesh = tm
	ring.scale = Vector3(1.0, 0.15, 1.0)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(1.0, 0.72, 0.35, 0.0)
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	ring.top_level = true
	ring.global_position = global_position + Vector3.UP * 0.08
	var secs := maxf(0.05, seconds)
	mat.albedo_color.a = 0.18  # F1234: lit from the start, not only at the very end
	var t := ring.create_tween()
	t.tween_property(mat, "albedo_color:a", 0.6, secs).set_ease(Tween.EASE_IN)
	t.tween_callback(ring.queue_free)
	# F1234 (owner, Dec 8: "there's no wind up to this attack. Sometimes I stand very close to him and it just goes
	# off"): up close the far ring is behind you and his swing looks like his Hammer Crack. Now the bell gathers: a
	# bright bronze ring pulses at his feet, a warm light swells on him and you, sparks rise round him, and a low bell
	# hum grows. All of it comes from him, so you see it however near you stand.
	var feet := MeshInstance3D.new()
	var fm := TorusMesh.new()
	fm.inner_radius = 1.05
	fm.outer_radius = 1.4
	fm.rings = 40
	fm.ring_segments = 4
	feet.mesh = fm
	feet.scale = Vector3(1.0, 0.12, 1.0)
	var fmat := mat.duplicate() as StandardMaterial3D
	fmat.albedo_color = Color(1.0, 0.8, 0.45, 0.25)
	feet.material_override = fmat
	feet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(feet)
	feet.position = Vector3.UP * 0.1
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.72, 0.35)
	glow.light_energy = 0.0
	glow.omni_range = 4.5
	add_child(glow)
	glow.position = Vector3.UP * 1.0
	var pulses := maxi(2, roundi(secs / 0.4))
	var f := feet.create_tween()
	for i in pulses:  # it beats faster and brighter, like a bell being swung harder
		var k := float(i + 1) / pulses
		f.tween_property(fmat, "albedo_color:a", 0.35 + 0.6 * k, secs / pulses * 0.5)
		f.parallel().tween_property(feet, "scale", Vector3(1.0 - 0.25 * k, 0.12, 1.0 - 0.25 * k), secs / pulses * 0.5)
		f.tween_property(fmat, "albedo_color:a", 0.2 + 0.3 * k, secs / pulses * 0.5)
	f.tween_callback(feet.queue_free)
	var gl := glow.create_tween()
	gl.tween_property(glow, "light_energy", 3.0, secs).set_ease(Tween.EASE_IN)
	gl.tween_callback(glow.queue_free)
	for i in pulses:
		get_tree().create_timer(secs * i / pulses, false).timeout.connect(func() -> void:
			if is_inside_tree():
				Fx.burst(get_parent(), global_position + Vector3.UP * 0.2, Color(1.0, 0.78, 0.4), 4, 1.6, Vector3.UP, 25.0, false, 0.5))
	Sfx.play(Sfx.pick("bell_toll", "parry_ring"), global_position, -14.0, 0.5, 30.0)  # (a low hum before the boom)


const STEP_IN_STOP := 1.6  ## m: a step_in attacker stops closing in this near (in mace reach, not on top of you)
const NO_PUSH_STOP := 1.5  ## m: a no_push creature stops chasing this near (F609)


## F789: stop closing in at `most` m, or nearer if attack `a`'s fair swing (FairReach) lands shorter than that.
func fair_stop(a: Dictionary, most: float) -> float:
	var f := FairReach.enemy_reach(kind, String(a.get("name", "")), leader)
	return most if f < 0.0 else minf(most, f - FairReach.START_ROOM)


## A no_push creature stops near enough for its shortest fair swing to start (F789), at most NO_PUSH_STOP away.
func _no_push_stop() -> float:
	var stop := NO_PUSH_STOP
	for a: Dictionary in data.get("attacks", []):
		if not a.get("lunge", false) and int(a.get("damage", 0)) > 0:
			stop = minf(stop, fair_stop(a, NO_PUSH_STOP) - 0.05)
	return stop
const POUR_PULL := 1.1  ## the last seconds of the Molten Pour's wind-up: he hauls on the chain (before: he walks to it)
const POUR_STRIDE := 1.4  ## his stride to the chain, times his run speed


## What it throws: "rune" (a glowing rune bolt) or "slag" (the Slag Thrower's lump of hot slag, F982).
func bolt_look() -> String:
	return String(data.get("bolt_look", "rune"))


## The colour of its rune bolts: `bolt_color` if it has one (the Vigil's amber runes), else its own colour.
func bolt_color() -> Color:
	return data.get("bolt_color", data.get("color", RuneBolt.COLOR))


func _land_sound(sound: String) -> void:
	if is_alive():
		Sfx.play(sound, global_position, 0.0, _voice())


## F1140 (owner, Dec 4: "a bat is stuck in mid-air"): a sleeping bat hung under a rock bridge that a ruin then dug
## away. Once a second the host checks the rock it hangs from is still there; if not, it moves up to the next rock
## above (still asleep).
var _roost_t := 0.0


func _check_roost(delta: float) -> void:
	if not multiplayer.is_server():
		return
	_roost_t -= delta
	if _roost_t > 0.0:
		return
	_roost_t = 1.0
	var from := global_position  # (from the body, not above it: the rock's surface can sit a little lower than planned)
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.UP * 40.0, World.TERRAIN_LAYER)
	q.hit_from_inside = true
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return  # (no rock found at all: the cave's rock isn't loaded here yet, leave it be)
	var top := float(hit.position.y)
	if top - global_position.y < 1.5:
		return  # (its feet are 0.3 m under the rock)
	var down := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 1.5, World.TERRAIN_LAYER)
	down.hit_from_inside = true
	if not get_world_3d().direct_space_state.intersect_ray(down).is_empty():
		return  # (resting on the ground, not floating)
	global_position.y = top - 0.3


## A sleeping bat hangs from the ceiling by its feet, so its body hangs DOWN from there with its picture (owner, Nov 19:
## bolts at a hanging bat did nothing: its body stood up into the rock above, where no bolt could reach it). Waking up,
## it drops its body's height out of the ceiling, so it doesn't start stuck in the rock (owner: "bats stuck in the walls").
func _hang_body(hang: bool) -> void:
	if hang == _roosted or _body_shape == null:
		return
	_roosted = hang
	var h: float = (_body_shape.shape as CapsuleShape3D).height
	_body_shape.position = Vector3.UP * h * (-0.5 if hang else 0.5)
	if not hang and is_inside_tree() and multiplayer.is_server():
		global_position += Vector3.DOWN * h  # (the host moves it; everyone else gets its new place)


## F750 (speed): a creature nobody sees works out its looks less often. Near you, or in plain sight: every frame.
## In sight but far: every 2nd frame. Off-screen, or behind rock: every 6th frame. The skipped time is saved up and
## used all at once, so it never falls behind (its moves, sounds and timers come out the same, only in fewer steps).
const LOOKS_NEAR := 10.0     ## m: always every frame this close (you turn fast; its shadow in your lantern light)
const LOOKS_FAR := 35.0      ## m: in sight but this far: every 2nd frame
const LOOKS_HIDDEN := 6      ## off-screen or behind rock: every 6th frame
const SIGHT_CHECK := 0.25    ## s between "is there rock between the camera and it?" checks
var _looks_every := 1
var _looks_n := 0
var _looks_dt := 0.0
var _sight_t := 0.0
var _behind_rock := false
static var looks_always := false  ## (speed check only: every creature every frame, to compare)


## F750: how often (every Nth frame) its looks are worked out now, from where the camera is.
func _looks_rate(delta: float) -> int:
	var cam := get_viewport().get_camera_3d()
	if cam == null or looks_always:
		return 1
	var chest := global_position + Vector3.UP * _body_height() * 0.5
	var d := cam.global_position.distance_to(chest)
	if d < LOOKS_NEAR:
		return 1
	if not cam.is_position_in_frustum(chest):
		return LOOKS_HIDDEN
	_sight_t -= delta
	if _sight_t <= 0.0:
		_sight_t = SIGHT_CHECK * randf_range(0.8, 1.2)  # (spread out, so they don't all ask in the same frame)
		var q := PhysicsRayQueryParameters3D.create(cam.global_position, chest, World.TERRAIN_LAYER)
		_behind_rock = not get_world_3d().direct_space_state.intersect_ray(q).is_empty()
	if _behind_rock:
		return LOOKS_HIDDEN
	return 2 if d > LOOKS_FAR else 1


## F750: a skeleton creature's bone player moves only when we step it (slowed down), or by itself (every frame).
func _set_looks_every(n: int) -> void:
	if n == _looks_every:
		return
	_looks_every = n
	if rig and rig.ap:
		rig.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL if n > 1 			else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE


## Only the three common cave creatures. Leave their own painted eyes, attack
## tells, glow and leg joints alone. Restore the exact overrides on leaving.
var _cavern_skins: Array[Dictionary] = []
var _detailed := false


func _cavern_detail(on: bool) -> void:
	if on == _detailed:
		return
	_detailed = on
	if on and _cavern_skins.is_empty():
		var shared := {}
		for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			if not part.mesh or part.material_override:
				continue
			for i in part.mesh.get_surface_count():
				var m := part.get_active_material(i) as StandardMaterial3D
				if not m or not m.albedo_texture or m.emission_enabled or m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					continue
				var key := m.resource_name.get_slice("_", 0)
				# Per-creature stone tints may have an unnamed material copy.
				if key.is_empty() and part.mesh.surface_get_material(i):
					key = part.mesh.surface_get_material(i).resource_name.get_slice("_", 0)
				if key not in ["stone", "bodychitin", "belly", "membrane", "cloak", "skin", "foot", "fur", "snout"]:
					continue
				if not shared.has(m):
					var paint := ShaderMaterial.new()
					paint.shader = preload("res://src/art/cavern_creature.gdshader")
					paint.set_shader_parameter("painted", m.albedo_texture)
					paint.set_shader_parameter("tint", m.albedo_color)
					paint.set_shader_parameter("baked_normal", m.normal_texture)
					paint.set_shader_parameter("normal_depth", m.normal_scale * 1.25 if m.normal_enabled else 0.0)
					paint.set_shader_parameter("rough", m.roughness)
					paint.set_shader_parameter("surface_grain", preload("res://assets/textures/props/prop_detail.png"))
					paint.set_shader_parameter("surface_kind", 1.0 if key == "stone" else (3.0 if key in ["cloak", "membrane"] else 4.0))
					shared[m] = paint
				_cavern_skins.append({part = part, index = i, old = part.get_surface_override_material(i), paint = shared[m]})
	for skin in _cavern_skins:
		if is_instance_valid(skin.part):
			skin.part.set_surface_override_material(skin.index, skin.paint if on else skin.old)


func _process(delta: float) -> void:
	if kind in MonsterModel.CREATURE_ART and _mgr and _mgr.auth and _mgr.auth.world and (_looks_n + uid) % 12 == 0:
		var room := World.opening_cavern(_mgr.auth.world.maker)
		_cavern_detail(World.opening_weight(room, global_position) > (0.15 if _detailed else 0.35))
	# (Not only looks: a waking bat drops its body out of the ceiling. Every frame, so bolts always find it.)
	model.set_meta("roosting", data.get("roosts", false) and state == State.SLEEP)
	_hang_body(model.get_meta("roosting"))
	# F750: seen less, worked out less often (with the time saved up)
	_looks_dt += delta
	_looks_n += 1
	_set_looks_every(_looks_rate(delta))
	if (_looks_n + uid) % _looks_every != 0 and _clock != 0.0:
		return
	delta = _looks_dt
	_looks_dt = 0.0
	# Coming alive (only looks): walk, waddle, flap, breathe, at the speed we really move.
	if _clock == 0.0:
		_last_pos = global_position  # first frame: we didn't really "move" from the origin
	var moved := Vector2(global_position.x - _last_pos.x, global_position.z - _last_pos.z).length()
	if clinging():
		moved = minf(global_position.distance_to(_last_pos), 1.0)  # (up a wall it moves up: its legs still walk)
	_rise = global_position.y - _last_pos.y
	if absf(_rise) > 1.0:
		_rise = 0.0  # (put somewhere new, not flown there: no nose tip)
	_last_pos = global_position
	_speed = lerpf(_speed, moved / maxf(delta, 0.001), minf(1.0, delta * 8.0))
	_clock += delta
	if _kd_looks > -1.0:
		_kd_looks -= delta
		if _kd_looks <= 0.0 and _kd_daze <= 0.0 and rig != null and rig.knocked_down:
			rig.get_up()  # (another player's computer: the host's own copy gets up in think)
	if rig:
		if rig.stands_dazed():
			# F1205 (owner, Dec 8 🔁 F625: "they should be falling down like they're dying, but not dying"): stunned, a
			# skeleton falls apart for the whole stun and gets up when it ends (F594 step 2 had it stand dazed). Every
			# computer knows the stun (set_hp), so everyone sees the same; the host's think does the same for itself.
			if rig.dazed:
				rig.undaze()
			if stun.is_stunned() and is_alive() and not rig.knocked_down and _kd_looks <= -0.5:
				rig.knock_down()
			elif not stun.is_stunned() and rig.knocked_down and _kd_daze <= 0.0 and _kd_looks <= 0.0 and is_alive():
				rig.get_up()
		rig.step(delta, _speed, float(data.run), _awake_looks(), _stop > 0.0)
		if relics and _stop <= 0.0:
			relics.live_step(model, rig, delta, _speed, _flinch)
		_stop = maxf(0.0, _stop - delta)
		if rig.ap and _looks_every > 1:
			rig.ap.advance(delta)  # (slowed down: its bones move only now, by all the saved-up time)
	elif _stop > 0.0:
		_stop -= delta
		_clock -= delta  # (frozen: its moves wait)
	else:
		MonsterModel.animate(model, _speed, _size, _clock + uid * 0.37)
	if _flash > 0.0:
		_flash -= delta
		MonsterModel.set_glow(model, 1.0 if _flash < 0.25 else 0.35)  # bright gleam in the last 250 ms
	else:
		MonsterModel.set_glow(model, 0.0)
	_creature_fx(delta)
	_daze_stars()
	if data.get("flies", false) and not model.get_meta("roosting", false):
		# A flyer tips its nose down as it dives and up as it climbs (F460).
		_vy = lerpf(_vy, _rise / maxf(delta, 0.001), minf(1.0, delta * 10.0))
		model.rotation.x += clampf(atan2(_vy, maxf(_speed, 1.0)), -0.8, 0.6) * 0.8
	if _trail_left > 0.0 or not _trail_pts.is_empty():
		_draw_trail(delta)
	if rig:
		if rig.stands_dazed() and not rig.knocked_down and not rig.dead:  # F594 step 2: dazed or wobbly, it sways
			model.rotation.z = daze_sway(_clock, false) * (1.0 if stun.is_stunned() else (0.6 if wobbly() else 0.0))
	elif model.get_meta("roosting", false):
		pass  # hanging upside down (MonsterModel.animate)
	elif stun.is_stunned():
		MonsterModel.dazed_sway(model, daze_sway(_clock, model.has_meta("foot")))  # (a snail sways, its foot stays put)
	elif wobbly():
		MonsterModel.dazed_sway(model, daze_sway(_clock, model.has_meta("foot")) * 0.6)  # F594 step 2: nearly stunned
	elif model.has_meta("bat_motion"):
		pass # The flight rig banks with the turn.
	elif model.has_meta("foot"):
		MonsterModel.dazed_sway(model, 0.0)  # a snail hops, it doesn't waddle
	else:
		MonsterModel.dazed_sway(model, 0.0)  # (puts a swayed shell back once the daze is over)
		if not model.has_meta("beetle_motion"):
			model.rotation.z = sin(_clock * (5.0 + _speed * 2.5)) * 0.07 * clampf(_speed / 3.0, 0.0, 1.0)  # waddle
	if relics and not rig and _stop <= 0.0:
		relics.live_step(model, rig, delta, _speed, _flinch)
	_lie_on_back(delta)


## Everyone (from the host, MonsterManager._ev_cling): the creature is now on this surface (ZERO: the floor).
## `cue`: "hiss" (an ambush: it is about to drop), "on_back" (knocked down: lies on its shell), "fall", "".
func show_cling(pos: Vector3, n: Vector3, cue: String) -> void:
	global_position = pos  # (the host is already there: the same numbers)
	_net_pos = pos
	apply_surface(n)
	match cue:
		"hiss":
			_flash = HISS_TIME
			Sfx.play("beetle_hiss", global_position, 2.0, 1.3 * _voice())  # (a sharper, higher hiss than its bite)
		"on_back":
			_on_back = FALL_DAZE
			_back_len = FALL_DAZE
			Sfx.play("shell_clunk", global_position, 0.0, _voice())


## Only looks: a knocked-down snail lies upside down on its shell, legs (its foot) in the air, then rolls back.
func _lie_on_back(delta: float) -> void:
	if _on_back <= 0.0 and not model.has_meta("back_pos"):
		return
	if not model.has_meta("back_pos"):
		model.set_meta("back_pos", model.position)
	_on_back = maxf(0.0, _on_back - delta)
	var k := clampf(minf((_back_len - _on_back) / 0.25, _on_back / 0.4), 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)  # (eased over and back)
	model.rotation.z = PI * k
	model.position = (model.get_meta("back_pos") as Vector3) + Vector3.UP * _body_height() * 0.8 * k
	if _stars:
		# The stars keep circling over it, not under the floor.
		_stars.top_level = k > 0.0
		if _stars.top_level:
			_stars.global_position = global_position + Vector3.UP * (_body_height() + 0.2)
	if _on_back <= 0.0:
		model.position = model.get_meta("back_pos")
		model.remove_meta("back_pos")


## F707 (owner's picks, Nov 26): [sound, seconds between plays] while it moves; skeletons rattle (pitched by size).
static func move_sound(k: String) -> Array:
	if k == "cave_spider":
		return ["spider_move", 1.8]
	if k == "rock_snail":
		return ["snail_move", 1.3]
	if k in ["rock_beetle", "great_rock_beetle"]:
		return ["beetle_move", 1.9]
	if Monsters.LIST.get(k, {}).get("rises", false):
		return ["bones_move", 1.9]
	return []


## Only looks and sounds: charge dust, wing beats, the jolt when hit.
var _blazing := 0.0  ## F1305: seconds left of the Soot Moth's dive look (wings folded back, spots blazing)
func _creature_fx(delta: float) -> void:
	if _blazing > 0.0:
		_blazing -= delta
		if _blazing <= 0.0:
			model.set_meta("dive_fold", false)
			MonsterModel.set_angry(model, false)
	if _charging > 0.0:
		_charging -= delta
		_dust_t -= delta
		if _dust_t <= 0.0:
			var fast := _speed > 2.5
			_dust_t = 0.05 if fast else 0.2  # pawing the ground, then a trail while it thunders along
			# Big, light puffs left behind it (owner, Nov 20, liked the 3D page's trail: the old small dark ones
			# were hard to see in a cave).
			var back := global_basis.z * Vector3(1, 0, 1) * 0.4 * _size
			Fx.dust(get_parent(), global_position + back, Color(0.66, 0.6, 0.5), 4 if fast else 2, (0.9 if fast else 0.7) * _size)
		if _charging <= 0.0:
			MonsterModel.set_angry(model, false)
			if data.get("straight_charge", false):  # the charge ends with a thump: stone chips and dust shake off its shell
				Fx.burst(get_parent(), global_position + Vector3.UP * 0.7 * _size, Color(0.5, 0.46, 0.42), 8, 2.0)
				Fx.dust(get_parent(), global_position, Color(0.45, 0.4, 0.33), 4, 0.6 * _size)
	if data.has("flap_sound") and not model.get_meta("roosting", false) and is_alive():
		var wing := sin((_clock + uid * 0.37) * 9.0)  # same beat as MonsterModel.animate's wings
		if _flap_was > 0.0 and wing <= 0.0:
			Sfx.play(data.flap_sound, global_position, -20.0, _voice())  # one beat per downstroke (-20: a pack of 10 was too loud, owner Nov 19)
		_flap_was = wing
	var walk := move_sound(kind)
	if walk.size() > 0 and is_alive() and _speed > 0.6:
		_move_t -= delta
		if _move_t <= 0.0:
			_move_t = walk[1] * randf_range(0.85, 1.25)  # (a pack doesn't rattle in step)
			Sfx.play(walk[0], global_position, -14.0, _voice())
	else:
		_move_t = randf() * 0.5
	if _charging > 0.0 and data.get("straight_charge", false):
		# Charging (owner F446): it rears up (head down, back end up) while it winds up, then runs normally (red eyes).
		var rear := charge_rear(_charge_len + 0.6 - _charging, _charge_len)
		model.rotation.x -= 0.22 * rear
		model.position.y += 0.05 * _size * rear
	if _flinch > 0.0 and rig == null:
		_flinch = maxf(0.0, _flinch - delta * 6.0)
		if model.has_meta("foot"):
			model.set_meta("flinch", _flinch)  # a snail: only the body jolts, its foot stays put (MonsterModel._snail)
		else:
			model.rotation.x += 0.3 * _flinch  # head tips back
			model.position.y += 0.06 * _flinch * _size
	model.set_meta("flinch_any", _flinch)  # (blink lids squeeze shut while it flinches: MonsterModel._blinks)
	if rig == null:
		var since := _clock - _tell_at
		var wind:=clampf(since / maxf(_tell_len, 0.01), 0.0, 1.0) if since < _tell_len else 0.0
		var strike:=clampf(1.0 - (since - _tell_len) / CritterMoves.BITE_TIME, 0.0, 1.0) if since >= _tell_len else 0.0
		if model.has_meta("bat_motion"):
			model.get_meta("bat_motion").combat(wind,strike,_flinch)
		elif not relics: # Spider and moth use the same pose curve as the Bestiary.
			CritterMoves.pose(model,wind,strike,_flinch)


func set_hp(value: float, stun_frac: float, stunned: bool) -> void:
	hp = value
	if stunned and not stun.is_stunned():
		stun.stunned_left = 3.0
	elif not stunned:
		stun.stunned_left = 0.0
	# (While dazed the meter is empty: a daze empties it. The host's own copy came here too and was filled to the top,
	# so its next small hit after the daze dazed it again at once: owner F448, "dazed when I'm not hitting them".)
	stun.value = 0.0 if stunned else stun_frac * stun.max_value
	_update_label()


func _update_label() -> void:
	if _hp_label == null:
		return
	# No names over creatures (owner, Nov 17), no "Dazed!" word and no stun meter (owner F449: stars show a daze).
	_hp_label.text = ""
	_hp_label.modulate = Color(1.0, 0.85, 0.3) if leader else Color(1, 1, 1, 0.75)
	_bars.visible = hp < max_hp() and not big_bar()  # (a boss shows the big bar at the top, F1031)
	_bar_fill.set_fill(hp / max_hp())
	_bar_fill.set_leader(leader)


## Which way a charge runs (F472): straight at the target if it is roughly in front (within CHARGE_AIM), else straight
## ahead, where the beetle is looking (a dwarf who slipped to its side during the wind-up has dodged).
static func charge_line(forward: Vector3, to_target: Vector3) -> Vector3:
	var f := Vector3(forward.x, 0.0, forward.z).normalized()
	var t := Vector3(to_target.x, 0.0, to_target.z)
	if t.length() < 0.1 or f.angle_to(t) > CHARGE_AIM:
		return f
	return t.normalized()


## Host: after every charge the beetle is dazed for a moment (owner F471: "like the bats after a parry"): stars
## over its head, your chance to hit it. Everyone sees it (monster_changed sends it).
func daze_after_charge(mgr: Node) -> void:
	stun.value = 0.0
	stun.stunned_left = float(data.get("charge_stars", CHARGE_STARS))
	state = State.STUNNED
	if mgr and mgr.has_method("monster_changed"):
		mgr.monster_changed(self)


## How far a charging beetle rears up (0..1), `elapsed` seconds into a charge whose wind-up is `tell` (owner F446):
## up quickly at the start, held while it paws the ground, then down flat the moment it starts to run.
static func charge_rear(elapsed: float, tell: float) -> float:
	var run_at := tell * (1.0 - CHARGE_RUN_PART)
	if elapsed < run_at:
		return clampf(elapsed / 0.15, 0.0, 1.0)
	return clampf(1.0 - (elapsed - run_at) / 0.1, 0.0, 1.0)


## Dazed: a slow, gentle sway from side to side, like a dizzy dwarf (owner F450). A snail's body sways a bit more.
static func daze_sway(clock: float, snail: bool) -> float:
	return sin(clock * 4.0) * (0.15 if snail else 0.09) + sin(clock * 1.7) * 0.03


## Only looks: two thin streaks of air from its wingtips while it dives (F460), fading out behind it.
func _draw_trail(delta: float) -> void:
	if _streak == null:
		_streak = MeshInstance3D.new()
		_streak.mesh = ImmediateMesh.new()
		_streak.top_level = true
		_streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_streak.material_override = m
		add_child(_streak)
		_streak.global_transform = Transform3D.IDENTITY
	_trail_left = maxf(0.0, _trail_left - delta)
	for p in _trail_pts:
		p[1] += delta
	_trail_pts = _trail_pts.filter(func(p: Array) -> bool: return p[1] < TRAIL_LIFE)
	if _trail_left > 0.0 and is_alive():
		var side := Basis(Vector3.UP, model.rotation.y).x * 0.5 * _size
		_trail_pts.push_front([global_position + Vector3.UP * (model.position.y + 0.35 * _size), 0.0, side])
	var im := _streak.mesh as ImmediateMesh
	im.clear_surfaces()
	if _trail_pts.size() < 2:
		return
	var tint := TRAIL_TINT  # (pale air for every bat: a crested one's purple streak looked like "purple things behind it", F563)
	for wing in [-1.0, 1.0]:
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for p in _trail_pts:
			var fade := 1.0 - float(p[1]) / TRAIL_LIFE
			var at: Vector3 = p[0] + (p[2] as Vector3) * wing
			var thick := Vector3.UP * 0.03 * _size * (0.4 + fade)
			im.surface_set_color(Color(tint, 0.55 * fade))
			im.surface_add_vertex(at - thick)
			im.surface_set_color(Color(tint, 0.55 * fade))
			im.surface_add_vertex(at + thick)
		im.surface_end()


## F594 step 2: its stun meter is nearly full (WOBBLY): it sways and sweats (F1228: not stars; not while stunned).
func wobbly() -> bool:
	return is_alive() and not stun.is_stunned() and stun.max_value < 1.0e8 and stun.fraction() >= WOBBLY


## Dazed: little stars circle its head (owner F449, every creature). Built the first time it is dazed.
## Nearly stunned (wobbly): a dizzy swirl instead (F1228 + F1277, owner Dec 8: not stars, not sweat bubbles).
func _daze_stars() -> void:
	# Knocked down = already on the floor; stars above an empty space look wrong.
	var on_floor := rig != null and rig.knocked_down
	var shown: bool = is_alive() and not on_floor and not model.get_meta("roosting", false)  # (a hanging bat wakes when hit)
	var dazed: bool = stun.is_stunned() and shown
	var wob: bool = wobbly() and shown
	if dazed and _stars == null:
		_stars = MonsterModel.add_daze_stars(model)
	if _stars:
		_stars.visible = dazed
		if dazed:
			MonsterModel.spin_daze_stars(_stars, _clock)
			if rig:  # (a skeleton's mesh box is its rest pose: the stars sat inside its body, owner Nov 20; over its head)
				_stars.top_level = true
				_stars.global_position = global_position + Vector3.UP * (float(data.get("height", 1.0)) + 0.25)
	if wob and _sweat == null:
		_sweat = MonsterModel.add_dizzy_swirl(model)
	if _sweat:
		_sweat.visible = wob
		if wob:
			MonsterModel.spin_swirl(_sweat, _clock)
			if rig:
				_sweat.top_level = true
				_sweat.global_position = global_position + Vector3.UP * (float(data.get("height", 1.0)) + 0.2)


## Did the last move run into a wall nearly head-on (its push `dir` straight into the rock or a pillar, not along it)?
func hit_wall_head_on(dir: Vector3) -> bool:
	if not is_on_wall() or dir.length() < 0.1:
		return false
	var n := get_wall_normal() * Vector3(1, 0, 1)
	return n.length() > 0.1 and n.normalized().dot(Vector3(dir.x, 0.0, dir.z).normalized()) < -WALL_CRASH_DOT


const WALL_CRASH_DOT := 0.6  ## how head-on a charge must hit a wall to crash (1 = straight in)


## Host: a wall_crash charge (the Crucible Captain, owner Dec 4) ran into a wall: it ends right there with a boom and a
## burst of dust on every computer, and when it ends he is dazed (stars): your chance to hit him.
func _crash_into_wall(mgr: Node) -> void:
	if _crashed:
		return
	_crashed = true
	_timer = 0.0
	velocity.x = 0.0
	velocity.z = 0.0
	if mgr and mgr.has_method("wall_crash"):
		mgr.wall_crash.rpc(uid, global_position + _charge_dir * float(data.get("size", 1.0)) * 0.5)
