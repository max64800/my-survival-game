"""Relief for the existing skeletons and geology. Metres, Y up in the game.
Feed survey.gd's original surface order back to bake.gd so the original UVs survive."""
from pathlib import Path
import sys,math,struct,random
import bpy,bmesh
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
from math import pi,tau,cos,sin,exp,atan2,sqrt
D=Path(__file__).parent.resolve()
sys.path.insert(0,str(D.parent/'asset_forge'))
import kit
kit.reset()
rng=random.Random(4271)
R=rng.uniform
out=(D/'relief.dat').open('wb')
deformed=(D/'sculpted.dat').open('wb')
X,Y,Z=V((1,0,0)),V((0,1,0)),V((0,0,1))
verts=[];tints=[];faces=[]
def clamp(t):return max(0,min(1,t))
def rowgrid(rows,closed=False):
    first=len(verts)
    for i,row in enumerate(rows):
        n=len(row)
        for j,(p,col,mask) in enumerate(row):
            verts.append((p.x,-p.z,p.y));tints.append((*col,mask))
            if i and (closed or j<n-1):
                k=first+(i-1)*n
                a,b=k+j,k+(j+1)%n
                faces.append((a,b,b+n,a+n))
def finish(key):
    mesh=bpy.data.meshes.new(key)
    mesh.from_pydata(verts,[],faces);mesh.update()
    for p in mesh.polygons:p.use_smooth=True
    obj=bpy.data.objects.new(key,mesh);bpy.context.collection.objects.link(obj)
    mesh.calc_loop_triangles()
    out.write(f'{key} {len(verts)} {len(mesh.loop_triangles)}\n'.encode())
    for v,c in zip(mesh.vertices,tints):
        x,y,z=v.co;u,v,w=v.normal
        out.write(struct.pack('<10f',x,z,-y,u,w,-v,*c))
    for tri in mesh.loop_triangles:out.write(struct.pack('<3I',*reversed(tri.vertices)))
    print(key,len(mesh.loop_triangles))
    verts.clear();faces.clear();tints.clear()
def sweep(path,width,depth,axis,c,mask=.08,n=8):
    rows=[]
    for i,p in enumerate(path):
        tang=(path[min(i+1,len(path)-1)]-path[max(0,i-1)]).normalized()
        a=tang.cross(axis).normalized();b=tang.cross(a).normalized()
        rows.append([(p+width[i]*a*cos(tau*j/n)+depth[i]*b*sin(tau*j/n),c*(.75+.24*cos(tau*j/n+.4)+.10*i/len(path)),mask) for j in range(n)])
    rowgrid(rows,True)
