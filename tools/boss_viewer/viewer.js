import * as T from 'three'
import {GLTFLoader} from 'three/addons/loaders/GLTFLoader.js'
import {OrbitControls} from 'three/addons/controls/OrbitControls.js'
import {RoomEnvironment} from 'three/addons/environments/RoomEnvironment.js'

const $ = id => document.getElementById(id)
const bosses = JSON.parse($('data').textContent)
$('data').remove()
const stage = $('stage'), seek = $('seek'), views = [...$('views').children]
const pressed = (el,on) => el.setAttribute('aria-pressed', String(on))
const buttons = (el, index) => [...el.querySelectorAll('button')].forEach((b,i) => pressed(b,i===index))
const point = (move, frame, channel) => new T.Vector3().fromArray(move.coords, frame*12+channel*3)
const bytes = b64 => Uint8Array.fromBase64 ? Uint8Array.fromBase64(b64) : Uint8Array.from(atob(b64),c=>c.charCodeAt(0))
function error(e) {
  $('loading').hidden = false
  $('loading').textContent = 'Could not show the model. ' + (e.message || e)
}
window.addEventListener('error', error)
window.addEventListener('unhandledrejection', e=>error(e.reason))
let tipTimer
function toast(msg) {
  $('toast').textContent = msg
  $('toast').hidden = false
  clearTimeout(tipTimer)
  tipTimer = setTimeout(()=>$('toast').hidden=true, 2300)
}

