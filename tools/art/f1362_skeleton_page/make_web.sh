#!/bin/bash
# F1362 skeleton rebuild review page: copies each new miner (journey/3d/f1362_skeleton, from builds/kaykit_miners.py +
# skeleton_body.py) and the old one in the game (assets/models/creatures) into web/ as text (base64; the page turns it
# back into the 3D file), plus the right half of the concept picture. Then publish web/ (index.html + the files).
cd "$(dirname "$0")"
G=../../..
for k in lost_miner_frost lost_miner_rime lost_miner_ghost; do
  base64 -w0 "$G/journey/3d/f1362_skeleton/$k.glb" > "web/new_$k.txt"
  base64 -w0 "$G/assets/models/creatures/$k.glb" > "web/old_$k.txt"
done
python3 -c "
from PIL import Image
im = Image.open('$G/assets/concepts/creatures/new_enemies/lost_miner_v1.png').convert('RGB')
w, h = im.size
im.crop((int(w * 0.56), 0, w, h)).save('web/concept.jpg', quality=85)"
du -ch web/*.txt web/*.jpg | tail -1
