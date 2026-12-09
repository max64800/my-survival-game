# F1305: one Forge Golem part sheet -> 3D part. Crops one view of a 3-view ChatGPT sheet, cuts the background (rembg isnet),
# sends it to TRELLIS running on our own PC (free Windows build trellis-stable-projectorz: run-fp16.bat, port 7960).
# usage: make_part.py sheet.png name view(0|1|2) seed
import sys, requests
from pathlib import Path
import numpy as np
from PIL import Image
work = Path.home() / "ai3d" / "work" / "golem_parts"; work.mkdir(parents=True, exist_ok=True)
name, view, seed = sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
cut = work / f"cut_{name}.png"
if not cut.exists():
    from rembg import new_session, remove
    sheet = Image.open(sys.argv[1]).convert("RGB")
    w = sheet.width // 3
    im = sheet.crop((w * view, 0, w * (view + 1), sheet.height))
    a = np.asarray(im).astype(int); bg = a[5, 5]
    ys, xs = np.nonzero(np.abs(a - bg).sum(2) > 30)
    im = im.crop((max(0, xs.min() - 20), max(0, ys.min() - 20), min(im.width, xs.max() + 20), min(im.height, ys.max() + 20)))
    side = max(im.size) + 160
    pad = Image.new("RGB", (side, side), tuple(bg)); pad.paste(im, ((side - im.width) // 2, (side - im.height) // 2))
    remove(pad, session=new_session("isnet-general-use")).save(cut)  # never rembg's BRIA default
U = "http://127.0.0.1:7960"
import base64  # (the server's file-upload path is broken: send the picture as base64 text)
r = requests.post(U + "/generate_no_preview", data={"image_base64": base64.b64encode(cut.read_bytes()).decode(),
                  "seed": seed, "mesh_simplify_ratio": 0.95, "texture_size": 2048}, timeout=3600)
if not r.ok: print(r.text)
r.raise_for_status()
dst = work / f"{name}_v{view}_s{seed}.glb"
dst.write_bytes(requests.get(U + "/download/model", timeout=600).content)
print("DONE", dst, dst.stat().st_size)
