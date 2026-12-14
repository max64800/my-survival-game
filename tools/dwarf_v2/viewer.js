import * as T from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

const $ = id => document.getElementById(id);
const TAU = 2 * Math.PI;
const FRAME_RATE = 30;
const CLIPS = { idle: 4, walk: 1.2, hop: 2, shake: 2.6 };
const looks = [
  { rhythm: .15, energy: 1, tilt: -.025 },
  { rhythm: .48, energy: .82, tilt: .025 },
  { rhythm: .51, energy: .70, tilt: -.033 },
  { rhythm: .10, energy: 1.15, tilt: .035 },
];
const clamp = T.MathUtils.clamp;
const mix = T.MathUtils.lerp;
const ease = t => {
  const u = clamp(t, 0, 1);
  return u * u * (3 - 2 * u);
};
const ramp = (t, from, to) => ease((t - from) / (to - from));
const pulse = (t, start, peak, end) => ramp(t, start, peak) * (1 - ramp(t, peak, end));

function playbackPose(clip, t, look) {
  const phase = TAU * t / CLIPS[clip];
  const breathing = Math.sin(phase + look.rhythm * TAU);
  const e = look.energy;
  const p = {
    x: .014 * breathing, y: -.024 + .011 * breathing, z: 0, pitch: .019,
    roll: look.tilt + .015 * breathing, yaw: .035 * Math.sin(phase + look.rhythm),
    headX: .025 * breathing, headY: -.039 * Math.sin(phase + .8), headZ: -.014 * breathing,
    leftArm: .08 + .018 * breathing, rightArm: -.03 - .02 * breathing,
    spread: .15, elbow: -.19, strideL: .045, strideR: -.045, liftL: 0, liftR: 0,
    footL: 0, footR: 0, springX: .009 * Math.sin(phase - .7), springZ: .007 * breathing,
    springY: .005 * Math.cos(phase - .5), jump: 0,
  };
  if (clip === 'walk') {
    const wave = phase + look.rhythm * .45;
    const step = Math.cos(wave);
    const swing = Math.sin(wave);
    p.x = .037 * Math.sin(wave - .8);
    p.y = -.058 + .032 * Math.cos(wave * 2);
    p.pitch = .095;
    p.roll = .047 * step;
    p.yaw = -.13 * step;
    p.headY = .06 * step;
    p.headX = -.046 + .024 * Math.sin(wave * 2);
    p.leftArm = -.47 * step * e;
    p.rightArm = .47 * step * e;
    p.elbow = -.25;
    p.strideL = .328 * step * e;
    p.strideR = -.328 * step * e;
    p.liftL = .14 * Math.max(0, -swing) ** 1.55;
    p.liftR = .14 * Math.max(0, swing) ** 1.55;
    p.footL = -.21 * p.liftL / .14;
    p.footR = -.21 * p.liftR / .14;
    p.springX = .042 * Math.sin(wave - .9) * e;
    p.springZ = .065 * Math.cos(wave * 2 - 1.1) * e;
    p.springY = .035 * Math.sin(wave * 2 - 1) * e;
  }
  if (clip === 'hop') {
    const crouch = pulse(t, .09, .36, .52);
    const land = pulse(t, .92, 1.047, 1.43);
    const air = clamp((t - .50) / .47, 0, 1);
    const leap = 4 * air * (1 - air);
    const follow = (t > .95) ? Math.exp(-(t - .95) * 6) * Math.sin((t - .95) * 24) : 0;
    p.jump = leap * (.27 + e * .12);
    p.y = -.023 - .24 * crouch - .185 * land - .052 * leap;
    p.z = -.105 * crouch - .063 * land;
    p.pitch = .42 * crouch + .34 * land - .13 * leap;
    p.headX = -.29 * crouch - .16 * land + .11 * leap;
    p.headY *= .45;
    p.leftArm = p.rightArm = .57 * crouch - .93 * leap - .32 * land;
    p.spread += .29 * leap + .15 * land;
    p.elbow = -.23 - .27 * leap;
    p.liftL = .11 * leap;
    p.liftR = .08 * leap;
    p.strideL += .09 * leap;
    p.strideR -= .055 * leap;
    p.springZ = .13 * pulse(t, .49, .80, 1.14) + .17 * follow;
    p.springY = -.066 * leap + .12 * follow;
    p.springX = .036 * follow;
  }
  if (clip === 'shake') {
    const windup = pulse(t, .16, .43, .61);
    const amount = ramp(t, .45, .70) * (1 - ramp(t, 1.20, 1.67));
    const shake = Math.sin((t - .55) * 19) * amount * e;
    const lag = Math.sin((t - .66) * 19) * (ramp(t, .54, .78) * (1 - ramp(t, 1.31, 1.84))) * e;
    p.y -= .055 * windup + .033 * amount;
    p.pitch += .15 * windup;
    p.yaw += .16 * shake;
    p.roll += .07 * shake;
    p.headY += .27 * shake - .15 * windup;
    p.headZ -= .07 * shake;
    p.leftArm += .22 * windup + .2 * shake;
    p.rightArm -= .20 * shake;
    p.spread += .17 * amount;
    p.springX += .17 * lag;
    p.springZ += .105 * Math.abs(lag);
    p.springY += .035 * lag;
  }
  return p;
}

