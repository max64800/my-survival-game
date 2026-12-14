import * as T from 'three';
import { shoulderHide, blendShoulderLight } from './armor.js';

const palettes = [
  ['#866343', '#335352', '#b99554', '#5b3926'],
  ['#473e39', '#71332a', '#ca995c', '#39251e'],
  ['#556141', '#254641', '#bcac77', '#503829'],
  ['#99532f', '#273e53', '#d39951', '#54331e'],
];

function clothMap(index, cloak) {
  const [shirt, wool, trim, leather] = palettes[index];
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = 1024;
  const ctx = canvas.getContext('2d');
  let seed = 12387 + index;
  function noise() {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
    return seed / 4294967296;
  }
  function stroke(points, color, width, dash = []) {
    ctx.beginPath();
    points.forEach(([x,y], i) => i ? ctx.lineTo(x,y) : ctx.moveTo(x,y));
    ctx.strokeStyle = color;
    ctx.lineWidth = width;
    ctx.setLineDash(dash);
    ctx.stroke();
  }
  function patch(x, y, w, h, tilt, fill) {
    ctx.save();
    ctx.translate(x,y);
    ctx.rotate(tilt);
    const outline = [[0,5],[w*.44,0],[w,8],[w-5,h*.52],[w,h-4],[w*.26,h],[4,h-8],[0,5]];
    ctx.shadowColor = '#160f0ad9';
    ctx.shadowBlur = 9;
    ctx.shadowOffsetY = 6;
    stroke(outline, '#291c18', 5);
    ctx.fillStyle = fill;
    ctx.fill();
    ctx.shadowBlur = ctx.shadowOffsetY = 0;
    stroke(outline, '#dbc496', 4, [10,9]);
    for (let j = 0; j < 4; j++) {
      const a = 12+j*13;
      stroke([[a,-6],[a+5,13]],'#dbc69b',3);
    }
    ctx.restore();
  }
  ctx.fillStyle = cloak ? wool : shirt;
  ctx.fillRect(0,0,1024,1024);
  if (cloak) {
    for (const offset of [14,27,57]) {
      const b = 1024-offset;
      stroke([[offset,0],[offset,b],[b,b],[b,0]],trim,offset === 27 ? 9 : 3);
    }
    for (let x=72; x<945; x+=55) {
      stroke([[x,982],[x+21,965],[x+42,982],[x+21,998],[x,982]],trim,3);
    }
    // Two passes of couched thread, with a dark backing under the gold.
    const emblems = [
      // Twin peaks and the setting sun
      [[[-194,86],[-64,-71],[77,86],[-194,86]], [[13,15],[87,-72],[194,86],[100,86]],
       [[-46,-98],[0,-147],[46,-98],[0,-49],[-46,-98]], [[-105,-20],[-66,8],[-29,-29]],
       [[-124,119],[0,153],[124,119]]],
      // The forge flame
      [[[0,172],[-116,79],[-134,-24],[-72,18],[-88,-108],[-35,-69],[14,-190],[91,-42],[136,-83],[116,69],[0,172]],
       [[0,119],[-49,62],[9,-47],[51,61],[0,119]]],
      // An old tree with mirrored roots
      [[[0,100],[0,-146]], [[0,-185],[30,-144],[0,-102],[-30,-144],[0,-185]],
       ...[-1,1].flatMap(d=>[[[0,-15],[74*d,-86],[74*d,-135]],[[0,37],[144*d,-32],[144*d,-89]],
         [[74*d,-86],[126*d,-115]],[[0,82],[112*d,139],[161*d,112]],[[0,82],[52*d,161]]])],
      // North star with swept wings
      [[[0,-180],[39,-35],[129,0],[39,35],[0,180],[-39,35],[-129,0],[-39,-35],[0,-180]],
       ...[-1,1].flatMap(d=>[[[55*d,-65],[194*d,-119],[159*d,-54],[105*d,-34]],
         [[72*d,54],[159*d,27],[83*d,103]]])]
    ];
    ctx.save();
    ctx.translate(512,465);
    ctx.lineJoin='bevel';
    for (const path of emblems[index]) {
      stroke(path,'#201810',23);
      stroke(path,trim,16);
      stroke(path,'#ffe0a4',4,[4,5]);
    }
    ctx.restore();
    for (const y of [29,40,77]) stroke([[0,y],[1024,y]],trim,y===40?8:3);
    // Interlaced selvedges and reinforced corners inside the gold hem.
    for (const side of [-1,1]) {
      ctx.save();
      if (side<0) { ctx.translate(1024,0); ctx.scale(-1,1); }
      for(let y=80;y<930;y+=52) {
        const braid=[[31,y],[53,y+25],[31,y+51]];
        stroke(braid,'#281a14',7);
        stroke(braid,trim,4);
        stroke([[52,y],[31,y+25],[52,y+51]],'#ffe1a2',2);
      }
      const corner=[[75,689],[75,944],[340,944],[303,912],[125,912],[105,892],[105,727],[75,689]];
      stroke(corner,'#1b1514',9);
      stroke(corner,trim,5);
      stroke([[135,929],[284,929]],'#f5d397',4,[8,7]);
      stroke([[89,749],[89,889]],'#f5d397',4,[8,7]);
      ctx.restore();
    }
    patch(140+index*170,793,123,88,-.16,shirt);
  } else {
    // The fabric map uses the original outstretched arms. The woven
    // border follows the sleeve around the arm when the elbow bends.
    for (const side of [-1,1]) {
      ctx.save();
      if(side<0) { ctx.translate(1024,0); ctx.scale(-1,1); }
      ctx.fillStyle=wool;
      ctx.fillRect(81,79,51,290);
      for (const x of [85,94,125,133]) stroke([[x,79],[x,369]],trim,x===125?4:2);
      stroke([[139,84],[139,360]],'#efd39b',3,[6,6]);
      for(let y=82;y<354;y+=28) {
        const motif=[[[97,y+20],[110,y+5],[122,y+20]],[[110,y],[121,y+14],[110,y+28],[98,y+14],[110,y]],
          [[99,y+26],[99,y+14],[119,y+3],[119,y+15],[99,y+26]],
          [[110,y],[110,y+27]],][index];
        stroke(motif,trim,3);
        if(index===3)stroke([[98,y+14],[122,y+14]],trim,3);
      }
      stroke([[417,105],[480,225],[480,385]],leather,11);
      stroke([[417,105],[480,225],[480,385]],trim,3,[7,5]);
      ctx.restore();
    }
    for(let y=237;y<369;y+=28) {
      stroke([[485,y],[539,y+22]],'#302018',8);
      stroke([[485,y],[539,y+22]],'#d6ad75',4);
      stroke([[539,y],[485,y+22]],'#d6ad75',4);
    }
    for (const y of [579,585,601]) stroke([[170,y],[854,y]],y===585?wool:trim,y===585?10:3);
    stroke([[182,593],[842,593]],'#e6c895',3,[7,6]);
    patch(index%2 ? 606 : 314,315,105,86,index%2 ? .17 : -.13,wool);
    patch(index%2 ? 345 : 612,551,86,65,-.11,leather);
  }
  const pixels = ctx.getImageData(0,0,1024,1024);
  for (let i=0; i<pixels.data.length; i+=4) {
    const x = (i/4)%1024, y = Math.floor(i/4096);
    const grain = .94 + .19*(noise()-.5) + .055*Math.cos(x*1.56)*Math.sin(y*1.57)
      + .045*Math.sin(x*.031+y*.014)*Math.cos(y*.063);
    for (let c=0;c<3;c++) pixels.data[i+c] *= grain;
  }
  ctx.putImageData(pixels,0,0);
  const map = new T.CanvasTexture(canvas);
  map.colorSpace = T.SRGBColorSpace;
  map.anisotropy = 4;
  return map;
}

