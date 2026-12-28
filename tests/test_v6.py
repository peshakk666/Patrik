"""Tests for the V6 content and integration contracts (not engine execution)."""
import unittest,json,hashlib,math
from pathlib import Path
from collections import Counter
import numpy as np
from PIL import Image,ImageDraw
from shapely.geometry import MultiPoint
from tools.v5_art import TREES
G=Path(__file__).resolve().parents[1]/'game';A=G/'assets/v6';D=G/'generated'
class V6(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
  cls.data=json.loads((A/'world.json').read_text());cls.cfg=json.loads((D/'world.json').read_text());cls.land=np.array(Image.open(D/'land.png').convert('RGB'));cls.H,cls.W=cls.land.shape[:2];cls.sx=(cls.cfg['nx']-1)*cls.cfg['step'];cls.sz=(cls.cfg['nz']-1)*cls.cfg['step'];cls.crop=np.array(Image.open(A/'crops.png'));cls.forest=(cls.land[:,:,0]==82)&(cls.land[:,:,1]==115);cls.fields=(cls.land[:,:,0]==185)&(cls.land[:,:,1]==161)
  im=Image.new('L',(cls.W,cls.H));draw=ImageDraw.Draw(im)
  for r in json.loads((D/'buildings.json').read_text()):
   hull=MultiPoint([(p[0],p[2]) for p in (r['mesh']['foundation'] or r['mesh']['walls'])]).convex_hull
   if hull.geom_type=='Polygon':draw.polygon([tuple(int(v) for v in cls.pixel(x,z)) for x,z in hull.exterior.coords],fill=255)
  cls.block=(np.array(im)>0)|(np.array(Image.open(D/'roads.png').convert('RGBA'))[:,:,3]>0)|(np.array(Image.open(G/'assets/v5/water.png').convert('RGBA'))[:,:,3]>0)|(np.array(Image.open(G/'assets/v4/trails.png'))>0)
 @classmethod
 def pixel(cls,x,z):return np.asarray((np.asarray(x)/cls.sx+.5)*cls.W,dtype=int),np.asarray((np.asarray(z)/cls.sz+.5)*cls.H,dtype=int)
 def test_hashes(self):
  m=json.loads((A/'source_hashes.json').read_text());self.assertEqual(m,{p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in D.iterdir() if p.is_file() and p.suffix!=".import"})
  self.assertEqual(self.data['source_grid_id'],self.cfg['grid_id'])
 def test_crops(self):
  self.assertEqual(set(np.unique(self.crop)),{0,100,200});self.assertFalse(np.any((self.crop>0)&(~self.fields|self.block)));self.assertGreater((self.crop==100).sum(),100000);self.assertGreater((self.crop==200).sum(),100000)
  self.assertEqual(self.data['field_m2'],{'wheat':float((self.crop==100).sum())*.25,'corn':float((self.crop==200).sum())*.25})
 def test_placements(self):
  rows=self.data['extra'];pts=np.array([r[1] for r in rows]);x,y=self.pixel(pts[:,0],pts[:,2]);self.assertTrue(np.all((x>=0)&(x<self.W)&(y>=0)&(y<self.H)));self.assertFalse(np.any(self.block[y,x]|self.fields[y,x]));self.assertEqual(Counter(r[0] for r in rows),self.data['counts']);self.assertGreater(len(rows),45000)
  h=np.fromfile(D/'height.f32',dtype='<f4').reshape(self.cfg['nz'],self.cfg['nx']);gx=pts[:,0]/self.cfg['step']+(self.cfg['nx']-1)/2;gz=pts[:,2]/self.cfg['step']+(self.cfg['nz']-1)/2;i=np.floor(gx).astype(int);j=np.floor(gz).astype(int);u=gx-i;v=gz-j;expected=np.where(u+v<=1,h[j,i]*(1-u-v)+h[j,i+1]*u+h[j+1,i]*v,h[j+1,i+1]*(u+v-1)+h[j,i+1]*(1-v)+h[j+1,i]*(1-u));self.assertLess(np.max(np.abs(expected-pts[:,1])),.01)
 def test_animals(self):
  kinds={'roe_deer','stag','fox','hare','boar','cat','chicken','dog'};self.assertEqual(set(self.data['animal_counts']),kinds);self.assertEqual(Counter(r['kind'] for r in self.data['animals']),self.data['animal_counts'])
  for r in self.data['animals']:
   pts=r['points'];self.assertEqual(len(pts),6)
   for p,q in zip(pts,pts[1:]+pts[:1]):
    t=np.linspace(0,1,1+math.ceil(math.hypot(p[0]-q[0],p[2]-q[2])/.4));x,y=self.pixel(p[0]+(q[0]-p[0])*t,p[2]+(q[2]-p[2])*t);self.assertFalse(np.any(self.block[y,x]|self.fields[y,x]));self.assertTrue(np.all(self.forest[y,x]==(r['kind'] in {'roe_deer','stag','fox','hare','boar'})))
 def test_gardens(self):
  self.assertGreater(len(self.data['plots']),100);self.assertEqual(len(self.data['fences']),len(self.data['plots'])*5)
  for p,q,style in self.data['fences']:
   t=np.linspace(0,1,20);x,y=self.pixel(p[0]+(q[0]-p[0])*t,p[2]+(q[2]-p[2])*t);self.assertFalse(np.any(self.block[y,x]|self.fields[y,x]));self.assertIn(style,[0,1,2])
  for k in ['tomato','cabbage','carrot','lettuce']:self.assertEqual(self.data['counts'][k],4*len(self.data['plots']))
 def test_resources(self):
  for key in ['plaster_rose','plaster_blue','plaster_gold','storybook_tiles','storybook_slate']:
   with Image.open(G/'assets/materials'/f'{key}.png') as im:self.assertEqual(im.size,(512,512));im.verify()
  src=(G/'assets/v6_art.gd').read_text()+(G/'assets/v5_art.gd').read_text()
  for k in self.data['counts']:self.assertIn('"'+k+'"',src)
  for file,key in [('world.gd','fauna.tick'),('terrain.gd','decorate_fields'),('objects.gd','V6.plant'),('map_ui.gd','res://assets/v6/map.png'),('export_presets.cfg','assets/v6/*.json')]:self.assertIn(key,(G/file).read_text())
if __name__=='__main__':unittest.main()
