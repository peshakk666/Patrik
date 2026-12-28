"""Bake the project's original seamless material maps and painted facade details."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "game/assets/materials"
OUT.mkdir(exist_ok=True)
rng = np.random.default_rng(577723)
SIZE = 256

def noise(size):
    grid = rng.normal(0, 1, (size, size))
    tiled = np.tile(grid, (3, 3)).astype("float32")
    image = Image.fromarray(tiled).resize((SIZE*3, SIZE*3), Image.Resampling.BICUBIC)
    return np.asarray(image)[SIZE:2*SIZE,SIZE:2*SIZE]

def base(color, grain=2):
    field = noise(8)*9 + noise(32)*2 + rng.normal(0,grain,(SIZE,SIZE))
    return Image.fromarray(np.uint8(np.clip(np.array(color)+field[:,:,None],0,255)))

def save(name,im):
    im.save(OUT/(name+".png"))

grass=base([136,174,88])
d=ImageDraw.Draw(grass)
for _ in range(850):
    x,y=rng.integers(0,SIZE,2)
    c=int(rng.integers(-23,22))
    d.line((x,y,x+2,y-2),fill=(130+c,174+c,82+c))
save("meadow",grass)
save("gravel",base([173,153,113],5))
save("limewash",base([250,232,189],2))
roof=base([193,92,55],2)
d=ImageDraw.Draw(roof)
for row in range(8):
    for col in range(-1,9):
        x=col*32+(row%2)*16
        y=row*32
        d.line((x,y,x+1,y+27,x+8,y+31,x+23,y+31,x+30,y+27),fill=(137,59,39),width=2)
        d.line((x+4,y+2,x+4,y+25),fill=(230,133,77),width=2)
save("tiles",roof)
wood=base([157,105,61])
d=ImageDraw.Draw(wood)
for x in range(0,256,32):
    d.line((x,0,x,255),fill=(75,64,53),width=3)
    for _ in range(7):
        a,b=rng.integers(2,29),rng.integers(0,256)
        d.line((x+a,b,x+a+1,b+22),fill=(119,95,72))
save("boards",wood)
wall=base([183,169,136])
d=ImageDraw.Draw(wall)
for row in range(8):
    y=row*32
    d.line((0,y,255,y),fill=(111,110,102),width=3)
    for x in range(row%2*32,256,64): d.line((x,y,x+2,y+31),fill=(113,112,104),width=3)
save("masonry",wall)
window=Image.new("RGB",(96,96),"#945f46")
d=ImageDraw.Draw(window)
d.rectangle((5,5,90,90),fill="#ede2c9")
for x in (11,50):
    for y in (11,50):
        d.rectangle((x,y,x+33,y+33),fill="#397c9b")
        d.polygon([(x,y),(x+31,y),(x,y+24)],fill="#9bd7dc")
d.rectangle((0,89,95,95),fill="#c9bba5")
save("sash",window)
door=wood.resize((96,160))
d=ImageDraw.Draw(door)
d.rectangle((3,2,92,158),outline="#493e35",width=5)
d.rectangle((14,15,81,76),fill="#589b99",outline="#504236",width=5)
d.rectangle((67,88,79,91),fill="#d2bd89")
save("entry",door)
