"""Bake non-geographical V7 parking, garden enrichment and airborne life."""
import json, math, hashlib
from pathlib import Path
from collections import Counter
import numpy as np
from PIL import Image, ImageDraw
from scipy.spatial import cKDTree
from scipy.ndimage import binary_dilation
from shapely.geometry import MultiPoint, LineString
G=Path(__file__).resolve().parents[1]/'game';D=G/'generated';A=G/'assets/v7';A.mkdir(exist_ok=True)
def bake():
 rng=np.random.default_rng(726);cfg=json.loads((D/'world.json').read_text());sx=(cfg['nx']-1)*cfg['step'];sz=(cfg['nz']-1)*cfg['step'];land=np.array(Image.open(D/'land.png').convert('RGB'));H,W=land.shape[:2];forest=(land[:,:,0]==82)&(land[:,:,1]==115);field=(land[:,:,0]==185)&(land[:,:,1]==161)
 def px(x,z):return int((x/sx+.5)*W),int((z/sz+.5)*H)
 def inside(x,z):return -sx/2+6<x<sx/2-6 and -sz/2+6<z<sz/2-6
 h=np.fromfile(D/'height.f32',dtype='<f4').reshape(cfg['nz'],cfg['nx'])
 def elev(x,z):
  gx=x/cfg['step']+(cfg['nx']-1)/2;gz=z/cfg['step']+(cfg['nz']-1)/2;i=min(max(int(gx),0),cfg['nx']-2);j=min(max(int(gz),0),cfg['nz']-2);u=gx-i;v=gz-j
  return float(h[j,i]*(1-u-v)+h[j,i+1]*u+h[j+1,i]*v if u+v<=1 else h[j+1,i+1]*(u+v-1)+h[j+1,i]*(1-u)+h[j,i+1]*(1-v))
 def pos(x,z):return [round(float(x),3),round(elev(x,z),3),round(float(z),3)]
 roads=np.array(Image.open(D/'roads.png').convert('RGBA'))[:,:,3]>0;water=np.array(Image.open(G/'assets/v5/water.png').convert('RGBA'))[:,:,3]>0;trails=np.array(Image.open(G/'assets/v4/trails.png'))>0
 im=Image.new('L',(W,H));draw=ImageDraw.Draw(im);houses=[]
 for r in json.loads((D/'buildings.json').read_text()):
  hull=MultiPoint([(p[0],p[2]) for p in (r['mesh']['foundation'] or r['mesh']['walls'])]).convex_hull
  if hull.geom_type=='Polygon':draw.polygon([px(x,z) for x,z in hull.exterior.coords],fill=255);houses.append(r['anchor'])
 building=np.array(im)>0;v6=json.loads((G/'assets/v6/world.json').read_text());v5=json.loads((G/'assets/v5/decor.json').read_text());skip=set(v6['suppress_v5']);old=[r for i,r in enumerate(v5['vegetation']+v5['extra']) if i not in skip]+v6['extra'];pts=np.array([[r[1][0],r[1][2]] for r in old]);tree=cKDTree(pts);trees=cKDTree(np.array([[r[1][0],r[1][2]] for r in old if r[0] in ['tree','pine','scots_pine','oak','spruce','fir','beech','birch','maple','linden','rowan','alder','willow','cherry','apple','lime']]))
 plots=Image.new('L',(W,H));pd=ImageDraw.Draw(plots)
 for r in v6['plots']:
  x,_,z=r['center'];q=r['half_extent']+1.4;pd.rectangle([px(x-q,z-q),px(x+q,z+q)],fill=255)
 blocked=binary_dilation(building|water|trails|np.array(plots).astype(bool),iterations=4)|forest|field
 candidates=[];origin=cfg['origin'];house_index=cKDTree(np.array([[p[0],p[2]] for p in houses]));spawn=cfg['spawn']
 for r in json.loads((D/'network.json').read_text()):
  if r['tags'].get('highway') not in ['secondary','tertiary','residential','service','unclassified'] or r['width']<3:continue
  line=LineString([(x-origin[0],origin[1]-y) for x,y in r['clipped_xy']]);
  for s in np.arange(5,line.length-5,6):
   p=line.interpolate(s);a=line.interpolate(s-3);b=line.interpolate(s+3);dx,dz=b.x-a.x,b.y-a.y;n=math.hypot(dx,dz)
   if n<.01:continue
   dx,dz=dx/n,dz/n
   for side in (-1,1):
    off=float(r['width'])/2+1.7;x,z=p.x-dz*off*side,p.y+dx*off*side
    if not inside(x,z) or house_index.query([x,z])[0]>65 or trees.query([x,z])[0]<4:continue
    good=True
    for along in (-2.9,-1.45,0,1.45,2.9):
     for cross in (-1.25,0,1.25):
      xx=x+dx*along-dz*cross;zz=z+dz*along+dx*cross;u,v=px(xx,zz)
      if not inside(xx,zz) or blocked[v,u] or roads[v,u] or abs(elev(xx,zz)-elev(x,z))>.43:good=False;break
     if not good:break
    if not good:continue
    if tree.query([x,z])[0]<1.4:continue
    yaw=math.atan2(-dx,-dz)+(math.pi if side<0 else 0)
    candidates.append((math.hypot(x-spawn[0],z-spawn[2]),x,z,yaw))
 candidates.sort();cars=[];kinds=['hatchback','sedan','wagon','pickup','van','offroad'];colors=['b94c43','468591','e4c47d','6b8757','dedbd0','737e9a','cf864d','455b59']
 # Guarantee accessible cars near the start, then distribute across the world.
 for _,x,z,yaw in candidates[:30]+[candidates[i] for i in rng.permutation(len(candidates))]:
  if any(math.hypot(x-r['position'][0],z-r['position'][2])<36 for r in cars):continue
  i=len(cars);cars.append({'kind':kinds[i%len(kinds)],'color':colors[(i*3+i//6)%len(colors)],'position':pos(x,z),'yaw':round(yaw,5)})
  if len(cars)>=36:break
 # Flowering fence borders and garden accents, with clear central entrance.
 extra=[];new=[];mask=binary_dilation(roads|water|trails|building,iterations=3)|field
 for plot in v6['plots']:
  x,_,z=plot['center'];q=plot['half_extent'];
  for j in range(12):
   side=j%3;t=(j//3-1.5)*1.5;xx=x+(-q-.65 if side==0 else q+.65 if side==1 else t);zz=z+(t if side<2 else q+.65)
   if not inside(xx,zz):continue
   u,v=px(xx,zz)
   if mask[v,u] or trees.query([xx,zz])[0]<1.8 or any(math.hypot(xx-r['position'][0],zz-r['position'][2])<4 for r in cars):continue
   if tree.query([xx,zz])[0]<.36:continue
   kind=['hydrangea','hollyhock','lavender','rose','marigold','sunflower'][j%6];extra.append([kind,pos(xx,zz),round(float(rng.uniform(.8,1.15)),3),round(float(rng.uniform(0,math.tau)),4)])
  for dx,dz in [(-q+.4,-q+.4),(q-.4,-q+.4)]:
   xx,zz=x+dx,z+dz
   if inside(xx,zz):new.append(['lantern',pos(xx,zz),1.,0.])
 # Airborne life anchors are decorative, not navigational obstacles.
 air=[]
 for plot in v6['plots'][::2]:
  x,_,z=plot['center'];air.append({'kind':'butterfly','position':pos(x,z),'phase':float(rng.uniform(0,math.tau))})
 for _ in range(400):
  x,z=rng.uniform(-sx/2+20,sx/2-20),rng.uniform(-sz/2+20,sz/2-20);u,v=px(x,z)
  if mask[v,u] or forest[v,u] or any(math.hypot(x-r['position'][0],z-r['position'][2])<45 for r in air):continue
  air.append({'kind':'butterfly','position':pos(x,z),'phase':float(rng.uniform(0,math.tau))})
  if len(air)>=170:break
 for _ in range(65):
  x,z=rng.uniform(-sx/2+50,sx/2-50),rng.uniform(-sz/2+50,sz/2-50);air.append({'kind':'bird','position':pos(x,z),'phase':float(rng.uniform(0,math.tau))})
 out={'source_grid_id':cfg['grid_id'],'cars':cars,'extra':extra,'props':new,'air':air,'counts':dict(Counter(r[0] for r in extra+new))}
 (A/'world.json').write_text(json.dumps(out,separators=(',',':')));(A/'source_hashes.json').write_text(json.dumps({p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in D.iterdir() if p.is_file()},indent=2));print('V7',len(cars),'cars',len(extra),'plants',len(new),'lanterns',len(air),'air; closest', min((math.hypot(r['position'][0]-spawn[0],r['position'][2]-spawn[2]) for r in cars),default=float('inf')))
if __name__=='__main__':bake()
