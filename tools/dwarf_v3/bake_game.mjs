import fs from 'node:fs';
import * as T from '../../video/editor/motion/node_modules/three/build/three.module.js';
import {GLTFLoader} from '../../video/editor/motion/node_modules/three/examples/jsm/loaders/GLTFLoader.js';
const code=fs.readFileSync('tools/dwarf_v3/armor.js','utf8');
const wardrobe=new Function('T',code.slice(code.indexOf('const faces')).replace('export function','function')+';return wardrobe;')(T);
const controls={armor:{},helmet:{checked:true},status:{}};
for(const tier of ['leather','copper','bronze']) controls['kit-'+tier]={textContent:tier+'.kit'};
globalThis.document={getElementById:id=>controls[id]};
async function read(name){
 const buf=fs.readFileSync('tools/dwarf_v3/build/'+name+'.glb');
 const end=20+buf.readUInt32LE(12);
 const doc=JSON.parse(buf.toString('utf8',20,end));
 for(const mat of doc.materials) {delete mat.normalTexture;delete mat.pbrMetallicRoughness.baseColorTexture;delete mat.pbrMetallicRoughness.metallicRoughnessTexture;}
 const json=Buffer.from(JSON.stringify(doc));buf.fill(32,20,end);json.copy(buf,20);
 return new GLTFLoader().parseAsync(buf.buffer.slice(buf.byteOffset,buf.byteOffset+buf.byteLength),'');
}
import {RoundedBoxGeometry} from '../../video/editor/motion/node_modules/three/examples/jsm/geometries/RoundedBoxGeometry.js';
const src=fs.readFileSync('tools/dwarf_v3/harness.js','utf8');
const harness=new Function('T','RoundedBoxGeometry','leather',src.slice(src.indexOf('export function harness')).replace('export function','function')+';return harness;')(T,RoundedBoxGeometry,()=>new T.MeshBasicMaterial({name:"strap"}));