const renderer = new T.WebGLRenderer({alpha:true, antialias:true})
renderer.setPixelRatio(Math.min(devicePixelRatio, 2))
renderer.toneMapping = T.ACESFilmicToneMapping
renderer.toneMappingExposure = 1.18
renderer.shadowMap.enabled = true
renderer.shadowMap.type = T.PCFShadowMap
stage.append(renderer.domElement)
const scene = new T.Scene(), cam = new T.PerspectiveCamera(31,1,.025,90)
const orbit = new OrbitControls(cam,renderer.domElement)
orbit.minDistance = .32
orbit.maxDistance = 26
orbit.maxPolarAngle = Math.PI*.94
const pmrem = new T.PMREMGenerator(renderer)
const room = new RoomEnvironment()
scene.environment = pmrem.fromScene(room,.04).texture
scene.environmentIntensity = .59
room.dispose()
pmrem.dispose()
function light(color, strength, x, y, z) {
  const l = new T.DirectionalLight(color,strength)
  l.position.set(x,y,z)
  scene.add(l)
  return l
}
const sun = light(0xffe1b3,2.65,-4,7,4)
sun.castShadow = true
sun.shadow.mapSize.set(2048,2048)
Object.assign(sun.shadow.camera,{left:-4,right:4,top:4,bottom:-4,near:.5,far:20})
sun.shadow.normalBias = .012
sun.shadow.bias = -.0003
sun.shadow.radius = 4
light(0xbddeff,1.7,4,3,2)
light(0xffae60,3.8,3,5,-5)
light(0x80dfff,2.4,-3,2,-4)
const floor = new T.Group()
scene.add(floor)
function plane(geometry,material,y) {
  const m = new T.Mesh(geometry,material)
  m.rotation.x = -Math.PI/2
  m.position.y = y
  floor.add(m)
  return m
}
const ground = plane(new T.PlaneGeometry(14,14),new T.ShadowMaterial({opacity:.42,depthWrite:false}),-.006)
ground.receiveShadow = true
function gradient(stops) {
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = 256
  const ctx = canvas.getContext('2d'), grad = ctx.createRadialGradient(128,128,0,128,128,128)
  for (const s of stops) grad.addColorStop(...s)
  ctx.fillStyle = grad
  ctx.fillRect(0,0,256,256)
  return new T.MeshBasicMaterial({map:new T.CanvasTexture(canvas),transparent:true,depthWrite:false})
}
plane(new T.PlaneGeometry(6,6),gradient([[0,'#45728766'],[.4,'#324b5855'],[1,'#17283100']]),-.013)
plane(new T.PlaneGeometry(1.82,1.16),gradient([[0,'#000d'],[.5,'#0006'],[1,'#0000']]),-.003)
function ring(radius,width,alpha) {
  plane(new T.RingGeometry(radius,radius+width,144),new T.MeshBasicMaterial({
    color:0xe5bd7d, transparent:true, opacity:alpha, depthWrite:false}),-.008)
}
ring(1.16,.004,.46)
ring(1.23,.002,.25)
const ticks = []
for(let i=0;i<96;i++){
  const a = i*Math.PI/48
  for(const r of [1.17, i%12===0 ? 1.27 : i%4===0 ? 1.22 : 1.19]) ticks.push(r*Math.cos(a),-.007,r*Math.sin(a))
}
const ticksGeo = new T.BufferGeometry()
ticksGeo.setAttribute('position',new T.Float32BufferAttribute(ticks,3))
floor.add(new T.LineSegments(ticksGeo,new T.LineBasicMaterial({color:0xe5bd7d,transparent:true,opacity:.4})))
const trail = new T.Line(new T.BufferGeometry(),new T.LineBasicMaterial({color:0xffbc55,transparent:true,opacity:.86}))
const tip = new T.Mesh(new T.SphereGeometry(.027),new T.MeshBasicMaterial({color:0xffdb80}))
scene.add(trail,tip)
trail.visible = tip.visible = false
let dirty = true
let model, move, action, frame = 0, playing = true, loop = true, arc = false, hands = false
let viewIndex=5, time=0, selected=0, request=0
const names = ['Great pickaxe','Bell hammer','Smith’s hammer','Great hammer','Gear staff','Long ladle']
const loader = new GLTFLoader()
const load = boss => boss.loading ??= (async()=>{
  boss.bytes = bytes(boss.glb)
  delete boss.glb
  const gltf = await loader.parseAsync(boss.bytes.buffer,'')
  const object = gltf.scene
  object.traverse(o=>{
    if(o.isMesh) {
      o.castShadow = o.receiveShadow = true
      o.frustumCulled = false
    }
  })
  const mixer = new T.AnimationMixer(object)
  for(const move of boss.moves) {
    move.coords = new Float32Array(bytes(move.points).buffer)
    delete move.points
    move.clip = gltf.animations.find(a=>a.name===move.name)
    if(!move.clip) throw Error('Missing clip ' + move.name)
  }
  const height = point(boss.moves[0],0,3).y * 1.34
  return Object.assign(boss,{object,mixer,height})
})()

