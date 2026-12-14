import * as T from 'three';
export { shoulderHide, blendShoulderLight };

const faces = ['happy','topknot','oldsly','blond'];

// Build the shading normal in the moving chest frame. Where two surfaces
// meet, their skinned points agree even when their bind poses differ.
function blendShoulderLight(shader,skeleton,lining=false){
  const joint=name=>skeleton.bones.findIndex(b=>b.name===name);
  shader.uniforms.chestJoint={value:joint('spine_03')};
  shader.uniforms.strapBones={value:new T.Vector4(joint('clavicle_l'),joint('upperarm_l'),joint('clavicle_r'),joint('upperarm_r'))};
  const vary='varying float shoulderMix; varying vec3 coatNormal; varying vec3 hideRest; varying vec3 strapPoint;\n';
  shader.vertexShader='uniform float chestJoint; uniform vec4 strapBones;\n'+vary+shader.vertexShader.replace('#include <skinning_vertex>',`
    #include <skinning_vertex>
    hideRest=position;
    mat4 chestPose=bindMatrixInverse*getBoneMatrix(chestJoint)*bindMatrix;
    vec3 localCoat=(inverse(chestPose)*vec4(transformed,1.)).xyz;
    // Project the entire strap through one moving shoulder frame. Even at
    // a sleeve seam, both sides of the seam agree on the stitch position.
    vec2 joints=position.x<0.?strapBones.zw:strapBones.xy;
    mat4 strapPose=bindMatrixInverse*(.82*getBoneMatrix(joints.x)+.18*getBoneMatrix(joints.y))*bindMatrix;
    strapPoint=(inverse(strapPose)*vec4(transformed,1.)).xyz;
    vec3 dome=vec3(.39*localCoat.x,max(.025,localCoat.y-.732),localCoat.z+.042);
    coatNormal=normalMatrix*mat3(chestPose)*dome;
    shoulderMix=${lining?'armored==1.?1.:0.':'1.'};
    shoulderMix*=smoothstep(.711,.803,localCoat.y)*(1.-smoothstep(.338,.42,abs(localCoat.x)));
  `);
  shader.fragmentShader=vary+shader.fragmentShader.replace('#include <normal_fragment_maps>',`
    #include <normal_fragment_maps>
    normal=normalize(mix(normal,normalize(coatNormal),shoulderMix));
  `).replace('#include <color_fragment>',`
    vec3 unshadedLeather=diffuseColor.rgb;
    #include <color_fragment>
    diffuseColor.rgb=mix(diffuseColor.rgb,unshadedLeather,shoulderMix);
  `).replace('#include <opaque_fragment>',`
    // Blend the different source materials into one matte finish across
    // the join, keeping the sculpted chest and sleeve trim below it.
    float chestEdge=hideRest.y-.625-.43*min(abs(hideRest.x),.29);
    float joinWeight=shoulderMix*smoothstep(.038,.062,chestEdge);
    if(joinWeight>0.){
      vec3 worldN=inverseTransformDirection(normalize(coatNormal),viewMatrix);
      float keyLight=max(dot(worldN,normalize(vec3(-3.,6.,5.))),0.);
      float fillLight=max(dot(worldN,normalize(vec3(3.,2.5,3.))),0.);
      vec3 hideLight=vec3(.44,.40,.37)+keyLight*vec3(.79,.68,.57)+fillLight*vec3(.20,.24,.32);
      outgoingLight=mix(outgoingLight,shoulderLeather(hideRest,hideDye,strapPoint)*hideLight,.94*joinWeight);
    }
    #include <opaque_fragment>
  `);
}
// All three visible surfaces use the same hide, strap path, and stitch phase.
// The sleeve and chest borders are applied separately below the shoulders.
const shoulderHide=`
vec3 shoulderLeather(vec3 p, vec3 tint, vec3 path){
  float grain=fract(sin(dot(floor(p*580.),vec3(13.7,72.1,41.5)))*4375.);
  float worn=.5+.25*sin(p.x*73.+sin(p.z*57.))*cos(p.y*58.)+.25*sin(dot(p,vec3(21.,34.,28.)));
  float nap=.69+.46*grain+.21*worn+.06*sin(p.z*118.+sin(p.y*97.));
  float strap=abs(abs(path.x)+.15*path.z-.285);
  vec3 base=mix(tint,vec3(.083,.028,.011),1.-smoothstep(.024,.027,strap));
  float edge=1.-smoothstep(.001,.0026,abs(strap-.020));
  float stitch=edge*smoothstep(-.25,.25,sin(53.*atan(path.z+.042,path.y-.746)));
  float stud=length(vec2(strap,path.y-.806));
  float brass=1.-smoothstep(.007,.009,stud);
  return base*nap+vec3(.51,.265,.075)*(.83*stitch+brass)*(.76+.35*grain);
}`;

// Signed curvature at each vertex. Raised rims catch light, seams collect
// grime. Use bind positions so wear stays on the same plate during a stride.
function relief(geometry) {
  const {position:p,normal:n} = geometry.attributes;
  const sum = new Float32Array(p.count), weight = new Float32Array(p.count);
  const indices = geometry.index.array;
  const point = new T.Vector3(), normal = new T.Vector3(), other = new T.Vector3();
  for(let i=0;i<indices.length;i+=3) for(let j=0;j<3;j++){
    const a=indices[i+j], b=indices[i+(j+1)%3];
    point.fromBufferAttribute(p,a).sub(other.fromBufferAttribute(p,b));
    const length=point.length();
    if(length<.00001) continue;
    const bend=point.dot(normal.fromBufferAttribute(n,a).sub(other.fromBufferAttribute(n,b)))/length;
    sum[a]+=bend;
    sum[b]+=bend;
    weight[a]++;
    weight[b]++;
  }
  for(let i=0;i<p.count;i++) sum[i]=Math.tanh(3*sum[i]/Math.max(1,weight[i]));
  geometry.setAttribute('relief',new T.BufferAttribute(sum,1));
}

