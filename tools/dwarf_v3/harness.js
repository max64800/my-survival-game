import * as T from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';

function leather(index) {
  const canvas = document.createElement('canvas');
  canvas.width = 128;
  canvas.height = 512;
  const ctx = canvas.getContext('2d');
  const base = ['#653820','#412729','#553c29','#78432a'][index];
  const dye = ctx.createLinearGradient(0,0,128,0);
  for (const [x,color] of [[0,'#22140e'],[.06,'#ae7646'],[.12,base],[.82,base],[.94,'#9a633c'],[1,'#271915']]) {
    dye.addColorStop(x,color);
  }
  ctx.fillStyle = dye;
  ctx.fillRect(0,0,128,512);
  for (let i=0;i<8500;i++) {
    ctx.fillStyle = i%2 ? '#140c0a29' : '#f4cca917';
    ctx.fillRect((i*73.13)%128, (i*317.37)%512, 1+(i%3),2+(i%7));
  }
  for (const x of [16,112]) {
    for (let y=0;y<512;y+=32) {
      ctx.fillStyle = '#28180d';
      ctx.fillRect(x-3,y,7,22);
      ctx.fillStyle = '#d7ad78';
      ctx.fillRect(x-2,y+1,4,17);
    }
  }
  const map = new T.CanvasTexture(canvas);
  map.wrapT = T.RepeatWrapping;
  map.anisotropy = 4;
  map.colorSpace = T.SRGBColorSpace;
  return new T.MeshStandardMaterial({map, bumpMap:map, bumpScale:.001, roughness:.76, side:T.DoubleSide});
}

