"""Blender -b --factory-startup -P tools/asset_forge/builds/deep_relics.py
Fitted parts for the enemy study. Local +Z up, -Y forward. One mesh per joint."""
import bpy, bmesh, random, sys
from math import pi, sin, cos
from pathlib import Path
from mathutils import Vector, Matrix
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import kit as K, creature_kit as C
C.reset()
random.seed(83)
out=Path(__file__).resolve().parents[3]/'assets/models/monsters/deep_relics.glb'
mats=[C.color('relic_'+k,(.4,.3,.2)) for k in ('iron','bronze','edge','bone','coal','fire','cloth','slate')]
iron,bronze,edge,bone,coal,fire,cloth,slate=mats
def mesh(v,f,m,bev=0):
 o=K._mesh_obj('relief',v,f,m,False)
 bm=bmesh.new();bm.from_mesh(o.data)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 if bev:bmesh.ops.bevel(bm,geom=list(bm.edges),offset=bev,segments=2,affect='EDGES',clamp_overlap=True)
 bm.to_mesh(o.data);bm.free()
 return o
def path(coords,mat,n=7,aspect=1):
 v=[];f=[]
 for i,(*p,r) in enumerate(coords):
  d=Vector(coords[min(len(coords)-1,i+1)][:3])-Vector(coords[max(0,i-1)][:3])
  d.normalize();u=d.orthogonal().normalized() if i==0 else (u-d*u.dot(d)).normalized()
  w=d.cross(u)
  for j in range(n):
   a=2*pi*j/n
   v.append(Vector(p)+r*(u*cos(a)+w*sin(a)*aspect))
   if i:
    k=(i-1)*n+j;l=(i-1)*n+(j+1)%n;f.append((k,l,l+n,k+n))
 f+=[tuple(range(n)),tuple(range(len(v)-n,len(v)))]
 mesh(v,f,mat)
def gem(x,y,z,r,mat,h=1):
 path([(x,y,z-r*h,.002),(x,y,z,r),(x,y,z+r*h,.002)],mat,4)
def plate(points,depth,m,bev=.003):
 n=len(points)
 mesh(points+[(x,y+depth,z) for x,y,z in points],[tuple(range(n)),tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,i+n) for i in range(n)],m,bev)
def arc(x,y,z,r,lo,hi,t,m,n=14):
 path([(x+r*cos(a),y,z+r*sin(a),t) for a in [lo+(hi-lo)*i/n for i in range(n+1)]],m,7)
for t in [2]:
 with C.part('nimbus'+str(t)):
  for j in range(-3,4):
   if t==0 and abs(j)==2:continue
   a=pi/2+j*.52
   for r,w,m in [(.352,.021,iron),(.324,.006,fire),(.369,.005,edge)]:
    arc(0,.0,0,r,a-.228,a+.228,w,m,6)
   r=.35
   def pt(u,v):return (u*cos(a)-v*sin(a),-.026,u*sin(a)+v*cos(a))
   l=.074+(.13 if j==0 else .046*(abs(j)%2))+t*.024
   plate([pt(r-.051,0),pt(r,.051),pt(r+l,0),pt(r,-.051)],.042,bronze,.004)
   path([(*pt(r+u,0)[:1],-.032,pt(r+u,0)[2],w) for u,w in [(-.026,.002),(.015,.018),(.78*l,.002)]],fire,4)
# The moth has swept feather combs, a forked lace train and copper false eyes.
with C.part('plume'):
 for j in range(10):
  s=j/10
  path([(.052*s,0,.082*s,.006),(.052*s+.023,-.018,.082*s+.037,.007),(.052*s+.054*(1-s*.62),-.014,.082*s+.071-.018*s,.0008)],edge if j%3==0 else cloth,5,.4)
with C.part('lace'):
 for j in range(5):
  x=j*.023;l=.18+.19*sin(j*.72)
  path([(x,.12,0,.022),(x,.22,.014,.029),(x+.006,.28,-.005,.025),(x-.017,.18+l,-.069,.011),(x+.01,.21+l,-.091,.0008)],cloth if j%2 else slate,6,.32)
  path([(x,.17,.02,.003),(x,.23,.037,.005),(x,.28,.016,.003),(x-.017,.18+l,-.058,.001)],edge,5)
