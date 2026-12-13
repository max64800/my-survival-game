#!/bin/bash
# F1362 skeleton rebuild review page: copies each new skeleton (journey/3d/f1362_skeleton, from builds/kaykit_miners.py +
# skeleton_body.py) into web/ as text (owner, Dec 13: only the new version on pages, never the old one) (base64; the page turns it
# back into the 3D file). Then publish web/ (index.html + the files).
# Use: make_web.sh [name]   e.g. make_web.sh foreman
cd "$(dirname "$0")"
G=../../..
WHO=${1:-tunnel_rat}
rm -f web/new_*.txt web/old_*.txt
for f in "$G"/journey/3d/f1362_skeleton/${WHO}*.glb; do
  k=$(basename "$f" .glb)
  base64 -w0 "$f" > "web/new_$k.txt"
done
du -ch web/*.txt | tail -1