export function harness(root, shirt, index) {
  const group = new T.Group();
  root.add(group);
  const hide = leather(index);
  const brass = new T.MeshStandardMaterial({
    color:[0xd59756,0xb7a28c,0xba985b,0xe0ad5e][index], roughness:.43, metalness:.62
  });
  const proxy = new T.Mesh(shirt.geometry,new T.MeshBasicMaterial({side:T.DoubleSide}));
  const ray = new T.Raycaster();
  const local = new T.Matrix4();
  const sample = new T.Vector3();
  const vertex = new T.Vector3();

  // Locate each edge once on the shirt triangles. At playback interpolate
  // the three skinned corners, including the active body shape.
  function anchor(origin, direction, outer = false) {
    ray.set(origin,direction.normalize());
    // A ray from the waist can hit the lining or a patch before the
    // outside of the tunic. Only the outermost surface supports a belt.
    const hit = ray.intersectObject(proxy,false).at(outer ? -1 : 0);
    if (!hit) throw new Error('Harness missed shirt at '+origin.toArray());
    const {a,b,c} = hit.face;
    const weights = hit.barycoord.toArray();
    const corners = [a,b,c];
    const point = new T.Vector3();
    return () => {
      point.setScalar(0);
      for (let i=0;i<3;i++) {
        shirt.getVertexPosition(corners[i],vertex);
        point.addScaledVector(vertex,weights[i]);
      }
      return point.applyMatrix4(local);
    };
  }

  function strapBand(count, path, repeats) {
    const pairs = Array.from({length:count+1},(_,i)=>[-1,1].map(side=>path(i/count,side)));
    const frames = pairs.map(()=>({
      center:new T.Vector3(), cross:new T.Vector3(), tangent:new T.Vector3(), out:new T.Vector3(),
      rawCenter:new T.Vector3(), rawCross:new T.Vector3()
    }));
    const geometry = new T.BufferGeometry();
    const profile = [[-1,0],[-1,.009],[-.91,.014],[.91,.014],[1,.009],[1,0],[-1,0]];
    const stride = profile.length;
    const pos = new T.BufferAttribute(new Float32Array(pairs.length*stride*3),3);
    const uv = [], triangles = [];
    for (let i=0;i<=count;i++) {
      profile.forEach(([side],j)=>{
        uv.push((side+1)/2,i/count*repeats);
        if (i===count || j===stride-1) return;
        const k = i*stride+j;
        triangles.push(k,k+stride,k+1,k+1,k+stride,k+stride+1);
      });
    }
    geometry.setAttribute('position',pos);
    geometry.setAttribute('uv',new T.Float32BufferAttribute(uv,2));
    geometry.setIndex(triangles);
    const mesh = new T.Mesh(geometry,hide);
    mesh.frustumCulled = false;
    mesh.castShadow = mesh.receiveShadow = true;
    group.add(mesh);
    const fittings = [];
    function fitting(i, brooch=false) {
      const holder = new T.Group();
      group.add(holder);
      fittings.push({i,holder});
      if (brooch) {
        // Cast rim, recessed field and a faceted stone on the left strap.
        const sides = [6,4,12,8][index];
        const patina = new T.MeshStandardMaterial({color:0x392419,roughness:.63});
        const stone = new T.MeshStandardMaterial({
          color:[0x158b83,0xcf3820,0x629751,0x3785bf][index],roughness:.24,flatShading:true
        });
        function disk(r,depth,z,mat) {
          const part = new T.Mesh(new T.CylinderGeometry(r,r+.002,depth,sides),mat);
          part.rotation.x = Math.PI/2;
          part.position.z = z;
          holder.add(part);
        }
        disk(.051,.012,.002,brass);
        disk(.043,.003,.009,patina);
        disk(.027,.004,.012,brass);
        const jewel = new T.Mesh(new T.DodecahedronGeometry(.023),stone);
        jewel.scale.z = .55;
        jewel.position.z = .014;
        holder.add(jewel);
        const bead = new T.SphereGeometry(.004,8,6);
        for (let k=0;k<sides;k++) {
          const a = k*2*Math.PI/sides;
          const pin = new T.Mesh(bead,brass);
          pin.position.set(.035*Math.sin(a),.035*Math.cos(a),.011);
          holder.add(pin);
        }
        return;
      }
      const stud = new T.Mesh(new T.SphereGeometry(.011,12,8),brass);
      stud.scale.z = .58;
      holder.add(stud);
    }
    const frameMatrix = new T.Matrix4();
    const toWaist = new T.Matrix4(), fromWaist = new T.Matrix4();
    const attachment = new T.Vector3();
    function update() {
      toWaist.multiplyMatrices(belt.inverse,root.matrixWorld);
      fromWaist.copy(toWaist).invert();
      pairs.forEach(([left,right],i)=>{
        const a=left(), b=right();
        frames[i].rawCenter.lerpVectors(a,b,.5);
        frames[i].rawCross.subVectors(b,a);
      });
      const at = i => frames[T.MathUtils.clamp(i,0,count)];
      // Thick hide bridges small wrinkles. Average both edges before
      // building the bevel so the buckle cannot twist with a single fold.
      frames.forEach(({center,cross},i)=>{
        center.setScalar(0);
        cross.setScalar(0);
        for (let j=-2;j<=2;j++) {
          const weight = (3-Math.abs(j))/9;
          center.addScaledVector(at(i+j).rawCenter,weight);
          cross.addScaledVector(at(i+j).rawCross,weight);
        }
      });
      frames.forEach(({center,cross,tangent,out},i)=>{
        tangent.subVectors(at(i+2).center,at(i-2).center).normalize();
        out.crossVectors(tangent,cross).normalize();
        cross.crossVectors(out,tangent).setLength(.031);
        const lift = .025;
        profile.forEach(([side,depth],j)=>{
          sample.copy(center).addScaledVector(cross,side).addScaledVector(out,lift+depth);
          // Run the last inches down over the gathered cloth, then tuck
          // the ends behind the leather where the two pieces meet.
          const end = Math.min(i,count-i);
          if (end < 9) {
            attachment.copy(sample).applyMatrix4(toWaist);
            const a = Math.atan2(attachment.x/belt.radius.x,attachment.z/belt.radius.y);
            const overlap = T.MathUtils.smoothstep(end,0,2);
            const offset = depth-.016+.029*overlap;
            attachment.set((belt.radius.x+offset)*Math.sin(a),
              Math.max(.018+.016*end,attachment.y*overlap),
              (belt.radius.y+offset)*Math.cos(a));
            sample.lerp(attachment.applyMatrix4(fromWaist),1-T.MathUtils.smoothstep(end,3,9));
          }
          pos.setXYZ(i*stride+j,sample.x,sample.y,sample.z);
        });
      });
      for (const {i,holder} of fittings) {
        const {center,tangent,out}=frames[i];
        holder.position.copy(center).addScaledVector(out,.041);
        holder.quaternion.setFromRotationMatrix(frameMatrix.makeBasis(tangent,sample.crossVectors(out,tangent),out));
      }
      pos.needsUpdate=true;
      geometry.computeVertexNormals();
    }
    return {update,fitting,frames, pos};
  }
  const belt = makeBelt(group, anchor, hide, brass, index);
  const straps = [-1,1].map(sign=>{
    const strap = strapBand(48,(t,side)=>{
      const x=sign*(.148+.087*Math.sin(Math.PI*t))-side*.027;
      const angle=(t-.5)*Math.PI;
      const y=.53+.187*Math.min(1,Math.min(t,1-t)*4);
      const arc = T.MathUtils.clamp(angle*2,-Math.PI/2,Math.PI/2);
      return anchor(new T.Vector3(x,y,0),new T.Vector3(0,Math.cos(arc),-Math.sin(arc)));
    },4);
    for (const i of [10,14,16,30]) strap.fitting(i);
    if (sign===1) strap.fitting(19,true);
    return strap;
  });
  proxy.material.dispose();
  return {
    group, belt, straps,
    update(phase=0,effort=0) {
      if (!group.visible && !group.userData.supportCape) return;
      root.updateMatrixWorld(true);
      local.copy(root.matrixWorld).invert().multiply(shirt.matrixWorld);
      belt.update(phase,effort);
      for (const strap of straps) strap.update();
    }
  };
}

