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
 const angle=[0,-Math.PI/2,Math.PI/2,Math.PI,-.46][index]
 const d=Math.max(4.65,3.65/cam.aspect)
 orbit.target.set(0,1.05,0);cam.position.set(Math.sin(angle)*d,1.05+d*.13,Math.cos(angle)*d);orbit.update()
}
view(4)
Array.from($('angles').children).forEach((el,i)=>el.onclick=()=>view(i))
const bytes=s=>Uint8Array.from(atob(s),v=>v.charCodeAt(0)).buffer
new GLTFLoader().parse(bytes(modelData),'',g=>{
 scene.add(g.scene)
 const bones=poses.names.map(name=>g.scene.getObjectByName(T.PropertyBinding.sanitizeNodeName(name)))
 if(bones.includes(undefined))throw Error('Missing joint '+poses.names[bones.indexOf(undefined)])
 let move,time=0,playing=true,index=0
 const moves=poses.moves
 function play(value){playing=value;$('play').textContent=value?'Ⅱ  Pause':'▶  Play'}
 function select(i){
  index=i;move=moves[i];time=0;seek.max=move.count
  Array.from($('moves').children).forEach((b,j)=>b.classList.toggle('active',i===j))
  $('impact').hidden=i<3;$('impact').textContent=i===3?'Contact':'Impact'
  $('note').textContent='';play(true)
 }
 moves.forEach((m,i)=>{
  m.frames=new Float32Array(bytes(m.data))
  const b=document.createElement('button');b.innerHTML='<b>0'+(i+1)+'</b>'+m.name
  b.onclick=()=>select(i);$('moves').appendChild(b)
 })
 function jump(f){play(false);time=T.MathUtils.clamp(f,0,move.count)*move.duration/move.count}
 const frame=()=>Math.round(time*move.count/move.duration)
 seek.oninput=()=>jump(+seek.value)
 $('prev').onclick=()=>jump(frame()-1);$('next').onclick=()=>jump(frame()+1)
 $('play').onclick=()=>play(!playing)
 $('impact').onclick=()=>jump(Math.round([0,0,0,1.2,.9,.97][index]*move.count/move.duration))
 window.onkeydown=e=>{
  if(e.target.tagName==='SELECT')return
  if(e.code==='Space'){e.preventDefault();play(!playing)}
  if(['ArrowLeft','ArrowRight'].includes(e.key)){e.preventDefault();jump(frame()+(e.key==='ArrowLeft'?-1:1))}
  if(/^[1-6]$/.test(e.key))select(+e.key-1)
 }
 $('copy').onclick=async()=>{
  jump(frame())
  const vec=v=>v.toArray().map(x=>x.toFixed(2)).join(', ')
  const msg='Vault Captain • '+move.name+' • frame '+frame()+'/'+move.count+' ('+time.toFixed(3)+'s) • camera ['+vec(cam.position)+'] target ['+vec(orbit.target)+']'
  try{await navigator.clipboard.writeText(msg);$('note').textContent='Copied frame '+frame()+' · '+move.name}
  catch{$('note').textContent=msg;window.getSelection().selectAllChildren($('note'))}
 }
 const q=new T.Quaternion(),v=new T.Vector3()
 function draw(){
  const f=time*move.count/move.duration,a=Math.min(Math.floor(f),move.count-1),mix=f-a,data=move.frames
  const stride=bones.length*10
  bones.forEach((bone,i)=>{
   const p=a*stride+i*10,n=p+stride
   bone.position.fromArray(data,p).lerp(v.fromArray(data,n),mix)
   bone.quaternion.fromArray(data,p+3).slerp(q.fromArray(data,n+3),mix)
   bone.scale.fromArray(data,p+7).lerp(v.fromArray(data,n+7),mix)
  })
  seek.value=frame();$('read').textContent=time.toFixed(2)+'s  ·  '+frame()+' / '+move.count
  orbit.update();renderer.render(scene,cam)
 }
 select(0);$('status').hidden=true;draw()
 let last=performance.now()
 renderer.setAnimationLoop(now=>{
  if(playing)time=(time+Math.min(.08,Math.max(0,(now-last)/1000))*Number($('speed').value))%move.duration
  last=now;draw()
 })
},error)
