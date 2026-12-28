"""Original hand-painted procedural art, map and decoration for V4. No downloads."""
from pathlib import Path
import json, math, wave
from collections import Counter
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.spatial import cKDTree
from shapely.geometry import MultiPoint

ROOT=Path(__file__).resolve().parents[1]
GAME=ROOT/'game'; OUT=GAME/'assets/materials'; DER=GAME/'assets/v4'; AUDIO=GAME/'assets/audio'
for p in (OUT,DER,AUDIO): p.mkdir(parents=True,exist_ok=True)
rng=np.random.default_rng(20261208)
S=512

def noise(k):
    g=rng.normal(size=(k,k)).astype('float32'); im=Image.fromarray(np.tile(g,(3,3))).resize((S*3,S*3),Image.Resampling.BICUBIC)
    return np.asarray(im)[S:2*S,S:2*S]
def base(c,detail=2):
    f=noise(8)*8+noise(24)*4+noise(100)*1.5+rng.normal(0,detail,(S,S))
    return Image.fromarray(np.uint8(np.clip(np.array(c)+f[...,None],0,255)))
def save(n,im): im.save(OUT/(n+'.png'))
def col(c,delta): return tuple(int(np.clip(x+delta,0,255)) for x in c)

def textures():
    global rng
    rng=np.random.default_rng(20261208)
    for key,c in [('meadow',(126,166,73)),('forest_floor',(75,107,48)),('gravel',(173,151,111)),('asphalt',(113,119,111)),('dirt',(155,123,76)),('rock',(151,136,104)),('limewash',(242,231,201))]:
        im=base(c,2); d=ImageDraw.Draw(im)
        for _ in range(2500 if key!='limewash' else 500):
            x,y=rng.integers(0,S,2); r=int(rng.integers(1,5)); v=int(rng.integers(-23,23))
            if key in ['meadow','forest_floor']:
                d.line((x,y,x+r,y-r*2),fill=col(c,v),width=1)
            elif key in ['gravel','dirt','asphalt','rock']:
                d.polygon([(x,y),(x+r,y-1),(x+r+2,y+r),(x,y+r)],fill=col(c,v))
            else: d.point((x,y),fill=col(c,v))
        if key=='rock':
            for i in range(7):
                y=i*74; pts=[(x,y+int(rng.integers(-13,13))) for x in range(-16,550,40)]; d.line(pts,fill=col(c,-25),width=3);d.line([(x,y+4) for x,y in pts],fill=col(c,18),width=2)
        save(key,im)
    for key,c in [('tiles',(181,83,49)),('tiles_moss',(124,108,58)),('tiles_slate',(83,106,108))]:
        im=base(c);d=ImageDraw.Draw(im)
        for y in range(-1,9):
            for x in range(-1,9):
                a=x*64+(y%2)*32;b=y*64;v=int(rng.integers(-16,17));cc=col(c,v)
                d.rounded_rectangle((a+1,b+1,a+63,b+63),radius=8,fill=col(cc,-13),outline=col(cc,-49),width=2)
                d.rounded_rectangle((a+5,b+1,a+58,b+55),radius=8,fill=cc)
                d.line((a+8,b+5,a+8,b+48),fill=col(cc,28),width=3)
                d.arc((a+8,b+30,a+56,b+57),0,180,fill=col(cc,18),width=2)
        save(key,im)
    im=base((151,104,64));d=ImageDraw.Draw(im)
    for x in range(0,S,64):
        c=col((151,104,64),int(rng.integers(-18,20)));d.rectangle((x,0,x+62,S),fill=c);d.line((x,0,x,S),fill=(79,51,32),width=3);d.line((x+4,0,x+4,S),fill=col(c,22),width=2)
        for _ in range(35):
            a=x+int(rng.integers(7,60));b=int(rng.integers(0,S));d.line((a,b,a+int(rng.integers(-2,3)),b+int(rng.integers(8,70))),fill=col(c,int(rng.integers(-24,17))),width=1)
        for b in [100,350]:
            a=x+int(rng.integers(15,48));d.ellipse((a-5,b-11,a+5,b+11),outline=col(c,-36),width=2)
    save('boards',im)
    im=base((159,148,121));d=ImageDraw.Draw(im)
    for j in range(8):
        for i in range(-1,5):
            x=i*128+(j%2)*64;y=j*64;c=col((164,151,124),int(rng.integers(-24,22)))
            d.rounded_rectangle((x+2,y+2,x+126,y+62),radius=9,fill=col(c,-26),outline=(91,92,76),width=2)
            d.rounded_rectangle((x+6,y+5,x+122,y+54),radius=8,fill=c);d.line((x+15,y+9,x+111,y+9),fill=col(c,25),width=2)
    save('masonry',im)
    for key,c in [('sash',(75,128,142)),('sash_night',(251,176,77))]:
        im=Image.new('RGB',(256,256),(90,55,34));d=ImageDraw.Draw(im);d.rounded_rectangle((10,10,245,245),radius=8,fill=(227,207,162));d.rectangle((24,23,232,231),fill=(50,66,61))
        for x in [30,137]:
            for y in [29,137]:
                d.rectangle((x,y,x+87,y+87),fill=c);d.polygon([(x+3,y+3),(x+84,y+3),(x+3,y+50)],fill=col(c,35));d.line((x+3,y+83,x+85,y+83),fill=col(c,-32),width=3)
        d.rectangle((4,235,251,253),fill=(162,133,91));save(key,im)
    im=Image.new('RGB',(256,512),(97,58,35));d=ImageDraw.Draw(im)
    d.rounded_rectangle((10,8,245,510),radius=18,fill=(151,94,50),outline=(63,40,26),width=8)
    for x in range(25,240,40):d.line((x,20,x,502),fill=(100,59,32),width=4)
    for y in (35,265):
        d.rounded_rectangle((31,y,224,y+180),radius=13,fill=(124,78,43),outline=(185,123,63),width=7)
        d.rounded_rectangle((43,y+13,211,y+166),radius=9,outline=(80,48,31),width=4)
    d.ellipse((185,246,210,271),fill=(223,180,88),outline=(80,51,26),width=3);save('entry',im)

