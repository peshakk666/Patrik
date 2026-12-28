"""Rebuild the OSM/DMR5G layers offline from cached files, download missing inputs."""
from pathlib import Path
import urllib.request, json, math, xml.etree.ElementTree as ET
import networkx as nx, numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import map_coordinates
from geo import forward
from shapely.geometry import Polygon,LineString
from shapely import STRtree
root=Path(__file__).resolve().parents[1]
src=root/'data/raw'
dest=root/'game/echo/map'
def get(name,url):
 p=src/name
 if not p.exists():
  src.mkdir(exist_ok=True,parents=True)
  req=urllib.request.Request(url,headers={'User-Agent':'ElohimGameDev/1.0 (local GIS project; educational game)'})
  data=urllib.request.urlopen(req,timeout=100).read()
  p.write_bytes(data)
 return p
x0,z0,x1,z1=-1056,-6048,4128,1056
step=3
geo=forward.transform
nodes={}; ways={}; marks={}
for i,x in enumerate([15.210,15.2565]):
 for j,y in enumerate([50.500,50.539]):
  fn=get('m%d%d'%(i,j),'https://api.openstreetmap.org/api/0.6/map?bbox=%.5f,%.5f,%.5f,%.5f'%(x,y,x+.0465,y+.039))
  for n in ET.parse(fn).getroot():
   k=n.get('id')
   tags={a.get('k'):a.get('v') for a in n.findall('tag')}
   if n.tag=='node':
    e,north=geo(float(n.get("lon")),float(n.get("lat")))
    nodes[k]=(round(e-516356,2),round(5596086-north,2))
    if k in ['1587332436','1587332417','10309163514','10309163515']:marks[tags['name']]=nodes[k]
   elif n.tag=='way':ways[k]=tags,[a.get('ref') for a in n.findall('nd')]
bounds=lambda x,z:x0+3<x<x1-3 and z0+3<z<z1-3
scale=1.5
size=(int((x1-x0)/scale),int((z1-z0)/scale))
roads,forest,land,block=[Image.new('L',size) for _ in range(4)]
r,f,l,b=[ImageDraw.Draw(im) for im in [roads,forest,land,block]]
def pix(p):return [(round((x-x0)/scale),round((z-z0)/scale)) for x,z in p]
def path(p,width,value):
 r.line(pix(p),value,max(2,round(width/scale)),joint='curve')
 b.line(pix(p),255,round((width+6)/scale),joint='curve')
g=nx.Graph()
buildings=[];polys=[]
for k,(t,ids) in ways.items():
 p=[nodes[a] for a in ids]
 if len(p)<2:continue
 if 'highway' in t and t['highway'] not in ['construction','proposed','platform']:
  kind=t['highway']
  paved=t.get('surface') in ('asphalt','concrete','paving_stones') or kind in ('residential','primary','secondary','tertiary','unclassified')
  path(p,6 if paved else 3,255 if paved else 135)
  if t.get('access') not in ('private','no') and t.get('foot')!='no':
   for a,c in zip(p,p[1:]):
    if bounds(*a) and bounds(*c) and a!=c:g.add_edge(a,c,weight=math.dist(a,c)*(1.4 if kind=='primary' else 1))
 elif len(p)>2:
  if t.get('natural')=='wood' or t.get('landuse')=='forest': f.polygon(pix(p),255)
  if t.get('landuse') in ['farmland','orchard']:l.polygon(pix(p),80)
  if t.get('natural')=='water':l.polygon(pix(p),255);b.polygon(pix(p),255)
  if k=='1030634022': continue # courtyard replaces one mapped structure
  if 'building' in t and all(bounds(*a) for a in p) and p[0]==p[-1]:
   poly=Polygon(p).simplify(.12)
   if not poly.is_valid or poly.area<6:continue
   p=list(poly.exterior.coords)[:-1]
   b.polygon(pix(p),255);b.line(pix(p+[p[0]]),255,6)
   buildings.append([k,p,t['building'],t.get('ref:ruian:building',''),int(t.get('building:levels','1')) if t.get('building:levels','1').isnumeric() else 1]);polys.append(poly)
