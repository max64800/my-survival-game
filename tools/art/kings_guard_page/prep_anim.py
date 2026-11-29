import json, sys, os
from urllib.parse import unquote
from PIL import Image
d = sys.argv[1]
os.makedirs(d + "/small", exist_ok=True)
for g in range(1, 5):
    j = json.load(open(f"{d}/guard{g}.gltf"))
    for m in j["meshes"]:
        for p in m["primitives"]:
            p["attributes"].pop("TANGENT", None)
    for im in j.get("images", []):
        u = unquote(im["uri"])
        out = "small/" + os.path.splitext(os.path.basename(u))[0] + ".jpg"
        if not os.path.exists(f"{d}/{out}"):
            i = Image.open(f"{d}/{u}").convert("RGB")
            i.thumbnail((1024, 1024))
            i.save(f"{d}/{out}", quality=85)
        im["uri"] = out
        im.pop("mimeType", None)
    json.dump(j, open(f"{d}/kg{g}.gltf", "w"))
print("ok")
