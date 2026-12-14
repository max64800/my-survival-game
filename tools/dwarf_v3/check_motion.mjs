/** Run with node tools/dwarf_v3/check_motion.mjs after sculpt.py. */
import {readFileSync} from 'node:fs';
import {Object3D, Vector3} from '../../video/editor/motion/node_modules/three/build/three.module.js';
import assert from 'node:assert/strict';

for (const face of ['happy','topknot','oldsly','blond']) {
  const raw = readFileSync(new URL('./build/'+face+'.review.glb',import.meta.url));
  const end = 20 + raw.readUInt32LE(12);
  const doc = JSON.parse(raw.toString('utf8',20,end));
  const nodes = doc.nodes.map(node => {
    const obj = new Object3D();
    if (node.translation) obj.position.fromArray(node.translation);
    if (node.rotation) obj.quaternion.fromArray(node.rotation);
    if (node.scale) obj.scale.fromArray(node.scale);
    return obj;
  });
  doc.nodes.forEach((node,i) => node.children?.forEach(child => nodes[i].add(nodes[child])));
  const bone = name => nodes[doc.nodes.findIndex(node => node.name === name)];
  function read(index) {
    const accessor = doc.accessors[index];
    const view = doc.bufferViews[accessor.bufferView];
    const offset = raw.byteOffset + end + 8 + view.byteOffset + (accessor.byteOffset || 0);
    return new Float32Array(raw.buffer, offset, view.byteLength/4);
  }

  assert.equal(doc.animations.length,4);
  for (const anim of doc.animations) {
    const label = face + ' ' + anim.name;
    const frames = read(anim.samplers[0].input);
    const tracks = anim.channels.map(channel => {
      const size = channel.target.path === 'rotation' ? 4 : 3;
      const values = read(anim.samplers[channel.sampler].output);
      assert.equal(values.length,frames.length*size);
      assert.deepEqual(values.slice(0,size),values.slice(-size),label+' loop seam');
      const property = {translation:'position',scale:'scale',rotation:'quaternion'}[channel.target.path];
      return {values,size,target:nodes[channel.target.node][property]};
    });
    const feet = [[],[]], head = [];
    for (let i=0; i<frames.length; i++) {
      for (const {values,size,target} of tracks) target.fromArray(values,i*size);
      feet[0].push(bone('foot_l').getWorldPosition(new Vector3()));
      feet[1].push(bone('foot_r').getWorldPosition(new Vector3()));
      head.push(bone('Head').getWorldPosition(new Vector3()));
    }
    if (anim.name === 'Standing') {
      const step = Math.max(...head.slice(1).map((v,i) => v.distanceTo(head[i])));
      assert.ok(step < .009,label+' abrupt head movement');
    } else {
      // The export faces +Z. On a treadmill the planted foot travels towards -Z.
      for (const foot of feet) {
        // Signed area of the ankle loop in the vertical plane. Above the
        // stance it must move forward, below the swing it must push back.
        let area = 0;
        for (let i=1; i<foot.length; i++) {
          area += (foot[i].z-foot[i-1].z)*(foot[i].y+foot[i-1].y)/2;
        }
        assert.ok(area > .005,label+' reversed or collapsed stride');
      }
    }
    console.log(label,frames.length,'keys passed');
  }
}