# New body contours stay in each moving part's own coordinates.
with (D/'sculpt.dat').open('rb') as f:
    while head:=f.readline():
        kind,look,node,slot,n,m=head.decode().split()
        pts=[V(v) for v in struct.iter_unpack('<3f',f.read(int(n)*12))]
        ix=struct.unpack('<'+m+'I',f.read(int(m)*4))
        tris=list(zip(ix[2::3],ix[1::3],ix[::3]))
        mesh=bpy.data.meshes.new(kind+node)
        mesh.from_pydata([(x,-z,y) for x,y,z in pts],[],tris);mesh.update()
        border=set()
        if node!='body':
            bm=bmesh.new();bm.from_mesh(mesh)
            border={v.index for v in bm.verts if v.is_boundary}
            bm.free()
        deformed.write(head)
        sculpt=[]
        for j,v in enumerate(mesh.vertices):
            x,y,z=pts[j]
            if kind=='rock_snail':
                # Break the spherical profile into overlapping spiral growth ridges.
                dy,dz=y-.646,z+.154
                s=sqrt(dy*dy+dz*dz)
                phase=44*s-atan2(dy,dz)*2
                amt=clamp((abs(x)-.14)*5)
                x+=math.copysign(amt*(.006+.024*(.5+.5*cos(phase))**3),x)
                z-=.044*clamp((-z-.28)*3)*clamp((y-.28)*2)
            elif kind=='rock_beetle':
                # Swept rear shield, central split and scalloped flanks. Preserve the amber seams.
                k=clamp((y-.47)*2.4)*clamp((.55-z)*3)
                x*=1+k*.12*clamp((abs(x)-.14)*3)
                y+=k*(.051*exp(-((abs(x)-.225)/.115)**2)-.021*exp(-(x/.085)**2))
                z-=k*.075*clamp((.04-z)*2)
            elif node=='body':
                mane=exp(-((y-.669)/.104)**2)*clamp((.21-z)*10)
                x*=1+.27*mane
                y+=.025*mane*cos(z*32)
                z-=.042*clamp((.08-z)*5)
            elif j not in border:
                # Camber between the fingers, leaving the moving seam vertices stationary.
                y+=.009*sin(24*abs(x)+3*z)*sin(z*22)
            v.co=(x,-z,y); sculpt.append(V((x,y,z)))
        mesh.update()
        for p,v in zip(sculpt,mesh.vertices):
            a,b,c=v.normal;deformed.write(struct.pack('<6f',*p,a,c,-b))
        if node!='body' or (kind=='cave_bat' and look!='mossy'):continue
        tree=BVHTree.FromPolygons(sculpt,tris,all_triangles=True)
        if kind=='rock_beetle':
            for sign in [-1,1]:
                for i in range(6):
                    z=.29-i*.157
                    p=tree.ray_cast((sign*1.4,.715+.067*sin(i*.8),z),(-sign,0,0),2)[0]
                    if p is None:continue
                    rows=[]
                    for k in range(11):
                        t=k/10;mid=p+X*sign*(.125*t-.055)+Y*(.127*sin(t*2.5)-.065)-Z*.149*t
                        w=.091*(1-t**1.6)+.003
                        rows.append([(mid+Z*w*cos(a)+V((sign*.78,-.74,0))*w*.56*sin(a),V((.166,.116,.066))*(.44+.58*t+.38*max(0,cos(3*a))),.13) for a in [j*tau/12 for j in range(12)]])
                    rowgrid(rows,True)
        elif kind=='rock_snail':
            for sign in [-1,1]:
                for i in range(25):
                    a=i*.36;rad=.39-i*.011
                    path=[]
                    for j in range(9):
                        b=a+.037*j
                        y=.641+rad*sin(b);z=-.147+rad*cos(b)
                        p=tree.ray_cast((sign*.89,y,z),(-sign,0,0),.86)[0]
                        if p is None:break
                        path.append(p-X*.004*sign)
                    if len(path)==9 and max((p-q).length for p,q in zip(path,path[1:]))<.067:
                        rs=[.002+.019*sin(j*pi/8)**.63 for j in range(9)]
                        sweep(path,rs,[k*.82 for k in rs],X,V((.35,.234,.099)),.18,8)
        else:
            for i in range(145):
                a=i*2.399;z=R(-.162,.17);d=X*cos(a)+Y*sin(a)
                p=tree.ray_cast(Y*.652+Z*z+d*.45,-d,.42)[0]
                if p is None:continue
                path=[p+d*(.041*sin(t*1.72)-.013)-Z*t*.098-Y*.032*t*t for t in [0,.25,.58,.8,1]]
                sweep(path,[.006,.016,.014,.009,.0004],[.004,.008,.009,.005,.0004],d,V((.212,.091,.041))*R(.5,1.26),.03,6)
        finish(kind if look=="mossy" else kind+"_"+look+"_trim")
