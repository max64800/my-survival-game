const fs=require('fs'),path=require('path')
const root=path.resolve(__dirname,'../..'),modules=path.join(root,'video/editor/motion/node_modules')
const bundle=require(path.join(modules,'esbuild')).buildSync({entryPoints:[path.join(__dirname,'viewer.js')],nodePaths:[modules],bundle:true,write:false,minify:true}).outputFiles[0].text
const load=name=>fs.readFileSync(path.join(__dirname,name),'utf8')
const html=load('index.html').replace('/*APP*/',()=>bundle.replaceAll('</script','<\\/script')).replace('MODEL_DATA',require('zlib').gzipSync(fs.readFileSync(path.join(__dirname,'player.glb'))).toString('base64')).replace('THREE_LICENSE',fs.readFileSync(path.join(modules,'three/LICENSE'),'utf8'))
fs.writeFileSync(path.join(root,'Dwarf Weapons.html'),html)
