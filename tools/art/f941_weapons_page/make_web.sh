#!/bin/bash
# F941 weapons review page: copies each new weapon (journey/3d/f941_weapons, from builds/metal_weapons.py) and the old one
# it replaces (assets/models/items) into web/ as text (base64; the page turns it back into the 3D file). Then publish
# web/ (index.html + the .txt files).
cd "$(dirname "$0")"
G=../../..
for k in sword mace spear shield axe_2h mace_2h crossbow; do
  for m in copper bronze; do
    base64 -i "$G/journey/3d/f941_weapons/${k}_$m.glb" -o "web/new_${k}_$m.txt"
    base64 -i "$G/assets/models/items/${k}_$m.glb" -o "web/old_${k}_$m.txt"
  done
done
du -ch web/*.txt | tail -1
