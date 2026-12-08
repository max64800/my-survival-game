class_name SaveGame
## Saving and loading a world (spec 5.11: autosave every 5 minutes and when you quit,
## plus a few backups in case one breaks).
##
## A save = the cave's seed (so the cave can be re-made exactly) + everything that changed
## since (the same "catch-up" package co-op friends get when they join) + each player's dwarf.
## Files live in user://saves/. Writing goes to a temp file first, then replaces the old save,
## and the previous saves are kept as .1 .2 .3 backups.
##
## Loading only reads plain data (store_var without objects), so a tampered save can't run code.

const FOLDER := "user://saves"
const ROBOT_FOLDER := "user://robot_saves"  ## test robots save here, so they never touch a real save


static func folder() -> String:
	if Controls.robot:
		return ROBOT_FOLDER
	if ClaudeTest.active():
		return ClaudeTest.SAVE_FOLDER  # Claude's test worlds stay out of the owner's list
	return Demo.SAVE_FOLDER if Demo.on() else FOLDER  # (F311: demo worlds never mix with the full game's)
const VERSION := 1
const BACKUPS := 3


static func path_for(seed: int) -> String:
	return folder().path_join("world_%d.save" % seed)


## A file for a brand-new world. Two worlds may share a cave seed, so the time is part of the name.
static func new_path(seed: int) -> String:
	return folder().path_join("world_%d_%d.save" % [seed, int(Time.get_unix_time_from_system())])


## Every saved world, newest first: [{path, name, seed, saved_at}]. Broken files show their backup.
static func list_worlds() -> Array:
	var out := []
	if not DirAccess.dir_exists_absolute(folder()):
		return out
	for f in DirAccess.get_files_at(folder()):
		if not f.ends_with(".save"):
			continue
		var p := folder().path_join(f)
		for candidate in [p, p + ".1", p + ".2", p + ".3"]:
			var d := read(candidate)
			if not d.is_empty():
				out.append({path = p, name = world_name(d), seed = d.seed, saved_at = str(d.saved_at),
					time = FileAccess.get_modified_time(p), newer = d.get("newer", false)})
				break
	out.sort_custom(func(a, b): return a.time > b.time)
	return out


## One world's save (or its newest good backup), with `path` set so playing saves back to it.
static func load_world(path: String) -> Dictionary:
	for candidate in [path, path + ".1", path + ".2", path + ".3"]:
		var d := read(candidate)
		if not d.is_empty():
			d.path = path
			return d
	return {}


