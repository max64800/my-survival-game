#!/bin/bash
# Orrin creatures 3D page (F1040, F1034): copies each creature's game file into web/ as text (base64; the page turns
# it back into the 3D file). Then publish web/ (index.html + the .txt files).
cd "$(dirname "$0")"
for n in bell_ringer rune_caller rune_elder; do
  base64 -w0 ../../../assets/models/creatures/$n.glb > web/$n.txt
done
ls -la web