// Adjust the revised shape in the outstretched pose. The forearm axis
// runs along X and slopes slightly forward between elbow and cuff.
function taperArms(geometry) {
  const p = geometry.attributes.position;
  const delta = geometry.morphAttributes.position[0];
  const smooth = T.MathUtils.smoothstep;
  for (let i=0;i<p.count;i++) {
    const x = Math.abs(p.getX(i));
    if (x<=.33 || x>=.615) continue;
    const taper = .21*smooth(x,.33,.46)*(1-smooth(x,.535,.615));
    const centerZ = -.048+.013*smooth(x,.37,.59);
    delta.setY(i,delta.getY(i)-taper*(p.getY(i)-.775));
    delta.setZ(i,delta.getZ(i)-taper*(p.getZ(i)-centerZ));
  }
  delta.needsUpdate = true;
}

export function tailor(parts, index, belt) {
  const fabric = clothMap(index,false);
  const phase = {value:0}, effort = {value:0};
  const capeLift = {value:0}, armored = {value:0}, hideDye={value:new T.Color()};
  for (const mesh of parts) {
    if (mesh.name === 'body_torso') taperArms(mesh.geometry);
    mesh.userData.plain = mesh.material;
    const mat = mesh.material.clone();
    mesh.userData.dressed = mat;
    const shirt = mesh.name === 'body_shirt';
    const cinched = shirt || ['body_shorts','body_pants','body_torso'].includes(mesh.name);
    const hair = ['body_head','body_rings'].includes(mesh.name);
    const skin = /body_(head|torso|hand_[lr]$|foot)/.test(mesh.name);
    if (!cinched && !hair && !skin) continue;
    mat.customProgramCacheKey = () => mesh.name + '_tailored';
    mat.onBeforeCompile = shader => {
      if(shirt) blendShoulderLight(shader,mesh.skeleton,true);
      Object.assign(shader.uniforms,{fabric:{value:fabric},phase,effort,capeLift,armored,hideDye});
      shader.vertexShader = 'varying vec3 rest; uniform float phase, effort, capeLift, armored;\n' + shader.vertexShader
        .replace('#include <begin_vertex>', '#include <begin_vertex>\nrest=position;')
        .replace('#include <morphtarget_vertex>', '#include <morphtarget_vertex>\n' + (['body_pants','body_shorts'].includes(mesh.name)?`
          if(armored==1.){
            // Narrow the opening into each boot and drop the outer hem.
            float cuff=(1.-smoothstep(.234,.348,rest.y))*smoothstep(.012,.075,abs(rest.x));
            transformed.x-=.22*cuff*(rest.x-sign(rest.x)*.146);
            transformed.z-=.14*cuff*(rest.z+.012);
            transformed.y-=.028*cuff;
          }
        `:''))
        .replace('#include <skinning_vertex>', (shirt ? `
          if(armored==1.){
            // Use the continuous, arm-weighted shirt surface as the hide
            // lining. Only turn the cuff under at the outer sleeve edge.
            float ax=abs(rest.x);
            float cuff=smoothstep(.34,.425,ax);
            float front=smoothstep(-.025,.105,rest.z)*(1.-smoothstep(.115,.27,ax));
            float shoulder=smoothstep(.78,.895,rest.y);
            float back=smoothstep(.055,.14,-rest.z)*(1.-smoothstep(.235,.36,ax));
            transformed.y+=shoulder*(.021*smoothstep(.095,.205,ax)-.032*front+.029*back);
            transformed.z-=.026*front*smoothstep(.65,.845,rest.y);
            transformed.yz-=.15*cuff*(rest.yz-vec2(.775,-.045));
            transformed.x-=sign(rest.x)*.019*cuff;
          }
        `:mesh.name==='body_torso'?`
          if(armored==1.){
            float chest=smoothstep(.027,.11,rest.z)*(1.-smoothstep(.15,.265,abs(rest.x)))
              *smoothstep(.62,.82,rest.y)*(1.-smoothstep(.95,1.02,rest.y));
            transformed.yz-=chest*vec2(.059,.062);
          }
        `:'')+'#include <skinning_vertex>\n' + (hair ? `
          float tip = (1.-smoothstep(.63,.985,rest.y))*smoothstep(.06,.19,abs(rest.z));
          float lag = phase - tip*1.3 - rest.x*2.;
          float nape = (1.-smoothstep(.855,1.05,rest.y))*smoothstep(.055,.17,-rest.z);
          float lift=capeLift*nape*(armored==1.?.38:armored==2.?.58:1.);
          // Turn the loose end down over the cloth. The band receives
          // the same bend, which relaxes as the cloth streams behind.
          if(armored==1. && capeLift>.09){
            float bend=smoothstep(.18,.308,-rest.z)*(1.-smoothstep(.80,.91,rest.y));
            transformed.yz+=vec2(-.044,.045)*bend*(1.-.85*effort);
          }
          if(armored==2. && rest.y>.90)
            transformed.z+=.023*smoothstep(.135,.205,-rest.z)*smoothstep(.90,.94,rest.y);
          transformed.z -= lift*(1.-.42*effort);
          transformed.y += lift*(.18+.75*effort);
          transformed.x += tip*(.002+.011*effort)*sin(lag);
          transformed.z += sign(rest.z)*tip*(.001+.014*effort)*(.6+.6*sin(lag*2.));
          transformed.y += tip*(.001+.007*effort)*cos(lag*2.);
        ` : shirt ? `
          float hem = 1.-smoothstep(.40,.59,rest.y);
          transformed.z += sign(rest.z)*hem*effort*.009*sin(phase*2.+rest.x*10.);
        ` : ''));
      if (cinched) {
        shader.uniforms.waistFromWorld = {value:belt.inverse};
        shader.uniforms.waistRadius = {value:belt.radius};
        shader.vertexShader = 'uniform mat4 waistFromWorld; uniform vec2 waistRadius;\n' + shader.vertexShader
          .replace('#include <project_vertex>', `
            mat4 waistFromMesh = waistFromWorld * modelMatrix;
            vec3 p = (waistFromMesh * vec4(transformed,1.)).xyz;
            // Allow for long triangles from the waist to the sleeve in a
            // bent sprint. Release the cloth sooner below the lower edge.
            float pressure = (1.-smoothstep(.102,.156,p.y))
                           * (1.-smoothstep(.068,.124,-p.y))
                           * (1.-smoothstep(.70,.75,rest.y));
            // In a bent pose the elbows cross the waist plane. Only
            // gather the trunk, using the unposed mesh to exclude arms.
            float arm = smoothstep(.255,.335,abs(rest.x))*smoothstep(.56,.65,rest.y);
            pressure *= (1.-arm)*(1.-min(1.,armored));
            if (armored>0.) {
              float under = (1.-arm)*smoothstep(.31,.49,rest.y)*(1.-smoothstep(.75,.90,rest.y));
              p.xz *= 1.-.09*under;
              transformed = (inverse(waistFromMesh)*vec4(p,1.)).xyz;
            }
            if (pressure > 0.) {
              vec2 inner = waistRadius - vec2(${shirt ? '.010' : '.017'});
              float radial = length(p.xz/inner);
              float scale = 1./max(radial, .001);
              // Gather the outer tunic at the leather. Only compress inner layers.
              scale = ${shirt ? 'min(scale, 1.23)' : 'min(scale, 1.)'};
              p.xz *= mix(1.,scale,pressure);
              transformed = (inverse(waistFromMesh)*vec4(p,1.)).xyz;
            }
            #include <project_vertex>
          `);
      }
      shader.fragmentShader = (shirt?shoulderHide+'\n':'')+'uniform vec3 hideDye; varying vec3 rest; uniform sampler2D fabric; uniform float armored;\n' + shader.fragmentShader
        .replace('#include <map_fragment>', '#include <map_fragment>\n' + (shirt ? `
          vec2 cut = vec2(.5+rest.x,rest.y);

          vec3 dye = texture2D(fabric,cut).rgb;
          float weave = dot(diffuseColor.rgb, vec3(.3,.55,.15));
          float crease = cos(99.*rest.y + 12.*rest.x + 1.6*sin(15.*rest.x));
          float tension = (1.-smoothstep(.47,.66,rest.y))*.13*crease;
          diffuseColor.rgb = dye*(.73+.63*sqrt(weave)+tension);
          if(armored==1.){
            diffuseColor.rgb=shoulderLeather(rest,hideDye,strapPoint);
          }
        ` : skin ? `
          float mottling = sin(rest.x*73.+rest.y*115.)*sin(rest.z*93.-rest.x*81.);
          float freckle = fract(sin(dot(floor(rest*320.),vec3(18.1,63.4,11.7)))*4375.);
          diffuseColor.rgb *= vec3(.92,.838,.774) * (1.+mottling*.043-.13*step(.963,freckle));
          ${mesh.name === 'body_torso' ? `
            // Faded ink above the existing cuff follows the skinned arm.
            if (abs(rest.x)>.48 && rest.y>.65) {
              float angle = atan(rest.y-.775,rest.z+.037);
              float band = abs(rest.x)-.556;
              float zig = abs(fract(angle*1.27323954)-.5);
              float line = min(abs(abs(band)-.015),abs(band-.039*(zig-.25)));
              float ink = 1.-smoothstep(.001,.0035,line);
              diffuseColor.rgb *= mix(vec3(1.),vec3(.36,.45,.49),ink*(.82+.13*mottling));
            }
          ` : ''}
        ` : ''));
      const trousers=mesh.name==='body_shorts'||mesh.name==='body_pants';
      if(trousers||mesh.name==='body_torso'||shirt){
        shader.fragmentShader=shader.fragmentShader.replace('#include <roughnessmap_fragment>',`
          #include <roughnessmap_fragment>
          // Cover from hip to boot with stitched split-hide breeches.
          if(armored==1. && ${trousers?'true':mesh.name==='body_torso'?'rest.y<.39':'false'}){
            float leg=abs(rest.x)-.146;
            float h=rest.y+.045*sin(leg*19.);
            float crease=sin(164.*h+sin(rest.z*49.));
            float nap=fract(sin(dot(floor(rest*540.),vec3(31.,17.,71.)))*4375.);
            float facing=smoothstep(.028,.085,rest.z);
            float kneePanel=(1.-smoothstep(.063,.071,abs(leg)))*facing*(1.-smoothstep(.068,.075,abs(rest.y-.27)));
            float seam=abs(abs(leg)-.069);
            vec3 hide=mix(vec3(.031,.019,.016),hideDye*.78,kneePanel);
            hide*=.78+.24*nap+.095*crease+.075*cos(84.*rest.y+leg*28.);
            float facingSeam=abs(rest.y-.273+.014*cos(leg*28.));
            hide*=1.-.52*(1.-smoothstep(.01,.014,facingSeam));
            hide+=vec3(.27,.145,.046)*(1.-smoothstep(.001,.003,abs(facingSeam-.009)))*step(.06,sin(rest.x*398.));
            hide*=1.-.4*(1.-smoothstep(.003,.01,seam));
            hide+=vec3(.3,.146,.044)*step(.1,sin(rest.y*344.))*(1.-smoothstep(.001,.003,abs(seam-.007)));
            hide*=1.-.42*(1.-smoothstep(.007,.011,abs(rest.y-.206)));
            diffuseColor.rgb=hide;
            roughnessFactor=.97;
          }
          if(armored>1.5 && rest.y>.55 && abs(rest.x)>.195){
            // Flexible dark mail continues under the arms to the elbow.
            vec2 link=vec2((rest.x+rest.z*.64)*51.,rest.y*73.);
            link.x+=.5*mod(floor(link.y),2.);
            vec2 d=fract(link)-.5;
            float rim=1.-smoothstep(.055,.14,abs(length(d)-.35));
            diffuseColor.rgb=vec3(.023,.019,.016)+rim*(.55+d.y)*vec3(.18,.15,.107);
            roughnessFactor=.61;
          }
        `);
      }
    };
  }
  return {phase,effort,capeLift,armored,hideDye,clearance:[.07,.115,.122,0][index]};
}