## Deletes a world and its backups. Only files inside the saves folder.
static func delete_world(path: String) -> void:
	if not path.begins_with(folder()) or not path.ends_with(".save"):
		return
	for p in [path, path + ".1", path + ".2", path + ".3", path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


const NAME_MAX := 40  ## longest world name (fits the menu card)


## F1188 (owner, Dec 8: "we need to rename the worlds"): gives a saved world a new name. Only the name changes;
## the world file and its backups are rewritten through a temp file. Returns "" or what went wrong.
static func rename_world(path: String, new_name: String) -> String:
	var n := new_name.strip_edges().left(NAME_MAX)
	if n == "":
		return "A world needs a name."
	if not path.begins_with(folder()) or not path.ends_with(".save"):
		return "That world isn't in the saves folder."
	var done := 0
	for p in [path, path + ".1", path + ".2", path + ".3"]:
		if not FileAccess.file_exists(p):
			continue
		var f := FileAccess.open_compressed(p, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
		if f == null:
			continue
		var data = f.get_var(false)
		f.close()
		if not data is Dictionary or not data.has("seed"):
			continue  # (a broken backup stays as it is)
		if int(data.get("version", 0)) > VERSION:
			return "That world was saved by a newer version of the game."
		data.name = n
		var tmp: String = p + ".tmp"
		var w := FileAccess.open_compressed(tmp, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
		if w == null:
			return "Couldn't write the save (%s)." % error_string(FileAccess.get_open_error())
		w.store_var(data, false)
		w.close()
		DirAccess.remove_absolute(p)
		DirAccess.rename_absolute(tmp, p)
		done += 1
	return "" if done > 0 else "That world's save is broken."


## The world's name (older saves had none: "Cave 1234").
static func world_name(data: Dictionary) -> String:
	var n: String = str(data.get("name", ""))
	return n if n != "" else "Cave %d" % int(data.get("seed", 0))


## Writes the save. Returns "" or an error message.
static func save(main: Node) -> String:
	var auth: GameAuthority = main.authority
	if auth == null or not auth.is_host():
		return "Only the host saves the world."
	DirAccess.make_dir_recursive_absolute(folder())
	var snap := auth.snapshot()
	snap.erase("monsters")  # monsters come back on their own
	var players := {}
	for pid in auth.players:
		var ps: GameAuthority.PlayerState = auth.players[pid]
		var slot: int = main.player_slots.get(pid, 0)
		players[slot] = player_data(ps)
		var keys = main.get("player_keys")  # F348: whose dwarf it is (their Steam ID), so they get it back
		if keys is Dictionary and keys.has(pid):
			players[slot].key = keys[pid]
	# Friends who are offline right now keep the dwarf they had when they left.
	var offline = main.get("_loaded")
	if offline is Dictionary:
		for slot in offline.get("players", {}):
			if not players.has(slot):
				players[slot] = offline.players[slot]
	var map: MapData = main.hud.map_data if main.hud else null
	var wname := str(main.get("world_name") if main.get("world_name") != null else "")
	if ClaudeTest.active():
		wname = ClaudeTest.world_name(wname)  # "🤖 TEST – waterfalls – safe to delete"
	var data := {
		version = VERSION, seed = main.seed, layout = CaveMaker.layout, name = wname, saved_at = Time.get_datetime_string_from_system(),
		snap = snap, players = players,
		map = map.to_data() if map else {},
	}
	var file = main.get("world_file")
	var path: String = file if file is String and file != "" else path_for(main.seed)
	var tmp := path + ".tmp"
	var f := FileAccess.open_compressed(tmp, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return "Couldn't write the save (%s)." % error_string(FileAccess.get_open_error())
	f.store_var(data, false)
	f.close()
	# Keep backups: .2 → .3, .1 → .2, current → .1, then the new one becomes current.
	for i in range(BACKUPS - 1, 0, -1):
		if FileAccess.file_exists("%s.%d" % [path, i]):
			DirAccess.rename_absolute("%s.%d" % [path, i], "%s.%d" % [path, i + 1])
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, path + ".1")
	DirAccess.rename_absolute(tmp, path)
	return ""


## Reads a save. Returns the data, or {} if it's missing or broken.
static func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return {}
	var data = f.get_var(false)  # false = never create objects from the file
	f.close()
	if not data is Dictionary or not data.has("seed") or not data.has("snap"):
		return {}
	if int(data.get("version", 0)) > VERSION:  # F346: made by a newer game: never load it (nor an older backup over it)
		return {newer = true, seed = data.seed, name = str(data.get("name", "")), saved_at = str(data.get("saved_at", ""))}
	return upgrade(data)


## F346: lifts an older save up to VERSION one step at a time, so an update never hides a world.
## When the save format changes: VERSION += 1 and add a step below that turns the old version into the new one.
static func upgrade(data: Dictionary) -> Dictionary:
	while int(data.get("version", 0)) < VERSION:
		match int(data.get("version", 0)):
			0:  # (a save from before the version number: nothing else differs)
				pass
		data.version = int(data.get("version", 0)) + 1
	return data


## The newest save (for "Continue"), trying backups if the newest is broken.
static func newest() -> Dictionary:
	if not DirAccess.dir_exists_absolute(folder()):
		return {}
	var best := ""
	var best_time := 0
	for f in DirAccess.get_files_at(folder()):
		if f.ends_with(".save"):
			var p := folder().path_join(f)
			var t := FileAccess.get_modified_time(p)
			if t > best_time:
				best_time = t
				best = p
	if best == "":
		return {}
	for candidate in [best, best + ".1", best + ".2", best + ".3"]:
		var d := read(candidate)
		if d.get("newer", false):
			return {}
		if not d.is_empty():
			d.path = best
			return d
	return {}


static func player_data(ps: GameAuthority.PlayerState) -> Dictionary:
	return {inv = ps.inventory.to_data(), vitals = ps.vitals.to_data(), progress = ps.progress.to_data(),
		fuel = ps.fuel, pos = ps.node.global_position, bed = ps.bed_pos, slot = ps.selected_slot, seen = ps.seen.keys()}


static func apply_player(ps: GameAuthority.PlayerState, d: Dictionary) -> void:
	ps.inventory.load_data(d.inv)
	ps.vitals.load_data(d.vitals)
	ps.progress.load_data(d.progress)
	ps.fuel = d.fuel
	ps.bed_pos = d.bed
	ps.selected_slot = d.slot
	for id in d.seen:
		ps.seen[id] = true
	ps.node.global_position = d.pos