function batchMeshes(parent, movingMeshes) {
  const byMaterial = new Map();
  for (const child of [...parent.children]) {
    if (!child.isMesh) {
      batchMeshes(child, movingMeshes);
      continue;
    }
    child.updateMatrix();
    const geometry = child.geometry.clone().applyMatrix4(child.matrix);
    const group = byMaterial.get(child.material) ?? [];
    group.push(geometry);
    byMaterial.set(child.material, group);
    child.geometry.dispose();
    parent.remove(child);
  }
  for (const [material, parts] of byMaterial) {
    const geometry = mergeGeometries(parts);
    parts.forEach(part => part.dispose());
    const mesh = new T.Mesh(geometry, material);
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    parent.add(mesh);
    if (parent.userData.flex && !parent.name.startsWith('Swing_Pouch')) {
      const pos = geometry.getAttribute('position');
      pos.setUsage(T.DynamicDrawUsage);
      mesh.frustumCulled = false;
      const rest = pos.array.slice();
      const weights = new Float32Array(pos.count);
      const crest = parent.name.startsWith('Swing_Crest');
      for (let i = 0; i < pos.count; i++) {
        const reach = crest ? Math.max(0, rest[i*3+1] * .69 - rest[i*3+2] * .78) : -rest[i*3+1];
        weights[i] = ease(reach / parent.userData.flex);
      }
      movingMeshes.push({ pos, rest, weights, weight: parent.userData.weight ?? 1,
        back: parent.name.startsWith('Swing_Back'), crest });
    }
  }
}

function setLeg(model, side, p, stride, lift, footPitch) {
  const [hip, knee, foot] = model.legs[side];
  const ankleY = .142 + lift + p.jump;
  const height = hip.position.y - ankleY;
  const reachZ = stride - p.z;
  const distance = clamp(Math.hypot(height, reachZ), .15, .8195);
  const a = .418;
  const b = .402;
  const hipAngle = Math.acos(clamp((a*a + distance*distance - b*b) / (2*a*distance), -1, 1));
  const kneeAngle = Math.PI - Math.acos(clamp((a*a+b*b-distance*distance)/(2*a*b), -1, 1));
  hip.rotation.x = -Math.atan2(reachZ, height) - hipAngle;
  knee.rotation.x = kneeAngle;
  foot.rotation.x = -hip.rotation.x - knee.rotation.x + footPitch;
}

