"""Run python tools/beetle_viewer/prepare.py PATH_TO_NEW_DIRECTORY.
In that folder run godot --headless --import, then godot to inspect, or
godot --headless --export-release Windows C:/path/to/RockBeetle.exe.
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
    prefix = "rock_beetle_" + skin
    copy("assets/models/ember/" + prefix + "_body.res")
    scene = "assets/models/creatures/" + prefix + ".glb"
    copy(scene)
    settings = copy(scene + ".import")
    settings.write_text(settings.read_text().replace(
        "gltf/embedded_image_handling=1", "gltf/embedded_image_handling=3"))
for texture in ("greystone_dark", "greystone_b", "bark_tree_moss"):
    copy("assets/textures/kit/" + texture + ".png")
for piece in ("shell", "maw"):
    for suffix in (".gd", ".gdshader"):
        copy("src/art/beetle_" + piece + suffix)
copy("src/combat/beetle_motion.gd")
copy("src/art/brood.gd")
