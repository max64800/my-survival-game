class_name CritterMoves
## F1182 (Claude noticed Dec 7, owner said yes): the bug creatures' own attack and hurt moves, made with their legs,
## mandibles and body instead of squashing or jolting the whole model. The Rock Beetle opens its mandibles wide, dips
## its head and braces its front legs, then snaps them shut as it jabs forward; the Cave Spider rears up with its two
## front leg pairs raised high, then stabs them down with the bite. Hurt: the legs kick out, the mandibles flare, a
## bat's wings clap in. Only looks: every computer plays them from the same events (Monster.show_tell, the hit), on
## top of the walk MonsterModel.animate has just set this frame (so nothing piles up from frame to frame).

const BITE_TIME := 0.3  ## s the strike pose takes to ease back to the walk after the blow


## Whether this model moves this way: a model from the pictures or a hand-built one, with legs (beetles, spiders).
static func has_moves(model: Node3D) -> bool:
	return model.has_meta("forged_root") and not model.has_meta("foot") and not (model.get_meta("legs", []) as Array).is_empty()


## A winged one (the bat): its wings rise high through the wind-up, then slam down as it dives in at the bite.
static func flaps(model: Node3D) -> bool:
	return model.has_meta("forged_root") and not (model.get_meta("wings", []) as Array).is_empty()


## tell: 0..1 through the wind-up (0 when not attacking); bite: 1 at the blow, easing to 0; hurt: the flinch 1 -> 0.
static func pose(model: Node3D, tell: float, bite: float, hurt: float) -> void:
	if not model.has_meta("forged_root"):
		return
	if model.has_meta("bat_motion"):
		model.get_meta("bat_motion").attack(tell,bite,hurt)
		return
	if model.has_meta("beetle_motion"):
		model.set_meta("combat_pose",true)
		model.get_meta("beetle_motion").pose(tell,bite,hurt,model.get_meta("angry",false))
		return
	var raise := smoothstep(0.0, 1.0, tell)
	for wing in model.get_meta("wings", []):  # (a bat: wings up through the wind-up, slammed down at the bite, clap in when hit)
		(wing[0] as MeshInstance3D).rotation.z += float(wing[2]) * (0.8 * raise - 1.1 * bite - 0.9 * hurt)
	if flaps(model) and not has_moves(model):
		model.rotation.x += 0.25 * raise - 0.45 * bite  # rears back, then dives nose-first
		var holder: Node3D = model.get_meta("forged_root")
		if not holder.has_meta("cm_z"):
			holder.set_meta("cm_z", holder.position.z)
		holder.position.z = float(holder.get_meta("cm_z")) + 0.08 * raise - 0.2 * bite
	if not has_moves(model):
		return
	var rise := smoothstep(0.0, 1.0, tell)
	var jaws: Array = model.get_meta("jaws", [])
	if jaws.is_empty() and not model.has_meta("jaws"):
		for mi: MeshInstance3D in (model.get_meta("forged_root") as Node3D).find_children("mandible*", "MeshInstance3D", true, false):
			jaws.append([mi, mi.rotation, signf(mi.position.x)])
		model.set_meta("jaws", jaws)
	var spider := jaws.is_empty()
	for j in jaws:  # open wide through the wind-up, snap shut past closed at the blow, flare when hurt
		(j[0] as MeshInstance3D).rotation = j[1] + Vector3(0, float(j[2]) * (0.65 * rise - 0.18 * bite + 0.45 * hurt), 0)
	for leg in model.get_meta("legs"):
		var mi: MeshInstance3D = leg[0]
		var n := String(mi.name)
		var idx := int(n.right(1)) if n.right(1).is_valid_int() else 0
		var side: float = leg[3] if leg.size() > 3 else signf(mi.position.x)
		var lift := 0.0  # + raises the leg (the walk's own lift direction)
		var reach := 0.0  # + swings it forward
		if spider and idx <= 1:
			# front two pairs: raised high and spread forward, then stabbed down in front of it
			var k := 1.0 if idx == 0 else 0.7
			lift = (1.1 * rise - 0.25 * bite) * k
			reach = (0.5 * rise + 0.35 * bite) * k
		elif idx == 0:
			reach = 0.35 * rise + 0.2 * bite  # beetle: front legs braced forward
			lift = -0.1 * rise
		else:
			lift = -0.15 * rise  # the back legs crouch, ready to push
		lift += 0.55 * hurt  # every leg kicks out when hit
		mi.rotation += Vector3(-reach, 0, side * lift)
	# body: a spider rears up (nose high), a beetle dips its head; both jab forward at the blow
	model.rotation.x += (0.38 * rise - 0.3 * bite) if spider else (-0.14 * rise + 0.06 * bite)
	var body: Node3D = model.get_meta("forged_root")
	if not body.has_meta("cm_z"):
		body.set_meta("cm_z", body.position.z)
	# (the holder's -Z is the monster's front: it draws back through the wind-up, then jabs forward)
	body.position.z = float(body.get_meta("cm_z")) + 0.06 * rise - 0.14 * bite
