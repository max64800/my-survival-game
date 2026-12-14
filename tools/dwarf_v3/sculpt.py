"""Blender 5.3. Add a reversible sculpt to each game export without rebinding its skin."""
import json
import mmap
import struct
from pathlib import Path

import bpy
import numpy as np

FOLDER = Path(__file__).parent / "build"
# Shoulder breadth, waist, beard length, spread, stance width, height.
SHAPES = {
    "happy": (.96, 1.10, .059, .048, .925, 1.015),
    "topknot": (1.024, 1.035, .045, .088, .976, 1.04),
    "oldsly": (.925, .985, .079, .06, .865, 1.012),
    "blond": (.948, .963, .054, .088, .89, 1.075),
}


def ramp(values, start, end):
    t = np.clip((values - start) / (end - start), 0, 1)
    return t*t*(3-2*t)


def sculpt(face, part, positions, triangles):
    shoulders, waist, length, spread, _, _ = SHAPES[face]
    x, y, z = positions.T
    result = positions.copy()
    if part in ("body_head", "body_rings", "body_eyes"):
        # Preserve facial proportions when narrowing the frame.
        result[:, 0] /= SHAPES[face][4]
        # Feather from cheek to jaw. Move the copper with its braid.
        front = ramp(z, .04, .17)
        jaw = ramp(y, 1.049, .887) * front
        tip = ramp(y, .986, .64) * front
        result[:, 0] += x*spread*jaw + .005*tip*np.sin(23*y + 8*x)
        fullness = ramp(y, 1.01, .89) * ramp(y, .64, .88) * front
        result[:, 1] -= length*tip*(1 + .085*np.sin(28*x)) + .037*fullness
        result[:, 2] += .022*jaw + .012*tip
        if part == "body_head":
            # Widen the mantle of hair behind the ears without touching the face.
            mane = ramp(z, -.085, -.21) * ramp(y, 1.16, .98)
            result[:, 0] += .078*x*mane
            result[:, 1] -= .026*mane*ramp(y, .99, .72)
            result[:, 2] -= .012*mane
    elif part.startswith("body_foot"):
        result[:, 0] += .19*(x - np.sign(x)*.146)
        result[:, 2] += .065*(z - .018)
    elif part in ("body_torso", "body_shirt", "body_shorts", "body_pants"):
        chest = ramp(y, .51, .80) * ramp(y, .98, .84)
        middle = ramp(y, .28, .44) * ramp(y, .74, .52)
        trunk = ramp(abs(x), .53, .32)
        scale = ((shoulders-1)*chest + (waist-1)*middle)*trunk
        result[:, 0] += x*scale
        result[:, 2] += z*scale*.58
        if part == "body_torso":
            calf = ramp(y, .36, .22)
            result[:, 0] += .19*(x - np.sign(x)*.146)*calf
            result[:, 2] += .065*(z - .018)*calf
        if part == "body_shirt":
            # Small diagonal tension folds near the hem, pulled up over the left hip.
            hem = ramp(y, .64, .435)
            fold = .008*(hem+.25)*np.sin(99*y + 12*x + 1.6*np.sin(15*x))
            result[:, 2] += (fold+.022*hem)*ramp(abs(z), .065, .18)*np.sign(z)
            result[:, 0] += x*.04*hem
            result[:, 1] += .013*hem*ramp(x, -.12, .22)
    else:
        return None
    mesh = bpy.data.meshes.new(part)
    mesh.from_pydata(result.tolist(), [], triangles.tolist())
    mesh.update()
    if mesh.validate():
        raise ValueError(f"Invalid sculpt on {part}")
    final = np.empty_like(result)
    mesh.vertices.foreach_get("co", final.ravel())
    bpy.data.meshes.remove(mesh)
    return final - positions


def make(face):
    with (FOLDER / (face + ".glb")).open("rb") as source:
        raw = mmap.mmap(source.fileno(), 0, access=mmap.ACCESS_READ)
    start = 20 + struct.unpack_from("<I", raw, 12)[0]
    doc = json.loads(raw[20:start])
    binary = memoryview(raw)[start+8:]
    accessors, views = doc["accessors"], doc["bufferViews"]
    blocks = [binary[v.get("byteOffset", 0):v.get("byteOffset", 0)+v["byteLength"]] for v in views]

    def read(index):
        a = accessors[index]
        width = {"VEC3": 3, "VEC4": 4, "SCALAR": 1}[a["type"]]
        dtype = {5126: "<f4", 5123: "<u2", 5125: "<u4"}[a["componentType"]]
        unit = np.dtype(dtype).itemsize
        stride = views[a["bufferView"]].get("byteStride", unit*width)
        return np.ndarray((a["count"], width), dtype, blocks[a["bufferView"]],
                          a.get("byteOffset", 0), strides=(stride, unit))

    # The headless exporter advances exactly one 30 Hz simulation step per key.
    # Its wall-clock timestamps can be arbitrarily close together. Use the game
    # cycle lengths (source frames divided by DwarfRig.GRIP_RATES) instead.
    period = {"Standing": 75/.7, "Walk": 40/1.2, "Run": 28/1.3, "Sprint": 20/1.65}
    replaced = set()
    for anim in doc["animations"]:
        cycle = period[anim["name"]]
        stamps = np.arange(0, cycle - .45)
        for sampler in anim["samplers"]:
            for key in ("input", "output"):
                index = sampler[key]
                if index in replaced:
                    continue
                a = accessors[index]
                if key == "input":
                    values = (np.append(stamps, cycle) / 30).astype("<f4")[:, None]
                else:
                    # Skip the initial settle and close the loop on exactly the first pose.
                    track = read(index)
                    start_frame = 60 if len(track) > 61 + cycle else 0
                    indices = start_frame + stamps.astype(int)
                    values = track[np.append(indices, start_frame)]
                blocks[a["bufferView"]] = values.tobytes()
                a.update(count=len(values), byteOffset=0, min=values.min(0).tolist(), max=values.max(0).tolist())
                replaced.add(index)

    for node in doc["nodes"]:
        if "mesh" not in node:
            continue
        mesh = doc["meshes"][node["mesh"]]
        for prim in mesh["primitives"]:
            offsets = sculpt(face, node["name"], read(prim["attributes"]["POSITION"]),
                             read(prim["indices"]).reshape(-1, 3))
            if offsets is None:
                continue
            prim["targets"] = [{"POSITION": len(accessors)}]
            mesh["weights"] = [0]
            accessors.append(dict(componentType=5126, type="VEC3", count=len(offsets), bufferView=len(views),
                                  min=offsets.min(0).tolist(), max=offsets.max(0).tolist()))
            views.append(dict(buffer=0, target=34962))
            blocks.append(offsets.tobytes())
    doc["scenes"][0]["extras"] = {"buildScale": list(SHAPES[face][-2:])}
    out = bytearray()
    for view, block in zip(views, blocks):
        view.update(byteOffset=len(out), byteLength=len(block))
        out.extend(block)
        out.extend(bytes(-len(out) % 4))
    doc["buffers"][0]["byteLength"] = len(out)
    header = json.dumps(doc, separators=(",", ":")).encode()
    header += b" " * (-len(header) % 4)
    with (FOLDER / (face + ".review.glb")).open("wb") as f:
        f.write(struct.pack("<4sIII4s", b"glTF", 2, 28+len(header)+len(out), len(header), b"JSON"))
        f.write(header)
        f.write(struct.pack("<I4s", len(out), b"BIN\x00"))
        f.write(out)
    print(face, len(out))


for variant in SHAPES:
    make(variant)