// Fit one continuous waist plane to the moving torso. The leather follows
// the average rotation of the hips without folding into the shirt creases.
function makeBelt(group, anchor, hide, brass, index) {
  const waist = new T.Group();
  waist.name = 'Waist';
  group.add(waist);
  const radius = new T.Vector2();
  const inverse = new T.Matrix4();
  const axes = new T.Matrix4();
  const right = new T.Vector3(), up = new T.Vector3(), front = new T.Vector3();
  const anchors = Array.from({length:32},(_,i)=>{
    const angle = Math.PI*2*i/32;
    const x = Math.sin(angle), z = Math.cos(angle);
    return {x,z,read:anchor(new T.Vector3(0,.514,0),new T.Vector3(x,0,z),true)};
  });

  const count = 96;
  const profile = [[-.049,0],[-.048,.013],[-.043,.019],[.043,.019],[.048,.013],[.049,0],[-.049,0]];
  const geometry = new T.BufferGeometry();
  const positions = new T.BufferAttribute(new Float32Array((count+1)*profile.length*3),3);
  const uv = [], triangles = [];
  for (let i=0;i<=count;i++) {
    profile.forEach(([y],j)=>{
      uv.push(.5+y/.098,i/count*5);
      if (i===count || j===profile.length-1) return;
      const k = i*profile.length+j, next = k+profile.length;
      triangles.push(k,next,k+1,k+1,next,next+1);
    });
  }
  geometry.setAttribute('position',positions);
  geometry.setAttribute('uv',new T.Float32BufferAttribute(uv,2));
  geometry.setIndex(triangles);
  const band = new T.Mesh(geometry,hide);
  band.name = 'Leather belt';
  band.castShadow = band.receiveShadow = true;
  band.frustumCulled = false;
  waist.add(band);

  const recess = new T.MeshStandardMaterial({color:0x361f16,roughness:.8});
  const enamel = new T.MeshStandardMaterial({
    color:[0x23524a,0x772f21,0x47603c,0x284057][index],metalness:.22,roughness:.46
  });
  const fittings = [];
  function mount(angle) {
    const holder = new T.Group();
    waist.add(holder);
    fittings.push({holder,angle});
    return holder;
  }
  function rivet(parent,x,y,z,size) {
    const head = new T.Mesh(new T.SphereGeometry(size,12,8),brass);
    head.position.set(x,y,z);
    head.scale.z = .62;
    parent.add(head);
  }
  function plate(parent,w,h,cut,z,material) {
    const shape = new T.Shape();
    shape.moveTo(-w+cut,-h);
    for (const [x,y] of [[w-cut,-h],[w,-h+cut],[w,h-cut],[w-cut,h],
                          [-w+cut,h],[-w,h-cut],[-w,-h+cut]]) shape.lineTo(x,y);
    shape.closePath();
    const geo = new T.ExtrudeGeometry(shape,{
      depth:.005,bevelThickness:.0025,bevelSize:.0025,bevelSegments:2
    });
    const mesh = new T.Mesh(geo,material);
    mesh.position.z = z;
    mesh.castShadow = true;
    parent.add(mesh);
  }
  const clasp = mount(0);
  plate(clasp,.074,.053,.019,-.009,recess);
  plate(clasp,.069,.049,.018,0,brass);
  plate(clasp,.057,.037,.014,.007,recess);
  plate(clasp,.034,.033,.031,.012,brass);
  plate(clasp,.021,.020,.019,.019,enamel);
  for (const side of [-1,1]) {
    rivet(clasp,.047*side,0,.015,.006);
    const keeper = mount(side*.38);
    const loop = new T.Mesh(new RoundedBoxGeometry(.031,.107,.032,3,.006),recess);
    keeper.add(loop);
    for (const y of [-.036,.036]) rivet(keeper,0,y,.016,.006);
    for (const angle of [.65,1.13,1.6,2.08,2.57]) {
      const holder = mount(side*angle);
      rivet(holder,0,0,0,.009);
    }
  }
  const kit = beltKit(mount(-.72),index,brass,recess,enamel);
  function update(phase,effort) {
    kit.rotation.z = -.08 + effort*.13*Math.sin(phase-.5);
    kit.rotation.x = -.14 - effort*(.14+.10*Math.sin(2*phase-.8));
    waist.position.setScalar(0);
    right.setScalar(0);
    front.setScalar(0);
    for (const {x,z,read} of anchors) {
      const p = read();
      waist.position.addScaledVector(p,1/anchors.length);
      right.addScaledVector(p,2*x/anchors.length);
      front.addScaledVector(p,2*z/anchors.length);
    }
    // An oval waist is broader than the first harmonic of its radial
    // samples. Keep the leather close to its cut size between poses.
    radius.set(.8*[.293,.279,.263,.257][index]+.2*(right.length()+.044),
               .8*[.224,.217,.210,.208][index]+.2*(front.length()+.018));
    right.normalize();
    up.crossVectors(front,right).normalize();
    front.crossVectors(right,up).normalize();
    waist.quaternion.setFromRotationMatrix(axes.makeBasis(right,up,front));
    waist.updateWorldMatrix(true,false);
    inverse.copy(waist.matrixWorld).invert();
    for (let i=0;i<=count;i++) {
      const a = i*2*Math.PI/count;
      profile.forEach(([y,d],j)=>{
        positions.setXYZ(i*profile.length+j,(radius.x+d)*Math.sin(a),y,(radius.y+d)*Math.cos(a));
      });
    }
    positions.needsUpdate = true;
    geometry.computeVertexNormals();
    for (const {holder,angle} of fittings) {
      const x = Math.sin(angle), z = Math.cos(angle);
      holder.position.set((radius.x+.020)*x,0,(radius.y+.020)*z);
      holder.rotation.y = Math.atan2(x*radius.y,z*radius.x);
    }
  }
  return {update,inverse,radius};
}

