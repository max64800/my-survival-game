// Run the standalone file from disk in Chrome, then check the GLBs against the
// coordinates captured from Godot before any glTF conversion took place.
const fs = require('node:fs'), path = require('node:path')
const {pathToFileURL} = require('node:url')
const assert = require('node:assert/strict')
const folder = path.resolve(process.argv[2])
const html = path.join(folder, 'Skeleton Bosses.html')

async function poses() {
  const loader = new GLTFLoader()
  const decode = s => Uint8Array.from(atob(s), c=>c.charCodeAt(0))
  const summary = []
  for (const boss of window.bakeData) {
    const {scene,animations} = await loader.parseAsync(decode(boss.glb).buffer,'')
    const mixer = new AnimationMixer(scene)
    const joint = name => scene.getObjectByName(PropertyBinding.sanitizeNodeName(name))
    const left = joint('handslot.l'), right = joint('handslot.r'), head = joint('head')
    const chest = joint('chest'), scale = joint('Rig').scale.y
    const arms = ['l','r'].map(side=>[joint('upperarm.'+side),joint('lowerarm.'+side),joint('handslot.'+side)])
    let frames = 0, worst = 0
    for (const move of boss.moves) {
      const clip = animations.find(a=>a.name===move.name)
      const ref = new Float32Array(decode(move.points).buffer)
      const action = mixer.clipAction(clip).play()
      action.paused = true
      for(let i=0;i<move.frames;i++) {
        action.time = Math.min(clip.duration,i/boss.fps)
        mixer.update(0)
        scene.updateMatrixWorld(true)
        const pts = [left.getWorldPosition(new Vector3()),right.getWorldPosition(new Vector3()),
          right.localToWorld(new Vector3(...move.tip)),head.getWorldPosition(new Vector3())]
        pts.forEach((p,j)=>{worst = Math.max(worst,p.distanceTo(new Vector3().fromArray(ref,12*i+j*3)))})
        // A good palm position alone can hide an elbow driven through the
        // jaw. Test both links against the chest, chin and helmet in rig units.
        const zones = [
          [chest.localToWorld(new Vector3(0,.04,.02)),.19,'chest'],
          [head.localToWorld(new Vector3(0,.09,.055)),.22,'jaw'],
          [head.localToWorld(new Vector3(0,.26,0)),.26,'helmet']
        ]
        for(const arm of arms) {
          const [shoulder,elbow,palm] = arm.map(b=>b.getWorldPosition(new Vector3()))
          for(const segment of [new Line3(shoulder,elbow),new Line3(elbow,palm)]) {
            for(const [center,radius,zone] of zones) {
              const nearest = segment.closestPointToPoint(center,true,new Vector3())
              if(nearest.distanceTo(center)<radius*scale)
                throw Error(boss.id+' '+move.name+' frame '+i+' '+arm[1].name+' near '+zone)
            }
          }
        }
        frames++
      }
      mixer.stopAllAction()
    }
    summary.push([boss.id,frames,worst])
  }
  return summary
}