graph=g.subgraph(max(nx.connected_components(g),key=len))
anchors=[min(graph,key=lambda pt:math.dist(pt,at)) for at in [marks['Žernov'],marks['Sýkořice'],(-11,0)]]
route=[anchors[0]]
for a,c in zip(anchors,anchors[1:]):route.extend(nx.shortest_path(graph,a,c,'weight')[1:])
route.insert(-2,(-11,-12.4)) # approach the gate from its north side
route.append((-2,0))
print(marks,anchors,len(route),LineString(route).length,route[-15:])
print('overlap',[(buildings[i][0],buildings[i][2]) for i in STRtree(polys).query(LineString(route).buffer(.48),predicate='intersects')])
path(route[-4:],3,125)
b.line(pix(route),255,6)
for pt in [(-14,-49),(-35,-33),(-60,-32),(34,-12),(56,-12),(-56,0)]:
 a,c=pix([pt])[0];f.ellipse((a-15,c-15,a+15,c+15),255)
b.rectangle(pix([(-66,-27),(78,45)]),255)
b.ellipse((*pix([(-100,-122)])[0],*pix([(-43,-68)])[0]),255)
Image.merge('RGB',(roads,forest,land)).save(dest/'soil.png')
Image.merge('RGB',(forest,block,land)).resize((864,1184)).save(dest/'atlas.png')
block.resize(size).save(dest/'exclude.png')
ht=get('height','https://ags.cuzk.gov.cz/arcgis2/rest/services/dmr5g/ImageServer/exportImage?bbox=515000,5594600,521000,5603000&bboxSR=32633&imageSR=32633&format=tiff&size=2000,2800&pixelType=F32&interpolation=RSP_BilinearInterpolation&f=image')
raw=np.asarray(Image.open(ht))
Z,X=np.mgrid[z0:z1+1:step,x0:x1+1:step]
h=map_coordinates(raw,[(6914+Z)/3-.5,(1356+X)/3-.5],order=1)
assert h.min()>200 and h.max()<700
# keep DMR in open country, adapt courtyard, tower bases and approach for play
def adjust(target,distance,radius=8):
 w=np.clip(1-distance/radius,0,1)
 h[:]+=w*w*(3-2*w)*(target-h)
adjust(472,np.hypot(np.maximum(abs(X-4)-26,0),np.maximum(abs(Z)-9,0)),10)
for x,z in [(-39,28),(61,25)]:
 adjust(473,np.maximum(0,np.hypot(X-x,Z-z)-11),12)
# Ramp to the northern postern
sub=np.s_[1990:2026,332:385]
for a,c in zip(route[-14:-1],route[-13:]):
 if a[1]<-60:continue
 for x,z in np.linspace(a,c,max(2,int(math.dist(a,c)))):
  if z<-27:continue
  dist=np.hypot(X[sub]-x,Z[sub]-z)
  t=472+min(z+10,0)*.5
  w=np.clip((5-dist)/3,0,1)
  h[sub]+=w*(t-h[sub])
H=np.round(h*100).astype('<u2')
H.tofile(dest/'dmr.bin')
data=dict(rect=[x0,z0,x1,z1],origin=[516356,5596086],step=step,marks=marks,route=route,mid=route.index(anchors[1]),houses=buildings,range=[float(h.min()),float(h.max())])
(dest/'world.json').write_text(json.dumps(data,ensure_ascii=False,separators=(',',':')),encoding='utf8')
print('houses',len(buildings),'utm heights',data['range'])
# Cartographic hillshade from the same mesh that the character traverses.
outsize=(864,1184)
Z=np.asarray(Image.fromarray(h).resize(outsize))
slope_z,slope_x=np.gradient(Z,6)
shade=np.clip((slope_x*.9+slope_z*.7)*56,-23,38)
wood=np.array(forest.resize(outsize))/255
fields=np.array(land.resize(outsize))
tracks=np.array(roads.resize(outsize))/255
image=np.array([49,53,78])+shade[:,:,None]+(Z[:,:,None]-340)*.092
image+=wood[:,:,None]*[-19.,12.,-14.]
image+=(fields>200)[:,:,None]*[-19.,47.,48.]
image+=tracks[:,:,None]*[114.,104.,81.]
image-=((Z%20)<.68)[:,:,None]*10
Image.fromarray(np.uint8(np.clip(image,0,255))).save(dest/'atlas.png')