def bake_world():
    global rng
    rng=np.random.default_rng(20261209)
    g=GAME/'generated'; w=json.loads((g/'world.json').read_text()); land=np.array(Image.open(g/'land.png').convert('RGB')); roads=np.array(Image.open(g/'roads.png').convert('RGBA')); water=np.array(Image.open(g/'water.png').convert('RGBA'))
    H,W=land.shape[:2]; sx=(w['nx']-1)*w['step']; sz=(w['nz']-1)*w['step']
    def pixel(x,z): return (int((x/sx+.5)*W),int((z/sz+.5)*H))
    def local(x,y): return ((x+.5)/W*sx-sx/2,(y+.5)/H*sz-sz/2)
    def inside(x,y):return 0<=x<W and 0<=y<H
    forest=(land[:,:,0]==82)&(land[:,:,1]==115)
    building=Image.new('L',(W,H)); d=ImageDraw.Draw(building)
    rows=json.loads((g/'buildings.json').read_text()); hulls=[]
    for r in rows:
        pts=r['mesh']['foundation'] or r['mesh']['walls']; hull=MultiPoint([(p[0],p[2]) for p in pts]).convex_hull
        if hull.geom_type!='Polygon':continue
        pp=[pixel(x,z) for x,z in hull.exterior.coords]; d.polygon(pp,fill=255);hulls.append((r,hull))
    b=np.asarray(building)>0; road=roads[:,:,3]>0; wet=water[:,:,3]>0; garden_clear=b|road|wet
    garden_clear=np.asarray(Image.fromarray(np.uint8(garden_clear)*255).filter(ImageFilter.MaxFilter(3)))>0
    forbidden=np.array(Image.fromarray(np.uint8((b|road|wet)*255)).filter(ImageFilter.MaxFilter(13)))>0
    # Trail loops connect to real forest roads; fictional, purely decorative overlay.
    trail=Image.new('L',(W,H)); td=ImageDraw.Draw(trail); loops=[]
    network=json.loads((g/'network.json').read_text()); candidates=[]
    for r in network:
        if r['tags'].get('highway') not in ('path','track','footway','service'):continue
        p=np.array(r['clipped_xy']); p[:,0]-=w['origin'][0]; p[:,1]=w['origin'][1]-p[:,1]
        for a,c in zip(p,p[1:]):
            if np.linalg.norm(c-a)<12:continue
            v=(c-a)/np.linalg.norm(c-a)
            for t in np.linspace(.15,.85,3):
                p0=a+(c-a)*t;px,py=pixel(*p0)
                if inside(px,py) and forest[py,px]:candidates.append((p0,v))
    rng.shuffle(candidates)
    for p0,v in candidates:
        if len(loops)>=16:break
        if any(np.linalg.norm(p0-np.array(l[0]))<65 for l in loops):continue
        side=np.array([-v[1],v[0]])*rng.choice([-1,1]);length=float(rng.uniform(18,34));width=float(rng.uniform(9,17))
        points=[p0, p0+side*width*.55-v*length*.15, p0+side*width-v*length*.02, p0+side*width*1.25+v*length*.45,p0+side*width*.72+v*length*.85,p0+v*length]
        pix=[pixel(*p) for p in points]
        if any(not inside(*p) for p in pix):continue
        x0=max(0,min(p[0] for p in pix)-3);x1=min(W,max(p[0] for p in pix)+4);y0=max(0,min(p[1] for p in pix)-3);y1=min(H,max(p[1] for p in pix)+4)
        trial=Image.new('L',(x1-x0,y1-y0)); ImageDraw.Draw(trial).line([(x-x0,y-y0) for x,y in pix],fill=255,width=4,joint='curve'); mask=np.asarray(trial)>0
        if not mask.any() or not np.all(forest[y0:y1,x0:x1][mask]) or np.any(b[y0:y1,x0:x1][mask]|wet[y0:y1,x0:x1][mask]):continue
        end=pix[-1]; nearby=road[max(0,end[1]-5):end[1]+6,max(0,end[0]-5):end[0]+6]
        if not nearby.any():continue
        yy,xx=np.nonzero(nearby);xx=xx+max(0,end[0]-5);yy=yy+max(0,end[1]-5);nearest=int(np.argmin((xx-end[0])**2+(yy-end[1])**2))
        snap=(int(xx[nearest]),int(yy[nearest]))
        # Connect the loop to the actual road pixel, avoiding water/buildings.
        if b[snap[1],snap[0]] or wet[snap[1],snap[0]]:continue
        pix.append(snap);points.append(np.array(local(*snap)))
        td.line(pix,fill=255,width=4,joint='curve');loops.append([list(map(float,p)) for p in points])
    tm=np.asarray(trail)>0;trail.save(DER/'trails.png')
    edge=Image.fromarray(np.uint8((road|tm)*255)).filter(ImageFilter.MaxFilter(11)).filter(ImageFilter.GaussianBlur(2));edge.save(DER/'shoulder.png')
    trail_clear=np.array(trail.filter(ImageFilter.MaxFilter(13)))>0
    occ=forbidden|trail_clear
    heights=np.fromfile(g/'height.f32',dtype='<f4').reshape(w['nz'],w['nx'])
    def elevation(x,z):
        gx=x/w['step']+(w['nx']-1)/2;gz=z/w['step']+(w['nz']-1)/2;i=min(max(int(gx),0),w['nx']-2);j=min(max(int(gz),0),w['nz']-2);u=gx-i;v=gz-j
        return float(heights[j,i]*(1-u-v)+heights[j,i+1]*u+heights[j+1,i]*v if u+v<=1 else heights[j+1,i+1]*(u+v-1)+heights[j,i+1]*(1-v)+heights[j+1,i]*(1-u))
    original=json.loads((g/'vegetation.json').read_text()); existing=np.array([[r[1][0],r[1][2]] for r in original]); tree=cKDTree(existing); extra=[]; used=set()
    def add(k,x,z,s,clear=occ):
        px,py=pixel(x,z)
        if not inside(px,py) or clear[py,px]:return False
        cell=(int(x*2),int(z*2));
        if cell in used:return False
        used.add(cell);extra.append([k,[round(x,3),round(elevation(x,z),3),round(z,3)],round(float(s),3)]);return True
    for y in range(6,H-6,11):
        for x in range(6,W-6,11):
            a=x+int(rng.integers(-4,5));c=y+int(rng.integers(-4,5))
            if not forest[c,a] or occ[c,a]:continue
            lx,lz=local(a,c);dist=tree.query([lx,lz])[0]
            if dist>3.7 and rng.random()<.48:add('pine' if rng.random()<.57 else 'oak',lx,lz,rng.uniform(.72,1.35))
            if rng.random()<.68:add(rng.choice(['fern','shrub','rock','flower'],p=[.44,.30,.15,.11]),lx+rng.uniform(-2,2),lz+rng.uniform(-2,2),rng.uniform(.65,1.4))
    # Gardens: around actual footprints, no structure/road/water placement; decorative, not cadastral.
    bed_mask=Image.new('L',(W,H));bd=ImageDraw.Draw(bed_mask)
    for r,hull in hulls:
        if r['attributes'].get('building') in ['garage','farm_auxiliary','shed','roof','carport']:continue
        ring=hull.buffer(2.2).exterior
        for k in range(min(32,max(6,int(ring.length/1.7)))):
            p=ring.interpolate(k/min(32,max(6,int(ring.length/1.7))),normalized=True)
            x,z=p.x,p.y;px,py=pixel(x,z)
            if not inside(px,py) or forest[py,px]:continue
            # smaller clearance near homes but no overlap with other footprints
            add('garden_flower' if k%4 else 'garden_bush',x,z,rng.uniform(.65,1.15),clear=garden_clear)
        outer=hull.buffer(5.2).exterior
        for k in range(7):
            p=outer.interpolate((k+.3)/7,normalized=True);x,z=p.x,p.y;px,py=pixel(x,z)
            if not inside(px,py) or forest[py,px] or occ[py,px]:continue
            if max(abs(elevation(x+1.3,z)-elevation(x-1.3,z)),abs(elevation(x,z+1.3)-elevation(x,z-1.3)))>.38:continue
            if not add('garden_bed',x,z,1.,clear=occ):continue
            angle=float(rng.uniform(0,math.tau));extra[-1].append(round(angle,5))
            f=np.array([math.cos(angle),-math.sin(angle)]);s=np.array([math.sin(angle),math.cos(angle)])
            corners=[pixel(*(np.array([x,z])+f*a+s*c)) for a,c in [(-1.45,-.78),(1.45,-.78),(1.45,.78),(-1.45,.78)]]
            bd.polygon(corners,fill=255)
            for i in [-.84,-.28,.28,.84]:
                for j in [-.28,.28]:
                    q=np.array([x,z])+f*i+s*j
                    add('garden_crop',float(q[0]),float(q[1]),.32,clear=garden_clear)
            break
    # Grass classification: zero around structures, fields, water and paths; 100 in forest.
    grass=np.full((H,W),255,dtype=np.uint8);grass[forest]=100
    blocked=(land[:,:,0].astype(np.int16)-land[:,:,1].astype(np.int16)>12)|garden_clear|trail_clear|(np.asarray(bed_mask)>0)
    grass[blocked]=0
    Image.fromarray(grass).save(DER/'grass_mask.png')
    # Filter original trees only when they would obstruct the new fictional trail.
    filtered=[]
    for r in original:
        x,y=pixel(r[1][0],r[1][2]);
        if not inside(x,y) or not trail_clear[y,x]:filtered.append(r)
    payload={'extra':extra,'vegetation':filtered,'trail_loops':loops,'counts':dict(Counter(r[0] for r in extra)),'source_grid_id':w['grid_id']}
    (DER/'decor.json').write_text(json.dumps(payload,separators=(',',':')))
    # Exact north-up map, without labels/legend margins. All markers use this extent.
    palette=np.zeros_like(land); palette[:]=[134,165,83];palette[forest]=[63,100,54];palette[(land[:,:,0]==185)]=[185,159,99];palette[(land[:,:,0]==168)]=[162,161,111]
    hsmall=np.array(Image.fromarray(heights).resize((W,H),Image.Resampling.BILINEAR)); shade=np.clip((hsmall-np.roll(hsmall,4,axis=0))*9,-20,20)
    palette=np.uint8(np.clip(palette.astype('float32')+shade[...,None],0,255));palette[np.asarray(bed_mask)>0]=[153,105,64];palette[tm]=[201,173,111];palette[road]=[219,206,173];palette[wet]=[74,151,171];palette[b]=[161,82,51]
    Image.fromarray(palette).resize((900,1350),Image.Resampling.LANCZOS).save(DER/'map.png')
    print('Decoration',payload['counts'],'loops',len(loops),'filtered',len(original)-len(filtered))

