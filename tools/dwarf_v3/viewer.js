import { harness } from './harness.js';
import * as T from 'three';
import { cape, tailor } from './tailor.js';
import { wardrobe } from './armor.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const $ = id => document.getElementById(id);
const FRAME_RATE = 30;
const clamp = T.MathUtils.clamp;

// Paint in bind space so wear follows the skin throughout the recorded motion.
function wearColors(mesh) {
  const { name, geometry } = mesh;
  const points = geometry.attributes.position;
  const colors = new Float32Array(points.count * 3);
  const smooth = T.MathUtils.smoothstep;
  for (let i = 0; i < points.count; i++) {
    const x = points.getX(i), y = points.getY(i), z = points.getZ(i);
    const grain = .5 + .25 * Math.sin(76*x + 14*z + 3*Math.sin(45*y))
      + .25 * Math.sin(161*z - 60*y + 5*Math.cos(31*x));
    let dirt = 0;
    if (name === 'body_shirt') {
      dirt = .48 * (1 - smooth(y + .04*grain, .43, .57)) + .14*grain;
    } else if (name === 'body_shorts') {
      dirt = .37 * (1 - smooth(y + .03*grain, .27, .36)) + .17*grain;
    } else if (name.startsWith('body_foot') || name === 'body_torso') {
      dirt = .63 * (1 - smooth(y + .038*grain, .04, .22));
    } else if (name === 'body_head') {
      dirt = .26 * (1 - smooth(y, .74, 1.02)) + .08*grain;
    }
    colors.set([1 - dirt*.86, 1 - dirt, 1 - dirt*1.13], i*3);
  }
  return new T.BufferAttribute(colors, 3);
}

function setVersion(model, revised) {
  model.revised = revised;
  model.gear.group.visible = revised;
  model.cape.mesh.visible = revised && $('cape').checked;
  const [width, height] = model.root.userData.buildScale;
  model.root.scale.set(revised ? width : 1, revised ? height : 1, 1);
  for (const mesh of model.parts) {
    if (mesh.morphTargetInfluences) mesh.morphTargetInfluences[0] = Number(revised);
    mesh.material = revised ? mesh.userData.dressed : mesh.userData.plain;
    const material = mesh.material;
    const colors = revised ? mesh.userData.wear : mesh.userData.original;
    if (colors) mesh.geometry.setAttribute('color', colors);
    else mesh.geometry.deleteAttribute('color');
    material.vertexColors = Boolean(colors);
    material.needsUpdate = true;
    material.color.copy(mesh.userData.base);
    if (!revised) continue;
    if (mesh.name === 'body_shirt') material.color.multiplyScalar(.69);
    if (mesh.name === 'body_shorts') material.color.multiplyScalar(.81);
    if (mesh.name === 'body_rings') material.color.multiply(new T.Color(1,.83,.62));
    if (mesh.name === 'body_head') material.color.multiply(new T.Color(1,.95,.90));
  }
}

async function decode(loader, data) {
  const packed = Uint8Array.fromBase64
    ? Uint8Array.fromBase64(data) : Uint8Array.from(atob(data), byte => byte.charCodeAt(0));
  const stream = new Blob([packed]).stream().pipeThrough(new DecompressionStream('gzip'));
  return loader.parseAsync(await new Response(stream).arrayBuffer(), '');
}

function contactMap() {
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = 128;
  const ctx = canvas.getContext('2d');
  const falloff = ctx.createRadialGradient(64,64,1,64,64,63);
  falloff.addColorStop(0,'rgba(0,0,0,.8)');
  falloff.addColorStop(.42,'rgba(0,0,0,.54)');
  falloff.addColorStop(1,'rgba(0,0,0,0)');
  ctx.fillStyle = falloff;
  ctx.fillRect(0,0,128,128);
  return new T.CanvasTexture(canvas);
}

