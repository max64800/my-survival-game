// Run from the project root after preparing the V3 review meshes.
// Front depth by 1 cm cell for Ginger. This samples vertices of the outer
// coat and yoke. Also review the lining and braid roots in the viewer.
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
const models=[];
for(const face of ['happy','topknot','oldsly','blond']){
 const {scene:root,animations}=await read(face+'.review');
 const parts=[];
 root.traverse(m=>{if(m.isMesh){parts.push(m);m.userData.plain=m.material;}});
 models.push({root,animations,parts,revised:true,gear:{group:new T.Group()},motion:{armored:{}}});
}
const dress=wardrobe(models,read);
const v=new T.Vector3();
controls.armor.value='leather';await controls.armor.onchange()
const {root,animations}=models[0], mixer=new T.AnimationMixer(root)
const hair=root.getObjectByName('armor_head_hair'), coat=root.getObjectByName('armor_chest_leather')
const points=(part,fn)=>{let p=part.geometry.attributes.position;return Array.from({length:p.count},(_,i)=>i).filter(i=>fn(p.getX(i),p.getY(i),p.getZ(i)))}
const front=points(coat,(x,y,z)=>z>.06&&y>.57&&Math.abs(x)<.27)
const yoke=root.getObjectByName('Leather yoke')
const collar=points(yoke,(x,y,z)=>z>.03&&Math.abs(x)<.27)
for(const model of models){
 const part=model.root.getObjectByName('Leather yoke')
 const {position,skinIndex,skinWeight}=part.geometry.attributes
 for(let i=0;i<skinIndex.count;i++){
  // A separate collar surface beneath the strap creates a second raised
  // edge as the shoulder rotates. Keep the collar inside the leather band.
  if(Math.abs(position.getX(i))+.15*position.getZ(i)>=.285-.027)
   throw Error('Collar reaches shoulder strap')
  let sum=0
  for(let j=0;j<4;j++){
   const w=skinWeight.getComponent(i,j)
   if(w<0 || !part.skeleton.bones[skinIndex.getComponent(i,j)])throw Error('Invalid shoulder joint')
   sum+=w
  }
  if(Math.abs(sum-1)>1e-5)throw Error('Unbalanced shoulder weights')
 }
}
const locks=points(hair,(x,y,z)=>z>.17&&y<.925&&y>.68)
if(!front.length||!locks.length)throw Error('No coat or braid samples')
for(const clip of animations){
 const action=mixer.clipAction(clip).reset().play()
 models[0].fitBeard({Standing:0,Walk:.26,Run:.66,Sprint:1}[clip.name]);const stats=[]
 for(let f=0;f<clip.duration*30;f++){
  action.time=f/30;mixer.update(0);root.updateMatrixWorld(true)
  const grid=new Float32Array(20000).fill(-5)
  const key=()=>Math.round(v.x*100)+50+100*Math.round(v.y*100)
  for(const i of front){coat.getVertexPosition(i,v);let k=key();grid[k]=Math.max(grid[k],v.z)}
  for(const i of collar){yoke.getVertexPosition(i,v);let k=key();grid[k]=Math.max(grid[k],v.z)}
  let n=0,c=0
  for(const i of locks){hair.getVertexPosition(i,v);let k=key()
    if(grid[k]>-5){n++;if(grid[k]>v.z)c++}
  }
  stats.push([f,Math.round(100*c/Math.max(n,1)),c,n])
 }
 console.log(clip.name,stats.length,stats.sort((a,b)=>b[2]-a[2])[0])
 if(stats.some(s=>s[2]||!s[3])) throw Error('Check leather clearance in '+clip.name)
 action.stop()
}




