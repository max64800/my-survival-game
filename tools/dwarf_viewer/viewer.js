import * as T from 'three'
import {GLTFLoader} from 'three/addons/loaders/GLTFLoader.js'
import {OrbitControls} from 'three/addons/controls/OrbitControls.js'
import {RoomEnvironment} from 'three/addons/environments/RoomEnvironment.js'
const $=id=>document.getElementById(id),stage=$('stage'),seek=$('seek')
function error(e){$('status').hidden=false;$('status').textContent=String(e.message||e)}
window.addEventListener('error',error)
const renderer=new T.WebGLRenderer({alpha:true,antialias:true})
renderer.setPixelRatio(Math.min(devicePixelRatio,2))
renderer.toneMapping=T.ACESFilmicToneMapping
renderer.toneMappingExposure=1.12
stage.appendChild(renderer.domElement)
const scene=new T.Scene(),cam=new T.PerspectiveCamera(34,1,.02,100)
const orbit=new OrbitControls(cam,renderer.domElement)
orbit.minDistance=.5;orbit.maxDistance=11
const env=new T.PMREMGenerator(renderer)
scene.environment=env.fromScene(new RoomEnvironment(),.04).texture
scene.environmentIntensity=.65
function light(color,intensity,x,y,z){const l=new T.DirectionalLight(color,intensity);l.position.set(x,y,z);scene.add(l)}
light(0xffe3b5,2.35,3,5,4);light(0xc2ddff,1.5,-4,2,2);light(0xffcc86,3,-2,4,-3)
function ring(r,width,opacity){
 const mesh=new T.Mesh(new T.RingGeometry(r,r+width,128),new T.MeshBasicMaterial({color:0xe0b881,transparent:true,opacity,side:T.DoubleSide}))
 mesh.rotation.x=-Math.PI/2;mesh.position.y=-.012;scene.add(mesh)
}
ring(1.04,.005,.4);ring(1.08,.002,.25)
const shadowCanvas=document.createElement('canvas');shadowCanvas.width=shadowCanvas.height=256
const ctx=shadowCanvas.getContext('2d'),gradient=ctx.createRadialGradient(128,128,0,128,128,128)
gradient.addColorStop(0,'#000b');gradient.addColorStop(1,'#0000');ctx.fillStyle=gradient;ctx.fillRect(0,0,256,256)
const shadow=new T.Mesh(new T.PlaneGeometry(2,1.6),new T.MeshBasicMaterial({map:new T.CanvasTexture(shadowCanvas),transparent:true,depthWrite:false}))
shadow.rotation.x=-Math.PI/2;shadow.position.y=-.01;scene.add(shadow)
function resize(){const w=stage.clientWidth,h=stage.clientHeight;cam.aspect=w/h;cam.updateProjectionMatrix();renderer.setSize(w,h)}
new ResizeObserver(resize).observe(stage);resize()
function view(index){
 const angle=[0,-Math.PI/2,Math.PI/2,Math.PI,-.92][index]
 const d=Math.max(3.3,3.25/cam.aspect)
 orbit.target.set(0,0.56,0);cam.position.set(Math.sin(angle)*d,0.56+d*.13,Math.cos(angle)*d);orbit.update()
}
view(4)
Array.from($('angles').children).forEach((el,i)=>el.onclick=()=>view(i))
async function load(){
 const compressed=Uint8Array.from(atob(modelData),v=>v.charCodeAt(0))
 const stream=new Blob([compressed]).stream().pipeThrough(new DecompressionStream('gzip'))
 const g=await new GLTFLoader().parseAsync(await new Response(stream).arrayBuffer(),'')
 scene.add(g.scene)
 const mixer=new T.AnimationMixer(g.scene)
 const equipment=$('equipment'),groups=new Map()
 for(const clip of g.animations){
  const [item,name]=clip.name.split('__')
  if(!groups.has(item)){groups.set(item,[]);equipment.add(new Option(item,item))}
  groups.get(item).push({clip,name,duration:clip.duration,count:Math.round(clip.duration*30)})
 }
 const order=['Full combo','Run to walk','Sprint','Run','Walk','Idle','Light 1','Light 2','Light 3','Light 4','Heavy','Chop','Work','Mine','Aim','Shoot','Reload','Block','Bash']
 for(const group of groups.values())group.sort((a,b)=>order.indexOf(a.name)-order.indexOf(b.name))
 equipment.value='Sword'
 let moves,move,action,time=0,playing=true
 function play(value){playing=value;$('play').textContent=value?'Pause':'Play'}
 function select(i){
  if(!moves[i])return
  action?.stop()
  move=moves[i];time=0;seek.max=move.count
  action=mixer.clipAction(move.clip).reset().setLoop(T.LoopOnce,1)
  action.clampWhenFinished=true
  action.play();action.paused=true
  Array.from($('moves').children).forEach((b,j)=>b.classList.toggle('active',i===j))
  $('impact').textContent=move.name==='Full combo'?'Next hit':'Impact'
  $('impact').hidden=!/Full combo|Light|Heavy|Bash|Work|Mine|Chop/.test(move.name)
  $('note').textContent='';play(true)
 }
 function equip(){
  moves=groups.get(equipment.value)
  $('title').textContent=equipment.value
  $('moves').replaceChildren()
  moves.forEach((m,i)=>{
   const b=document.createElement('button')
   b.innerHTML='<b>'+String(i+1).padStart(2,'0')+'</b>'+m.name
   b.onclick=()=>select(i);$('moves').appendChild(b)
  })
  $('moves').scrollTop=0
  select(0)
 }
 equipment.onchange=equip
 function jump(f){play(false);time=T.MathUtils.clamp(f,0,move.count)*move.duration/move.count}
 const frame=()=>Math.round(time*move.count/move.duration)
 seek.oninput=()=>jump(+seek.value)
 $('prev').onclick=()=>jump(frame()-1);$('next').onclick=()=>jump(frame()+1)
 $('play').onclick=()=>play(!playing)
 $('impact').onclick=()=>{
  if(move.name==='Full combo'){
   let start=0
   const hits=moves.filter(m=>m.name.startsWith('Light ')).map(m=>{
    const hit=Math.round(start+.4*m.count)
    start+=m.count
    return hit
   })
   jump(hits.find(f=>f>frame())??hits[0])
   return
  }
  jump(Math.round(move.count * (/Chop|Work|Mine/.test(move.name) ? .55 : equipment.value==='Great axe' && move.name==='Heavy' ? .22 : .4)))
 }
 window.onkeydown=e=>{
  if(e.target.tagName==='SELECT')return
  if(e.code==='Space'){e.preventDefault();play(!playing)}
  if(['ArrowLeft','ArrowRight'].includes(e.key)){e.preventDefault();jump(frame()+(e.key==='ArrowLeft'?-1:1))}
  if(/^[0-9]$/.test(e.key))select((+e.key||10)-1)
 }
 $('copy').onclick=async()=>{
  jump(frame())
  const vec=v=>v.toArray().map(x=>x.toFixed(2)).join(', ')
  const msg='Dwarf '+equipment.value+' • '+move.name+' • frame '+frame()+'/'+move.count+' ('+time.toFixed(3)+'s) • camera ['+vec(cam.position)+'] target ['+vec(orbit.target)+']'
  try{await navigator.clipboard.writeText(msg);$('note').textContent='Copied frame '+frame()+' · '+move.name}
  catch{$('note').textContent=msg;window.getSelection().selectAllChildren($('note'))}
 }
 function draw(){
  action.time=time
  mixer.update(0)
  seek.value=frame();$('read').textContent=time.toFixed(2)+'s  ·  '+frame()+' / '+move.count
  orbit.update();renderer.render(scene,cam)
 }
 equip();$('status').hidden=true;draw()
 let last=performance.now()
 renderer.setAnimationLoop(now=>{
  if(playing)time=(time+Math.min(.08,Math.max(0,(now-last)/1000))*Number($('speed').value))%move.duration
  last=now;draw()
 })
}
load().catch(error)
