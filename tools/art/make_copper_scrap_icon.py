"""(OLD, replaced Dec 2 by cut_copper_scrap_icon.py: F1063) Copper Scrap's item icon (F985, Nov 30): the item's own 3D model (night_materials.py copper_scrap) rendered from
above at a slant on a clear background, then given the painted icons' dark outline and soft shadow.
   blender --background --factory-startup --python tools/art/make_copper_scrap_icon.py   (run from the game folder)"""
import math
import subprocess
import sys
from pathlib import Path

GAME = Path(__file__).resolve().parents[2]
OUT = GAME / "assets" / "icons" / "copper_scrap.png"

try:
	import bpy
except ImportError:
	bpy = None

if bpy:
	bpy.ops.wm.read_factory_settings(use_empty=True)
	bpy.ops.import_scene.gltf(filepath=str(GAME / "assets" / "models" / "items" / "copper_scrap.glb"))
	sc = bpy.context.scene
	sc.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE_NEXT"
	sc.render.film_transparent = True
	sc.render.resolution_x = sc.render.resolution_y = 384
	sc.view_settings.view_transform = "Standard"
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
	cam.data.type = "ORTHO"
	cam.data.ortho_scale = 0.27
	sc.collection.objects.link(cam)
	sc.camera = cam
	cam.location = (0.0, -0.32, 0.36)
	cam.rotation_euler = (math.radians(42), 0, 0)
	cam.location = (0.0, -0.32 * 0.95 + 0.0, 0.33)
	for rot, energy in (((math.radians(40), 0, math.radians(-30)), 4.0), ((math.radians(70), 0, math.radians(150)), 1.2)):
		sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
		sun.data.energy = energy
		sun.rotation_euler = rot
		sc.collection.objects.link(sun)
	sc.world = bpy.data.worlds.new("w")
	sc.world.color = (0.35, 0.33, 0.3)
	tmp = GAME / "journey" / "3d" / "v2_hand_built" / "items" / "copper_scrap_icon_raw.png"
	sc.render.filepath = str(tmp)
	bpy.ops.render.render(write_still=True)
	print("ICON_RAW", tmp)
	sys.exit(0)

# (plain Python: the outline + shadow, like the painted icons)
from PIL import Image, ImageEnhance, ImageFilter  # noqa: E402

raw = Image.open(GAME / "journey" / "3d" / "v2_hand_built" / "items" / "copper_scrap_icon_raw.png").convert("RGBA")
box = raw.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
raw = raw.crop(box)
alpha = raw.getchannel("A")
raw = ImageEnhance.Color(ImageEnhance.Contrast(ImageEnhance.Brightness(raw.convert("RGB")).enhance(1.5)).enhance(1.15)).enhance(1.3).convert("RGBA")
raw.putalpha(alpha)
side = max(raw.size) + 40
sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
sq.paste(raw, ((side - raw.width) // 2, (side - raw.height) // 2), raw)
a = sq.getchannel("A")
line = a.filter(ImageFilter.MaxFilter(7))
out = Image.new("RGBA", sq.size, (0, 0, 0, 0))
shadow = Image.new("RGBA", sq.size, (20, 12, 8, 0))
shadow.putalpha(line.filter(ImageFilter.GaussianBlur(6)).point(lambda v: v * 0.45))
out.alpha_composite(shadow, (4, 6))
edge = Image.new("RGBA", sq.size, (38, 22, 14, 255))
edge.putalpha(line)
out.alpha_composite(edge)
out.alpha_composite(sq)
out.resize((128, 128), Image.LANCZOS).save(OUT)
print("ICON_OK", OUT)