// Vegetable-tanned edges remain visible where the dyed hide is cut.
const dyes=[0x184546,0x591922,0x273e2c,0x1e3553];
function finish(mesh,tier,index,skeleton) {
  const mat=mesh.material.clone(), name=mat.name;
  const leather=name.includes('leather');
  const trim=/rivet|brass|medal|knot/.test(name);
  const metal=trim || /plate|hammered/.test(name);
  const bronze=tier==='bronze';
  const kind=mesh.userData.piece;
  const hide=tier==='leather';
  const shade=leather ? [.68,.75,.64] : trim ? [1.24,1.03,.72] :
    metal ? (bronze ? [.87,.83,.66] : [.92,.84,.74]) : [1,.94,.86];
  mat.color.multiply(new T.Color(...shade));
  mat.metalness=trim?.66:metal?(bronze?.61:.53):leather?0:mat.metalness;
  mat.roughness=trim?.37:metal?(bronze?.46:.54):leather?.97:.83;
  if(mat.normalMap) mat.normalScale.multiplyScalar(leather?.52:.86);
  if(hide && leather){
    mat.roughnessMap=null;
    mat.metalnessMap=null;
    mat.envMapIntensity=.08;
    if(kind==='armor_chest_leather') mat.aoMap=null;
  }
  if(!mesh.geometry.attributes.relief) relief(mesh.geometry);
  mat.customProgramCacheKey=()=>tier+'_'+name+'_'+kind;
  mat.onBeforeCompile=shader=>{
    if(hide && kind==='armor_chest_leather') blendShoulderLight(shader,skeleton);
    shader.uniforms.hideDye={value:new T.Color(dyes[index])};
    const vary='varying vec3 armorPoint; varying float edgeWear;\n';
    shader.vertexShader=vary+'attribute float relief;\n'+shader.vertexShader.replace('#include <begin_vertex>',
      '#include <begin_vertex>\n armorPoint=position; edgeWear=relief;');
    shader.fragmentShader=shoulderHide+'\nuniform vec3 hideDye;\n'+vary+shader.fragmentShader.replace('#include <map_fragment>',`
      #include <map_fragment>
      vec3 q=armorPoint;
      float ax=abs(q.x);
      float grain=fract(sin(dot(floor(q*610.),vec3(13.7,72.1,41.5)))*4375.);
      float stain=.5+.25*sin(q.x*73.+sin(q.z*57.))*cos(q.y*58.)+.25*sin(dot(q,vec3(21.,34.,28.)));
      float dirt=(1.-smoothstep(.0,.24,q.y))*(.15+.38*stain);
      float ridge=max(edgeWear,0.);
      float seam=max(-edgeWear,0.);
      diffuseColor.rgb *= (1.-.42*seam)*(1.-dirt)*(.88+.16*stain+.12*grain);
      ${hide && leather ? `
        // Dark saddle leather, waxed binding and opposing saddle stitches.
        float tone=dot(diffuseColor.rgb,vec3(.32,.55,.13));
        // Suede nap, mottled dye and a darker reinforced lower panel.
        float tooth=sin(q.x*370.+sin(137.*q.z))*sin(q.y*428.+sin(q.z*192.));
        float wear=smoothstep(.54,.95,stain+.1*grain);
        tone=pow(max(.0002,tone),.91)*(.7+.19*grain+.075*tooth+.19*wear);
        // Cut dyed panels in bind space so the borders bend with the hide.
        vec3 russet=vec3(1.64,.43,.18)*tone;
        vec3 field=hideDye*clamp(.48+tone*7.,.54,1.92);
        vec3 brass=vec3(.68,.36,.105)*(.62+.32*grain+.22*wear);
        vec3 binding=vec3(.026,.012,.009)*(.8+tone*3.);
        ${kind==='armor_chest_leather'?`
          float v=q.y-.625-.43*min(ax,.29);
          float skirt=.441-q.y-.085*ax;
          float dyed=max(v,skirt);
          diffuseColor.rgb=mix(russet,field,smoothstep(-.003,.003,dyed));
          float track=dyed-.022;
          float zig=.010*(4.*abs(fract((ax+.38*abs(q.z))*18.)-.5)-1.);
          float line=min(abs(abs(track)-.016),abs(track-zig));
          diffuseColor.rgb=mix(diffuseColor.rgb,binding,1.-smoothstep(.018,.022,abs(track)));
          diffuseColor.rgb=mix(diffuseColor.rgb,brass,1.-smoothstep(.001,.003,line));
          float belt=abs(q.y-.482);
          diffuseColor.rgb=mix(diffuseColor.rgb,binding,1.-smoothstep(.038,.044,belt));
          diffuseColor.rgb+=brass*(1.-smoothstep(.001,.003,abs(belt-.031)))*step(.0,cos(310.*(q.x+q.z)));
          float sleeve=ax+.26*(.80-q.y);
          float rim=abs(sleeve-.393);
          diffuseColor.rgb=mix(diffuseColor.rgb,russet,smoothstep(.367,.374,sleeve));
          diffuseColor.rgb=mix(diffuseColor.rgb,brass,1.-smoothstep(.001,.003,abs(rim-.015)));
          diffuseColor.rgb+=brass*.46*(1.-smoothstep(.001,.003,abs(rim-.007)))*step(.08,sin(290.*(q.z+q.y)));
          float dart=abs(ax-.17-.044*sin(10.*q.y));
          float seamFade=1.-smoothstep(.68,.736,q.y);
          diffuseColor.rgb*=1.-.38*seamFade*(1.-smoothstep(.003,.009,dart));
          diffuseColor.rgb+=brass*.44*seamFade*(1.-smoothstep(.001,.0028,abs(dart-.01)))*step(0.,sin(q.y*365.));
        `:kind==='armor_head_leather'?`
          float band=q.y-1.153+.30*ax;
          float stripe=abs(ax-.024);
          diffuseColor.rgb=mix(russet,field,smoothstep(-.004,.002,band));
          diffuseColor.rgb=mix(diffuseColor.rgb,binding,1.-smoothstep(.012,.016,abs(band)));
          float knot=abs(abs(band)-.009);
          float notch=abs(band-.007*(4.*abs(fract((ax+q.z*.37)*23.)-.5)-1.));
          diffuseColor.rgb=mix(diffuseColor.rgb,brass,1.-smoothstep(.0008,.002,min(knot,notch)));
          if(band>.01){
            diffuseColor.rgb=mix(diffuseColor.rgb,binding,1.-smoothstep(.021,.026,ax));
            diffuseColor.rgb+=brass*(1.-smoothstep(.001,.0025,stripe));
          }
        `:`
          float toe=q.z-.115+.26*(q.y-.06);
          diffuseColor.rgb=mix(russet,field,smoothstep(.107,.125,q.y));
          diffuseColor.rgb=mix(diffuseColor.rgb,binding,max(smoothstep(-.004,.004,toe),1.-smoothstep(.018,.029,q.y)));
          diffuseColor.rgb+=brass*(1.-smoothstep(.001,.003,abs(toe+.01)))*step(.0,cos(q.x*390.));
        `}
        diffuseColor.rgb*=.87+.17*grain+.09*stain;
        ${kind==='armor_chest_leather'?`
          float coverage=smoothstep(.035,.060,v)*(1.-smoothstep(.345,.375,sleeve));
          diffuseColor.rgb=mix(diffuseColor.rgb,shoulderLeather(q,hideDye,strapPoint),coverage);
        `:''}
      ` : ''}
      ${metal ? `
        float pits=smoothstep(.76,.94,stain+.18*grain);
        vec3 oxide=${bronze?'vec3(.031,.132,.107)':'vec3(.072,.028,.014)'};
        diffuseColor.rgb=mix(diffuseColor.rgb,oxide,clamp((pits*.48+seam*.55)*(1.-ridge),0.,.72));
        diffuseColor.rgb+=vec3(1.,.73,.42)*ridge*(.06+.14*grain);
        ${!trim && !hide ? `
          // Cut channels with burnished edging around the brow, bracers,
          // outer breast and the overlapping lower plates.
          float along=q.x+q.z*.7;
          float d=${kind==='armor_head_plate'?'q.y-1.162':
            kind.includes('gauntlet')?'ax-.582':
            kind==='armor_chest_plate'?'min(abs(q.y-.417),abs(q.y-.657-.37*ax))':
            kind==='armor_legs_plate'?'q.y-.286':'q.y-.113'};
          ${kind.includes('gauntlet')?'along=q.y+q.z;':''}
          float border=1.-smoothstep(.015,.019,abs(d));
          float lattice=abs(fract(along*20.)-.5)*.039-.00975;
          float cut=min(abs(abs(d)-.014),abs(d-lattice));
          ${bronze?'cut=min(cut,abs(d+lattice));':''}
          float inlay=1.-smoothstep(.001,.003,cut);
          diffuseColor.rgb=mix(diffuseColor.rgb, ${bronze?'vec3(.012,.067,.061)':'vec3(.067,.022,.014)'},border*.86);
          diffuseColor.rgb=mix(diffuseColor.rgb,vec3(.8,.47,.16)*(.72+.35*grain),inlay);
        ` : ''}
      ` : leather ? `
        diffuseColor.rgb+=vec3(.14,.068,.026)*ridge*(.4+.6*grain);
        diffuseColor.rgb *= .96+.06*sin(410.*q.y+4.*sin(80.*q.x)+6.*stain);
      ` : ''}
    `);
  };
  return mat;
}

