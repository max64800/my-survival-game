#!/bin/bash
# usage: render_chunks.sh <props.json> <name>   -> video/out/<name>.mp4  (EQ=<ffmpeg filter> brightens the picture; 60 s video pieces + one audio pass, then loudness to -14 LUFS)
set -e
cd "$(dirname "$0")/../../editor/motion"; export PUB=public_ep02
P=$1; N=$2; W=../../work/ep02/chunks_$N; mkdir -p $W
TOT=$(python3 -c "import json;print(json.load(open('$P',encoding='utf-8'))['duration'])")
i=0; s=0
while python3 -c "import sys;sys.exit(0 if $s < $TOT else 1)"; do
  e=$((s+60)); f=$W/c_$(printf %02d $i).mp4
  [ -f $f ] || MUTED=1 CONC=12 node render_ep01.mjs video $P $f $s $e > $W/log_$i.txt 2>&1
  echo "chunk $i done $(date +%H:%M)"; echo "file 'c_$(printf %02d $i).mp4'" >> $W/list.tmp; i=$((i+1)); s=$e
done
mv $W/list.tmp $W/list.txt
CONC=12 node render_ep01.mjs video $P $W/audio.wav > $W/log_audio.txt 2>&1; echo "audio done"
if [ -n "$EQ" ]; then VC="-vf $EQ -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p"; else VC="-c:v copy"; fi
ffmpeg -v error -y -f concat -safe 0 -i $W/list.txt -i $W/audio.wav -map 0:v -map 1:a $VC -af loudnorm=I=-14:TP=-1.5:LRA=11 -ar 48000 -c:a aac -b:a 256k -shortest ../../out/$N.mp4
echo "ALL DONE $N"
