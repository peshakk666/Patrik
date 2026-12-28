"""Deterministic V6 decorative layers; original geography stays read-only."""
import json, math, hashlib
from collections import Counter
import numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import binary_dilation,label
from scipy.spatial import cKDTree
from shapely.geometry import MultiPoint
from .v5_art import G,V4,V5,TREES
from . import v4_art as art
V6=art.GAME/'assets/v6'; V6.mkdir(exist_ok=True)
def textures():
    rng=np.random.default_rng(6006)
    for key,base in [('plaster_rose',(238,203,178)),('plaster_blue',(186,215,217)),('plaster_gold',(241,216,163)),('storybook_tiles',(172,88,61)),('storybook_slate',(91,113,124))]:
        n=512; yy,xx=np.mgrid[:n,:n]; noise=3*np.sin(xx*2*np.pi/n*7+np.cos(yy*2*np.pi/n*3))+4*np.sin(yy*2*np.pi/n*5+np.sin(xx*2*np.pi/n*4))+rng.normal(0,1.5,(n,n)); im=Image.fromarray(np.uint8(np.clip(np.array(base)[None,None,:]+noise[:,:,None],0,255))); d=ImageDraw.Draw(im)
        if 'storybook' in key:
            for j in range(-1,17):
                for i in range(-1,9):
                    x=i*64+(j%2)*32;y=j*32;c=tuple(int(np.clip(v+rng.integers(-14,15),0,255)) for v in base)
                    d.rounded_rectangle((x+1,y,x+62,y+31),radius=8,fill=c,outline=tuple(max(0,v-35) for v in c),width=2);d.arc((x+4,y+2,x+59,y+28),180,355,fill=tuple(min(255,v+34) for v in c),width=2);d.line((x+11,y+24,x+48,y+25),fill=tuple(max(0,v-19) for v in c),width=2)
        else:
            for _ in range(160):
                x,y=rng.integers(0,512,2);d.line((x,y,x+int(rng.integers(2,12)),y+1),fill=tuple(max(0,v-10) for v in base))
        im.save(art.GAME/'assets/materials'/f'{key}.png')
