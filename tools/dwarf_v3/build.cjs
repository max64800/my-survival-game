const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');
const { gzipSync } = require('node:zlib');

async function build() {
  const workspace = path.resolve(__dirname, '../..');
  const motion = path.join(workspace, 'video/editor/motion');
  const resolveModule = createRequire(path.join(motion, 'package.json')).resolve;
  const threeModule = path.join(motion, 'node_modules/three/build/three.module.js');
  const { build: bundle } = require(resolveModule('esbuild'));
  const { outputFiles: [{ text: app }] } = await bundle({
    stdin: { contents: fs.readFileSync(path.join(__dirname, 'viewer.js'), 'utf8'), sourcefile: 'viewer.js' },
    bundle: true,
    write: false,
    minify: true,
    plugins: [{
      // Resolve through Node to support workspaces whose parent directories cannot be enumerated.
      name: 'workspace-module-resolution',
      setup(builder) {
        builder.onResolve({ filter: /./ }, ({ path: request, importer }) => ({
          path: request === 'three' ? threeModule : request.startsWith('.')
            ? path.resolve(importer === 'viewer.js' ? __dirname : path.dirname(importer), request) : resolveModule(request),
          namespace: 'three-source',
        }));
        builder.onLoad({ filter: /./, namespace: 'three-source' }, ({ path: source }) => ({
          contents: fs.readFileSync(source, 'utf8'),
          loader: 'js',
        }));
      },
    }],
  });
  const characters = ['happy', 'topknot', 'oldsly', 'blond'];
  const data = characters.map(name =>
    gzipSync(fs.readFileSync(path.join(__dirname, 'build', name + '.review.glb')), { level: 9 }).toString('base64'));
  const source = fs.readFileSync(path.join(__dirname, 'index.html'), 'utf8');
  const output = source
    .replace('THREE_LICENSE', () => fs.readFileSync(path.join(motion, 'node_modules/three/LICENSE'), 'utf8'))
    .replace('MODEL_DATA;', () => JSON.stringify(data) + ';')
    .replace('/*APP*/', () => app.replaceAll('</script', '<\\/script'));
  const [before,after] = output.split('<!--ARMOR_DATA-->');
  const file = path.join(workspace,'Dwarves V3.html');
  const kits = ['leather','copper','bronze'].map(tier=>[tier,path.join(__dirname,'build',tier+'.kit.glb')]);
  for (const [,kit] of kits) fs.accessSync(kit);
  fs.writeFileSync(file,before);
  for (const [tier,kit] of kits) {
    const encoded = gzipSync(fs.readFileSync(kit),{level:6}).toString('base64');
    fs.appendFileSync(file,'<script type="application/octet-stream" id="kit-'+tier+'">'+encoded+'</script>');
  }
  fs.appendFileSync(file,after);
}

build().catch(error => { console.error(error); process.exitCode = 1; });