function piece(parent,geometry,material,x,y,z) {
  const part = new T.Mesh(geometry,material);
  part.position.set(x,y,z);
  part.castShadow = part.receiveShadow = true;
  parent.add(part);
  return part;
}

function beltKit(holder,index,metal,leather,dye) {
  const bag = new T.Group();
  bag.position.set(0,.032,.009);
  holder.add(bag);
  const box = (x,y,z,w,h,d,m,r=.005)=>piece(bag,new RoundedBoxGeometry(w,h,d,2,r),m,x,y,z);
  const loop = (x,y,z,r,t)=>piece(bag,new T.TorusGeometry(r,t,8,28),metal,x,y,z);
  const disk = (x,y,z,r,m)=>piece(bag,new T.CylinderGeometry(r,r,.009,24),m,x,y,z).rotateX(Math.PI/2);
  const tan = new T.MeshStandardMaterial({color:0x994b22,roughness:.8});
  box(0,-.037,0,.044,.085,.02,leather);
  disk(0,-.014,.012,.008,metal);
  if (index===0) {
    box(0,-.104,.022,.141,.126,.064,leather,.024);
    box(0,-.109,.033,.134,.107,.056,tan,.021);
    box(0,-.076,.058,.143,.066,.023,leather,.013);
    box(0,-.081,.071,.031,.093,.012,tan);
    box(0,-.103,.081,.029,.029,.009,metal).rotation.z=Math.PI/4;
    disk(0,-.103,.088,.007,dye);
    for(const side of [-1,1]) for(let j=0;j<3;j++)
      box(side*(.026+.015*j),-.098,.071,.009,.003,.003,metal,.001);
  } else if (index===1) {
    // Three stamped, overlapping plates on the smith's leather apron.
    box(0,-.102,.014,.134,.15,.032,leather,.012);
    for(let j=0;j<3;j++){
      const y=-.141+j*.044, z=.036+j*.009;
      box(0,y,z,.126+j*.007,.058,.016,dye);
      box(0,y-.021,z+.01,.118+j*.007,.006,.005,metal);
      for(const side of [-1,1]) disk(.047*side,y+.006,z+.01,.006,metal);
    }
  } else if (index===2) {
    box(0,-.083,.014,.134,.106,.025,leather,.01);
    for(const side of [-1,1]){
      const x=side*.034;
      const glaze=new T.MeshStandardMaterial({color:side<0?0x248278:0xc97a26,roughness:.24});
      piece(bag,new T.LatheGeometry([[0,-.05],[.022,-.049],[.03,-.034],[.03,.016],[.016,.031],[.016,.05],[0,.05]].map(p=>new T.Vector2(...p)),16),glaze,x,-.098,.043);
      piece(bag,new T.CylinderGeometry(.014,.012,.02,10),tan,x,-.043,.043);
      for(const [y,r,m] of [[-.054,.019,metal],[-.107,.032,leather],[-.116,.032,metal]])
        piece(bag,new T.CylinderGeometry(r,r,m===metal?.007:.016,16),m,x,y,.043);
    }
  } else {
    loop(0,-.045,.026,.019,.005);
    disk(0,-.115,.022,.063,leather);
    disk(0,-.115,.031,.054,dye);
    loop(0,-.115,.038,.054,.006);
    for(let j=0;j<8;j++){
      const a=j*Math.PI/4;
      box(.04*Math.sin(a),-.115+.04*Math.cos(a),.039,.005,j%2?.009:.014,.004,metal,.001).rotation.z=-a;
    }
    for(const side of [-1,1]){
      const needle=piece(bag,new T.ConeGeometry(.012,.04,4),side===1?metal:tan,-side*.009,-.115+side*.017,.043);
      needle.rotation.z=.48+(side<0?Math.PI:0);
    }
    disk(0,-.115,.05,.007,metal);
  }
  return bag;
}