async function verify() {
  const {chromium} = require('playwright-core')
  const browser = await chromium.launch({channel:'chrome',headless:true,args:['--enable-unsafe-swiftshader']})
  try {
    const page = await browser.newPage({viewport:{width:1280,height:820}})
    const errors = []
    page.on('pageerror',e=>errors.push(e.message))
    page.on('request',r=>{if(/^https?:/.test(r.url())) errors.push('External request ' + r.url())})
    const raw = fs.readFileSync(html,'utf8').split('type="application/json">')[1].split('</script>')[0]
    const data = JSON.parse(raw)
    for(const boss of data) {
      const file = fs.readFileSync(path.join(folder,boss.id+'.glb'))
      assert(file.equals(Buffer.from(boss.glb,'base64')))
      const {issues} = await require('gltf-validator').validateBytes(new Uint8Array(file))
      assert.equal(issues.numErrors+issues.numWarnings,0,JSON.stringify(issues.messages.filter(m=>m.severity<2).slice(0,3)))
      // In the review stance, +Z faces the target and X measures sideways drift.
      // Check every recorded frame, including locomotion and the exit from an attack.
      for(const move of boss.moves) {
        const ref = Buffer.from(move.points,'base64')
        const xyz = new Float32Array(ref.buffer,ref.byteOffset,ref.byteLength/4)
        const label = boss.name+' / '+move.name
        assert(xyz[3]<-.2,label+' should start beside the right hip')
        for(let i=0;i<move.frames;i++) {
          const p = 12*i
          const gap = Math.hypot(xyz[p]-xyz[p+3],xyz[p+1]-xyz[p+4],xyz[p+2]-xyz[p+5])
          assert(gap>.4,label+' hands too close on frame '+i)
        }
        for(const hit of move.marks) {
          const p = 12*hit+6
          assert(Math.abs(xyz[p])<.15 && xyz[p+2]>1,label+' misses center on frame '+hit)
          if(move.name==='Rage Slams')
            assert(Math.abs(xyz[p+1])<.12,label+' misses the floor on frame '+hit)
        }
      }
    }
    await page.goto(pathToFileURL(html).href)
    await page.waitForFunction(()=>document.querySelectorAll('#roster img[src]').length===6)
    const click = s => page.locator(s).click({timeout:5000})
    const frame = async()=>Number(await page.locator('#seek').inputValue())
    await click('#play')
    await click('#hits')
    assert.equal(await frame(),54)
    await click('#moves button:nth-child(2)')
    await click('#jump')
    assert.equal(await frame(),289)
    await page.keyboard.press('ArrowRight')
    assert.equal(await frame(),290)
    await click('#prev')
    await click('#grips')
    await click('#arc')
    await click('#next')
    assert.equal(await frame(),290)
    await click('#hits')
    assert.equal(await frame(),58)
    await click('#hits')
    assert.equal(await frame(),112)
    await click('#views button:last-child')
    await page.locator('#speed').selectOption('.25')
    await click('#replay')
    await page.waitForFunction(()=>Number(document.querySelector('#seek').value)>0)
    await page.keyboard.press('Space')
    await page.locator('#speed').selectOption('1')
    const [download] = await Promise.all([page.waitForEvent('download'),click('#save')])
    assert(fs.readFileSync(await download.path()).equals(fs.readFileSync(path.join(folder,'foreman.glb'))))
    await page.context().grantPermissions(['clipboard-read','clipboard-write'])
    await click('#copy')
    await page.waitForFunction(()=>!document.querySelector('#toast').hidden)
    assert((await page.evaluate(()=>navigator.clipboard.readText())).includes('Pick Whirl'))
    for(const [i,boss] of data.entries()) {
      await page.locator('#roster button').nth(i).click()
      assert.equal(await page.locator('#name').innerText().then(s=>s.toUpperCase()),boss.name.toUpperCase())
      for(const [j,move] of boss.moves.entries()) {
        await page.locator('#moves button').nth(j).click()
        await page.keyboard.press('End')
        assert.equal(await frame(),move.frames-1)
        assert.equal(await page.locator('#move').textContent(),move.name)
      }
    }
    for(const [width,height] of [[1440,900],[1024,700],[800,600],[390,810]]) {
      await page.setViewportSize({width,height})
      const overflow = await page.evaluate(()=>[...document.querySelectorAll('footer,header,.transport,.views,main')].filter(e=>e.scrollWidth>e.clientWidth+1).map(e=>e.className||e.tagName))
      assert.deepEqual(overflow,[],width+' overflow '+overflow)
    }
    assert.deepEqual(errors,[])
    console.log('Offline controls, 35 moves, model download, copy, layouts and glTF validation passed.')
    await page.goto('about:blank')
    const test = require('esbuild').buildSync({
      stdin:{contents:`import {GLTFLoader} from "three/addons/loaders/GLTFLoader.js"
        import {AnimationMixer, Vector3, Line3, PropertyBinding} from "three"
        window.verify = ${poses}`,resolveDir:__dirname},
      nodePaths:require.resolve.paths('three'),bundle:true,write:false,minify:true
    }).outputFiles[0].text
    await page.addScriptTag({content:test})
    await page.evaluate(input=>{window.bakeData=JSON.parse(input)},raw)
    const summary = await page.evaluate(()=>window.verify())
    console.table(summary)
    for(const [name,,err] of summary) assert(err<.0001,name+' error '+err+' m')
    assert.deepEqual(errors,[])
  } finally { await browser.close() }
}
verify().catch(e=>{console.error(e);process.exitCode=1})