// The two shorter hair rigs omit fourteen braid bones, shifting the
// leg indices. Share the plate geometry but map joints by name.
function armorSkeleton(model,reference) {
  const bones=model.parts.find(m=>m.name==='body_shirt').skeleton;
  const order=reference.parts.find(m=>m.name==='body_shirt').skeleton.bones.map(b=>{
    const i=bones.bones.findIndex(other=>other.name===b.name);
    return i>=0?i:bones.bones.findIndex(other=>other.name==='Head_even');
  });
  return new T.Skeleton(order.map(i=>bones.bones[i]),order.map(i=>bones.boneInverses[i]));
}

// Set the clasp into the existing waist strap. All its layers inherit
// one skin weight tuple so the cut stone stays rigid as the belly bends.
function clasp(items,tier,index) {
  const hide=tier==='leather', bronze=tier==='bronze';
  const {part}=items.find(({part})=>part.name===(hide?'armor_chest_leather':'armor_chest_belt'));
  const {position,skinIndex,skinWeight}=part.geometry.attributes;
  const center=new T.Vector3(0,hide?.477:.557,hide?.224:.24);
  const v=new T.Vector3();
  let near=0,dist=Infinity;
  for(let i=0;i<position.count;i++){
    const d=v.fromBufferAttribute(position,i).distanceToSquared(center);
    if(d<dist) {near=i;dist=d;}
  }
  const metal=new T.MeshStandardMaterial({color:bronze?0xe4b869:hide?0xc19358:0xe49864,metalness:.63,roughness:.41});
  const enamel=new T.MeshStandardMaterial({color:bronze?0x124c43:0x361d19,roughness:.58});
  const stone=new T.MeshStandardMaterial({color:[0x309c96,0xc94729,0x83a662,0x498ec3][index],roughness:.26});
  function mount(g,mat,z) {
    g.translate(center.x,center.y,center.z+z);
    for(const attr of [skinIndex,skinWeight]){
      const Key=attr.array.constructor;
      const data=new Key(g.attributes.position.count*4);
      const tuple=attr.array.subarray(near*4,near*4+4);
      for(let i=0;i<data.length;i+=4) data.set(tuple,i);
      g.setAttribute(attr===skinIndex?'skinIndex':'skinWeight',new T.BufferAttribute(data,4,attr.normalized));
    }
    const mesh=new T.SkinnedMesh(g,mat);
    mesh.name='Clasp';
    mesh.frustumCulled=false;
    mesh.castShadow=true;
    part.parent.add(mesh);
    mesh.bind(part.skeleton,part.bindMatrix);
    items.push({part:mesh,revised:mat,extra:true});
  }
  function plate(sides,r,w,mat,z){
    const g=new T.CylinderGeometry(r,r+.002,.009,sides);
    g.rotateX(Math.PI/2);
    if(sides===8) g.rotateZ(Math.PI/8);
    mount(g.scale(w,1,1),mat,z);
  }
  if(hide){
    // Short layered buckle tongue with a stamped mountain mark.
    const dyed=new T.MeshStandardMaterial({color:dyes[index],roughness:.92});
    for(const [inset,material] of [[0,enamel],[.008,dyed]]){
      const w=.059-inset;
      const outline=new T.Shape();
      outline.moveTo(-w,0);
      outline.lineTo(w,0);
      outline.lineTo(w*.84,-.100+inset);
      outline.lineTo(0,-.135+inset);
      outline.lineTo(-w*.84,-.100+inset);
      outline.closePath();
      const tab=new T.ExtrudeGeometry(outline,{depth:.005,bevelThickness:.002,bevelSize:.002,bevelSegments:2});
      mount(tab.rotateX(-.105),material,-.007+inset);
    }
    for(const sign of [-1,1]){
      for(const [length,y] of [[.047,-.072],[.029,-.094]]){
        const bar=new T.BoxGeometry(length,.006,.004);
        mount(bar.rotateZ(-sign*.79).translate(sign*length*.35,y,0),metal,.011-y*.105);
      }
      mount(new T.SphereGeometry(.005,8,6).translate(sign*.037,-.047,0),metal,.013);
    }
  }
  if(bronze){
    // Three articulated-looking pointed faulds with green recessed
    // fields. Their sloped faces follow the front of the existing skirt.
    for(let j=2;j>=0;j--){
      const y=-.066-j*.052, depth=.025+j*.015;
      for(const [inset,material] of [[0,metal],[.009,enamel]]){
        const width=.071-.008*j-inset;
        const path=new T.Shape();
        path.moveTo(-width,.034-inset);
        path.lineTo(width,.034-inset);
        path.lineTo(width*.87,-.01);
        path.lineTo(0,-.05+inset);
        path.lineTo(-width*.87,-.01);
        path.closePath();
        const g=new T.ExtrudeGeometry(path,{depth:.006,bevelThickness:.002,bevelSize:.002,bevelSegments:2});
        g.rotateX(-.32).translate(0,y,0);
        mount(g,material,depth+inset*.77);
      }
      const stud=new T.OctahedronGeometry(.013);
      stud.scale(1,1.3,.57).translate(0,y-.006,0);
      mount(stud,metal,depth+.019);
    }
  }
  plate(8,.046,1.48,metal,0);
  plate(8,.038,1.51,enamel,.007);
  plate(bronze?6:4,.032,1.13,metal,.014);
  mount(new T.OctahedronGeometry(.022).scale(1,1,.52),stone,.021);
  for(const x of [-.045,.045]) mount(new T.SphereGeometry(.005,10,6).translate(x,0,0),metal,.014);
}