// Follow a row of real skinned shoulder points. Delayed waves and a fixed
// segment length let the hem stream out without stretching the wool.
export function cape(root, shirt, index, straps) {
  const cols = 56, rows = 46, collarRows = 4;
  const geometry = new T.PlaneGeometry(1,1,cols,rows+collarRows);
  const {position} = geometry.attributes;
  const cloth = new T.MeshStandardMaterial({map:clothMap(index,true),side:T.DoubleSide,roughness:.96, vertexColors:true});
  const shade = new T.BufferAttribute(new Float32Array(position.count*3),3);
  geometry.setAttribute('color',shade);
  cloth.bumpMap = cloth.map;
  cloth.bumpScale = .002;
  const mesh = new T.Mesh(geometry,cloth);
  mesh.frustumCulled = false;
  mesh.castShadow = mesh.receiveShadow = true;
  root.add(mesh);
  const coords = shirt.geometry.attributes.position;
  // Project the moving back and leather onto a support curve across
  // the shoulders. The projection axis tilts with the harness, even
  // during a blend between a sprint and standing still.
  const samples = [];
  for (let i=0;i<coords.count;i++) {
    if (coords.getY(i)>.60 && coords.getZ(i)<.045) samples.push(i);
  }
  const local = new T.Matrix4();
  const edge = new T.Vector3(), point = new T.Vector3(), normal = new T.Vector3();
  const pins = straps.map(()=>new T.Vector3());
  const collar = Array.from({length:collarRows},()=>straps.map(()=>new T.Vector3()));
  const heights = new Float32Array(121);
  const rear = new Float32Array(121);
  const waist = root.getObjectByName('Waist');
  const band = waist.getObjectByName('Leather belt').geometry.attributes.position;
  const beltDepth = new Float32Array(121);
  function support(p, padding) {
    const slot = Math.round(p.x*100)+60;
    if (slot>=0 && slot<heights.length) {
      heights[slot] = Math.max(heights[slot],p.dot(normal)+padding);
      rear[slot] = Math.max(rear[slot],-p.z+padding);
    }
  }
  function surface(x, samples=heights) {
    let high = -Infinity;
    const slot = x*100+60;
    for (let k=Math.max(0,Math.floor(slot)-20); k<=Math.min(120,Math.ceil(slot)+20); k++)
      high = Math.max(high, samples[k]-.00095*(k-slot)**2);
    return high;
  }
  // Sample the equipped coat itself in a rotating plane. Each cell
  // retains the outer surface, including the skirt and plate ridges.
  const grid = new Float32Array(65*90), outer = new Float32Array(grid.length);
  let shell=[], ny=0,nz=-1;
  const seam=[], anchor=new T.Vector3(), sample=new T.Vector3();
  function fitArmor(parts) {
    if(shell.length && parts.includes(shell[0].part)) return;
    shell=[];
    seam.length=0;
    for(const part of parts) {
      if(!/^armor_chest_(plate|leather|belt|brass|rivet)/.test(part.name)) continue;
      const p=part.geometry.attributes.position;
      const cells=new Map();
      for(let i=0;i<p.count;i++){
        const x=p.getX(i),y=p.getY(i),z=p.getZ(i);
        if(z>-.046 || Math.abs(x)>.355) continue;
        const key=Math.round(x*70)+100*Math.round(y*70);
        const old=cells.get(key);
        if(old===undefined || p.getZ(old)>z) cells.set(key,i);
      }
      shell.push({part,indices:[...cells.values()]});
    }
    if(!shell.length) return;
    // Bind a short yoke to stable samples on the actual coat. The moving
    // collision grid handles free cloth only, never the buried seam.
    const plate=shell.some(s=>s.part.name==='armor_chest_plate');
    const back=shell.filter(s=>s.part.name===(plate?'armor_chest_plate':'armor_chest_leather'));
    for(let row=0;row<=collarRows+3;row++) for(let col=0;col<=cols;col++){
      const u=2*col/cols-1, x=u*(.182+.006*row);
      const y=(plate?.941:.951)-.016*row-.019*u*u;
      let best=-Infinity;
      const nearby=[];
      for(const {part,indices} of back){
        const p=part.geometry.attributes.position;
        for(const i of indices){
          const dx=p.getX(i)-x, dy=p.getY(i)-y;
          if(Math.abs(dx)>.058||Math.abs(dy)>.06) continue;
          const score=-p.getZ(i)-28*(dx*dx+dy*dy);
          nearby.push({part,i,score});
          best=Math.max(best,score);
        }
      }
      const picks=nearby.filter(s=>s.score>best-.026);
      let total=0;
      for(const s of picks) total+=s.weight=(s.score-best+.026)**2;
      for(const s of picks) s.weight/=total;
      seam.push(picks);
    }
  }
  function sampleArmor(effort) {
    const tilt=.19+1.04*T.MathUtils.smoothstep(effort,0,1);
    ny=Math.sin(tilt); nz=-Math.cos(tilt);
    grid.fill(-10);
    for(const {part,indices} of shell) for(const i of indices){
      const p=part.getVertexPosition(i,point).applyMatrix4(local);
      const col=Math.round(p.x*50)+32, row=Math.round((-p.y*nz+p.z*ny)*50)+20;
      if(col<0||col>=65||row<0||row>=90) continue;
      const k=row*65+col;
      grid[k]=Math.max(grid[k],p.y*ny+p.z*nz);
    }
    // Bridge narrow grooves without following every rivet. A separable
    // parabolic envelope avoids a large per-vertex collision search.
    for(let k=0;k<grid.length;k++){
      let v=-10;
      for(let j=Math.max(-6,-(k%65));j<=Math.min(6,64-k%65);j++)
        v=Math.max(v,grid[k+j]-.0027*j*j);
      outer[k]=v;
    }
    for(let k=0;k<grid.length;k++){
      let v=-10;
      for(let j=-6;j<=6;j++){
        const q=k+j*65;
        if(q>=0&&q<grid.length) v=Math.max(v,outer[q]-.0027*j*j);
      }
      grid[k]=v;
    }
  }
  function place(k,x,y,z){
    if(shell.length){
      const row=Math.floor(k/(cols+1)), picks=seam[k];
      if(picks?.length){
        anchor.setScalar(0);
        for(const s of picks) anchor.addScaledVector(s.part.getVertexPosition(s.i,sample),s.weight);
        anchor.applyMatrix4(local);
        const inset=[-.032,-.012,.006,.012,.015,.016,.017,.017][row];
        const free=T.MathUtils.smoothstep(row,3,8);
        x=T.MathUtils.lerp(anchor.x,x,free);
        y=T.MathUtils.lerp(anchor.y+ny*inset,y,free);
        z=T.MathUtils.lerp(anchor.z+nz*inset,z,free);
        if(row<=3) return position.setXYZ(k,x,y,z);
      }
      const a=T.MathUtils.clamp(x*50+32,0,63.999);
      const b=T.MathUtils.clamp((-y*nz+z*ny)*50+20,0,88.999);
      const h=Math.floor(a)+65*Math.floor(b);
      const mix=T.MathUtils.lerp;
      const depth=mix(mix(grid[h],grid[h+1],a%1),mix(grid[h+65],grid[h+66],a%1),b%1);
      const d=depth+.017-y*ny-z*nz;
      const push=d<-.018?0:d>.018?d:(d+.018)**2/.072;
      y+=ny*push;
      z+=nz*push;
    }
    position.setXYZ(k,x,y,z);
  }
  const lengths = [.993,1.012,.976,.995];
  function update(phase, effort) {
    if (!mesh.visible) return;
    root.updateMatrixWorld(true);
    local.copy(root.matrixWorld).invert().multiply(shirt.matrixWorld);
    if(shell.length) sampleArmor(effort);
    normal.setScalar(0);
    straps.forEach(({frames},i)=>{
      const {center,out} = frames[30];
      pins[i].copy(center).addScaledVector(out,.044);
      collar.forEach((pair,row)=>{
        const shoulder = frames[30-collarRows+row];
        pair[i].copy(shoulder.center).addScaledVector(shoulder.out,.041);
      });
      normal.add(out);
    });
    normal.x = 0;
    normal.normalize();
    heights.fill(-Infinity);
    rear.fill(-Infinity);
    for (const i of samples) support(shirt.getVertexPosition(i,point).applyMatrix4(local),.014);
    for (const {pos} of straps)
      for (let k=0;k<pos.count;k++) support(point.fromBufferAttribute(pos,k),.009);
    // Sample the moving belt in dwarf space. Include room for its
    // rivets and the shorts, without pushing the collar off the back.
    beltDepth.fill(-Infinity);
    for (let k=0;k<band.count;k++) {
      point.fromBufferAttribute(band,k).applyQuaternion(waist.quaternion).add(waist.position);
      const slot=Math.round(point.x*100)+60;
      if (slot>=0 && slot<beltDepth.length)
        beltDepth[slot]=Math.max(beltDepth[slot],-point.z+.028);
    }
    const wind = T.MathUtils.smoothstep(effort,0,.8);
    const gust = phase + [0,1.84,3.29,4.76][index];
    const motion = .045 + .955*T.MathUtils.smoothstep(effort,0,.39);
    for (let i=0;i<=cols;i++) {
      const u = 2*i/cols-1;
      // Scalloped, forked, rounded and pointed cuts share the same stride.
      const cut = [.055*u*u+.03*Math.sin(2*Math.PI*u)**2,
        .165*Math.exp(-25*u*u)+.025*u*u,.14*u*u,.145*Math.abs(u)][index];
      const length = lengths[index] - cut + .007*Math.sin(19*u);
      const clearance = 1-u*u;
      // Carry the collar up over the crown of each shoulder. The old
      // seam still drives the hanging panel, so the hem keeps its travel.
      for (let row=0;row<collarRows;row++) {
        const pair = collar[row], rise = 1-row/collarRows;
        edge.lerpVectors(pair[0],pair[1],.5+.5*u);
        edge.y += (.043-.009*rise)*clearance;
        edge.z += (.023-.027*rise)*clearance;
        // Pin the ends directly into the leather. The back plane
        // only applies below the rounded shoulder, never at the neck.
        const contact = (1-rise)*T.MathUtils.smoothstep(clearance,0,.65);
        edge.addScaledVector(normal,contact*Math.max(0,surface(edge.x)-edge.dot(normal)));
        const k = row*(cols+1)+i;
        place(k,edge.x,edge.y,edge.z);
        const value = .60+.10*Math.cos(14*u)+.12*rise;
        shade.setXYZ(k,value,value,value);
      }
      edge.lerpVectors(pins[0],pins[1],.5+.5*u);
      edge.y += .043*clearance;
      edge.z += .023*clearance;
      let y = edge.y, z = edge.z;
      for (let j=0;j<=rows;j++) {
        const t = j/rows;
        // Phase delay increases down the cloth. A crosswind crosses the
        // panel diagonally, so the two corners lift at different times.
        const wave = gust - 5.3*t + 1.42*u;
        const ripple = Math.sin(2*gust - 9*t - 2.55*u + .7*Math.sin(4*u));
        const fold = Math.cos(14*u + .88*motion*Math.sin(wave)*t + .46*Math.sin(7*u) + 1.1*t);
        if (j) {
          const collar = Math.exp(-12*t);
          const flutter = motion*(.53*Math.sin(wave) + .39*ripple)*Math.pow(t,.8);
          const angle = .015 + .75*collar + (1.055+.13*collar)*wind + .19*effort
            + flutter + .16*motion*Math.sin(phase*2-4*t+u);
          const dy = length/rows*Math.cos(angle);
          // Let excess length drag back across the floor instead of sinking.
          const drop = Math.min(dy, Math.max(0,y-.008));
          y -= drop;
          z -= drop < dy ? Math.sqrt((length/rows)**2-drop**2) : length/rows*Math.sin(angle);
        }
        const flare = .056*(1-Math.exp(-10*t))+.105*t + .062*t*wind + .039*motion*t*Math.sin(wave);
        const x = edge.x + u*flare + motion*t*t*(.079*Math.sin(wave)+.034*ripple);
        const k = (j+collarRows)*(cols+1)+i;
        const drape = 1-Math.exp(-30*t);
        const value = (.71+.27*fold)*(.7+.3*drape);
        shade.setXYZ(k,value,value,value);
        // Let gravity take over at the shoulder blades. A tangent plane
        // alone keeps sloping away from the back all the way to the belt.
        const pleat = (.013+.018*t)*fold;
        const back = z-drape*(pleat+.029*clearance+.009+wind*(.015+.013*clearance));
        const attached = T.MathUtils.smoothstep(t,0,.075);
        const blend = T.MathUtils.smoothstep(clearance,0,.65);
        const supportWeight = blend+(1-blend)*attached;
        const gap = t<.55 ? Math.max(0,surface(x)-y*normal.y-back*normal.z) : 0;
        const lift = gap*supportWeight*(1-T.MathUtils.smoothstep(t,.30,.55));
        const depth = t<.55 ? Math.max(0,surface(x,rear)+back) : 0;
        const settle = attached*(1-wind);
        const dz = Math.min(depth,lift/Math.max(.08,-normal.z));
        const clothY = y+lift*normal.y*(1-settle);
        let clothZ = back+lift*normal.z*(1-settle)-dz*settle;
        const level = clothY-waist.position.y;
        if (level<.25 && level>-.48) {
          const falloff = Math.max(0,level-.07,-level-.22);
          const excess = clothZ+surface(x,beltDepth)-5*falloff*falloff;
          // Round the contact to avoid a hard crease across the crest.
          if (excess>-.025)
            clothZ -= excess>.025 ? excess : (excess+.025)**2/.1;
        }
        place(k,x,clothY,clothZ);
      }
    }
    position.needsUpdate = true;
    shade.needsUpdate = true;
    geometry.computeVertexNormals();
  }
  return {mesh,update,fitArmor};
}
