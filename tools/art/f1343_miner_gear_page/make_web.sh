#!/bin/bash
# F1343 skeleton miner pick + beard review page: copies each new miner (journey/3d/f1343_miner_gear, from
# builds/kaykit_miners.py + skeleton_gear.py) and the old one in the game (assets/models/creatures) into web/ as text
# (base64; the page turns it back into the 3D file). Then publish web/ (index.html + the .txt files).
cd "$(dirname "$0")"
G=../../..
for k in lost_miner_frost foreman tunnel_rat_grime; do
  base64 -w0 "$G/journey/3d/f1343_miner_gear/$k.glb" > "web/new_$k.txt"
  base64 -w0 "$G/assets/models/creatures/$k.glb" > "web/old_$k.txt"
done
du -ch web/*.txt | tail -1