deformed.close()
# Flowstone curtains. Each joins the vault above its origin. No flat cylinder caps.
for variant in range(4):
    for finger in range([11,7,9,13][variant]):
        a=finger*2.399;d=(finger/13)**.55
        offset=(X*cos(a)*1.12+Z*sin(a)*.52)*d
        length=R(1.35,3.21)*(1-.58*d)*(1.3 if variant==3 else 1)
        width=R(.26,.56)*(1-.27*d)
        base=V((.194,.144,.096)).lerp(V((.104,.106,.109)),R(.05,.86))
        rows=[]
        for j in range(21):
            t=j/20
            center=offset*(.79+.26*t)+Y*(.61-(length+.61)*t)+X*(.13*sin(3*t+a)+.12*t)
            w=width*(.031+1.27*(1-t)**.77)*(.98+.081*cos(14*t+a)+.045*cos(32*t+a))
            ring=[]
            for k in range(16):
                b=tau*k/16
                flute=.13*cos(5*b+a+.53*sin(t*2))+.094*sin(7*b+3*a)
                q=center+(X*cos(b)+Z*sin(b))*w*(1+flute)
                shade=.63+.28*t+.61*flute+.092*sin(38*t+2*b+a)
                ring.append((q,base*shade,.065))
            rows.append(ring)
        rowgrid(rows,True)
    finish('karst'+str(variant))
# Door wall is 2m wide. Opening centre .70 high, .78 radius. Stone projects to .14.
copper=V((.342,.158,.047)); worn=V((.568,.316,.115)); patina=V((.049,.116,.089)); basalt=V((.084,.065,.051))
def arc(a,r,d):return X*(r*cos(a))+Y*(.7+r*sin(a))+Z*d
for i in range(25):
    a=-.753+i*(pi+1.506)/25
    rows=[]
    for j in range(5):
        b=a+.006+j*((pi+1.506)/25-.012)/4
        rows.append([(arc(b,r,d),col*(.77+.17*sin(i*7.4)+.08*cos(j)),mask) for r,d,col,mask in [
          (.805,.102,basalt,.08),(.805,.176,basalt,.1),(.82,.198,copper,.72),(.844,.198,worn,.81),
          (.847,.176,patina,.45),(.929,.178,basalt,.09),(.939,.192,copper,.81),(.96,.191,worn,.72),(.98,.153,basalt,.1),(.98,.082,basalt,.1)]])
    rowgrid(rows)
    t=a+.5*(pi+1.506)/25
    path=[arc(t+b,r,.185) for b,r in [(-.074,.914),(-.036,.869),(0,.92),(.036,.869),(.074,.914)]]
    sweep(path,[.009]*5,[.008]*5,Z,worn,.78)
for side in [-1,1]:
    for i in range(4):
        p=[V((side*x,y+i*.048,.171)) for x,y in [(.06,1.636),(.29,1.526),(.546,1.697),(.736,1.52),(.938,1.586)]]
        sweep(p,[.021]*5,[.046]*5,Z,patina if i==1 else copper,.71)
    p=[V((side*x,y,.185)) for x,y in [(0,1.545),(.163,1.768),(0,1.961)]]
    sweep(p,[.027,.044,.021],[.062,.069,.054],Z,worn,.8)
finish('sundial')
# Shelf fungus. Broad scalloped shelf, dark gills, pale ochre growth margin. +Z out of trunk.
for species in range(2):
    for i in range(5 if species==0 else 3):
        w=R(.19,.43) if species==0 else R(.28,.56)
        center=X*R(-.141,.141)+Y*i*.129-Z*.101
        rows=[]
        for t,ht in [(0,-.092),(.51,-.076),(.91,-.022),(1,-.004),(.98,.016),(.83,.032),(.49,.066),(.07,.06)]:
            row=[]
            for k in range(29):
                a=-1.42+2.84*k/28
                radius=w*t*(1+.095*sin(4*a+i)+.027*sin(14*a-i))
                q=center+(X*sin(a)+Z*cos(a))*radius+Y*(ht+.058*t*sin(3*a+i)+.015*cos(4*a))
                col=V((.189,.088,.034)) if species==0 else V((.074,.139,.081))
                col=col*(.72+.35*sin(a*21+i)) if ht<-.01 else col*(.85+.29*cos(19*t)+.09*sin(12*a))
                if t>.96:col=V((.71,.423,.174)) if species==0 else V((.214,.437,.239))
                row.append((q,col,.98 if species and t>.96 else .045))
            rows.append(row)
        rowgrid(rows)
    finish('conk'+str(species))