// Ginger's current painted face uses a different UV atlas from the
// legacy cap mesh. Keep his own face, tuck the crown inside the lining,
// and leave the jaw, eyes and animated front braids alone.
function gingerCap(head,tier) {
  const g=head.geometry.clone(), p=g.attributes.position;

  g.deleteAttribute('color');
  const smooth=T.MathUtils.smoothstep;
  const {skinIndex,skinWeight}=g.attributes;
  const skull=head.skeleton.bones.findIndex(b=>b.name==='Head_even');
  for(let i=0;i<p.count;i++){
    const x=p.getX(i),y=p.getY(i),z=p.getZ(i);
    const backHair=head.skeleton.bones[skinIndex.getX(i)].name.startsWith('hair_back');
    if(backHair && (tier!=='leather'||y>.98)){
      const h=tier==='leather'?y:1.038+.17*(y-1.);
      p.setXYZ(i,x*.72,h,-.136);
      skinIndex.setXYZW(i,skull,0,0,0);
      skinWeight.setXYZW(i,1,0,0,0);
      g.morphAttributes.position[0].setXYZ(i,0,0,0);
      continue;
    }
    const crown=smooth(y,1.105,1.154);
    const rear=smooth(-z,.055,.145)*smooth(y,.83,.995);
    const side=smooth(Math.abs(x),.12,.185)*smooth(y,.97,1.085);
    const gather=Math.max(crown,rear,side);
    const radius=tier==='leather'?.107:(z<-.04?.099:.144);
    const k=1-gather*Math.max(0,1-radius/Math.max(.001,Math.hypot(x,z+.052)));
    const top=Math.max(0,y-1.114);
    if(z<-.055 && y>.98) g.morphAttributes.position[0].setXYZ(i,0,0,0);
    const beard=(1-smooth(y,.79,.98))*smooth(z,.08,.18);
    p.setXYZ(i,x*k,y-top*(tier==='leather'?.75:.38),
      (z+.052)*k-.052+beard*(tier==='leather'?.009:.037));
  }
  g.computeVertexNormals();
  return g;
}

