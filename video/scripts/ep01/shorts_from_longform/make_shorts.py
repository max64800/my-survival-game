import json,subprocess,sys,os
from PIL import Image,ImageDraw,ImageFont
S=os.environ.get("WORK","/tmp/ep01shorts/")  # holds runs.jsonl + b/ (temp files)
GAME=os.path.abspath(os.path.join(os.path.dirname(__file__),"../../../.."))+"/"  # repo root
V=GAME+"video/out/posts-dec7-dec14/ep01_v4.mp4"
OUT=sys.argv[1]; only=sys.argv[2:] 
os.makedirs(OUT,exist_ok=True); os.makedirs(S+"b",exist_ok=True)
W=[];
for l in open(S+"runs.jsonl"):
    for w in json.loads(l)["words"]: W.append(w)
def t(m,s): return m*60+s
# name, start, end, hook, maxgap
SH=[
("01-turns-to-stone",t(3,37.5),t(4,1.5),"EVERYTHING YOU KILL TURNS TO STONE",0.9),
("02-deleted-a-wall",t(10,17.0),t(10,55.5),"I DELETED A WALL BY ACCIDENT… AND KEPT IT IN",0.6),
("03-no-bows",t(7,13.0),t(7,36.5),"DWARVES DON'T USE BOWS. CROSSBOWS ONLY.",0.6),
("04-parry-anything",t(5,42.8),t(6,14.0),"YOU CAN PARRY ANY ATTACK IN MY GAME",0.7),
("05-tea-throw-up",t(11,17.5),t(11,42.0),"THIS TEA MAKES YOU THROW UP… ON PURPOSE",0.6),
("06-tower-rebuilds",t(7,37.0),t(8,2.0),"WATCH A RUINED TOWER REBUILD ITSELF",0.9),
("07-round-doors",t(8,2.3),t(8,24.4),"WHY MY GAME ONLY HAS ROUND DOORS",0.6),
("08-why-my-own-game",t(1,0.9),t(1,31.8),"RETURN TO MORIA WAS OKAY… SO I MADE MY OWN DWARF GAME",0.6),
("09-first-game-vs-now",t(0,38.7),t(1,0.9),"MY FIRST GAME VS. MY GAME NOW",0.6),
("10-lost-king",t(1,31.8),t(1,53.7),"THE DWARF KING WENT INTO THE DEEP… AND NEVER CAME BACK",0.6),
("11-four-skill-trees",t(8,41.0),t(9,8.0),"4 SKILL TREES… AND A PERK FOR CO-OP",0.6),
("12-healing-stops",t(12,54.6),t(13,17.2),"GET HIT WHILE HEALING? YOUR HEALING STOPS.",0.6),
("13-lantern-stuck",t(5,8.2),t(5,38.0),"HOW DO I PUT MY LANTERN AWAY?? (MY OWN GAME)",0.6),
("14-chop-trees",t(9,16.6),t(9,51.0),"CHOP TREES → GET STRONGER AT CHOPPING",0.6),
("15-snail-spits-poison",t(11,42.9),t(12,27.0),"THIS SNAIL SPITS POISON",0.7),
("16-peek-hard-dungeon",t(13,33.5),t(14,12.0),"I PEEKED INTO A DUNGEON… NOPE",0.6),
("17-glowcaps",t(4,1.7),t(4,30.9),"GLOWCAPS: +15% HEALTH, -20% SNAIL DAMAGE",0.6),
]
SPEED=1.2
def font(sz): return ImageFont.truetype("/System/Library/Fonts/Supplemental/Impact.ttf",sz)
def hook_png(txt,path):
    im=Image.new("RGBA",(1080,200),(0,0,0,0)); d=ImageDraw.Draw(im); f=font(70)
    words=txt.split(); lines=[];cur=""
    for w in words:
        c=(cur+" "+w).strip()
        if d.textlength(c,font=f)>940 and cur: lines.append(cur);cur=w
        else: cur=c
    lines.append(cur); lh=82; h=lh*len(lines)+30
    d.rounded_rectangle((40,0,1040,h),radius=28,fill=(15,12,10,225),outline=(240,180,60,255),width=5)
    for i,l in enumerate(lines):
        x=(1080-d.textlength(l,font=f))/2; y=15+i*lh
        d.text((x,y),l,font=f,fill=(255,255,255,255),stroke_width=0)
    im.crop((0,0,1080,h)).save(path)
