"""V7 data and integration contracts. These tests do NOT execute the Godot engine."""
import hashlib,json,math,re,unittest,wave
from pathlib import Path
from collections import Counter
import numpy as np
from PIL import Image,ImageDraw
from shapely.geometry import MultiPoint
from scipy.spatial import cKDTree
G=Path(__file__).resolve().parents[1]/'game';D=G/'generated';A=G/'assets/v7'
class V7(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
  cls.cfg=json.loads((D/'world.json').read_text());cls.data=json.loads((A/'world.json').read_text());cls.v6=json.loads((G/'assets/v6/world.json').read_text());cls.land=np.asarray(Image.open(D/'land.png').convert('RGB'));cls.H,cls.W=cls.land.shape[:2];cls.sx=(cls.cfg['nx']-1)*cls.cfg['step'];cls.sz=(cls.cfg['nz']-1)*cls.cfg['step'];cls.roads=np.asarray(Image.open(D/'roads.png').convert('RGBA'))[:,:,3]>0;cls.water=np.asarray(Image.open(G/'assets/v5/water.png').convert('RGBA'))[:,:,3]>0;cls.trails=np.asarray(Image.open(G/'assets/v4/trails.png'))>0;cls.fields=(cls.land[:,:,0]==185)&(cls.land[:,:,1]==161);cls.forest=(cls.land[:,:,0]==82)&(cls.land[:,:,1]==115)
  im=Image.new('L',(cls.W,cls.H));draw=ImageDraw.Draw(im)
  for r in json.loads((D/'buildings.json').read_text()):
   hull=MultiPoint([(p[0],p[2]) for p in (r['mesh']['foundation'] or r['mesh']['walls'])]).convex_hull
   if hull.geom_type=='Polygon':draw.polygon([tuple(int(v) for v in cls.pixel(x,z)) for x,z in hull.exterior.coords],fill=255)
  cls.building=np.asarray(im)>0;cls.block=cls.roads|cls.water|cls.trails|cls.building|cls.fields
  cls.heights=np.fromfile(D/'height.f32',dtype='<f4').reshape(cls.cfg['nz'],cls.cfg['nx'])
 @classmethod
 def pixel(cls,x,z):return np.asarray((np.asarray(x)/cls.sx+.5)*cls.W,dtype=int),np.asarray((np.asarray(z)/cls.sz+.5)*cls.H,dtype=int)
 @classmethod
 def elevation(cls,x,z):
  gx=np.asarray(x)/cls.cfg['step']+(cls.cfg['nx']-1)/2;gz=np.asarray(z)/cls.cfg['step']+(cls.cfg['nz']-1)/2;i=np.clip(np.floor(gx).astype(int),0,cls.cfg['nx']-2);j=np.clip(np.floor(gz).astype(int),0,cls.cfg['nz']-2);u=gx-i;v=gz-j;h=cls.heights
  return np.where(u+v<=1,h[j,i]*(1-u-v)+h[j,i+1]*u+h[j+1,i]*v,h[j+1,i+1]*(u+v-1)+h[j+1,i]*(1-u)+h[j,i+1]*(1-v))
 def test_geography_hashes(self):
  self.assertEqual(self.data['source_grid_id'],self.cfg['grid_id']);self.assertEqual(json.loads((A/'source_hashes.json').read_text()),{p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in D.iterdir() if p.is_file() and p.suffix!=".import"})
 def test_vehicle_variety_and_access(self):
  cars=self.data['cars'];self.assertEqual(len(cars),36);self.assertEqual(set(Counter(r['kind'] for r in cars).values()),{6});self.assertEqual(set(r['kind'] for r in cars),{'hatchback','sedan','wagon','pickup','van','offroad'});self.assertTrue(all(re.fullmatch('[0-9a-f]{6}',r['color']) for r in cars))
  p=np.array([r['position'] for r in cars]);self.assertGreaterEqual(cKDTree(p[:,[0,2]]).query(p[:,[0,2]],k=2)[0][:,1].min(),35.9);self.assertLess(np.linalg.norm(p[:,[0,2]]-np.array(self.cfg['spawn'])[[0,2]],axis=1).min(),10)
 def test_parking_footprints_and_slope(self):
  for row in self.data['cars']:
   x,y,z=row['position'];yaw=row['yaw'];dx,dz=-math.sin(yaw),-math.cos(yaw)
   for along in (-2.9,-1.45,0,1.45,2.9):
    for cross in (-1.25,0,1.25):
     xx=x+dx*along-dz*cross;zz=z+dz*along+dx*cross;u,v=self.pixel(xx,zz)
     self.assertTrue(0<=u<self.W and 0<=v<self.H);self.assertFalse(self.block[v,u] or self.forest[v,u]);self.assertLess(abs(float(self.elevation(xx,zz))-y),.435)
   u,v=self.pixel(x,z);r=24;self.assertTrue(self.roads[v-r:v+r+1,u-r:u+r+1].any());self.assertLess(abs(float(self.elevation(x,z))-y),.01)
   for plot in self.v6['plots']:
    px,_,pz=plot['center'];self.assertTrue(max(abs(px-x),abs(pz-z))>plot['half_extent']+2.6)
 def test_new_flora_placement(self):
  extra=self.data['extra']+self.data['props'];self.assertEqual(Counter(r[0] for r in extra),self.data['counts']);self.assertGreater(len(extra),1500);p=np.array([r[1] for r in extra]);x,z=self.pixel(p[:,0],p[:,2]);self.assertTrue(np.all((x>=0)&(x<self.W)&(z>=0)&(z<self.H)));self.assertFalse(np.any(self.block[z,x]));self.assertLess(np.max(np.abs(self.elevation(p[:,0],p[:,2])-p[:,1])),.01)
 def test_air_life(self):
  rows=self.data['air'];self.assertEqual(Counter(r['kind'] for r in rows),{'bird':65,'butterfly':170});p=np.array([r['position'] for r in rows]);self.assertLess(np.max(np.abs(self.elevation(p[:,0],p[:,2])-p[:,1])),.01);self.assertTrue(all(0<=r['phase']<2*math.pi for r in rows))
 def test_fence_openings(self):
  self.assertEqual(len(self.v6['fences']),len(self.v6['plots'])*5)
  for i,plot in enumerate(self.v6['plots']):
   f=self.v6['fences'][i*5:(i+1)*5];a=f[0][1];b=f[1][0];self.assertGreater(math.hypot(a[0]-b[0],a[2]-b[2]),1.9);self.assertLess(math.hypot(a[0]-b[0],a[2]-b[2]),2.1)
 def test_engine_sound(self):
  with wave.open(str(A/'engine.wav')) as f:
   self.assertEqual((f.getnchannels(),f.getsampwidth(),f.getframerate()),(1,2,22050));data=np.frombuffer(f.readframes(f.getnframes()),dtype='<i2');self.assertEqual(len(data),44100);self.assertGreater(np.max(np.abs(data)),3000);self.assertLess(abs(int(data[0])-int(data[-1])),1000)
 def test_render_and_drive_contracts(self):
  obj=(G/'objects.gd').read_text();terrain=(G/'terrain.gd').read_text();world=(G/'world.gd').read_text();vehicle=(G/'vehicle.gd').read_text();fauna=(G/'fauna.gd').read_text()
  for needle in ['visibility_range_end=0.0','visible_instance_count=-1','multi.custom_aabb','fence_collision(a,b,parent)','CylinderShape3D.new()','tree_proxy']:self.assertIn(needle,obj)
  for needle in ['result.append([key,sector(key,layouts,banks.has(key))])','far_tiles[key]=tile','attach_sector(pair[0],pair[1])','indices=layouts[size]','for patch in patches:channel.append_patch(','grass_nodes[key]=node','crop_nodes[key].append(node)', 'ground.attach(tile,key,self)']:self.assertIn(needle,terrain)
  self.assertIn('res://lany/ground_shapes.gd',terrain)
  collision=(G/'lany/ground_shapes.gd').read_text()
  for needle in ['HeightMapShape3D.new()', 'land.channel.values', 'tile.mesh.create_trimesh_shape()', 'if recent.size()>LIMIT']:self.assertIn(needle,collision)
  self.assertNotIn('far_tiles[key].hide()',terrain);self.assertNotIn('visibility_range_end=[',terrain)
  for needle in ['car.drive','KEY_G','vehicle_exit','intersect_shape(q,1)','map_ui.set_vehicles(cars)','life.update_flight']:self.assertIn(needle,world)
  for needle in ['move_and_slide()','collision_mask=1|4','terrain.vehicle_allowed','wheel.rotation.x','SpotLight3D.new()']:self.assertIn(needle,vehicle)
  self.assertIn('phases[id]+=dt',fauna);self.assertIn('multi.set_instance_transform(proxy_index[id]',fauna);self.assertIn('assets/v7/*.json',(G/'export_presets.cfg').read_text())
if __name__=='__main__':unittest.main()