async function start() {
  const stage = $('stage');
  const renderer = new T.WebGLRenderer({antialias:true, alpha:true});
  renderer.setPixelRatio(Math.min(devicePixelRatio,1.7));
  renderer.toneMapping = T.ACESFilmicToneMapping;
  renderer.toneMappingExposure = .98;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = T.PCFShadowMap;
  renderer.domElement.setAttribute('aria-label', 'Dwarf model. Use the camera buttons for set views.');
  stage.appendChild(renderer.domElement);
  const scene = new T.Scene();
  const pmrem = new T.PMREMGenerator(renderer);
  const room = new RoomEnvironment();
  scene.environment = pmrem.fromScene(room,.08).texture;
  scene.environmentIntensity = .31;
  room.dispose();
  pmrem.dispose();
  scene.add(new T.HemisphereLight(0xffe7c9,0x81919f,1.16));
  const light = (color,energy,position) => {
    const lamp = new T.DirectionalLight(color,energy);
    lamp.position.set(...position);
    scene.add(lamp);
    return lamp;
  };
  const key = light(0xffe0b9,2.55,[-3,6,5]);
  key.castShadow = true;
  key.shadow.mapSize.set(2048,2048);
  Object.assign(key.shadow.camera,{left:-2.7,right:2.7,top:2.7,bottom:-2.4,far:17});
  key.shadow.normalBias = .023;
  key.shadow.bias = -.00015;
  light(12443356,1.03,[3,2.5,3]);
  light(16760196,2.45,[-1,4,-4]);
  const floor = new T.Mesh(new T.PlaneGeometry(200,200),new T.ShadowMaterial({opacity:.14}));
  floor.rotation.x = -Math.PI/2;
  floor.position.y = -.004;
  floor.receiveShadow = true;
  scene.add(floor);
  const camera = new T.PerspectiveCamera(32,1,.06,120);
  const controls = new OrbitControls(camera,renderer.domElement);
  controls.enableDamping = true;
  controls.dampingFactor = .12;
  controls.minDistance = .68;
  controls.maxDistance = 25;
  controls.maxPolarAngle = Math.PI*.52;
  controls.screenSpacePanning = true;
  const loader = new GLTFLoader();
  const map = contactMap();
  const models = await Promise.all(DWARF_MODELS.map(async (data,index) => {
    const {scene:root,animations} = await decode(loader,data);
    const mixer = new T.AnimationMixer(root);
    const parts = [];
    root.traverse(mesh=>{
      if (!mesh.isMesh) return;
      mesh.frustumCulled = false;
      mesh.castShadow = mesh.receiveShadow = true;
      mesh.material = mesh.material.clone();
      mesh.userData.original = mesh.geometry.attributes.color;
      mesh.userData.wear = wearColors(mesh);
      mesh.userData.base = mesh.material.color.clone();
      parts.push(mesh);
    });
    const actions = new Map(animations.map(clip=>[clip.name,mixer.clipAction(clip)]));
    scene.add(root);
    const shadow = new T.Mesh(new T.PlaneGeometry(1.16,.73),
      new T.MeshBasicMaterial({map,transparent:true,depthWrite:false,opacity:.62}));
    shadow.rotation.x = -Math.PI/2;
    shadow.position.set(0,.004,.11);
    scene.add(shadow);
    const shirt = parts.find(part=>part.name==='body_shirt');
    const gear = harness(root,shirt,index);
    const cloak = cape(root,shirt,index,gear.straps);
    const motion = tailor(parts,index,gear.belt);
    return {root,parts,mixer,actions,shadow,motion,gear,cape:cloak};
  }));
  const dress = wardrobe(models,data=>decode(loader,data));
  const versions = [...$('versions').children];
  function version(index) {
    $('cape').disabled = index===0;
    versions.forEach((button,i)=>button.setAttribute('aria-pressed',index===i));
    for (const model of models) setVersion(model,index===1);
    dress();
  }
  versions.forEach((button,i)=>button.onclick=()=>version(i));
  version(1);
  $('cape').onchange=()=>{
    for (const model of models) model.cape.mesh.visible = model.revised && $('cape').checked;
  };
  const CLIPS = Object.fromEntries([...models[0].actions].map(([name,action])=>[name,action.getClip().duration]));
  const characters = [...$('characters').querySelectorAll('button')];
  const clipButtons = [...$('clips').querySelectorAll('button')];
  const faceButton = $('angles').querySelector('[data-angle="face"]');
  let selected=0, clip, blend=1, time=0;
  let playing = !matchMedia('(prefers-reduced-motion: reduce)').matches;
  let last=performance.now(), lastFrame=-1, angle='reset';
  const lineup = ()=>selected===models.length;
  function cameraView(view) {
    const face = view==='face' && !lineup();
    const theta = {front:0,side:Math.PI/2,back:Math.PI,face:-.27,reset:lineup()?0:-.35}[view];
    const targetY = face?.985:.63;
    const distance = lineup()?Math.max(3.4,9.06/camera.aspect)
      :face?Math.max(1.54,1.27/camera.aspect):Math.max(2.93,2.29/camera.aspect);
    controls.target.set(0,targetY,0);
    camera.position.set(Math.sin(theta)*distance,targetY+(face?.12:distance*.09),Math.cos(theta)*distance);
    controls.update();
    angle=view;
  }
  function resize() {
    const {clientWidth:width,clientHeight:height}=stage;
    camera.aspect=width/Math.max(height,1);
    camera.updateProjectionMatrix();
    renderer.setSize(width,height,false);
    if(angle) cameraView(angle);
  }
  function selectCharacter(index) {
    selected=index;
    stage.dataset.lineup=String(lineup());
    for(const [i,model] of models.entries()){
      model.root.visible=model.shadow.visible=lineup()||i===index;
      model.root.position.x=model.shadow.position.x=lineup()?(i-1.5)*1.15:0;
      model.root.rotation.y=lineup()?(1.5-i)*.02:0;
    }
    characters.forEach((button,i)=>button.setAttribute('aria-pressed',i===selected));
    faceButton.disabled=lineup();
    cameraView('reset');
  }
  function setPlaying(value) {
    playing=value;
    $('play').textContent=value?'Pause':'Play';
  }
  const frame=()=>Math.round(time/CLIPS[clip]*Number($('seek').max));
  function updateTimeline() {
    const current=frame();
    if(current===lastFrame) return;
    lastFrame=current;
    $('seek').value=current;
    $('time').textContent=time.toFixed(2)+' s';
  }
  function scrub(value) {
    setPlaying(false);
    blend=1;
    time=clamp(value/Number($('seek').max),0,1)*CLIPS[clip];
    updateTimeline();
  }
  function setClip(value) {
    if(value===clip) return;
    blend=clip&&playing?0:1;
    for(const model of models){
      model.previous=model.actions.get(clip);
      model.mixer.stopAllAction();
      if(blend===0){
        model.previous.play();
        model.previous.time=time;
        model.previous.paused=true;
      }
      const action=model.actions.get(value);
      action.reset().play();
      action.paused=true;
    }
    clip=value;
    time=0;
    $('seek').max=Math.round(CLIPS[clip]*FRAME_RATE);
    lastFrame=-1;
    updateTimeline();
    clipButtons.forEach(button=>button.setAttribute('aria-pressed',button.dataset.clip===clip));
  }
  characters.forEach((button,i)=>button.onclick=()=>selectCharacter(i));
  clipButtons.forEach(button=>button.onclick=()=>setClip(button.dataset.clip));
  $('angles').querySelectorAll('button').forEach(button=>button.onclick=()=>cameraView(button.dataset.angle));
  controls.addEventListener('start',()=>{angle=null;});
  $('seek').oninput=event=>scrub(Number(event.target.value));
  $('play').onclick=()=>setPlaying(!playing);
  $('prev').onclick=()=>scrub(frame()-1);
  $('next').onclick=()=>scrub(frame()+1);
  window.addEventListener('keydown',event=>{
    if(event.target.closest('button,input,select')) return;
    if(event.code==='Space'){
      event.preventDefault();
      setPlaying(!playing);
    } else if(event.key==='ArrowLeft'||event.key==='ArrowRight'){
      event.preventDefault();
      scrub(frame()+(event.key==='ArrowRight'?1:-1));
    }
  });
  resize();
  setClip('Standing');
  selectCharacter(0);
  setPlaying(playing);
  if(location.hash==='#leather'){
    setPlaying(false);
    $('armor').value='leather';
    await $('armor').onchange();
    cameraView('face');
  }
  new ResizeObserver(resize).observe(stage);
  $('status').hidden=true;
  renderer.setAnimationLoop(now=>{
    const dt=clamp((now-last)/1000,0,.05);
    last=now;
    if(playing){
      time=(time+dt*Number($('speed').value))%CLIPS[clip];
      blend=Math.min(1,blend+dt/.18);
    }
    const weight=T.MathUtils.smoothstep(blend,0,1);
    for(const model of models){
      if(model.previous){
        model.previous.setEffectiveWeight(1-weight);
        if(blend===1){
          model.previous.stop();
          model.previous=null;
        }
      }
      const action=model.actions.get(clip);
      action.setEffectiveWeight(weight);
      if(!model.root.visible) continue;
      action.time=time;
      model.mixer.update(0);
      const phase=time/CLIPS[clip]*Math.PI*2;
      const effort={Standing:0,Walk:.26,Run:.66,Sprint:1}[clip];
      model.motion.phase.value=phase;
      model.motion.capeLift.value=model.cape.mesh.visible?model.motion.clearance:0;
      model.motion.effort.value=effort*weight;
      model.fitBeard?.(effort*weight);
      model.gear.update(phase,effort*weight);
      model.cape.update(phase,effort*weight);
    }
    updateTimeline();
    controls.update();
    renderer.render(scene,camera);
  });
}
start().catch(error=>{
  console.error(error);
  $('status').hidden=false;
  $('status').textContent='The 3D viewer could not start. Open this file in a current browser with WebGL enabled.';
});