// Plate edges and studs share the glove's joint weights. Reduce the
// flared bell at the wrist and seat each finger segment on its own liner.
function fitGloves(scene,skeleton) {
  const glove=scene.children.find(m=>m.userData.piece==='armor_chest_gauntlet_glove');
  if(!glove) return;
  const liner=glove.geometry.attributes;
  const groups=new Map(), p=new T.Vector3(), q=new T.Vector3();
  for(let i=0;i<liner.position.count;i++){
    const id=liner.skinIndex.getX(i);
    if(!groups.has(id)) groups.set(id,[]);
    groups.get(id).push(i);
  }
  for(const mesh of scene.children){
    if(!mesh.userData.piece.startsWith('armor_chest_gauntlet_') || mesh===glove) continue;
    if(!mesh.geometry.attributes.relief) relief(mesh.geometry);
    const fitted=mesh.geometry.clone(), attr=fitted.attributes;
    for(let i=0;i<attr.position.count;i++){
      const id=attr.skinIndex.getX(i), candidates=groups.get(id);
      if(!candidates) continue;
      const name=skeleton.bones[id].name;
      p.fromBufferAttribute(attr.position,i);
      if(name.startsWith('lowerarm')){
        const k=1-.35*T.MathUtils.smoothstep(Math.abs(p.x),.595,.72);
        p.y=.774+(p.y-.774)*k;
        p.z=-.035+(p.z+.035)*k;
      } else if(!name.startsWith('upperarm')){
        let near=0,best=Infinity;
        for(const j of candidates){
          const d=q.fromBufferAttribute(liner.position,j).distanceToSquared(p);
          if(d<best){near=j;best=d;}
        }
        q.fromBufferAttribute(liner.position,near);
        const distance=Math.sqrt(best);
        const clearance=name.startsWith('hand_')?.006:.0035;
        if(distance>clearance) p.lerp(q,.87*(1-clearance/distance));
        for(const key of ['skinIndex','skinWeight']) attr[key].copyAt(i,liner[key],near);
      }
      attr.position.setXYZ(i,p.x,p.y,p.z);
    }
    fitted.computeVertexNormals();
    mesh.userData.fitted=fitted;
  }
}

// A fitted insert inherits the helmet's joint, including its even scale.
function helmetDetails(items,tier,index) {
  const hide=tier==='leather';
  if(tier==='copper') return;
  const {part}=items.find(({part})=>part.name===(hide?'armor_head_leather':'armor_head_band'));
  const bone=part.skeleton.bones.findIndex(b=>b.name==='Head_even');
  function add(g,m) {
    const count=g.attributes.position.count;
    const ids=new Uint16Array(4*count),w=new Float32Array(4*count);
    for(let k=0;k<count;k++){ids[4*k]=bone;w[4*k]=1;}
    g.setAttribute('skinIndex',new T.BufferAttribute(ids,4));
    g.setAttribute('skinWeight',new T.BufferAttribute(w,4));
    const mesh=new T.SkinnedMesh(g,m);
    mesh.frustumCulled=false;
    mesh.name='armor_head_insert';
    mesh.castShadow=mesh.receiveShadow=true;
    part.parent.add(mesh);
    mesh.bind(part.skeleton,part.bindMatrix);
    items.push({part:mesh,revised:m,extra:true});
  }
  const finish=(color,metalness,roughness)=>new T.MeshStandardMaterial({color,metalness,roughness,side:T.DoubleSide});
  if(hide){
    // A small hammered maker's seal seated in the forehead strap.
    const brass=finish(0xc08b49,.55,.48);
    const dark=finish(0x341d16,.05,.81);
    const seal=(r,z,m)=>add(new T.CylinderGeometry(r,r+.002,.008,8)
      .rotateX(Math.PI/2).rotateZ(Math.PI/8).rotateX(-.36).translate(0,1.173,z),m);
    seal(.024,.108,brass);
    seal(.018,.114,dark);
    add(new T.OctahedronGeometry(.013).scale(.82,1,.5).translate(0,1.175,.121),brass);
    if(index!==3) return;
    // Curve the existing leather and fleece around the nape. Close
    // the braid channel with a soft lining inside the rolled edge.
    for(const item of items) {
      if(!/^armor_head_(leather|fleece|brass)/.test(item.part.name)) continue;
      const g=item.original.clone(),p=g.attributes.position;
      for(let i=0;i<p.count;i++){
        const z=p.getZ(i), x=p.getX(i), y=p.getY(i);
        const tuck=T.MathUtils.smoothstep(-z,.125,.23)*(1-T.MathUtils.smoothstep(y,1.04,1.16));
        p.setZ(i,z+tuck*(.057-.02*Math.abs(x)));
      }
      g.computeVertexNormals();
      item.fitted=g;
    }
    const lining=new T.SphereGeometry(1,28,16);
    lining.scale(.122,.06,.062).translate(0,1.06,-.123);
    add(lining,finish(0x603c22,0,.98));
    const path=Array.from({length:21},(_,k)=>{
      const u=k/10-1;
      return new T.Vector3(.121*u,1.011+.016*u*u,-.181+.036*u*u);
    });
    add(new T.TubeGeometry(new T.CatmullRomCurve3(path),24,.012,8,false),finish(0xe1c18b,0,.96));
    return;
  }
  // Bronze has a fluted, swept crest with overlapping enamel leaves.
  const gold=finish(0xcd9640,.63,.4), enamel=finish(0x154940,.4,.5);
  for(let i=0;i<9;i++){
    const a=-.83+i*.211;
    const y=1.099+.174*Math.cos(a), z=-.033-.17*Math.sin(a);
    const height=.041+.042*Math.sin(Math.PI*(i+1)/10);
    const blade=new T.OctahedronGeometry(1,0);
    blade.scale(.027,height,.046).rotateX(-a-.38).translate(0,y,z);
    add(blade,gold);
    const inset=new T.OctahedronGeometry(1,0);
    inset.scale(.028,height*.76,.039).rotateX(-a-.38).translate(0,y+.003,z);
    add(inset,enamel);
  }
}