def outro_png(path):
    im=Image.new("RGBA",(1080,792),(0,0,0,0)); d=ImageDraw.Draw(im)
    d.rectangle((0,0,1080,792),fill=(10,8,6,245))
    lg=Image.open(GAME+"docs/steam/page/art/library_logo_1280x720.png"); lg=lg.crop(lg.getbbox()); r=960/lg.width; lg=lg.resize((960,int(lg.height*r)))
    im.alpha_composite(lg,(60,80))
    f=font(96); s="WISHLIST ON STEAM"; d.text(((1080-d.textlength(s,font=f))/2,80+lg.height+40),s,font=f,fill=(255,200,70,255),stroke_width=4,stroke_fill=(20,10,0,255))
    im.save(path)
outro_png(S+"b/outro.png")
# outro words
ow=[w for w in W if w[1]>=t(15,20.3) and w[2]<=t(15,24) and w[0]!="Bye."]
O0=ow[0][1]-0.1; O1=ow[-1][2]+0.2; print("outro",O0,O1,[w[0] for w in ow])
def run(a): subprocess.run(a,check=True,stdout=subprocess.DEVNULL,stderr=subprocess.PIPE)
for name,s0,s1,hook,mg in SH:
    if only and not any(o in name for o in only): continue
    ws=[w for w in W if w[1]>=s0-0.05 and w[1]<s1-0.3]
    segs=[];a=ws[0][1]-0.12;prev=ws[0]
    for w in ws[1:]:
        if w[1]-prev[2]>mg: segs.append((a,prev[2]+0.15)); a=w[1]-0.12
        prev=w
    segs.append((a,prev[2]+0.15))
    # intermediate
    c0=max(0,segs[0][0]-1); c1=segs[-1][1]+1
    clip=S+f"b/{name}_src.mp4"
    run(["ffmpeg","-y","-ss",str(c0),"-t",str(c1-c0),"-i",V,"-c:v","libx264","-crf","12","-preset","veryfast","-c:a","pcm_s16le",clip])
    oc=S+"b/outro_src.mp4"
    if not os.path.exists(oc): run(["ffmpeg","-y","-ss",str(O0-0.5),"-t",str(O1-O0+1),"-i",V,"-c:v","libx264","-crf","12","-preset","veryfast","-c:a","pcm_s16le",oc])
    hook_png(hook,S+f"b/{name}_hook.png")
    parts=[];tot=0
    for i,(x,y) in enumerate(segs):
        x-=c0;y-=c0;tot+=y-x
        parts.append(f"[0:v]trim={x:.3f}:{y:.3f},setpts=PTS-STARTPTS[v{i}];[0:a]atrim={x:.3f}:{y:.3f},asetpts=PTS-STARTPTS,afade=t=in:d=0.01,afade=t=out:st={y-x-0.01:.3f}:d=0.01[a{i}]")
    n=len(segs); od=O1-O0; om=0.5
    parts.append(f"[1:v]trim={om:.3f}:{om+od:.3f},setpts=PTS-STARTPTS[v{n}];[1:a]atrim={om:.3f}:{om+od:.3f},asetpts=PTS-STARTPTS[a{n}]")
    cat="".join(f"[v{i}][a{i}]" for i in range(n+1))
    T=(tot+od)/SPEED; Os=(tot)/SPEED
    g=";".join(parts)+f";{cat}concat=n={n+1}:v=1:a=1[cv][ca];"
    g+=f"[cv]setpts=PTS/{SPEED},fps=30,split=3[b0][g0][c0];"
    g+="[b0]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,gblur=sigma=28,eq=brightness=-0.3[bg];"
    g+="[g0]crop=1472:1080:160:0,scale=1080:792:flags=lanczos[gm];[c0]crop=288:215:1632:640,scale=600:448:flags=lanczos,pad=608:456:4:4:color=white[cm];"
    g+=f"[bg][gm]overlay=0:430[l1];[l1][cm]overlay=236:1290:enable='lt(t,{Os:.3f})'[l2];"
    g+=f"[l2][2:v]overlay=40:255:enable='lt(t,3.6)'[l3];[l3][3:v]overlay=0:430:enable='gte(t,{Os:.3f})'[vo];"
    g+=f"[ca]atempo={SPEED},loudnorm=I=-14:TP=-1.5[ao]"
    out=f"{OUT}/{name}.mp4"
    run(["ffmpeg","-y","-i",clip,"-i",oc,"-loop","1","-i",S+f"b/{name}_hook.png","-loop","1","-i",S+"b/outro.png","-filter_complex",g,"-map","[vo]","-map","[ao]","-t",f"{T:.2f}","-r","30","-c:v","libx264","-crf","18","-preset","medium","-pix_fmt","yuv420p","-c:a","aac","-b:a","192k","-movflags","+faststart",out])
    print(name,f"{T:.1f}s",n,"cuts:"," ".join(w[0] for w in ws)[:400]);sys.stdout.flush()