// Make the roster portraits from each boss's actual guard pose.
function portrait(boss) {
  const camera = new T.PerspectiveCamera(26,1,.01,15)
  const pose = boss.moves.find(m=>m.name==='Guard')
  boss.mixer.clipAction(pose.clip).play()
  boss.mixer.update(0)
  const head = point(pose,0,3).add(new T.Vector3(0,boss.height*.127,0))
  camera.position.copy(head).add(new T.Vector3(-.64,.14,1.75).multiplyScalar(boss.height/1.73))
  camera.lookAt(head)
  const tmp = new T.Scene()
  tmp.environment = scene.environment
  for(const child of scene.children) if(child.isLight) {
    const l = child.clone()
    l.castShadow = false
    tmp.add(l)
  }
  tmp.add(boss.object)
  const off = new T.WebGLRenderTarget(144,144,{colorSpace:T.SRGBColorSpace})
  renderer.setRenderTarget(off)
  renderer.render(tmp,camera)
  const pixels = new Uint8Array(144*144*4)
  renderer.readRenderTargetPixels(off,0,0,144,144,pixels)
  renderer.setRenderTarget(null)
  off.dispose()
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = 144
  const context = canvas.getContext('2d'), pic = context.createImageData(144,144)
  for(let y=0;y<144;y++) pic.data.set(pixels.subarray(y*576,(y+1)*576),(143-y)*576)
  context.putImageData(pic,0,0)
  boss.thumb.src = canvas.toDataURL()
  tmp.remove(boss.object)
  for(const l of tmp.children) l.dispose()
  boss.mixer.stopAllAction()
}
for(const [i,boss] of bosses.entries()) {
  if(i===4) $('roster').insertAdjacentHTML('beforeend','<div class="kicker mini">Mini-bosses</div>')
  const btn = document.createElement('button')
  boss.thumb = new Image()
  boss.thumb.alt = ''
  const label = document.createElement('span')
  label.innerHTML = boss.name.replace(/^The /,'') + '<small>'+names[i]+'</small>'
  btn.append(boss.thumb,label)
  btn.onclick = ()=>openBoss(i)
  $('roster').append(btn)
  $('phone').add(new Option(boss.name,i))
}
$('phone').onchange = e=>openBoss(+e.target.value)
async function openBoss(i) {
  const token = ++request
  $('loading').hidden = false
  $('loading').textContent = 'Loading ' + bosses[i].name + '…'
  const next = await load(bosses[i])
  if(token!==request) return
  if(!next.thumb.src) portrait(next)
  if(model) {
    scene.remove(model.object)
    model.mixer.stopAllAction()
  }
  selected = i
  model = next
  scene.add(model.object)
  floor.scale.setScalar(model.height/1.86)
  $('loading').hidden = true
  document.querySelectorAll('[inert]').forEach(el=>el.inert=false)
  buttons($('roster'), i)
  $('phone').value = i
  $('name').textContent = model.name
  $('moves').replaceChildren()
  model.moves.forEach((m,j)=>{
    if(m.name==='Guard') $('moves').insertAdjacentHTML('beforeend','<i class="sep"></i>')
    const b = document.createElement('button')
    b.textContent = m.name
    if(!m.marks.length) b.className = 'basic'
    b.onclick = ()=>choose(j)
    $('moves').append(b)
  })
  hands = false
  pressed($('grips'),false)
  choose(0)
  view(5)
}
function play(on) {
  playing = on
  const shape = on ? 'M8 5v14M16 5v14' : 'M6 4l13 8-13 8Z'
  $('play').innerHTML = '<svg viewBox="0 0 24 24"><path d="'+shape+'" style="stroke-width:3"/></svg>'+(on?'Pause':'Play')
}
function choose(i) {
  model.mixer.stopAllAction()
  move = model.moves[i]
  action = model.mixer.clipAction(move.clip)
  action.setLoop(T.LoopOnce,1)
  action.clampWhenFinished = true
  action.reset().play()
  action.paused = true
  seek.max = move.frames-1
  $('move').textContent = move.name
  buttons($('moves'),i)
  $('ticks').replaceChildren()
  move.marks.forEach((f,j)=>{
    const b = document.createElement('button')
    b.style.left = f/(move.frames-1)*100+'%'
    b.title = 'Hit '+(j+1)+' · Frame '+f
    b.onclick = ()=>pauseAt(f)
    $('ticks').append(b)
  })
  $('hits').hidden = !move.marks.length
  $('jump').hidden = !move.marks.length
  $('jump').textContent = move.jump ? 'Check return' : 'Recovery'
  $('jump').title = move.jump ? 'Step through the change in hand position' : 'Pause after the last hit'
  trail.geometry.dispose()
  trail.geometry = new T.BufferGeometry().setFromPoints(Array.from({length:move.frames},(_,i)=>point(move,i,2)))
  show(0)
  if(viewIndex>=0) view(viewIndex)
  play(true)
}
function hitIndex() {
  return Math.max(0,move.marks.findIndex(f=>f>frame))
}
function updateStatus() {
  if(hands) {
    const span = point(move,frame,0).distanceTo(point(move,frame,1))
    $('state').textContent = 'Grip points · '+Math.round(span*100)+' cm apart'
  } else {
    $('state').textContent = move.marks.length ? (move.marks.length===1?'Single hit':move.marks.length+' hits') : 'Movement'
  }
}
function show(f) {
  dirty = true
  frame = T.MathUtils.clamp(f,0,move.frames-1)
  updateStatus()
  time = frame/model.fps
  action.time = Math.min(time,move.clip.duration)
  model.mixer.update(0)
  seek.value = frame
  seek.style.setProperty('--pct',(frame/(move.frames-1)*100)+'%')
  $('frameLabel').textContent = 'Frame '+frame+' / '+(move.frames-1)
  $('time').textContent = time.toFixed(2)+' s / '+((move.frames-1)/model.fps).toFixed(2)+' s'
  const n = move.marks.indexOf(frame)
  $('phase').textContent = !move.marks.length ? move.name : n!==-1 ? 'Hit '+(n+1) :
    frame < move.marks[0] ? 'Wind-up' : frame > move.marks.at(-1) ? 'Recovery' : 'Follow-through'
  $('hits').textContent = move.marks.length>1 ? '◆ Hit '+(hitIndex()+1)+' / '+move.marks.length : '◆ Hit'
  if(arc) {
    const first = Math.max(0,frame-30)
    trail.geometry.setDrawRange(first,frame-first+1)
    tip.position.copy(point(move,frame,2))
  }
  if(hands) {
    const delta = handCenter().sub(orbit.target)
    orbit.target.add(delta)
    cam.position.add(delta)
  }
}
function handCenter() {
  return point(move,frame,0).lerp(point(move,frame,1),.5)
}
function view(i) {
  if(!move) return
  dirty = true
  updateStatus()
  viewIndex = i
  buttons($('views'),i===5 ? -1 : i)
  const a = [0, Math.PI/2,-Math.PI/2,Math.PI,0,-.82][i]
  const dir = new T.Vector3(Math.sin(a),i===4 ? 90 : .16,Math.cos(a)).normalize()
  const h = model.height
  if(hands) {
    orbit.target.copy(handCenter())
    cam.position.copy(orbit.target).addScaledVector(dir,h*.87 / Math.min(1,cam.aspect))
  } else {
    // Fit the whole swing using the captured head, weapon and ground positions.
    const high = Math.max(h*1.15,...Array.from({length:move.frames},(_,f)=>Math.max(move.coords[f*12+7]+.12,move.coords[f*12+10]+h*.16)))
    orbit.target.set(0, high*.48, 0)
    const across = new T.Vector3().crossVectors(cam.up,dir).normalize()
    const up = new T.Vector3().crossVectors(dir,across)
    let distance = 0
    function fit(p, margin) {
      p.sub(orbit.target)
      const extent = Math.max((Math.abs(p.dot(across))+margin)/cam.aspect,Math.abs(p.dot(up))+margin)
      distance = Math.max(distance, p.dot(dir) + extent / Math.tan(cam.fov*Math.PI/360)*1.16)
    }
    for(let f=0;f<move.frames;f++) {
      fit(point(move,f,3),h*.16)
      fit(point(move,f,2),h*.13)
      fit(point(move,f,0),h*.13)
    }
    fit(new T.Vector3(0,0,h*.25),.12)
    fit(new T.Vector3(0,0,-h*.25),.12)
    cam.position.copy(orbit.target).addScaledVector(dir,distance)
  }
  orbit.update()
}
views.forEach((b,i)=>b.onclick=()=>{
  if(i===5) {
    hands = false
    pressed($('grips'),hands)
  }
  view(i)
})
orbit.addEventListener('change',()=>{dirty=true})
orbit.addEventListener('start',()=>{
  viewIndex = -1
  buttons($('views'),-1)
})
$('grips').onclick = ()=>{
  hands = !hands
  updateStatus()
  pressed($('grips'),hands)
  if(viewIndex>=0) view(viewIndex)
  else {
    const direction = cam.position.clone().sub(orbit.target).normalize()
    orbit.target.copy(hands ? handCenter() : new T.Vector3(0,model.height*.54,0))
    cam.position.copy(orbit.target).addScaledVector(direction,model.height*(hands ? .9 : 2.9))
    orbit.update()
  }
}
$('arc').onclick = ()=>{
  arc = !arc
  pressed($('arc'),arc)
  trail.visible = tip.visible = arc
  show(frame)
}
function pauseAt(f) { play(false); show(f) }
function toggle() {
  if(!playing && frame===move.frames-1) show(0)
  play(!playing)
}
$('play').onclick = toggle
$('prev').onclick = ()=>pauseAt(frame-1)
$('next').onclick = ()=>pauseAt(frame+1)
$('hits').onclick = ()=>pauseAt(move.marks[hitIndex()])
$('jump').onclick = ()=>{
  pauseAt(move.jump ? move.jump.frame-1 : move.marks.at(-1)+15)
  if(move.jump) toast('Step forward once to check the return')
}
$('replay').onclick = ()=>{ show(0); play(true) }
$('loop').onclick = ()=>{ loop=!loop; pressed($('loop'),loop) }
seek.oninput = ()=>pauseAt(+seek.value)
window.addEventListener('keydown',e=>{
  if(!move || e.metaKey || e.ctrlKey || e.altKey || e.target.tagName==='SELECT') return
  const key = e.key
  if(!['ArrowLeft','ArrowRight',' ','Home','End'].includes(key)) return
  e.preventDefault()
  if(key===' ') toggle()
  else if(key==='Home') pauseAt(0)
  else if(key==='End') pauseAt(move.frames-1)
  else pauseAt(frame+(key==='ArrowRight'?1:-1)*(e.shiftKey?10:1))
})
$('save').onclick = ()=>{
  const a = document.createElement('a')
  a.href = URL.createObjectURL(new Blob([model.bytes],{type:'model/gltf-binary'}))
  a.download = model.name + '.glb'
  a.click()
  setTimeout(()=>URL.revokeObjectURL(a.href),30000)
}
$('copy').onclick = async()=>{
  play(false)
  const angle = viewIndex===5 ? 'three-quarter view' : viewIndex<0 ? 'orbit '+Math.round(orbit.getAzimuthalAngle()*180/Math.PI)+'°' : views[viewIndex].textContent
  const note = [model.name, move.name, 'frame '+frame+' ('+(frame/model.fps).toFixed(2)+' s)',angle+(hands?' · hands':'')].join(' · ')
  try {
    await navigator.clipboard.writeText(note)
    toast('Copied the frame details')
  } catch { window.prompt('Copy these frame details',note) }
}
function resize() {
  const w = stage.clientWidth,h = Math.max(stage.clientHeight,1)
  cam.aspect = w/h
  cam.updateProjectionMatrix()
  renderer.setSize(w,h)
  dirty = true
  if(viewIndex>=0) view(viewIndex)
}
new ResizeObserver(resize).observe(stage)
resize()
let last = 0
function animate(stamp) {
  const dt = Math.min(.1,(stamp-last)/1000)
  last = stamp
  if(move && playing) {
    const t = time + dt*Number($('speed').value)
    if(t >= move.frames/model.fps && !loop) { pauseAt(move.frames-1) }
    else {
      const next = t%(move.frames/model.fps)
      const f = Math.floor(next*model.fps)
      if(f!==frame) show(f)
      time = next
    }
  }
  orbit.update()
  if(dirty) { renderer.render(scene,cam); dirty = false }
  requestAnimationFrame(animate)
}
openBoss(0).then(async()=>{
  requestAnimationFrame(animate)
  for(const boss of bosses.slice(1)) {
    await load(boss)
    if(!boss.thumb.src) portrait(boss)
  }
})