// Flexible mail gussets bridge the breastplate and upper arm. Weight
// the inside to the spine and the outside to the moving sleeve.
function mailSleeves(items,shirt,tier) {
  const skeleton=shirt.skeleton;
  const joint=name=>skeleton.bones.findIndex(b=>b.name===name);
  const mail=new T.MeshStandardMaterial({
    color:tier==='bronze'?0x897c58:0x846e57,metalness:.46,roughness:.65,side:T.DoubleSide
  });
  mail.onBeforeCompile=shader=>{
    shader.vertexShader='varying vec2 mailUV;\n'+shader.vertexShader.replace('#include <begin_vertex>',
      '#include <begin_vertex>\n mailUV=uv;');
    shader.fragmentShader='varying vec2 mailUV;\n'+shader.fragmentShader.replace('#include <map_fragment>',`
      #include <map_fragment>
      vec2 link=mailUV*vec2(41.,17.);
      link.x+=.5*mod(floor(link.y),2.);
      vec2 d=fract(link)-.5;
      float ring=1.-smoothstep(.055,.14,abs(length(d)-.35));
      diffuseColor.rgb*=.125+ring*(.75+d.y);
    `);
  };
  for(const sign of [-1,1]){
    const g=new T.PlaneGeometry(1,1,40,16), p=g.attributes.position;
    const ids=new Uint16Array(p.count*4),w=new Float32Array(p.count*4);
    const arm=joint(sign<0?'upperarm_r':'upperarm_l'), spine=joint('spine_03');
    for(let i=0;i<p.count;i++){
      const a=2*Math.PI*(p.getX(i)+.5), t=p.getY(i)+.5;
      const radius=.142-.035*t+.002*Math.cos(t*47.);
      p.setXYZ(i,sign*(.19+.28*t),.772+radius*.89*Math.sin(a),-.039+radius*Math.cos(a));
      const f=T.MathUtils.smoothstep(t,.02,.68);
      ids[i*4]=spine; ids[i*4+1]=arm;
      w[i*4]=1-f; w[i*4+1]=f;
    }
    g.setAttribute('skinIndex',new T.BufferAttribute(ids,4));
    g.setAttribute('skinWeight',new T.BufferAttribute(w,4));
    g.computeVertexNormals();
    const part=new T.SkinnedMesh(g,mail);
    part.name='Mail sleeve';
    part.frustumCulled=false;
    part.castShadow=part.receiveShadow=true;
    shirt.parent.add(part);
    part.bind(skeleton,shirt.bindMatrix);
    items.push({part,revised:mail,extra:true});
  }
}

// Ginger's three locks swing into the breast as the torso pitches.
// Use the same extra shape for the hair and ties, before bone motion.
function beardClearance(g){
  const p=g.attributes.position, delta=new T.BufferAttribute(new Float32Array(p.count*3),3);
  for(let i=0;i<p.count;i++){
    const smooth=T.MathUtils.smoothstep, y=p.getY(i), z=p.getZ(i);
    const front=smooth(z,.09,.185)*(1-smooth(y,.815,.943));
    // Outer roots sit further back than the centre braid and pass
    // beside a rising shoulder during the forward swing.
    const side=smooth(Math.abs(p.getX(i)),.09,.155)*smooth(z,.028,.115)
      *smooth(y,.765,.855)*(1-smooth(y,.908,.974));
    delta.setXYZ(i,0,.012*side,.05*front+.041*side);
  }
  g.morphAttributes.position.push(delta);
  for(const key of ['normal','color']){
    const attrs=g.morphAttributes[key];
    if(attrs?.length) attrs.push(new T.BufferAttribute(new Float32Array(attrs[0].array.length),attrs[0].itemSize));
  }
}

// Wrapped, tapered hide. Rolled rims and diagonal lacing share the arm's
// elbow blend, with the existing wrist cuff left visible at the end.
function leatherSleeves(items,shirt,index){
  const material=new T.MeshStandardMaterial({vertexColors:true,roughness:.82,side:T.DoubleSide});
  const dye=new T.Color(dyes[index]);
  const rim=new T.Color(0x401e15), piping=new T.Color(0xc08b48);
  const rows=[[.505,-.007,rim],[.505,.002,rim],[.509,.004,rim],[.514,.005,piping],
    [.517,.005,piping],[.519,.002,rim],[.524,0,dye],[.539,0,dye],[.555,0,dye],
    [.57,0,dye],[.585,0,dye],[.597,0,dye],[.601,.002,rim],[.603,.004,piping],
    [.606,.004,piping],[.609,.003,rim],[.614,.001,rim],[.614,-.008,rim]];
  const count=48;
  for(const sign of [-1,1]){
    const bone=name=>shirt.skeleton.bones.findIndex(b=>b.name===name+'arm_'+(sign<0?'r':'l'));
    const upper=bone('upper'), lower=bone('lower');
    const verts=[],colors=[],ids=[],weights=[],tri=[];
    rows.forEach(([x,roll,color],j)=>{
      const t=(x-.505)/.109, w=1-.68*(1-t)**1.65;
      for(let k=0;k<count;k++){
        const a=k*2*Math.PI/count, y=Math.cos(a), z=Math.sin(a);
        const rad=roll+.005+.002*Math.sin(6*a+3*t);
        verts.push(sign*x,.775+y*(.067-.014*t+rad),-.039+.004*t+z*(.079-.020*t+rad));
        const lace=j>=6&&j<=11&&((k+2*j)%12===0||(k-2*j+48)%12===0);
        colors.push(...(lace?piping:color).clone().multiplyScalar(.89+.12*Math.sin(7*a+j)).toArray());
        ids.push(upper,lower,0,0);
        weights.push(1-w,w,0,0);
        const h=j*count+k, n=j*count+(k+1)%count;
        if(j)tri.push(h-count,n-count,h,n-count,n,h);
      }
    });
    const g=new T.BufferGeometry();
    g.setIndex(sign>0?tri:tri.reverse());
    g.setAttribute('position',new T.Float32BufferAttribute(verts,3));
    g.setAttribute('color',new T.Float32BufferAttribute(colors,3));
    g.setAttribute('skinIndex',new T.Uint16BufferAttribute(ids,4));
    g.setAttribute('skinWeight',new T.Float32BufferAttribute(weights,4));
    g.computeVertexNormals();
    const part=new T.SkinnedMesh(g,material);
    part.name='Laced bracer';
    part.frustumCulled=false;
    part.castShadow=part.receiveShadow=true;
    shirt.parent.add(part);
    part.bind(shirt.skeleton,shirt.bindMatrix);
    items.push({part,revised:material,extra:true});
  }
}