// Reuse the reviewed mesh builders. The game uses its live Skeleton3D;
// this pass stores only rest geometry, material coordinates and cloth poses.
const dir='tools/dwarf_v3/build/';
const cloth=fs.readFileSync('tools/dwarf_v3/tailor.js','utf8');
const cape=new Function('T','clothMap','return '+cloth.slice(cloth.indexOf('function cape(')))(T,()=>null);
const taper=new Function('T','return '+cloth.slice(cloth.indexOf('function taperArms'),cloth.indexOf('export function tailor')))(T);
const faces=['happy','topknot','oldsly','blond'],models=[];
const smooth=T.MathUtils.smoothstep;
const mat4=new T.Matrix4(),tmp=new T.Vector3();
const manifest={};
let fd=fs.openSync(dir+'meshes.bin','w'),offset=0;
function block(array){
 const start=offset; offset+=array.byteLength;
 fs.writeSync(fd,Buffer.from(array.buffer,array.byteOffset,array.byteLength));return [start,array.byteLength]
}
function collect(name,part,options={}){
 const g=part.geometry,p=g.attributes.position, n=p.count;
 const a=g.attributes,normal=a.normal,c=a.color;
 const entry=manifest[name]??={bones:options.bones||part.skeleton.bones.map(b=>b.name),surfaces:{}};
 // The same accessory can combine the armor file's rig and the wearer's
 // rig. Hair chains change the indices of all joints listed after them.
 const remap=options.weight?null:part.skeleton.bones.map(b=>{
  const id=entry.bones.indexOf(b.name);
  return id<0?entry.bones.push(b.name)-1:id;
 });
 const group=entry.surfaces[options.group||'main']??=[];
 const xyz=new Float32Array(3*n), uv=new Float32Array(2*n), ids=new Int32Array(n*4), weights=new Float32Array(n*4);
 const rgba=new Float32Array(4*n),rest=new Float32Array(4*n);
 const tint=options.tint||new T.Color(1,1,1);
 const v=new T.Vector3();
 for(let i=0;i<n;i++){
  v.fromBufferAttribute(p,i);
  if(options.transform)v.applyMatrix4(options.transform);
  const {x,y,z}=v,ax=Math.abs(x);
  if(options.morph)T.Mesh.prototype.getVertexPosition.call(part,i,v);
  if(options.fit)options.fit(v,i);
  v.toArray(xyz,3*i);
  if(a.uv){uv[2*i]=a.uv.getX(i);uv[2*i+1]=options.flip?1-a.uv.getY(i):a.uv.getY(i)}
  if(options.weight)options.weight(v,i,ids,weights);
  else for(let j=0;j<4;j++){ids[i*4+j]=remap[a.skinIndex.getComponent(i,j)];weights[i*4+j]=a.skinWeight.getComponent(i,j)}
  const col=options.colored&&c?new T.Color().fromBufferAttribute(c,i):tint;
  col.toArray(rgba,4*i);rgba[4*i+3]=1;
  rest.set([x,y,z,a.relief?.getX(i)||0],4*i);
 }
 const idx=g.index?Int32Array.from(g.index.array):Int32Array.from({length:n},(_,i)=>i);
 for(let i=0;i<idx.length;i+=3){const t=idx[i];idx[i]=idx[i+2];idx[i+2]=t}
 const copy=new T.BufferGeometry().setAttribute('position',new T.BufferAttribute(xyz,3)).setIndex(new T.BufferAttribute(idx,1));
 copy.computeVertexNormals();
 const norm=copy.attributes.normal.array;for(let i=0;i<norm.length;i++)norm[i]*=-1;
 group.push([xyz,norm,uv,rgba,ids,weights,idx,rest].map(block));
}
function fitUnder(v,i,kind,mode,belt){
 const {x,y,z}=v,ax=Math.abs(x);
 if(mode==='cloth'){
  const t=v.clone().applyMatrix4(belt.inverse),p=(1-smooth(Math.abs(t.y),.08,.145))*(1-smooth(y,.70,.75))*(1-smooth(ax,.255,.335)*smooth(y,.56,.65));
  const edge=kind==='body_shirt'?.010:.017;
  const factor=Math.min(kind==='body_shirt'?1.23:1,1/Math.max(.001,Math.hypot(t.x/(belt.radius.x-edge),t.z/(belt.radius.y-edge))));
  t.x*=1+p*(factor-1);t.z*=1+p*(factor-1);v.copy(t.applyMatrix4(mat4.copy(belt.inverse).invert()));return
 }
 if(mode==='leather'){
  if(kind==='body_shirt'){
   const cuff=smooth(ax,.34,.425),front=smooth(z,-.025,.105)*(1-smooth(ax,.115,.27));
   const back=smooth(-z,.055,.14)*(1-smooth(ax,.235,.36));
   v.y+=smooth(y,.78,.895)*(.021*smooth(ax,.095,.205)-.032*front+.029*back);
   v.z-=.026*front*smooth(y,.65,.845);
   v.y-=.15*cuff*(y-.775);v.z-=.15*cuff*(z+.045);v.x-=Math.sign(x)*.019*cuff;
  }else if(kind==='body_torso'){
   const t=smooth(z,.027,.11)*(1-smooth(ax,.15,.265))*smooth(y,.62,.82)*(1-smooth(y,.95,1.02));
   v.y-=t*.059;v.z-=t*.062;
  }else{
   const cuff=(1-smooth(y,.234,.348))*smooth(ax,.012,.075);
   v.x-=.22*cuff*(x-Math.sign(x)*.146);v.z-=.14*cuff*(z+.012);v.y-=.028*cuff;
  }
 }
 const factor=1-.09*(1-smooth(ax,.255,.335)*smooth(y,.56,.65))*smooth(y,.31,.49)*(1-smooth(y,.75,.90));
 v.x*=factor;v.z*=factor;
}
function packHarness(model,face){
 const {shirt,gear,root}=model;
 // Read the exact garment anchors in the bind pose rather than baking idle.
 const get=shirt.getVertexPosition;
 shirt.getVertexPosition=T.Mesh.prototype.getVertexPosition;
 gear.update();root.updateMatrixWorld(true);
 shirt.getVertexPosition=get;
 const waist=root.getObjectByName('Waist'),bones=shirt.skeleton.bones.map(b=>b.name);
 const spine=bones.indexOf('spine_01');
 const a=shirt.geometry.attributes, cache=new Map();
 function sleeve(v,i,ids,w){
  const key=[v.x,v.y,v.z].map(x=>Math.round(x*120)).join();
  let k=cache.get(key);
  if(k===undefined){
   let best=1e6;
   for(let j=0;j<a.position.count;j++){
    const dist=tmp.fromBufferAttribute(a.position,j).distanceToSquared(v);
    if(dist<best){k=j;best=dist}
   }
   cache.set(key,k);
  }
  const blend=smooth(v.y,.53,.68);
  const entries=new Map([[spine,1-blend]]);
  for(let b=0;b<4;b++){const id=a.skinIndex.getComponent(k,b);entries.set(id,(entries.get(id)||0)+a.skinWeight.getComponent(k,b)*blend)}
  const sorted=[...entries].sort((a,b)=>b[1]-a[1]).slice(0,4),total=sorted.reduce((s,e)=>s+e[1],0);
  sorted.forEach(([id,amt],b)=>{ids[4*i+b]=id;w[4*i+b]=amt/total});
 }
 gear.group.traverse(m=>{
  if(!m.isMesh)return;
  let parent=m;while(parent&&parent!==waist)parent=parent.parent;
  const strap=m.material.name==='strap';
  collect(face+'_harness',m,{bones,flip:true,group:strap?'strap':m.material.metalness>.35?'metal':'detail',weight:parent?(v,i,ids,w)=>{ids[i*4]=spine;w[i*4]=1}:sleeve,transform:m.matrixWorld,tint:m.material.color});
 });
}
for(const face of faces){
 const {scene:root,animations}=await read(face+'.review');
 const parts=[];
 root.traverse(m=>{if(m.isMesh){parts.push(m);m.userData.plain=m.material;if(m.morphTargetInfluences)m.morphTargetInfluences[0]=1}});
 const shirt=parts.find(m=>m.name==='body_shirt');
 taper(parts.find(m=>m.name==='body_torso').geometry);
 const gear=harness(root,shirt,models.length);
 const cloak=cape(root,shirt,models.length,gear.straps);
 const model={root,shirt,animations,parts,revised:true,gear,cape:cloak,motion:{armored:{}}};
 models.push(model);
 packHarness(model,face);
 for(const m of parts){
  if(!m.morphTargetInfluences)continue;
  if(['body_shirt','body_torso','body_shorts','body_pants'].includes(m.name)){
   for(const mode of ['cloth','leather','plate']){
    if(mode==='plate'&&face!=='happy')continue;
    collect((mode==='plate'?'base':face)+'_'+mode+'_'+m.name,m,{morph:mode==='cloth',fit:(v,i)=>fitUnder(v,i,m.name,mode,gear.belt)});
   }
  }else collect(face+'_'+m.name,m,{morph:true});
 }
 console.log(face,gear.belt.radius,shirt.skeleton.bones.length);
}
const dress=wardrobe(models,read);
for(const tier of ['leather','copper','bronze']){
 controls.armor.value=tier;await controls.armor.onchange();
 if(controls.armor.value!==tier)throw Error('missing '+tier);
 for(const [j,m] of models.entries()){
  const prefix=faces[j]+'_'+tier+'_';
  m.fitBeard?.(.42);
  m.root.traverse(part=>{
   if(!part.isSkinnedMesh||!part.visible||m.parts.includes(part))return;
   const piece=part.name;
   if(piece==='armor_head_hair'||piece==='armor_head_braid'){
    collect(prefix+piece,part,{morph:true,fit:v=>{
     const nape=(1-smooth(v.y,.855,1.05))*smooth(-v.z,.055,.17);
     if(tier==='leather'&&(j===1||j===2)){
      const bend=smooth(-v.z,.18,.308)*(1-smooth(v.y,.80,.91));
      v.z-=.046*nape-.045*bend;v.y+=.012*nape-.044*bend;
     }
    }});return;
   }
   if(piece.startsWith('armor_')&&piece!=='armor_head_insert'){
    if(j!==0&&!(tier==='leather'&&j===3&&piece.startsWith('armor_head_')))return;
    if(!piece.startsWith('armor_chest_gauntlet')&&!piece.includes('plate')&&tier!=='leather'&&!piece.startsWith('armor_head_')&&!piece.startsWith('armor_chest_'))return;
    const name=(j===3?'blond_':'')+tier+'_'+piece;
    collect(name,part,{group:'s'+Object.keys(manifest[name]?.surfaces||{}).length});return
   }
   const mat=part.material;
   const group=piece==='Leather yoke'?'yoke':piece==='Mail sleeve'?'mail':mat.metalness>.35?'metal':'detail';
   const slot=piece==='armor_head_insert'?'head':'chest';
   collect(prefix+slot+'_extras',part,{group,tint:mat.color,colored:true});
  });
 }
}
fs.closeSync(fd);
fs.writeFileSync(dir+'meshes.json',JSON.stringify(manifest));
console.log(Object.keys(manifest).length,'meshes',offset,'bytes');
// Store the simulated cloth in chest bind space. Godot follows the actual
// chest transform (including turns and other actions) and blends the cycles.
if(process.argv.includes('--cloth')){
 for(const tier of ['','leather','copper','bronze']){
  controls.armor.value=tier;await controls.armor.onchange();
  for(const [i,m] of models.entries()){
   const {root,animations,shirt,gear,cape}=m;
   const mixer=new T.AnimationMixer(root);
   const chest=shirt.skeleton.bones.findIndex(b=>b.name==='spine_03');
   const data=[];
   for(const [clipName,effort] of [['Standing',0],['Walk',.26],['Run',.66],['Sprint',1]]){
    const clip=animations.find(a=>a.name===clipName),action=mixer.clipAction(clip).reset().play();
    for(let frame=0;frame<16;frame++){
     action.time=frame/16*clip.duration;mixer.update(0);root.updateMatrixWorld(true);
     const phase=2*Math.PI*frame/16;
     gear.update(phase,effort);cape.update(phase,effort);
     const {position:p,color:c}=cape.mesh.geometry.attributes;
     const inv=shirt.skeleton.bones[chest].matrixWorld.clone().multiply(shirt.skeleton.boneInverses[chest]).invert().multiply(root.matrixWorld);
     for(let row=0;row<=50;row+=2)for(let col=0;col<=56;col+=2){
      const k=row*57+col;
      tmp.fromBufferAttribute(p,k).applyMatrix4(inv);
      data.push(tmp.x,tmp.y,tmp.z,c.getX(k));
     }
    }
    action.stop();
   }
   fs.writeFileSync(dir+faces[i]+'_'+(tier||'cloth')+'.cape',Buffer.from(new Float32Array(data).buffer));
   console.log('cape',tier,faces[i]);
  }
 }
}
