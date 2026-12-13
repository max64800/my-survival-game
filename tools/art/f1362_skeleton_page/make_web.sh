#!/bin/bash
# F1362 skeleton rebuild review page: copies each new skeleton (journey/3d/f1362_skeleton, from builds/kaykit_miners.py +
# skeleton_body.py) and the old one (from git, before the rebuild) into web/ as text (base64; the page turns it
# back into the 3D file). Then publish web/ (index.html + the files).
# Use: make_web.sh [name] [old commit]   e.g. make_web.sh tunnel_rat 76a010b6
cd "$(dirname "$0")"
G=../../..
WHO=${1:-tunnel_rat}
OLD=${2:-76a010b6}
rm -f web/new_*.txt web/old_*.txt
for f in "$G"/journey/3d/f1362_skeleton/${WHO}_*.glb; do
  k=$(basename "$f" .glb)
  base64 -w0 "$f" > "web/new_$k.txt"
  git show "$OLD:assets/models/creatures/$k.glb" | base64 -w0 > "web/old_$k.txt"
done
du -ch web/*.txt | tail -1