# The fissure plants have pendent, branching sprays. The mount sits within bark.
for i in range(11):
    u=R(-.34,.34);length=R(.43,1.74)
    def point(t):return V((u*t+.068*sin(5*t+i),-length*t,.16*sin(t*2.36)+.16*t-.067))
    path=[point(j/18) for j in range(19)]
    sweep(path,[.012*(1-j/20) for j in range(19)],[.011]*(19),Z,V((.073,.091,.019)),.05,5)
    for j in range(2,17):
        p=point(j/18);sgn=(-1)**j;span=R(.065,.159)
        row=[]
        for t in [0,.29,.57,.8,1]:
            mid=p+V((sgn*t,-.9*t*t,.6*sin(t*2.6)))*span
            w=(sin(t*pi)**.7+.016)*span*.24
            row.append([(mid+V((k*sgn*.25,k,abs(k)*.52))*w,V((.144,.19,.046))*(.35+.48*t+.26*abs(k)+.13*cos(i)),.05) for k in [-1,0,1]])
        rowgrid(row)
finish('weeper')
# Two master masons on the gallery uprights. A chamfered relief, brows over a
# sunken eye line, hammered copper circlet, braided chisel cuts tapering into the post.
def profile(levels,col,mask):
    rows=[]
    for y,width,depth,front in levels:
        rows.append([(X*(s*width)+Y*y+Z*(front+depth*t),col*(.76+.23*t+.055*cos(s*8+y*6)),mask)
         for s,t in [(-1,-1),(-1,.29),(-.85,.73),(-.51,.97),(0,1),(.51,.97),(.85,.73),(1,.29),(1,-1)]])
    rowgrid(rows,True)
for variation in range(2):
    granite=V((.197,.159,.12)) if variation==0 else V((.169,.151,.125))
    profile([(.19,.021,.01,.149),(.35,.128,.038,.162),(.84,.182,.051,.159),(1.31,.196,.072,.17),(1.56,.145,.051,.174),(1.655,.013,.012,.132)],basalt,.093)
    profile([(.74,.045,.036,.197),(.826,.165,.059,.193),(1.044,.186,.081,.19),(1.18,.18,.048,.185),(1.292,.183,.063,.194),(1.412,.145,.046,.172),(1.461,.008,.003,.153)],granite,.097)
    profile([(.967,.011,.011,.234),(.986,.061,.042,.273),(1.043,.049,.066,.272),(1.187,.029,.038,.242),(1.233,.018,.01,.224)],granite*1.31,.118)
    for sign in [-1,1]:
        def line(points,w,dep,col,mask):
            sweep([V((sign*x,y,z)) for x,y,z in points],w,dep,Z,col,mask,9)
        line([(.021,1.124,.233),(.068,1.143,.253),(.143,1.158,.221)],[.006,.018,.005],[.013,.026,.012],patina,.48)
        line([(.012,1.176,.256),(.051,1.187,.27),(.153,1.236,.24),(.198,1.268,.145)],[.026,.032,.024,.008],[.028,.044,.039,.018],granite*1.28,.18)
        line([(.012,.956,.278),(.075,.989,.275),(.13,.92,.244),(.178,.792,.223),(.147,.687,.195)],[.021,.043,.04,.039,.009],[.032,.052,.049,.034,.012],granite*.84,.13)
        for n in range(3):
            path=[];width=[];dep=[]
            for i in range(17):
                t=i/16
                x=(n*.059+.033)*(.83+.17*cos(t*3.4))+.012*sin(10*t+n)
                path.append((x,.91-t*(.645-.09*n-variation*.084),.244-.061*t+.019*sin(pi*t)))
                width.append((.031+.003*cos(t*24))*(1-.87*t**4))
                dep.append(.049*(1-.87*t**3))
            line(path,width,dep,granite*(1.11-.112*n),.138)
            line(path[8+n:10+n],[.031]*2,[.045]*2,copper,.72)
        line([(.004,1.266,.248),(.067,1.313,.244),(.198,1.419,.139)],[.023,.021,.031],[.04,.04,.03],copper,.76)
        line([(.008,1.477,.23),(.082,1.391,.23),(.187,1.64,.149)],[.017,.033,.004],[.037,.042,.012],worn,.72)
    for y in [.13,1.76,1.865]:
        profile([(y-.036,.149,.012,.146),(y-.023,.19,.041,.18),(y+.018,.19,.041,.18),(y+.036,.151,.012,.147)],copper,.76)
    finish('warden'+str(variation))
