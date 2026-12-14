const {spawn} = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');
const {pathToFileURL} = require('node:url');
const work = path.resolve('tools/dwarf_v3/build');
const profile = fs.mkdtempSync(path.join(work, 'chrome-'));
const chrome = spawn('C:/Program Files/Google/Chrome/Application/chrome.exe', [
  '--headless=new', '--no-first-run', '--disable-extensions', '--disable-background-networking',
  '--disable-gpu-shader-disk-cache', '--in-process-gpu', '--disable-dev-shm-usage', '--use-angle=swiftshader', '--enable-unsafe-swiftshader',
  '--remote-debugging-port=0', '--user-data-dir='+profile, 'about:blank',
], {windowsHide:true, stdio:['ignore','ignore','pipe']});
let stderr=''; const hold = setInterval(()=>{}, 1000);
chrome.stderr.on('data', d=> stderr += d);
const delay = ms => new Promise(r=>setTimeout(r,ms));
async function wait(check) {
  for(let i=0;i<160;i++){ const result=await check(); if(result) return result; await delay(100); }
  throw new Error('Timed out '+stderr.slice(-1200));
}
async function test(){
  const port = await wait(()=>{try{return fs.readFileSync(path.join(profile,'DevToolsActivePort'),'utf8').split(/\r?\n/)[0]}catch{return false}});
  const tabs=await fetch('http://127.0.0.1:'+port+'/json/list').then(r=>r.json());
  const ws=new WebSocket(tabs[0].webSocketDebuggerUrl);
  await new Promise((resolve,reject)=>{ws.addEventListener('open',resolve,{once:true}); ws.addEventListener('error',e=>reject(e.error??new Error('WebSocket connection failed')),{once:true});});
  console.log("DevTools connected " + port); ws.addEventListener("close",e=> console.log("DevTools closed",e.code,e.reason)); let seq=0;
  const pending=new Map(), errors=[];
  ws.addEventListener('message', e=>{
    const data=JSON.parse(e.data);
    if(data.id && pending.has(data.id)){const {resolve,reject}=pending.get(data.id);pending.delete(data.id);if(data.error)reject(data.error);else resolve(data.result);}
    if(data.method==='Runtime.exceptionThrown') errors.push(data.params.exceptionDetails.exception?.description);
    if(data.method==='Runtime.consoleAPICalled' && data.params.type==='error') errors.push(data.params.args.map(x=>x.description??x.value).join(' '));
    if(data.method==='Network.requestWillBeSent' && /^https?:/.test(data.params.request.url)) errors.push('External request: '+data.params.request.url);
  });
  const send=(method,params={})=>new Promise((resolve,reject)=>{const id=++seq;pending.set(id,{resolve,reject});setTimeout(()=>{if(pending.delete(id)) reject(new Error(method+" timed out "+stderr.slice(-850)))},50000).unref();ws.send(JSON.stringify({id,method,params}));});
  const evaluate=async fn=>(await send('Runtime.evaluate',{expression:fn,returnByValue:true,awaitPromise:true})).result.value;
  const assert=(condition,label)=>{if(!condition)throw new Error(label+' '+errors.join(' '));console.log(label);};
  const cloth=fs.readFileSync('tools/dwarf_v3/tailor.js','utf8');
  const belt=fs.readFileSync('tools/dwarf_v3/harness.js','utf8');
  const code=cloth.slice(cloth.indexOf('const palettes'),cloth.indexOf('function taperArms'))+
     belt.slice(belt.indexOf('function leather'),belt.indexOf('export function harness'));
  for(let i=0;i<4;i++)for(const key of ['tunic','cape','strap']){
    const fn=key==='strap'?'leather('+i+').map':'clothMap('+i+','+(key==='cape')+')';
    const url=await evaluate('(()=>{const T={CanvasTexture:class{constructor(c){this.canvas=c}},MeshStandardMaterial:class{constructor(o){this.map=o.map}}};'+code+';return '+fn+'.canvas.toDataURL("image/webp",.94)})()');
    if(!url?.startsWith('data:image/webp'))throw Error('Texture export failed');
    fs.writeFileSync(path.join(work,key+i+'.webp'),Buffer.from(url.split(',')[1],'base64'));
  }
  ws.close();
}
test().catch(e=>{console.error(e);process.exitCode=1;}).finally(()=>{clearInterval(hold);chrome.kill()});
