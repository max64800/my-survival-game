"""Arrange Godot captures as matched review plates. Requires Pillow."""
from pathlib import Path
import sys
from PIL import Image, ImageDraw, ImageFont

before, after, out = map(Path, sys.argv[1:4])
out.mkdir(exist_ok=True, parents=True)
kinds = ['cave_bat','rock_snail','rock_beetle']
skins = ['mossy','ember','frost','spore']
bg = '#101720'
gold = '#edbd7b'
def title(draw,xy,text,size=33,color=gold):
    draw.text(xy,text,fill=color,font=ImageFont.truetype('segoeuib.ttf',size))

def shot(folder,name):
    with Image.open(folder/(name+'.png')) as im:
        return im.convert('RGB').crop((18,48,942,706))

def plate(name):
    group = name in kinds and "--workshop" not in sys.argv
    canvas = Image.new('RGB',(1856,835 if group else 776),bg)
    draw = ImageDraw.Draw(canvas)
    title(draw,(30,27),'BEFORE',30,'#b9c7d3')
    title(draw,(960,27),'AFTER',30)
    title(draw,(1819-21*len(name),27),name.removeprefix('piece_').replace('_',' ').title(),29,'#f5f1e5')
    for i,path in enumerate((before,after)):
        x=i*932
        if group:
            for j,skin in enumerate(skins):
                y=100+j//2*366
                left=x+j%2*463
                pic=shot(path,name+'_'+skin)
                if name=='cave_bat': pic=pic.crop((108,68,816,565))
                pic.thumbnail((460,322))
                canvas.paste(pic,(left+(460-pic.width)//2,y))
                title(draw,(left+14,y+322),skin.upper(),19,'#becbd8')
        else:
            canvas.paste(shot(path,name),(x,96))
    canvas.save(out/(name+'.jpg'),quality=95,subsampling=0)

if "--workshop" in sys.argv:
    for p in sorted(after.glob("*.png")):
        plate(p.stem)
    sys.exit()

for asset in kinds:
    plate(asset)
for p in sorted(after.glob('*.png')):
    if not p.stem.startswith(tuple(kinds)):
        plate(p.stem)

def sheet(rows,name):
    canvas=Image.new('RGB',(1840,1140),bg)
    d=ImageDraw.Draw(canvas)
    for i,row in enumerate(rows):
        for j,item in enumerate(row):
            x=j*460
            y=i*378
            pic=shot(after,item)
            if item.startswith('cave_bat'): pic=pic.crop((108,68,816,565))
            pic.thumbnail((455,323))
            canvas.paste(pic,(x+(455-pic.width)//2,y+48))
            title(d,(x+16,y+7),item.replace('piece_','').replace('_',' ').title(),22)
    canvas.save(out/(name+'.jpg'),quality=96,subsampling=0)

sheet([[k+'_'+s for s in skins] for k in kinds],'01_Bestiary')
sheet([['workbench','armoury_bench','masonry_table','gem_bench'],['smelter','kiln','anvil','stone_oven'],['bed','piece_bunk_bed','piece_table','chest_copper']],'02_Workshop')
