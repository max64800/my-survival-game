extends TestCase
## F417 (Dec 3): the "13 FPS" was the graphics card running out of its own memory. The 3D models' pictures (12,000+
## .jpg files baked out of every model) were kept uncompressed on the card: the game used 6 GB of the 8 GB card (5.3 GB
## of it pictures), so with Chrome or Zoom open the card overflowed and every frame took 70-100 ms. They now use the
## card's own compression (about 4x smaller). New models bring new pictures in uncompressed: this check catches them.
## These pictures are not in git (Godot pulls them out of each model on every computer): project.godot's
## [importer_defaults] makes new ones compressed; pictures pulled out before that (e.g. on the Mac) stay uncompressed.
## Fix: `python3 tools/perf/compress_textures.py`, then `godot --headless --path . --import`.

const ROOTS := ["res://assets/models", "res://assets/characters", "res://assets/textures"]


func _jpg_imports(dir: String, out: PackedStringArray) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".jpg.import"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_jpg_imports(dir.path_join(d), out)


func test_model_pictures_use_card_compression() -> void:
	var files := PackedStringArray()
	for r in ROOTS:
		_jpg_imports(r, files)
	check(files.size() > 1000, "found the model pictures (%d)" % files.size())
	var bad := PackedStringArray()
	for f in files:
		var cfg := ConfigFile.new()
		cfg.load(f)
		if int(cfg.get_value("params", "compress/mode", 0)) != 2 or not bool(cfg.get_value("params", "mipmaps/generate", false)):
			bad.append(f.get_file())
	check(bad.is_empty(), "%d model pictures are uncompressed on the graphics card (run tools/perf/compress_textures.py): %s" % [
		bad.size(), ", ".join(bad.slice(0, 5))])