function applyPose(model, p, followThrough) {
  const { pelvis, chest, head, pouch, limbs, legs, movingMeshes } = model;
  pelvis.position.set(p.x, .935 + p.y + p.jump, .005 + p.z);
  chest.rotation.set(p.pitch, p.yaw, p.roll);
  head.rotation.set(p.headX, p.headY, p.headZ);
  for (const [side, sign] of [['L', -1], ['R', 1]]) {
    const [shoulder, elbow, hand] = limbs[side];
    const arm = side === 'L' ? p.leftArm : p.rightArm;
    shoulder.rotation.set(arm, sign * -.08, sign * p.spread);
    elbow.rotation.set(p.elbow - .18 * Math.max(0, -arm), 0, sign * .038);
    hand.rotation.set(-.07 + arm * .13, sign * -.06, 0);
    legs[side][0].position.set(sign * .244 + p.x, pelvis.position.y, pelvis.position.z);
  }
  setLeg(model, 'L', p, p.strideL, p.liftL, p.footL);
  setLeg(model, 'R', p, p.strideR, p.liftR, p.footR);
  pouch.rotation.set(p.springZ * -3.5 * followThrough, 0, p.springX * 2.9 * followThrough);
  for (const { pos, rest, weights, weight, back, crest } of movingMeshes) {
    const x = p.springX * weight * followThrough * (crest ? .76 : 1);
    const y = p.springY * weight * followThrough * (crest ? 1.05 : .82);
    // Chest and shoulders limit inward travel. The ends have room to fall or flare outward.
    const z = (back ? clamp(-p.springZ * .88, -.17, .015) : Math.max(-.022, p.springZ)) * weight * followThrough;
    for (let i = 0, v = 0; i < weights.length; i++, v += 3) {
      const w = weights[i];
      pos.array[v] = rest[v] + x * w;
      pos.array[v + 1] = rest[v + 1] + y * w;
      pos.array[v + 2] = rest[v + 2] + z * w;
    }
    pos.needsUpdate = true;
  }
  model.pose = p;
}

async function decode(loader, data) {
  const packed = Uint8Array.from(atob(data), byte => byte.charCodeAt(0));
  const stream = new Blob([packed]).stream().pipeThrough(new DecompressionStream('gzip'));
  const gltf = await loader.parseAsync(await new Response(stream).arrayBuffer(), '');
  return gltf.scene.children[0];
}

function contactMap() {
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = 128;
  const ctx = canvas.getContext('2d');
  const falloff = ctx.createRadialGradient(64, 64, 1, 64, 64, 63);
  falloff.addColorStop(0, 'rgba(0,0,0,.8)');
  falloff.addColorStop(.42, 'rgba(0,0,0,.54)');
  falloff.addColorStop(1, 'rgba(0,0,0,0)');
  ctx.fillStyle = falloff;
  ctx.fillRect(0, 0, 128, 128);
  return new T.CanvasTexture(canvas);
}

