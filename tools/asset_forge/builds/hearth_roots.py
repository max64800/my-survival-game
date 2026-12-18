"""Blender --background --factory-startup --python hearth_roots.py -- <output directory>
Raised bark and buttress roots fitted to the three Ancient Trunks in cave_rootpillar.py.
In Blender Z runs from the crown (0) to the foot (1), inverted on placement.
"""
from math import sin, cos, pi
from pathlib import Path
from random import Random
import sys
import bpy
from mathutils import Vector


def build(index, seed, count, twist):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    rng = Random(seed)
    lean = rng.uniform(.02, .05)
    radius = rng.uniform(.15, .18)
    verts, faces, uvs, colors = [], [], [], []
    sides = 10

    def ridge(k, start, end, thickness, phase, fork):
        steps = 36 if not fork else 17
        base = len(verts)
        for j in range(steps + 1):
            v = j / steps
            z = start + (end - start) * v
            u = (z + .05) / 1.1
            # Follow the same centre and swelling as the existing trunk.
            heart = Vector((lean*sin(u*5+seed), lean*cos(u*4+seed), z))
            core = radius*(1+.5*(2*u-1)**4)*(1+.06*sin(u*11+seed))
            swell = max(0, (z-.74)*4)
            wind = phase + twist*sin(4*u+k*.57) + .13*sin(11*u+k)
            if fork:
                wind += .45*sin(pi*v)
            radial = Vector((cos(wind), sin(wind), 0))
            tangent = Vector((-sin(wind), cos(wind), 0))
            taper = min(1, v*5, (1-v)*5)
            size = thickness*(.13+.87*taper)*(1+.16*sin(14*z+k)+.6*swell)
            offset = core - .014 + .033*swell - (1-taper)*.048
            for i in range(sides):
                angle = 2*pi*i/sides
                flute = 1+.14*cos(3*angle+z*6)+rng.uniform(-.065,.065)
                pt = heart+radial*(offset+size*flute*cos(angle))+tangent*(size*1.4*sin(angle))
                verts.append(tuple(pt))
                # Bake the dark cleft, lighter spine and green damp tips into vertex colours.
                edge = max(0, cos(angle))
                moss = max(0, sin(z*20+phase*5)*.6+.5*edge-.24)*taper
                shade = (.27+.73*edge)*rng.uniform(.82,1)
                colors.append((shade, shade*(.69+.3*moss), shade*.45, moss))
                if j:
                    a = base+(j-1)*sides+i
                    b = base+(j-1)*sides+(i+1)%sides
                    faces.append((a,b,b+sides,a+sides))
                    y = (z-start)*15
                    prev = y-(end-start)*15/steps
                    uvs.extend([(i/sides,prev),((i+1)/sides,prev),((i+1)/sides,y),(i/sides,y)])
    for k in range(count):
        phase = 2*pi*k/count+rng.uniform(-.17,.17)
        strength = rng.uniform(.027,.049)
        ridge(k,-.04,1.05,strength,phase,False)
        ridge(k,.23+.12*sin(k),.87+.08*cos(k),strength*.51,phase,True)
    mesh = bpy.data.meshes.new("Carved bark")
    mesh.from_pydata(verts, [], faces)
    uv = mesh.uv_layers.new(name="Grain")
    for i, p in enumerate(uvs):
        uv.data[i].uv = p
    tint = mesh.color_attributes.new(name="Lichen", type='FLOAT_COLOR', domain='POINT')
    for i, color in enumerate(colors):
        tint.data[i].color = color
    obj = bpy.data.objects.new("Buttress", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.ops.export_scene.gltf(filepath=str(out / f"hearth_root_{index}.glb"), export_format="GLB",
                              export_vertex_color="ACTIVE", export_active_vertex_color_when_no_material=True)


out = Path(sys.argv[-1])
out.mkdir(exist_ok=True, parents=True)
for idx, params in enumerate([(311, 6, .64), (337, 8, .29), (359, 5, .93)]):
    build(idx, *params)
