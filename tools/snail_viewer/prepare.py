"""Run python tools/snail_viewer/prepare.py PATH_TO_NEW_DIRECTORY.
In that folder run godot --headless --import, then godot to inspect, or
godot --headless --export-release Windows C:/path/to/RockSnail.exe.
Use Godot 4.7.2 with matching release templates.
"""
import shutil
import sys
from pathlib import Path

source = Path(__file__).resolve().parent
repo = source.parents[1]
dest = Path(sys.argv[1]).resolve()
if repo == dest or repo in dest.parents:
    raise SystemExit("Choose an empty location outside the game.")
dest.mkdir(parents=True, exist_ok=False)
for filename in ("viewer.gd", "viewer.tscn", "project.godot", "export_presets.cfg"):
    shutil.copyfile(source / filename, dest / filename)


def copy(filename):
    target = dest / filename
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(repo / filename, target)
    return target

copy("src/art/hand_wear.gdshaderinc")


for skin in ("mossy", "ember", "frost", "spore"):
    prefix = "rock_snail_" + skin
    copy("assets/models/ember/" + prefix + "_body.res")
    scene = "assets/models/creatures/" + prefix + ".glb"
    copy(scene)
    settings = copy(scene + ".import")
    settings.write_text(settings.read_text().replace(
        "gltf/embedded_image_handling=1", "gltf/embedded_image_handling=3"))
for texture in ("greystone_dark", "greystone_b", "bark_tree_moss", "greystone_a", "brownrock_b"):
    copy("assets/textures/kit/" + texture + ".png")
for path in (repo / "assets/models/ember").glob("rock_snail*.res"):
    if not path.name.endswith("_body.res"):
        copy(path.relative_to(repo))
for name in ("ember_detail.gd", "ember_relief.gdshader", "ember_stone.gdshaderinc"):
    copy("src/art/" + name)
detail = dest / "src/art/ember_detail.gd"
detail.write_text(detail.read_text().replace("MonsterModel.LOOKS", '["mossy","ember","spore","frost"]').replace('GraphicsSettings.preset', '"high"'))
# Share the actual game hop and blink functions without importing the game autoloads.
source_text = (repo / "src/combat/monster_model.gd").read_text(encoding="utf8")
constants = [line for line in source_text.splitlines() if line.startswith(("const HOP_", "const FOOT_TALL ", "const BLINK_"))]
motion = source_text[source_text.index("static func _snail("):source_text.index("## Dazed (stunned)")]
(dest / "motion.gd").write_text("\n".join(["extends RefCounted", *constants, motion]), encoding="utf8")
copy("src/art/snail.gd")
copy("src/art/snail.gdshader")
copy("src/art/snail_spit.gd")
copy("src/art/brood.gd")