def bake_world():
    rng=np.random.default_rng(62026);w=json.loads((G/'world.json').read_text());sx=(w['nx']-1)*w['step'];sz=(w['nz']-1)*w['step'];land=np.array(Image.open(G/'land.png').convert('RGB'));H,W=land.shape[:2];forest=(land[:,:,0]==82)&(land[:,:,1]==115);fields=(land[:,:,0]==185)&(land[:,:,1]==161)
    roads=np.array(Image.open(G/'roads.png').convert('RGBA'))[:,:,3]>0;water=np.array(Image.open(V5/'water.png').convert('RGBA'))[:,:,3]>0;trails=np.array(Image.open(V4/'trails.png'))>0
    def px(x,z):return int((x/sx+.5)*W),int((z/sz+.5)*H)
    def loc(x,y):return (x+.5)/W*sx-sx/2,(y+.5)/H*sz-sz/2
    def inside(a,b):return 0<=a<W and 0<=b<H
    bimg=Image.new('L',(W,H));draw=ImageDraw.Draw(bimg);houses=[]
    for row in json.loads((G/'buildings.json').read_text()):
        hull=MultiPoint([(p[0],p[2]) for p in (row['mesh']['foundation'] or row['mesh']['walls'])]).convex_hull
        if hull.geom_type=='Polygon':draw.polygon([px(x,z) for x,z in hull.exterior.coords],fill=255);houses.append((row,hull))
    building=np.asarray(bimg)>0;clear=binary_dilation(roads|water|trails|building,iterations=5);labels,n=label(fields&~clear);area=np.bincount(labels.ravel());pal=rng.integers(1,3,n+1,dtype=np.uint8);pal[0]=0;pal[area<100]=0;crop=pal[labels];del labels;Image.fromarray(crop*100).save(V6/'crops.png')
    h=np.fromfile(G/'height.f32',dtype='<f4').reshape(w['nz'],w['nx'])
    def pos(x,z):
        gx=x/w['step']+(w['nx']-1)/2;gz=z/w['step']+(w['nz']-1)/2;i=min(max(int(gx),0),w['nx']-2);j=min(max(int(gz),0),w['nz']-2);u=gx-i;v=gz-j;y=h[j,i]*(1-u-v)+h[j,i+1]*u+h[j+1,i]*v if u+v<=1 else h[j+1,i+1]*(u+v-1)+h[j,i+1]*(1-v)+h[j+1,i]*(1-u);return [round(x,3),round(float(y),3),round(z,3)]
    d=json.loads((V5/'decor.json').read_text());old=d['vegetation']+d['extra'];trees=np.array([[r[1][0],r[1][2]] for r in old if r[0] in TREES]);tree_index=cKDTree(trees);used=set((round(r[1][0]*2),round(r[1][2]*2)) for r in old);extra=[];fences=[];animals=[];plots=[];occupied=np.zeros_like(clear);extra_tree=[]
    def ok(x,z,mask=clear):
        a,b=px(x,z);return inside(a,b) and not mask[b,a]
    def add(k,x,z,s=1.,ang=None,force=False):
        if not ok(x,z):return False
        key=(round(x*2),round(z*2));a,b=px(x,z)
        if not force and (key in used or fields[b,a] or occupied[b,a]):return False
        used.add(key);extra.append([k,pos(x,z),round(float(s),3),round(float(rng.uniform(0,math.tau) if ang is None else ang),4)]);return True
    for b in range(12,H-12,19):
        for a in range(12,W-12,19):
            aa=a+int(rng.integers(-7,8));bb=b+int(rng.integers(-7,8));x,z=loc(aa,bb)
            if clear[bb,aa] or fields[bb,aa]:continue
            if forest[bb,aa]:
                if rng.random()<.58:
                    k=str(rng.choice(['wood_fern','moss_tuft','wild_garlic','bramble','toadstool','fallen_branch','forest_grass']))
                    for _ in range(3):add(k,x+rng.uniform(-2,2),z+rng.uniform(-2,2),rng.uniform(.65,1.4))
                if rng.random()<.23 and tree_index.query([x,z])[0]>4.2 and all((x-u)**2+(z-v)**2>16 for u,v in extra_tree[-80:]):
                    if add(str(rng.choice(['beech','oak','fir','spruce','birch','maple'])),x,z,rng.uniform(.65,1.05)):extra_tree.append((x,z))
            elif rng.random()<.25:
                k=str(rng.choice(['clover','buttercup','wild_grass','poppy','cornflower','daisy','chamomile','yarrow']))
                for _ in range(4):add(k,x+rng.uniform(-2,2),z+rng.uniform(-2,2),rng.uniform(.65,1.3))
    village={'individualresidence','residential','collectiveresidence','yes','publicservices','commerceandservices'}
    for row,hull in houses:
        if row['attributes'].get('building') not in village:continue
        ring=hull.buffer(7.5).exterior;chosen=None
        for i in rng.permutation(32):
            p=ring.interpolate(i/32,normalized=True);x,z=p.x,p.y;a,b=px(x,z);r=8
            if not (r<a<W-r and r<b<H-r):continue
            sl=np.s_[b-r:b+r+1,a-r:a+r+1]
            if (clear[sl]|forest[sl]|fields[sl]|occupied[sl]).any() or tree_index.query([x,z])[0]<5.:continue
            chosen=(x,z,a,b);break
        if chosen is None:continue
        x,z,a,b=chosen;occupied[b-8:b+9,a-8:a+9]=True;plots.append({'house':row['id'],'center':pos(x,z),'half_extent':3.5});corners=[(-3.5,-3.5),(3.5,-3.5),(3.5,3.5),(-3.5,3.5)]
        for j in range(4):
            u,v=corners[j],corners[(j+1)%4]
            for t0,t1 in ([(0,.36),(.64,1)] if j==0 else [(0,1)]):
                ax=x+u[0]+(v[0]-u[0])*t0;az=z+u[1]+(v[1]-u[1])*t0;bx=x+u[0]+(v[0]-u[0])*t1;bz=z+u[1]+(v[1]-u[1])*t1;fences.append([pos(ax,az),pos(bx,bz),int(rng.integers(0,3))])
        for xx,k in [(-2.,'tomato'),(-.65,'cabbage'),(.7,'carrot'),(2.05,'lettuce')]:
            add('vegetable_bed',x+xx,z-.1,1.,0.,True)
            for zz in [-1.7,-.65,.4,1.45]:add(k,x+xx,z+zz,1.,0.,True)
        for xx in [-2.7,-1.7,-.7,.7,1.7,2.7]:add(str(rng.choice(['rose','sunflower','marigold','lavender'])),x+xx,z+2.7,.95,0.,True)
        for xx,k in [(-2.65,'watering_can'),(2.6,'crate'),(-1.65,'basket'),(1.7,'garden_pot')]:add(k,x+xx,z-2.65,.9,0.,True)
    for row,hull in houses:
        if row['attributes'].get('building') not in village:continue
        ring=hull.buffer(3.2).exterior
        for i,k in enumerate(['woodpile','bench','barrel','cart','well','birdhouse','hydrangea','hollyhock','beehive','laundry','bicycle','crate']):
            p=ring.interpolate((i+.3)/12,normalized=True);x,z=p.x,p.y;a,b=px(x,z)
            if not inside(a,b) or forest[b,a] or tree_index.query([x,z])[0]<1.6:continue
            add(k,x,z,rng.uniform(.8,1.1))
    patrol_block=clear|binary_dilation(occupied,iterations=2)|fields;forest_block=patrol_block|binary_dilation(~forest,iterations=2);village_block=patrol_block|binary_dilation(forest,iterations=2)
    tree_index=cKDTree(np.concatenate([trees,np.asarray(extra_tree).reshape(-1,2)]))
    def route(x,z,r,mask):
        ang=rng.uniform(0,math.tau);pts=[(round(x+math.cos(ang+i*math.tau/6)*r,3),round(z+math.sin(ang+i*math.tau/6)*r,3)) for i in range(6)]
        for i,(ax,az) in enumerate(pts):
            bx,bz=pts[(i+1)%6]
            for t in np.linspace(0,1,1+math.ceil(math.hypot(ax-bx,az-bz)/.4)):
                xx=ax+(bx-ax)*t;zz=az+(bz-az)*t
                if not ok(xx,zz,mask) or tree_index.query([xx,zz])[0]<.65:return None
        return [pos(*p) for p in pts]
    counts=Counter()
    for kind,target,radius in [('roe_deer',52,8),('stag',28,11),('fox',30,7),('hare',64,4),('boar',38,7)]:
        for _ in range(4000):
            if counts[kind]>=target:break
            a=int(rng.integers(20,W-20));b=int(rng.integers(20,H-20));x,z=loc(a,b)
            if forest_block[b,a]:continue
            p=route(x,z,radius,forest_block)
            if p:animals.append({'kind':kind,'points':p,'phase':float(rng.random())});counts[kind]+=1
    for row,hull in houses:
        if row['attributes'].get('building') not in village:continue
        ring=hull.buffer(5.2).exterior
        for kind in ['cat','chicken','dog']:
            if rng.random()<.25:continue
            for i in rng.permutation(12):
                p=ring.interpolate(i/12,normalized=True);pts=route(p.x,p.y,1.2 if kind=='chicken' else 2.0,village_block)
                if pts:animals.append({'kind':kind,'points':pts,'phase':float(rng.random())});counts[kind]+=1;break
    grass=np.array(Image.open(V5/'grass_mask.png'));grass[occupied]=0;Image.fromarray(grass).save(V6/'grass_mask.png')
    suppressed=[]
    for i,r in enumerate(old):
        a,b=px(r[1][0],r[1][2]);
        if inside(a,b) and occupied[b,a] and r[0] not in TREES:suppressed.append(i)
    out={'source_grid_id':w['grid_id'],'extra':extra,'fences':fences,'plots':plots,'animals':animals,'suppress_v5':suppressed,'counts':dict(Counter(r[0] for r in extra)),'animal_counts':dict(counts),'field_m2':{'wheat':int((crop==1).sum())*.25,'corn':int((crop==2).sum())*.25}}
    (V6/'world.json').write_text(json.dumps(out,separators=(',',':')));(V6/'source_hashes.json').write_text(json.dumps({p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in G.iterdir() if p.is_file()},indent=2));print('V6',len(extra),len(plots),len(fences),out['animal_counts'],out['field_m2'])
    m=np.array(Image.open(V5/'map.png').convert('RGB'));cm=np.array(Image.fromarray(crop).resize((900,1350),Image.Resampling.NEAREST));m[cm==1]=[202,174,91];m[cm==2]=[148,164,77];Image.fromarray(m).save(V6/'map.png')
if __name__=='__main__':textures();bake_world()