def audio():
    global rng
    rng=np.random.default_rng(20261210)
    sr=22050
    def write(n,v):
        v=np.asarray(v);v=np.clip(v,-1,1);a=np.int16(v*32760)
        with wave.open(str(AUDIO/(n+'.wav')),'wb') as f:f.setnchannels(1);f.setsampwidth(2);f.setframerate(sr);f.writeframes(a.tobytes())
    def noise_loop(seconds,low,high):
        t=np.arange(sr*seconds)/sr;n=t.size;f=np.fft.rfftfreq(n,1/sr);s=np.fft.rfft(rng.normal(size=n));s*=np.exp(-.5*((f-low)/high)**2);a=np.fft.irfft(s,n);return t,a/(np.max(np.abs(a))+1e-8)
    t,w= noise_loop(12,120,190);_,h=noise_loop(12,1000,600);write('wind',(.24*w+.035*h)*(.75+.25*np.sin(t*math.tau/6)))
    t,a=noise_loop(12,2200,2200);_,b=noise_loop(12,370,400);write('rain',a*.25+b*.18)
    t,a=noise_loop(12,400,320);birds=a*.035
    for start in [1,2.1,4.4,6.1,8.5,10.2]:
        for j in range(3):
            q=t-start-j*.23;mask=(q>=0)&(q<.16);u=q[mask];birds[mask]+=.15*np.sin(2*np.pi*(1700*u+4200*u*u))*np.sin(np.pi*u/.16)**2
    write('birds',birds)
    t,a=noise_loop(12,3100,500);write('night',a*.035+.045*np.sin(t*math.tau*3050)*(np.maximum(0,np.sin(t*math.tau*3))**8))
    t,a=noise_loop(5,85,110);write('thunder',a*.65*(1-np.exp(-t*18))*np.exp(-t*.75))

if __name__=='__main__': textures();bake_world();audio()
