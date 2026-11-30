"""Turn the Iron King's recorded moves into the 3D moves page's files (see README.md).

python prep_page.py <recorded folder> <web folder>
Writes king.json (the 3D file without its binary), king_0..3.txt (the binary as text, in 4 pieces: the page host
only serves text and pictures, max 16 MB a file), moves.json and tex/*.jpg (1024 px at most).
"""
import base64, json, os, shutil, sys
from urllib.parse import unquote
from PIL import Image

src, web = sys.argv[1], sys.argv[2]
os.makedirs(web + "/tex", exist_ok=True)
j = json.load(open(f"{src}/iron_king_moves.gltf"))
binary = open(f"{src}/" + j["buffers"][0]["uri"], "rb").read()

# the page never uses tangents: drop them, then keep only the binary pieces something still reads
for m in j["meshes"]:
    for p in m["primitives"]:
        p["attributes"].pop("TANGENT", None)
used = set()
def mark(a):
    if a is not None:
        used.add(a)
for m in j["meshes"]:
    for p in m["primitives"]:
        for a in p["attributes"].values():
            mark(a)
        mark(p.get("indices"))
        for t in p.get("targets", []):
            for a in t.values():
                mark(a)
for s in j.get("skins", []):
    mark(s.get("inverseBindMatrices"))
for an in j.get("animations", []):
    for sm in an["samplers"]:
        mark(sm["input"]); mark(sm["output"])
views = {j["accessors"][a]["bufferView"] for a in used if "bufferView" in j["accessors"][a]}
out = bytearray()
remap = {}
new_views = []
for i, v in enumerate(j["bufferViews"]):
    if i not in views:
        continue
    while len(out) % 4:
        out.append(0)
    start = v.get("byteOffset", 0)
    nv = dict(v, byteOffset=len(out))
    out += binary[start:start + v["byteLength"]]
    remap[i] = len(new_views)
    new_views.append(nv)
acc_map = {}
new_acc = []
for i, a in enumerate(j["accessors"]):
    if i in used:
        acc_map[i] = len(new_acc)
        new_acc.append(dict(a, bufferView=remap[a["bufferView"]]) if "bufferView" in a else a)
def re(a):
    return acc_map[a]
for m in j["meshes"]:
    for p in m["primitives"]:
        p["attributes"] = {k: re(a) for k, a in p["attributes"].items()}
        if "indices" in p:
            p["indices"] = re(p["indices"])
        if "targets" in p:
            p["targets"] = [{k: re(a) for k, a in t.items()} for t in p["targets"]]
for s in j.get("skins", []):
    if "inverseBindMatrices" in s:
        s["inverseBindMatrices"] = re(s["inverseBindMatrices"])
for an in j.get("animations", []):
    for sm in an["samplers"]:
        sm["input"] = re(sm["input"]); sm["output"] = re(sm["output"])
j["accessors"], j["bufferViews"] = new_acc, new_views
j["buffers"] = [{"byteLength": len(out)}]

for im in j.get("images", []):
    u = unquote(im["uri"])
    name = "tex/" + os.path.splitext(os.path.basename(u))[0] + ".jpg"
    i = Image.open(f"{src}/{u}").convert("RGB")
    i.thumbnail((1024, 1024))
    i.save(f"{web}/{name}", quality=85)
    im["uri"] = name
    im.pop("mimeType", None)
json.dump(j, open(f"{web}/king.json", "w"), separators=(",", ":"))
text = base64.b64encode(bytes(out))
n = (len(text) + 3) // 4
n += (4 - n % 4) % 4  # (each piece a whole number of base64 blocks, so each decodes alone)
for k in range(4):
    open(f"{web}/king_{k}.txt", "wb").write(text[k * n:(k + 1) * n])
shutil.copy(f"{src}/iron_king_moves.json", f"{web}/moves.json")
print("binary %.1f MB -> %.1f MB, pieces of %.1f MB" % (len(binary) / 1e6, len(out) / 1e6, n / 1e6))