async function start() {
  const stage = $('stage');
  const renderer = new T.WebGLRenderer({ antialias: true, alpha: true });
  renderer.setPixelRatio(Math.min(devicePixelRatio, 1.7));
  renderer.toneMapping = T.ACESFilmicToneMapping;
  renderer.toneMappingExposure = .98;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = T.PCFShadowMap;
  renderer.domElement.setAttribute('aria-label', 'Dwarf model. Use the camera buttons for set views.');
  stage.appendChild(renderer.domElement);

  const scene = new T.Scene();
  const pmrem = new T.PMREMGenerator(renderer);
  const room = new RoomEnvironment();
  scene.environment = pmrem.fromScene(room, .08).texture;
  scene.environmentIntensity = .31;
  room.dispose();
  pmrem.dispose();
  scene.add(new T.HemisphereLight(0xffe7c9, 0x81919f, 1.16));
  const light = (color, energy, position) => {
    const lamp = new T.DirectionalLight(color, energy);
    lamp.position.set(...position);
    scene.add(lamp);
    return lamp;
  };
  const key = light(0xffe0b9, 2.55, [-3, 6, 5]);
  key.castShadow = true;
  key.shadow.mapSize.set(2048, 2048);
  Object.assign(key.shadow.camera, { left: -4.9, right: 4.9, top: 3.9, bottom: -3.9, far: 17 });
  key.shadow.normalBias = .023;
  key.shadow.bias = -.00015;
  light(0xbddedc, 1.03, [3, 2.5, 3]);
  light(0xffbd84, 2.45, [-1, 4, -4]);
  const ground = new T.Mesh(new T.PlaneGeometry(200, 200), new T.ShadowMaterial({ opacity: .14 }));
  ground.rotation.x = -Math.PI / 2;
  ground.position.y = -.004;
  ground.receiveShadow = true;
  scene.add(ground);

  const camera = new T.PerspectiveCamera(32, 1, .06, 120);
  const controls = new OrbitControls(camera, renderer.domElement);
  controls.enableDamping = true;
  controls.dampingFactor = .12;
  controls.minDistance = .68;
  controls.maxDistance = 25;
  controls.maxPolarAngle = Math.PI * .52;
  controls.screenSpacePanning = true;

  const loader = new GLTFLoader();
  const map = contactMap();
  const models = await Promise.all(DWARF_MODELS.map(async data => {
    const root = await decode(loader, data);
    const get = name => {
      const node = root.getObjectByName(name);
      if (!node) throw new Error('Missing model joint: ' + name);
      return node;
    };
    const movingMeshes = [];
    batchMeshes(root, movingMeshes);
    scene.add(root);
    const shadow = new T.Mesh(new T.PlaneGeometry(2.1, 1.18),
      new T.MeshBasicMaterial({ map, transparent: true, depthWrite: false, opacity: .62 }));
    shadow.rotation.x = -Math.PI / 2;
    shadow.position.set(0, .004, .11);
    scene.add(shadow);
    return {
      root, shadow, movingMeshes, pose: null,
      pelvis: get('Pelvis'), chest: get('Chest'), head: get('Head'), pouch: get('Swing_Pouch'),
      limbs: Object.fromEntries(['L','R'].map(side => [side, ['Shoulder_', 'Elbow_', 'Hand_'].map(j => get(j + side))])),
      legs: Object.fromEntries(['L','R'].map(side => [side, ['Hip_', 'Knee_', 'Foot_'].map(j => get(j + side))])),
    };
  }));
  const characters = [...$('characters').querySelectorAll('button')];
  const clipButtons = [...$('clips').querySelectorAll('button')];
  const faceButton = $('angles').querySelector('[data-angle="face"]');
  let selected = 0;
  let clip = 'idle';
  let time = 0;
  let playing = !matchMedia('(prefers-reduced-motion: reduce)').matches;
  let last = performance.now();
  let transition = null;
  let lastFrame = -1;
  let angle = 'reset';

  const lineup = () => selected === models.length;
  function cameraView(view) {
    const face = view === 'face' && !lineup();
    const theta = { front: 0, side: Math.PI / 2, back: Math.PI, face: -.27, reset: lineup() ? 0 : -.35 }[view];
    const targetY = face ? (selected === 3 ? 2.12 : 2.04) : 1.37;
    const distance = lineup() ? Math.max(7.1, 15.3 / camera.aspect)
      : face ? Math.max(1.58, 1.05 / camera.aspect) : Math.max(5.72, 3.63 / camera.aspect);
    controls.target.set(0, targetY, 0);
    camera.position.set(Math.sin(theta) * distance, targetY + (face ? .12 : distance * .09), Math.cos(theta) * distance);
    controls.update();
    angle = view;
  }

  function resize() {
    const { clientWidth: width, clientHeight: height } = stage;
    camera.aspect = width / Math.max(height, 1);
    camera.updateProjectionMatrix();
    renderer.setSize(width, height, false);
    if (angle) cameraView(angle);
  }

  function selectCharacter(index) {
    selected = index;
    stage.dataset.lineup = String(lineup());
    for (const [i, model] of models.entries()) {
      model.root.visible = model.shadow.visible = lineup() || i === index;
      const x = lineup() ? (i - 1.5) * 1.93 : 0;
      model.root.position.x = model.shadow.position.x = x;
      model.root.rotation.y = lineup() ? (1.5 - i) * .05 : 0;
    }
    characters.forEach((button, i) => button.setAttribute('aria-pressed', i === selected));
    faceButton.disabled = lineup();
    cameraView('reset');
  }

  function setPlaying(value) {
    playing = value;
    $('play').textContent = value ? 'Pause' : 'Play';
  }

  const frame = () => Math.round(time * FRAME_RATE);
  function updateTimeline() {
    const current = frame();
    if (current === lastFrame) return;
    lastFrame = current;
    $('seek').value = current;
    $('time').textContent = (current / FRAME_RATE).toFixed(2) + ' s';
  }

  function scrub(frame) {
    setPlaying(false);
    transition = null;
    time = clamp(frame / FRAME_RATE, 0, CLIPS[clip]);
    updateTimeline();
  }

  function setClip(value) {
    if (value === clip) return;
    transition = playing ? { from: models.map(model => model.pose), elapsed: 0 } : null;
    clip = value;
    time = 0;
    $('seek').max = Math.round(CLIPS[clip] * FRAME_RATE);
    lastFrame = -1;
    updateTimeline();
    clipButtons.forEach(button => button.setAttribute('aria-pressed', button.dataset.clip === clip));
  }

  characters.forEach((button, i) => button.addEventListener('click', () => selectCharacter(i)));
  clipButtons.forEach(button => button.addEventListener('click', () => setClip(button.dataset.clip)));
  $('angles').querySelectorAll('button').forEach(button => {
    button.addEventListener('click', () => cameraView(button.dataset.angle));
  });
  controls.addEventListener('start', () => { angle = null; });
  $('seek').addEventListener('input', event => scrub(Number(event.target.value)));
  $('play').addEventListener('click', () => setPlaying(!playing));
  $('prev').addEventListener('click', () => scrub(frame() - 1));
  $('next').addEventListener('click', () => scrub(frame() + 1));
  window.addEventListener('keydown', event => {
    if (event.target.closest('button,input,select')) return;
    if (event.code === 'Space') {
      event.preventDefault();
      setPlaying(!playing);
    } else if (event.key === 'ArrowLeft' || event.key === 'ArrowRight') {
      event.preventDefault();
      scrub(frame() + (event.key === 'ArrowRight' ? 1 : -1));
    }
  });

  resize();
  selectCharacter(0);
  setPlaying(playing);
  new ResizeObserver(resize).observe(stage);
  $('status').hidden = true;
  renderer.setAnimationLoop(now => {
    const dt = clamp((now - last) / 1000, 0, .05);
    last = now;
    if (playing) {
      time = (time + dt * Number($('speed').value)) % CLIPS[clip];
      if (transition) {
        transition.elapsed += dt;
        if (transition.elapsed >= .20) transition = null;
      }
    }
    for (const [index, model] of models.entries()) {
      if (!model.root.visible) continue;
      const p = playbackPose(clip, time, looks[index]);
      if (transition?.from[index]) {
        const blend = ease(transition.elapsed / .20);
        for (const key of Object.keys(p)) p[key] = mix(transition.from[index][key], p[key], blend);
      }
      applyPose(model, p, 1);
      model.shadow.material.opacity = .59 - p.jump * .89;
      model.shadow.scale.setScalar(1 + p.jump * .35);
    }
    updateTimeline();
    controls.update();
    renderer.render(scene,camera);
  });
}

start().catch(error => {
  console.error(error);
  $('status').hidden = false;
  $('status').textContent = 'The 3D viewer could not start. Open this file in a current browser with WebGL enabled.';
});
