#!/bin/sh
# F1133: the ear-ringing you hear as your stun meter fills (and while stunned). Made from our real sword-clash
# recording (parry_ring_0, FunWithSound, CC0): skip the clash, keep the blade's ringing tail, stretch it 8x
# (pitch stays), keep the high whine, soften, fade both ends so it can loop.
cd "$(dirname "$0")/../.."
ffmpeg -hide_banner -loglevel error -y -ss 0.18 -t 1.2 -i assets/sfx/parry_ring_0.ogg \
  -af "atempo=0.5,atempo=0.5,atempo=0.5,highpass=f=1800,lowpass=f=6000,aecho=0.6:0.5:60|110:0.35|0.25,dynaudnorm=f=150,volume=0.7,afade=t=in:d=0.6,areverse,afade=t=in:d=1.2,areverse" \
  -ac 1 -ar 44100 -c:a libvorbis -q:a 4 assets/sfx/ear_ring_0.ogg