// The stand collar ends inside the coat, well before either strap.
// Each row specifies half-width, front/back reach, and side/front/back height.
// Both boundaries turn down into the undercoat so a lean cannot expose a rim.
function leatherYoke(items,shirt,index){
  const rows=[
    [.072,.064,.063,.928,.875,.928],
    [.100,.077,.091,.991,.901,1.018],
    [.113,.086,.102,1.003,.904,1.037],
    [.125,.092,.112,1.004,.905,1.038],
    [.137,.101,.120,.997,.901,1.032],
    [.147,.112,.129,.971,.888,1.008],
    [.158,.124,.138,.942,.865,.979],
    [.172,.138,.148,.891,.818,.914],
    [.179,.147,.155,.843,.770,.855]
  ];
  const vertices=[],ids=[],weights=[],uv=[],faces=[],count=96;
  const joint=name=>shirt.skeleton.bones.findIndex(b=>b.name===name);
  const neck=joint('neck_01_even'),spine=joint('spine_03');
  const smooth=T.MathUtils.smoothstep;
  rows.forEach(([width,front,back,sideY,frontY,backY],j)=>{
    for(let k=0;k<count;k++){
      const a=k*Math.PI*2/count, c=Math.cos(a), s=Math.sin(a);
      const x=width*s, z=-.042+c*(c>0?front:back);
      const y=T.MathUtils.lerp(sideY,c>0?frontY:backY,c*c);
      vertices.push(x,y,z);
      uv.push(k/count,j);
      const side=x<0?'r':'l', ax=Math.abs(x);
      const head=.82*(1-smooth(j,2,7));
      const clav=smooth(ax,.031,.238)*(1-head);
      ids.push(neck,spine,joint('clavicle_'+side),0);
      weights.push(head,1-head-clav,clav,0);
      const h=j*count+k,n=j*count+(k+1)%count;
      if(j) faces.push(h-count,h,n-count,n-count,h,n);
    }
  });
  const g=new T.BufferGeometry();
  g.setIndex(faces);
  g.setAttribute('position',new T.Float32BufferAttribute(vertices,3));
  g.setAttribute('uv',new T.Float32BufferAttribute(uv,2));
  g.setAttribute('skinIndex',new T.Uint16BufferAttribute(ids,4));
  g.setAttribute('skinWeight',new T.Float32BufferAttribute(weights,4));
  g.computeVertexNormals();
  const mat=new T.MeshStandardMaterial({color:dyes[index],roughness:.96,side:T.DoubleSide});
  mat.onBeforeCompile=shader=>{
    blendShoulderLight(shader,shirt.skeleton);
    shader.uniforms.hideDye={value:mat.color};
    const varying='uniform vec3 hideDye; varying vec4 hidePoint;\n';
    shader.vertexShader=varying+shader.vertexShader.replace('#include <begin_vertex>',
      '#include <begin_vertex>\n hidePoint=vec4(position,uv.y);');
    shader.fragmentShader=shoulderHide+'\n'+varying+shader.fragmentShader.replace('#include <map_fragment>',`
      #include <map_fragment>
      vec3 p=hidePoint.xyz;
      float row=hidePoint.w;
      diffuseColor.rgb=shoulderLeather(p,mix(vec3(.083,.028,.011),diffuseColor.rgb,smoothstep(4.6,4.85,row)),strapPoint);
      float angle=atan(p.x,p.z+.042);
      float stitch=step(.0,cos(52.*angle))*(1.-smoothstep(.055,.15,abs(row-4.1)));
      diffuseColor.rgb+=vec3(.46,.23,.061)*stitch;
    `);
  };
  const part=new T.SkinnedMesh(g,mat);
  part.name='Leather yoke';
  // The underlying coat already casts this silhouette. A second shadow
  // here prints the hidden overlap edge onto the chest during a bend.
  part.castShadow=false;
  part.receiveShadow=true;
  part.frustumCulled=false;
  shirt.parent.add(part);
  part.bind(shirt.skeleton,shirt.bindMatrix);
  items.push({part,revised:mat,extra:true});
}