with C.part('ocellus'):
 for r,h,m in [(.057,.0,bronze),(.045,.004,coal),(.028,.008,fire),(.014,.012,iron)]:
  path([(0.,0.,h,r),(0.,0.,h+.003,r*.91)],m,12)
# Reuse the game's Quaternius spider, restoring complete legs and the original four eyes.
import struct,json,collections
b=open(out.parent/'cave_spider_v0.glb','rb').read();l=struct.unpack_from('<I',b,12)[0];d=json.loads(b[20:20+l])
def get(i):
 a=d['accessors'][i];v=d['bufferViews'][a['bufferView']];p=28+l+v.get('byteOffset',0)+a.get('byteOffset',0);f={5126:'fff',5123:'H',5125:'I'}[a['componentType']]
 return list(struct.iter_unpack('<'+f,b[p:p+struct.calcsize('<'+f)*a['count']]))
tris=[];pivots={};edges=collections.defaultdict(set)
for n in d['nodes']:
 if not 'mesh' in n:continue
 pivots[n['name']]=Vector(n['translation'])
 for a in d['meshes'][n['mesh']]['primitives']:
  pts=[tuple(round((x+y)*10000) for x,y in zip(v,n['translation'])) for v in get(a['attributes']['POSITION'])]
  ids=[pts[i] for i, in get(a['indices'])]
  for j in range(0,len(ids),3):
   tris.append(ids[j:j+3])
   for p in ids[j:j+3]:edges[p].update(ids[j:j+3])
while edges:
 q=[next(iter(edges))];vs=set()
 while q:
  p=q.pop();vs.add(p);q.extend(edges.pop(p,set())-vs)
 if len(vs)<10:continue
 # Reassemble by welded connectivity in rest space, never by individual weights.
 pts=sorted(vs);lookup={p:i for i,p in enumerate(pts)}
 fs=[tuple(lookup[v] for v in tri) for tri in tris if tri[0] in vs]
 pts=[Vector(p)*.0001 for p in pts]
 left=sum(v.x for v in pts)>0
 if len(vs)==84:
  if not left:continue
  j=min(range(4),key=lambda k:min((p-pivots['leg_l'+str(k)]).length for p in pts))
  name='stride'+str(j);origin=pivots['leg_l'+str(j)];mat=iron
 elif len(vs)==74:
  if not left:continue
  name='fang';origin=Vector((.066,.12,.071));mat=bone
 else:
  name='spider_body';origin=pivots['body'];mat=fire if len(vs)==98 else slate
 def xyz(v):
  x,y,z=v-origin
  return (x,-z,y)
 with C.part(name):
  o=mesh([xyz(v) for v in pts],fs,mat)
  bm=bmesh.new();bm.from_mesh(o.data)
  bmesh.ops.join_triangles(bm,faces=list(bm.faces),angle_face_threshold=.92,angle_shape_threshold=1.3)
  bm.to_mesh(o.data);bm.free()
  mod=o.modifiers.new('polished shell','SUBSURF');mod.levels=2;mod.render_levels=2
assert all('stride'+str(i) in C._parts for i in range(4))
# Keep the authoring origin on every part. Apply modifiers and join by hinge.
for obj in list(bpy.context.scene.objects):
 if obj.type!='MESH':continue
 bpy.context.view_layer.objects.active=obj
 for mod in list(obj.modifiers):bpy.ops.object.modifier_apply(modifier=mod.name)
for name in C._parts:
 group=[o for o in bpy.context.scene.objects if o.get('part')==name]
 if not group:continue
 bpy.ops.object.select_all(action='DESELECT')
 for o in group:o.select_set(True)
 bpy.context.view_layer.objects.active=group[0]
 bpy.ops.object.join()
 o=bpy.context.object;o.name=name;o.data.name=name
 for poly in o.data.polygons:
  if len(poly.vertices)<=4 and not name.startswith(('tatter','nimbus')):poly.use_smooth=True
 bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',export_yup=True,export_materials='EXPORT')
