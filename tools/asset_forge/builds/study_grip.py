"""Blender -b -P study_grip.py -- OUTPUT_DIR. Hand coordinates in millimetres.
X points toward wrist, Y along grip toward head. Mirror Z for left.
Voxel union makes a continuous palm with two curled digits and opposing thumb.
"""
import bpy, sys, pathlib, math, struct
from mathutils import Vector
out=pathlib.Path(sys.argv[-1])
out.mkdir(exist_ok=True,parents=True)

def build(label,loose):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    verts,faces=[],[]
    def sweep(path):
        n=18
        start=len(verts)
        prev=None
        for i,(*xyz,r,w) in enumerate(path):
            pos=Vector(xyz)
            tangent=(Vector(path[min(len(path)-1,i+1)][:3])-Vector(path[max(i-1,0)][:3])).normalized()
            ref=prev if prev is not None else (Vector((0,1,0)) if abs(tangent.y)<.86 else Vector((1,0,0)))
            b=tangent.cross(ref).normalized()
            a=b.cross(tangent).normalized()
            prev=a
            for j in range(n):
                u=math.tau*j/n
                verts.append(pos+a*r*math.cos(u)+b*w*math.sin(u))
                if i:
                    k=start+(i-1)*n+j
                    l=start+(i-1)*n+(j+1)%n
                    faces.append((k,l,l+n,k+n))
        faces.extend([tuple(reversed(range(start,start+n))),tuple(range(len(verts)-n,len(verts)))])
    sweep([(16,-2,0,39,23),(23,-3,0,52,35),(38,-7,0,56,42),(55,-13,0,48,41),(70,-19,0,33,32),(80,-22,0,15,18)])
    for j,y in enumerate([19,-25]):
        d=13 if loose else 0
        sweep([(46,y-6,9,17,18),(33,y-2,28,23,25),(14,y,39,22,23),(-9,y,40,21,22),
               (-30,y,30+d*.35,21,21),(-40,y,12+d,20,19),(-39,y-2,-6+d*1.7,18,17),
               (-31,y-4,-21+d*2,15,15),(-24,y-4,-27+d*2,8,8),(-20,y-4,-29+d*2,2,2)])
    sweep([(46,0,-14,25,26),(36,18,-29,25,25),(20,35,-34,23,24),(0,43,-38,21,21),(-20,39,-39,19,20),(-36,30,-31,18,18),(-46,23,-21,14,15),(-50,20,-15,7,8),(-51,19,-12,2,3)])
    mesh=bpy.data.meshes.new(label)
    mesh.from_pydata(verts,[],faces)
    obj=bpy.data.objects.new(label,mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    mesh.remesh_voxel_size=2.15
    bpy.ops.object.voxel_remesh()
    for name,props in [('SMOOTH',dict(factor=.64,iterations=5)),('DECIMATE',dict(ratio=.14))]:
        mod=obj.modifiers.new(name,name)
        for k,v in props.items():setattr(mod,k,v)
        bpy.ops.object.modifier_apply(modifier=mod.name)
    mesh=obj.data
    mesh.calc_loop_triangles()
    with (out/(label+'.raw')).open('wb') as f:
        f.write(struct.pack('<II',len(mesh.vertices),len(mesh.loop_triangles)))
        for v in mesh.vertices:f.write(struct.pack('<6f',*(v.co*.001),*v.normal))
        for t in mesh.loop_triangles:f.write(struct.pack('<III',*reversed(t.vertices)))
    print(label,len(mesh.vertices))
for key in ['grasp','loose']:build(key,key=='loose')

# Longitudinal profile normalized to the final wrist span. The renderer
# scales only Y, keeping the two embedded ends at full diameter.
def wrist():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    profile=[(-.50,32),(-.44,43),(-.32,46),(-.21,45),(-.08,41),
             (.06,38),(.17,37),(.23,37.5),(.29,40),(.38,43),(.45,39),(.5,30)]
    n=32
    verts,faces=[],[]
    for i,(y,r) in enumerate(profile):
        for j in range(n):
            u=math.tau*j/n
            verts.append((r*math.sin(u),y*112,r*.94*math.cos(u)))
            if i:
                k=(i-1)*n+j
                l=(i-1)*n+(j+1)%n
                faces.append((k,l,l+n,k+n))
    faces.extend([tuple(reversed(range(n))),tuple(range(len(verts)-n,len(verts)))])
    mesh=bpy.data.meshes.new('wrist')
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    mesh.calc_loop_triangles()
    with (out/'wrist.raw').open('wb') as f:
        f.write(struct.pack('<II',len(mesh.vertices),len(mesh.loop_triangles)))
        for v in mesh.vertices:
            p=v.co
            f.write(struct.pack('<6f',p.x*.001,p.y/112,p.z*.001,*v.normal))
        for t in mesh.loop_triangles:f.write(struct.pack('<III',*reversed(t.vertices)))
wrist()