# New growth from the living trunks. Contact is along local +Z. Preserve the old
# solid core. Stocky pollarded boughs, long trailing catkins or a fluted fan crown.
for race in range(3):
    rng.seed(2743+race)
    bark=V((.108,.054,.022))
    def branch(fn,w,taper,n):
        path=[fn(j/n) for j in range(n+1)]
        widths=[w*(1-(1-taper)*t)**1.25*(1+.154*cos(10*t)) for t in [j/n for j in range(n+1)]]
        sweep(path,widths,[a*.88 for a in widths],X,bark,.12,9)
    def leaf(p,d,across,w,tint,droop,mask):
        rows=[]
        for j in range(8):
            f=j/7
            r=w*(.014+sin(pi*f)**.63)*(.94+.1*sin(f*25))
            q=p+d*f-Y*(droop*f*f)+across*w*.32*sin(5*f)
            rows.append([(q+across*r*k+Y*r*(.28*abs(k)+.21*k*f),tint*(.51+.44*f+.26*abs(k)+.11*cos(23*f)),mask) for k in (-1,0,1)])
        rowgrid(rows)
    def limb(t):
        return Z*(-.27+t*(1.72+.28*race))+Y*(.53*t+.21*sin(t*6)+.49*t**4)+X*(.32*sin(t*4)+.12*t)
    branch(limb,.25,.032,19)
    for side in [-1,1]:
        for i in range(3):
            start=limb(.27+.22*i+.053*side)
            size=R(.67,1.16)
            def fork(t):
                return start+size*(X*(side*t*(1-.18*i))+Y*(.31*t+.43*t*t+.12*sin(8*t+i)-.12*sin(i))+Z*(.55*t+.074*sin(6*t)))
            branch(fork,.089-.019*i,.056,12)
            for j in range(3):
                u=fork(.52+j*.23)
                if race==0:
                    length=R(.83,2.31)
                    def drop(t):return u+V((side*(.28*t+.052*sin(7*t)),.14*sin(t*4)-length*t**1.4,.27*t))
                    branch(drop,.022,.1,12)
                    for m in range(12):
                        leaf(drop(m/12),V(((-1)**m*.186,-.125,.092)),Z,.046,V((.138,.218,.038))*R(.49,1.26),.198,.07)
                if race==1:
                    for m in range(8):
                        a=tau*m/8+j
                        leaf(u,V((cos(a)*.51,R(.39,.86),sin(a)*.51)),Z*cos(a)-X*sin(a),R(.07,.126),V((.113,.218,.101))*R(.6,1.15),.21,.09)
                if race==2:
                    for m in range(5):
                        a=m*2.399+i
                        d=X*cos(a)+Z*sin(a)
                        p=u+d*.23+Y*R(.18,.42)
                        branch(lambda t:u+(p-u)*t,.022,.2,4)
                        for n in range(3):
                            b=a+(n-1)*.99
                            col=V((.312,.137,.025)) if m==1 else V((.181,.169,.029))
                            leaf(p,(X*cos(b)+Z*sin(b))*R(.23,.42)+Y*R(.15,.3),Z*cos(b)-X*sin(b),.112,col*R(.62,1.28),.27,.13)
    finish('bough'+str(race))
out.close()