function attach(scene,model,index,tier) {
  const shirt=model.parts.find(m=>m.name==='body_shirt');
  const head=model.parts.find(m=>m.name==='body_head');
  const items=[];
  if(index===0) fitGloves(scene,model.armorSkeleton);
  scene.traverse(source=>{
    if(!source.isMesh) return;
    const {face,piece}=source.userData;
    if(face && face!==faces[index]) return;
    const base=face?head.userData.plain.clone():source.material;
    if(face) base.vertexColors=false;
    const geometry=face==='happy'?gingerCap(head,tier):source.geometry;
    if(face==='happy' && tier==='leather') beardClearance(geometry);
    const part=new T.SkinnedMesh(geometry,base);
    part.name=piece;
    part.frustumCulled=false;
    part.castShadow=part.receiveShadow=true;
    shirt.parent.add(part);
    part.bind(face?shirt.skeleton:model.armorSkeleton,shirt.bindMatrix);
    const dyedLeather=!face && tier==='leather' && piece.endsWith('_leather');
    if(!face && !dyedLeather && !source.userData.finish) source.userData.finish=finish(source,tier,index,model.armorSkeleton);
    // Keep the rear cape seat high, but scoop the front below the jaw.
    // The outer roll must meet the continuous leather lining at the top.
    if(tier==='leather' && /^armor_chest_(leather|brass)$/.test(piece) && !source.userData.fitted){
      const fitted=geometry.clone(), p=fitted.attributes.position;
      for(let i=0;i<p.count;i++){
        const x=Math.abs(p.getX(i)), y=p.getY(i);
        const smooth=T.MathUtils.smoothstep, z=p.getZ(i);
        const crown=smooth(y,.767,.913);
        const bib=smooth(z,-.025,.105)*(1-smooth(x,.115,.27));
        const rise=(.066-.057*smooth(x,.14,.36))*(1-smooth(z,-.15,.026));
        p.setY(i,y+crown*(rise-.045*bib));
        p.setZ(i,z*(1+.034*crown*(1-bib))-.036*bib*smooth(y,.65,.845));
      }
      fitted.computeVertexNormals();
      source.userData.fitted=fitted;
    }
    const revised=face ? base.clone() : dyedLeather
      ? finish(source,tier,index,model.armorSkeleton) : source.userData.finish;
    if(face){
      revised.color.multiply(new T.Color(1,.95,.90));
      if(index!==0 && tier==='leather' && !source.userData.fitted){
        const fitted=geometry.clone(), p=fitted.attributes.position;
        for(let i=0;i<p.count;i++){
          const crown=T.MathUtils.smoothstep(p.getY(i),1.132,1.201);
          p.setY(i,p.getY(i)-.038*crown);
        }
        fitted.computeVertexNormals();
        source.userData.fitted=fitted;
      }
      // The sleeve of each braid and its hair must use the same motion.
      if(index!==0) revised.onBeforeCompile=head.userData.dressed?.onBeforeCompile || revised.onBeforeCompile;
      revised.customProgramCacheKey=()=> 'fitted-hair-'+index;
    }
    items.push({part,base,revised,original:geometry,fitted:source.userData.fitted});
  });
  if(tier==='leather'){
    leatherSleeves(items,shirt,index);
    leatherYoke(items,shirt,index);
    const rings=model.parts.find(m=>m.name==='body_rings');
    const band=rings.geometry.clone();
    // The topknot tie is hidden under the helmet. Keep only bands on
    // the actual braids, at the same rest length as the fitted head.
    const filtered=[], pos=band.attributes.position, triangles=band.index.array;
    for(let i=0;i<triangles.length;i+=3) if(pos.getY(triangles[i])<1)
      filtered.push(triangles[i],triangles[i+1],triangles[i+2]);
    band.setIndex(filtered);
    if(index===0) beardClearance(band);
    if(index!==0) band.morphAttributes={};
    const mat=rings.userData.plain.clone();
    mat.vertexColors=false;
    if(index!==0 && rings.userData.dressed) mat.onBeforeCompile=rings.userData.dressed.onBeforeCompile;
    mat.customProgramCacheKey=()=> 'fitted-braid';
    mat.color.multiply(new T.Color(1,.83,.62));
    const tie=new T.SkinnedMesh(band,mat);
    tie.name='armor_head_braid';
    tie.frustumCulled=false;
    shirt.parent.add(tie);
    tie.bind(rings.skeleton,rings.bindMatrix);
    items.push({part:tie,revised:mat,extra:true,sharedMaps:true});
    if(index===0){
      const locks=items.find(({part})=>part.name==='armor_head_hair').part;
      model.fitBeard=effort=>{
        const amount=model.revised?T.MathUtils.smoothstep(effort,.10,.66):0;
        for(const part of [locks,tie]){
          const weights=part.morphTargetInfluences;
          weights[weights.length-1]=amount;
        }
      };
    }
  }
  if(tier!=='leather') mailSleeves(items,shirt,tier);
  helmetDetails(items,tier,index);
  clasp(items,tier,index);
  return items;
}

export function wardrobe(models,decode) {
  for(const model of models) model.armorSkeleton=armorSkeleton(model,models[0]);
  const select=document.getElementById('armor'), helmet=document.getElementById('helmet');
  const status=document.getElementById('status');
  const cache=new Map();
  let tier='';
  function dress(){
    models.forEach((model,i)=>{
      const armed=!!tier, helm=armed && helmet.checked, metal=armed && tier!=='leather';
      model.motion.hideDye?.value.setHex(dyes[i]);
      model.motion.armored.value=armed && model.revised ? (metal?2:1) : 0;
      const suit=cache.get(tier)?.[i] || [];
      model.gear.group.visible=model.revised && !armed;
      model.gear.group.userData.supportCape=armed && model.revised;
      model.root.position.y=armed?.029:0;
      for(const m of model.parts) {
        m.visible=!(helm && m.name==='body_head' || helm && (metal || model.revised) && m.name==='body_rings' ||
          metal && m.name.startsWith('body_hand') || armed && m.name.startsWith('body_foot'));
        if(m.morphTargetInfluences && ['body_shirt','body_torso','body_shorts','body_pants'].includes(m.name))
          m.morphTargetInfluences[0]=Number(!armed && model.revised);
      }
      for(const [key,sets] of cache) for(const {part,base,revised,extra,original,fitted} of sets[i]) {
        if(fitted) part.geometry=model.revised?fitted:original;
        if(part.morphTargetInfluences) part.morphTargetInfluences[0]=Number(model.revised);
        part.visible=tier===key && (!extra || model.revised) && (helm || !part.name.startsWith('armor_head'));
        part.material=model.revised || extra ? revised : base;
      }
      model.cape?.fitArmor(model.revised?suit.map(item=>item.part):[]);
    });
    helmet.disabled=!tier;
  }
  helmet.onchange=dress;
  select.onchange=async()=>{
    const next=select.value;
    try {
      if(next && !cache.has(next)){
        select.disabled=true;
        status.textContent='Fitting '+next+' armorâ€¦';
        status.hidden=false;
        const {scene}=await decode(document.getElementById('kit-'+next).textContent);
        const fitted=models.map((m,i)=>attach(scene,m,i,next));
        // Keep just one suit resident on machines with limited graphics memory.
        for(const sets of cache.values()){
          const resources=new Set();
          for(const items of sets) for(const {part,base,revised,sharedMaps,original,fitted} of items) {
            part.removeFromParent();
            resources.add(part.geometry);
            if(fitted){resources.add(fitted);resources.add(original);}
            if(base) resources.add(base);
            resources.add(revised);
            if(!sharedMaps && part.name!=='armor_head_hair'){
              for(const texture of [revised.map,revised.normalMap,revised.roughnessMap,revised.metalnessMap])
                if(texture) resources.add(texture);
            }
          }
          for(const resource of resources) resource.dispose();
        }
        if(next!=='leather') models[0].fitBeard=null;
        cache.clear();
        cache.set(next,fitted);
      }
      tier=next;
      dress();
      status.hidden=true;
    } catch(error) {
      console.error(error);
      select.value=tier;
      status.textContent='Could not fit this armor. Select a different set.';
    } finally { select.disabled=false; }
  };
  return dress;
}

