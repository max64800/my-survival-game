"""Make the portable inspection project in a new directory. Pass output, comparison folder."""
import shutil
import sys
from pathlib import Path

here=Path(__file__).resolve().parent
repo=here.parents[1]
dest=Path(sys.argv[1]).resolve()
album=Path(sys.argv[2])
dest.mkdir(exist_ok=False,parents=True)

def copy(path):
    target=dest/path
    target.parent.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(repo/path,target)
    return target

for f in ("viewer.tscn","export_presets.cfg"):
    shutil.copyfile(here.parent/"bat_viewer"/f,dest/f)
settings=(here.parent/"bat_viewer/project.godot").read_text().replace("Cave Bat","Workshop")
globals_text=(repo/"project.godot").read_text().split("[shader_globals]")[1].split("[importer_defaults]")[0]
(dest/"project.godot").write_text(settings+"\n[shader_globals]\n"+globals_text)
shutil.copyfile(here/"viewer.gd",dest/"viewer.gd")
for shot in album.glob("*.jpg"):
    copy("assets/models/workshop/"+shot.stem+".res")
    shutil.copyfile(shot,dest/shot.name)
for f in ("hand_wear.gdshaderinc","fire.gd","workshop_sculpt.gd","forged_goods.gdshader","pot_steam.gdshader","see_through.gdshaderinc"):
    copy("src/art/"+f)
for tex in ("shackplank_v3","sack_b","soil_a","greystone_b"):
    copy("assets/textures/kit/"+tex+".png")
