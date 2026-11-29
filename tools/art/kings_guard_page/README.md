# King's Guard 3D page (F985)

How the page with the Guard and Move drop-downs is made:
1. In the game, record the moves: `--audio-driver Dummy --path . -- claude=kingsguard kingsguard guardexport=<dir>`.
   It prints `GUARD_EXPORT N 0` for each guard and takes about 5–8 minutes.
2. Run `python prep_anim.py <dir>` to write `kgN.gltf`.
3. Run `blender -b --factory-startup --python web_anim.py -- <dir> N` to write `<dir>/guardN.glb` (Draco-packed).
4. Turn each file into text with `base64 -w0 <dir>/guardN.glb > web/guardN.txt`. Put `index.html` in `web/` and publish
   `web/` with the files guard1..4.txt.
5. `probe_anim.py <file>` (Blender) prints where the meshes and bones are, which helps when a guard looks wrong on the page.
