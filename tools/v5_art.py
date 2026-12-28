"""Decorative V5 bake; never modifies generated geography."""
import json, math, hashlib
from collections import Counter
import numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import binary_dilation,binary_erosion
from scipy.spatial import cKDTree
from shapely.geometry import MultiPoint
from . import v4_art as art
G=art.GAME/'generated'; V4=art.DER; V5=art.GAME/'assets/v5'; V5.mkdir(exist_ok=True)
TREES=['oak','beech','birch','maple','linden','spruce','fir','scots_pine','willow','alder','apple','cherry','rowan']
FLOWERS=['daisy','poppy','cornflower','lavender','foxglove','lupin','sunflower','marigold','rose','bluebell','anemone','iris','water_lily']
def textures():
    art.rng=np.random.default_rng(55051); rng=art.rng
    for key,c in [('stonewall',(137,126,102)),('cobbles',(154,143,120)),('shakes',(116,83,56)),('brickwork',(166,92,67)),('logs',(122,77,45)),('plaster_green',(211,221,179))]:
        im=art.base(c);d=ImageDraw.Draw(im)
        if key in ['stonewall','cobbles','brickwork','shakes']:
            h=64 if key in ['stonewall','brickwork'] else 48; width=112 if key=='stonewall' else (104 if key=='brickwork' else 64)
            for j in range(-1,512//h+2):
                for i in range(-2,512//width+2):
                    x=i*width+(j%2)*width//2;y=j*h;cc=art.col(c,int(rng.integers(-23,23)));pts=[(x+3,y+8),(x+width-10,y+3),(x+width-3,y+15),(x+width-6,y+h-5),(x+8,y+h-3),(x+2,y+h-12)]
                    d.polygon(pts,fill=cc,outline=art.col(c,-42));d.line(pts[:3],fill=art.col(cc,29),width=3)
                    for _ in range(9):
                        a=x+int(rng.integers(10,width-9));b=y+int(rng.integers(10,h-8));d.line((a,b,a+int(rng.integers(2,8)),b+2),fill=art.col(cc,int(rng.integers(-15,15))))
        elif key=='logs':
            for y in range(0,512,64):
                cc=art.col(c,int(rng.integers(-15,16)));d.rectangle((0,y,512,y+63),fill=cc);d.line((0,y+3,512,y+3),fill=art.col(cc,30),width=4);d.line((0,y+61,512,y+61),fill=art.col(cc,-44),width=4)
                for _ in range(80):
                    x=int(rng.integers(0,512));z=y+int(rng.integers(9,53));d.line((x,z,x+int(rng.integers(6,70)),z+int(rng.integers(-2,3))),fill=art.col(cc,int(rng.integers(-25,22))))
        art.save(key,im)
    for key,c in [('dirt',(156,121,75)),('gravel',(174,153,119)),('asphalt',(106,111,105)),('meadow',(126,166,73)),('forest_floor',(75,107,48))]:
        im=art.base(c);d=ImageDraw.Draw(im)
        for _ in range(1700):
            x,y=rng.integers(0,512,2);r=int(rng.integers(1,8));cc=art.col(c,int(rng.integers(-28,29)))
            if key in ('meadow','forest_floor'):d.line((x,y,x+r,y-r),fill=cc,width=2);d.line((x,y,x-r,y-r//2),fill=art.col(cc,-8),width=1)
            else:d.polygon([(x,y),(x+r,y-2),(x+r+2,y+r),(x-2,y+r-1)],fill=cc);d.line((x,y,x+r,y-2),fill=art.col(cc,18))
        art.save(key,im)
def bake_world():
    manifest={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in G.iterdir() if p.is_file()}
    rng=np.random.default_rng(5552026);w=json.loads((G/'world.json').read_text());d4=json.loads((V4/'decor.json').read_text());land=np.asarray(Image.open(G/'land.png').convert('RGB'));H,W=land.shape[:2];sx=(w['nx']-1)*w['step'];sz=(w['nz']-1)*w['step']
    roads=np.asarray(Image.open(G/'roads.png').convert('RGBA'))[:,:,3]>0;wet=np.asarray(Image.open(G/'water.png').convert('RGBA'))[:,:,3]>0;trails=np.asarray(Image.open(V4/'trails.png'))>0
    def px(x,z):return int((x/sx+.5)*W),int((z/sz+.5)*H)
    def loc(x,y):return (x+.5)/W*sx-sx/2,(y+.5)/H*sz-sz/2
    bimg=Image.new('L',(W,H));bd=ImageDraw.Draw(bimg);houses=[]
    for row in json.loads((G/'buildings.json').read_text()):
        hull=MultiPoint([(p[0],p[2]) for p in (row['mesh']['foundation'] or row['mesh']['walls'])]).convex_hull
        if hull.geom_type=='Polygon':bd.polygon([px(x,z) for x,z in hull.exterior.coords],fill=255);houses.append((row,hull))
    buildings=np.asarray(bimg)>0;safe=~binary_dilation(roads|trails|buildings,iterations=4);water=wet.copy(); yy,xx=np.ogrid[:H,:W]; variable=np.sin(xx*.012+yy*.008)+np.sin(yy*.031-xx*.019)
    for i in range(1,8):water |= binary_dilation(water)&safe&(variable > -2.05+(i-1)*.43)
    del variable
    depth=np.zeros((H,W),np.uint8);inner=water.copy()
    for i in range(1,13):depth[inner]=min(255,i*22);inner=binary_erosion(inner)
    rgba=np.zeros((H,W,4),np.uint8);rgba[:,:,0]=depth;rgba[:,:,1]=np.uint8(wet)*255;rgba[:,:,2]=np.uint8(water&~wet)*255;rgba[:,:,3]=np.uint8(water)*255;Image.fromarray(rgba).save(V5/'water.png');del rgba
    forest=(land[:,:,0]==82)&(land[:,:,1]==115);fields=land[:,:,0].astype(np.int16)-land[:,:,1].astype(np.int16)>12;blocked=roads|trails|buildings|water;clear=binary_dilation(blocked,iterations=3);tree_clear=binary_dilation(blocked,iterations=7);bank=binary_dilation(water,iterations=12)&~clear
    heights=np.fromfile(G/'height.f32',dtype='<f4').reshape(w['nz'],w['nx'])
    def elevation(x,z):
        gx=x/w['step']+(w['nx']-1)/2;gz=z/w['step']+(w['nz']-1)/2;i=min(max(int(gx),0),w['nx']-2);j=min(max(int(gz),0),w['nz']-2);u=gx-i;v=gz-j
        return float(heights[j,i]*(1-u-v)+heights[j,i+1]*u+heights[j+1,i]*v if u+v<=1 else heights[j+1,i+1]*(u+v-1)+heights[j,i+1]*(1-v)+heights[j+1,i]*(1-u))
    existing=[];new=[];used=set();tree_points=[];tree_cells=set()
    def forest_tree():return str(rng.choice(TREES[:8]+['rowan'],p=[.17,.18,.11,.08,.05,.22,.07,.09,.03]))
    def cell(x,z):return math.floor(x/3.2),math.floor(z/3.2)
    for row in d4['vegetation']+d4['extra']:
        k,p,s,*rest=row;x,y,z=p;a,b=px(x,z)
        if not(0<=a<W and 0<=b<H) or water[b,a]:continue
        if k in ('tree','oak','pine'):
            k=forest_tree() if not bank[b,a] else str(rng.choice(['willow','alder','birch']));tree_points.append((x,z));tree_cells.add(cell(x,z))
        elif k in ('flower','garden_flower'):k=str(rng.choice(FLOWERS[:11]))
        elif k in ('shrub','garden_bush'):k=str(rng.choice(['hazel','juniper','berry','rose_bush','heather']))
        existing.append([k,p,s,*rest]);used.add((round(x*2),round(z*2)))
    tree_index=cKDTree(tree_points)
    def add(k,x,z,s,mask=clear):
        a,b=px(x,z)
        if not(0<=a<W and 0<=b<H) or mask[b,a]:return False
        key=(round(x*2),round(z*2))
        if key in used:return False
        if k in TREES:
            if tree_index.query([x,z])[0]<3.3:return False
            c=cell(x,z)
            if any((c[0]+i,c[1]+j) in tree_cells for i in [-1,0,1] for j in [-1,0,1]):return False
            tree_cells.add(c)
        used.add(key);new.append([k,[round(x,3),round(elevation(x,z),3),round(z,3)],round(float(s),3),round(float(rng.uniform(0,math.tau)),5)]);return True
    for y in range(9,H-9,15):
        for x in range(9,W-9,15):
            a=x+int(rng.integers(-6,7));b=y+int(rng.integers(-6,7));lx,lz=loc(a,b)
            if clear[b,a]:continue
            if forest[b,a]:
                if rng.random()<.54:add(forest_tree(),lx,lz,rng.uniform(.78,1.42),tree_clear)
                if rng.random()<.83:
                    k=str(rng.choice(['fern','bluebell','anemone','mushroom','hazel','juniper','heather','berry','rock','deadwood'],p=[.20,.12,.08,.14,.08,.06,.12,.07,.07,.06]))
                    for _ in range(int(rng.integers(1,4))):add(k,lx+rng.uniform(-2.2,2.2),lz+rng.uniform(-2.2,2.2),rng.uniform(.50,1.25))
            elif not fields[b,a] and rng.random()<.21:
                k=str(rng.choice(FLOWERS[:7]+['heather','meadow_tall']))
                for _ in range(int(rng.integers(2,6))):add(k,lx+rng.uniform(-2.5,2.5),lz+rng.uniform(-2.5,2.5),rng.uniform(.6,1.3))
    by,bx=np.where(bank[::6,::6]);
    for a,b in zip(bx*6,by*6):
        if rng.random()>.43:continue
        x,z=loc(a,b);k=str(rng.choice(['reeds','cattail','iris','fern','willow','alder','rock'],p=[.31,.23,.17,.10,.045,.045,.10]));add(k,x,z,rng.uniform(.7,1.3),tree_clear if k in TREES else clear)
    lily_mask=~(water & ~roads & ~trails & (depth>44));by,bx=np.where(~lily_mask[::9,::9]);
    for a,b in zip(bx*9,by*9):
        if rng.random()<.09:
            x,z=loc(a,b);add('water_lily',x,z,rng.uniform(.7,1.2),lily_mask)
    for row,hull in houses:
        if row['attributes'].get('building') not in ['individualresidence','residential','collectiveresidence','yes','publicservices','commerceandservices']:continue
        choice=list(rng.choice(FLOWERS[:11],size=3,replace=False))
        for distance in [3.,5.6,8.5]:
            ring=hull.buffer(distance).exterior;n=min(48,max(8,int(ring.length/1.9)))
            for i in range(n):
                p=ring.interpolate((i+.3)/n,normalized=True);x,z=p.x,p.y;a,b=px(x,z)
                if not(0<=a<W and 0<=b<H) or forest[b,a] or clear[b,a]:continue
                if distance==8.5 and i%8==0:k=str(rng.choice(['apple','cherry','rowan','linden']))
                elif distance==5.6 and i%5==0:k=str(rng.choice(['barrel','garden_pot','cabbage','pumpkin','berry','rose_bush']))
                else:k=str(choice[i//4%3])
                add(k,x,z,rng.uniform(.72,1.25),tree_clear if k in TREES else clear)
    grass=np.asarray(Image.open(V4/'grass_mask.png')).copy();grass[water]=0;Image.fromarray(grass).save(V5/'grass_mask.png')
    payload={'source_grid_id':w['grid_id'],'vegetation':existing,'extra':new,'counts':dict(Counter(r[0] for r in new)),'all_counts':dict(Counter(r[0] for r in existing+new)),'original_water_pixels':int(wet.sum()),'expanded_water_pixels':int(water.sum()),'trail_loops':d4['trail_loops']};(V5/'decor.json').write_text(json.dumps(payload,separators=(',',':')))
    (V5/'source_hashes.json').write_text(json.dumps(manifest,indent=2))
    m=np.asarray(Image.open(V4/'map.png').convert('RGB')).copy();mask=np.asarray(Image.fromarray(np.uint8(water&~wet)*255).resize((900,1350),Image.Resampling.NEAREST))>0;m[mask]=[74,151,171];Image.fromarray(m).save(V5/'map.png');print('V5',len(existing),len(new),payload['counts'],'water',int(wet.sum()),int(water.sum()))
if __name__=='__main__':textures();bake_world()
