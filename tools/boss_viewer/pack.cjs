// Rebuild the rig's GLB with the game's refined surfaces and final 60 Hz poses.
// Keep the source skin, textures and bind matrices. No external URIs at play time.
const fs = require('node:fs'), path = require('node:path'), assert = require('node:assert/strict')
const root = path.resolve(__dirname, '../..')
const sizes = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4, MAT4: 16 }
const u32 = n => { const b = Buffer.alloc(4); b.writeUInt32LE(n); return b }
function pack(folder, id) {
  const read = f => fs.readFileSync(path.join(folder, f))
  const rec = JSON.parse(read(id + '.json'))
  const src = fs.readFileSync(path.join(root, 'assets/models/creatures', id + '.glb'))
  const end = 20 + src.readUInt32LE(12)
  const original = JSON.parse(src.subarray(20, end))
  const bin = src.subarray(end + 8)
  const g = {...original, bufferViews: [], accessors: [], animations: [], meshes: []}
  const chunks = []
  let bytes = 0
  function view(data) {
    const b = Buffer.from(data.buffer, data.byteOffset, data.byteLength)
    const pad = (-b.length) & 3
    chunks.push(b, Buffer.alloc(pad))
    const idx = g.bufferViews.push({buffer: 0, byteOffset: bytes, byteLength: b.length}) - 1
    bytes += b.length + pad
    return idx
  }
  function copy(idx) {
    const {byteOffset = 0, byteLength} = original.bufferViews[idx]
    return view(bin.subarray(byteOffset, byteOffset + byteLength))
  }
  function accessor(data, type, bounds = false) {
    const size = sizes[type]
    const a = {bufferView: view(data), type, count: data.length / size,
      componentType: data instanceof Uint16Array ? 5123 : data instanceof Uint32Array ? 5125 : 5126}
    assert(Number.isInteger(a.count) && a.count > 0)
    if (bounds) {
      a.min = Array(size).fill(Infinity)
      a.max = Array(size).fill(-Infinity)
      data.forEach((x, i) => {
        a.min[i % size] = Math.min(x, a.min[i % size])
        a.max[i % size] = Math.max(x, a.max[i % size])
      })
    }
    return g.accessors.push(a) - 1
  }
  for (const image of g.images) image.bufferView = copy(image.bufferView)
  const skin = g.skins[0]
  const inv = original.accessors[skin.inverseBindMatrices]
  skin.inverseBindMatrices = g.accessors.push({...inv, bufferView: copy(inv.bufferView)}) - 1
  const index = name => {
    const i = g.nodes.findIndex(n => n.name === name)
    assert(i >= 0, 'Unknown joint ' + name)
    return i
  }
  const rig = index('Rig')
  g.nodes[rig].scale = Array(3).fill(rec.scale)
  const mesh = read(id + '.mesh')
  for (const node of g.nodes) {
    if (node.mesh === undefined) continue
    if (rec.hidden.includes(node.name)) {
      delete node.mesh
      delete node.skin
      continue
    }
    const part = rec.parts[node.name]
    assert(part, 'Missing mesh ' + node.name)
    const bind = part.joints.map(n => skin.joints.indexOf(index(n)))
    assert(!bind.includes(-1))
    const primitives = []
    for (const s of part.surfaces) {
      const arr = (k, T = Float32Array) => new T(mesh.buffer, mesh.byteOffset + s[k][0], s[k][1] / 4)
      const tri = arr(12, Uint32Array)
      if (tri.length === 3 && tri[0] === tri[1]) continue
      // Godot uses clockwise faces. glTF uses counterclockwise.
      for (let i = 0; i < tri.length; i += 3) [tri[i],tri[i+2]] = [tri[i+2],tri[i]]
      const weights = arr(11), joints = arr(10, Uint32Array)
      for (let i = 0; i < weights.length; i += 4) {
        const sum = weights[i] + weights[i+1] + weights[i+2] + weights[i+3]
        assert(sum > 0)
        for (let j = i; j < i+4; j++) weights[j] /= sum
      }
      const material = g.materials.findIndex(m => m.name === s.material)
      assert(material >= 0, 'Missing material ' + s.material)
      const attributes = {
        POSITION: accessor(arr(0), 'VEC3', true),
        NORMAL: accessor(arr(1), 'VEC3'),
        JOINTS_0: accessor(Uint16Array.from(joints, (v,i) => weights[i] ? bind[v] : 0), 'VEC4'),
        WEIGHTS_0: accessor(weights, 'VEC4')
      }
      if (s[4]) attributes.TEXCOORD_0 = accessor(arr(4), 'VEC2')
      primitives.push({attributes, material, indices: accessor(tri, 'SCALAR')})
    }
    node.mesh = g.meshes.push({name:node.name, primitives}) - 1
  }
  // The bones carry Rig's transforms. Skinned meshes must be scene roots.
  const children = g.nodes[rig].children
  g.scenes[g.scene].nodes.push(...children.filter(i => g.nodes[i].skin !== undefined))
  g.nodes[rig].children = children.filter(i => g.nodes[i].mesh === undefined)
  const stride = rec.bones.length * 10 + 13
  for (const move of rec.moves) {
    const {frames, marks, name} = move
    const data = read(move.file + '.bin')
    const values = new Float32Array(data.buffer, data.byteOffset, data.length / 4)
    assert.equal(values.length, stride * frames)
    assert(values.every(Number.isFinite))
    const animation = {name, samplers: [], channels: [], extras:{fps:rec.fps, hitFrames:marks}}
    g.animations.push(animation)
    const input = accessor(Float32Array.from({length:frames}, (_,i) => i/rec.fps), 'SCALAR', true)
    function track(node, property, start) {
      const size = property === 'rotation' ? 4 : 3
      const keys = new Float32Array(frames * size)
      for (let f = 0; f < frames; f++) {
        const off = start + f * stride
        if (node === rig) keys[3*f+1] = values[off]
        else keys.set(values.subarray(off, off + size), f * size)
      }
      if (keys.every((v,i) => Math.abs(v - keys[i%size]) < 1e-6)) {
        // Static channels can still differ from rest, or another clip's pose.
        const rest = g.nodes[node][property] || {translation:[0,0,0],scale:[1,1,1],rotation:[0,0,0,1]}[property]
        if (rest.every((v,i) => Math.abs(v-keys[i]) < 1e-6)) return
      }
      const output = accessor(keys, 'VEC' + size)
      const sampler = animation.samplers.push({input,output}) - 1
      animation.channels.push({sampler, target:{node, path:property}})
    }
    track(rig, 'translation', stride - 13)
    rec.bones.forEach((bone,i) => {
      const node = index(bone)
      track(node, 'translation', 10*i)
      track(node, 'rotation', 10*i+3)
      track(node, 'scale', 10*i+7)
    })
    const positions = Float32Array.from({length:12*frames}, (_,i) => values[(1+Math.floor(i/12))*stride-12+i%12])
    move.points = Buffer.from(positions.buffer).toString('base64')
    // Mark large changes during the return to guard without smoothing them out.
    for (let i = marks.at(-1) + 1; i < frames; i++) {
      const j = 12*i+6
      const step = Math.hypot(...[0,1,2].map(k => positions[j+k] - positions[j+k-12]))
      if (step > 0.85 && step > (move.jump?.length || 0)) move.jump = {frame:i, length:step}
    }
  }
  g.asset.generator = 'Dwarves Never Fall / Godot boss review'
  g.buffers = [{byteLength:bytes}]
  const json = Buffer.from(JSON.stringify(g))
  const header = Buffer.concat([json,Buffer.alloc((-json.length)&3,32)])
  const glb = Buffer.concat([Buffer.from('glTF'),u32(2),u32(28+header.length+bytes),
    u32(header.length), Buffer.from('JSON'), header, u32(bytes), Buffer.from('BIN\0'), ...chunks])
  fs.writeFileSync(path.join(folder, id + '.glb'), glb)
  return {id, name:rec.name, fps:rec.fps, moves:rec.moves, glb:glb.toString('base64')}
}
module.exports = pack
