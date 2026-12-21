const fs = require('node:fs'), path = require('node:path')
const pack = require('./pack.cjs')
const folder = path.resolve(process.argv[2])
const bosses = ['foreman','bell_ringer','forge_foreman','master_of_works','gearmaster','smeltwarden']
const models = bosses.map(id => pack(folder,id))
const code = require('esbuild').buildSync({
  entryPoints:[path.join(__dirname,'viewer.js')],
  nodePaths:require.resolve.paths('three'), bundle:true, write:false, minify:true
}).outputFiles[0].text
const read = name => fs.readFileSync(path.resolve(__dirname,name),'utf8')
const license = fs.readFileSync(path.resolve(require.resolve('three'),'../../LICENSE'),'utf8')
const font = fs.readFileSync(path.resolve(__dirname,'../../assets/fonts/Cinzel-Bold.ttf')).toString('base64')
const page = read('index.html').replace('FONT_DATA',font)
  .replace('LICENSES',()=>license+'\n'+read('../../assets/fonts/OFL-Cinzel.txt'))
  .replace('BOSS_DATA',()=>JSON.stringify(models))
  .replace('/*APP*/',()=>code.replaceAll('</script','<\\/script'))
const dest = path.join(folder,'Skeleton Bosses.html')
fs.writeFileSync(dest,page)
console.log(models.length,'models,',models.flatMap(x=>x.moves).length,'moves in',dest)
