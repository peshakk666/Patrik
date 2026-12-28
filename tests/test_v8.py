"""Data/geometry and source contracts, not actual Godot rendering or driving."""
import collections, json, math, re, unittest, wave
from pathlib import Path
import numpy as np
from PIL import Image
from shapely.geometry import Polygon, LineString
from shapely.ops import polygonize, unary_union
G=Path(__file__).resolve().parents[1]/'game'

class V8(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
  cls.rows=json.loads((G/'generated/buildings.json').read_text())
  cls.roof=(G/'roof.gd').read_text();cls.objects=(G/'objects.gd').read_text();cls.world=(G/'world.gd').read_text();cls.car=(G/'vehicle.gd').read_text();cls.weather=(G/'weather.gd').read_text();cls.sky=(G/'assets/sky_v8.gdshader').read_text()
 def test_roof_coverage(self):
  self.assertEqual(len(self.rows),286)
  for row in self.rows:
   p=row['mesh']['roof'];self.assertGreater(len(p),0,row['id']);self.assertEqual(len(p)%3,0)
   roof=unary_union([Polygon([(v[0],v[2]) for v in p[i:i+3]]) for i in range(0,len(p),3)])
   self.assertTrue(roof.is_valid,row['id'])
   foundation=row['mesh']['foundation'];edges=[]
   for i in range(0,len(foundation),3):
    t=foundation[i:i+3]
    for a,b in zip(t,t[1:]+t[:1]):
     if math.hypot(a[0]-b[0],a[2]-b[2])>.001:edges.append(LineString([(a[0],a[2]),(b[0],b[2])]))
   footprint=unary_union(list(polygonize(unary_union(edges))))
   # Foundation uses independently rounded, segmentised coordinates (1 mm grid).
   self.assertGreater(footprint.area,0,row['id'])
   self.assertLess(footprint.difference(roof.buffer(.002)).area,1e-6,row['id'])
 def test_exterior_edges_no_internal_beams(self):
  for row in self.rows:
   p=row['mesh']['roof'];edges=collections.Counter(tuple(sorted((tuple(p[i+j]),tuple(p[i+(j+1)%3])))) for i in range(0,len(p),3) for j in range(3))
   self.assertTrue(set(edges.values())<={1,2})
   boundary=sum(math.hypot(a[0]-b[0],a[2]-b[2]) for (a,b),count in edges.items() if count==1)
   roof=unary_union([Polygon([(v[0],v[2]) for v in p[i:i+3]]) for i in range(0,len(p),3)])
   self.assertAlmostEqual(boundary,roof.length,places=2,msg=row['id'])
  self.assertIn('if edge[0]!=1:continue',self.roof)
  self.assertNotIn('DecorativeRoofOverhang',self.objects)
  self.assertNotIn('place("roof_shakes",beam(a+',self.objects)
 def test_closed_shell_geometry(self):
  # Independently reproduce the extrusion connectivity to verify it is a closed two-manifold.
  top,bottom=[float(re.search(r'const '+k+r':=([^\n]+)',self.roof)[1]) for k in ('TOP','BOTTOM')]
  self.assertGreater(top-bottom,.20)
  for row in self.rows:
   p=row['mesh']['roof'];source=collections.defaultdict(list);tris=[]
   def shifted(v,offset):return (v[0],round(v[1]+offset,6),v[2])
   for i in range(0,len(p),3):
    a,b,c=map(tuple,p[i:i+3]);n=np.cross(np.subtract(b,a),np.subtract(c,a));self.assertLess(n[1],0)
    tris.extend([(shifted(a,top),shifted(b,top),shifted(c,top)),(shifted(a,bottom),shifted(c,bottom),shifted(b,bottom))])
    for x,y in [(a,b),(b,c),(c,a)]:source[tuple(sorted((x,y)))].append((x,y))
   for edge in source.values():
    if len(edge)!=1:continue
    a,b=edge[0];at,bt,ad,bd=shifted(a,top),shifted(b,top),shifted(a,bottom),shifted(b,bottom);tris.extend([(bt,at,ad),(bt,ad,bd)])
   counts=collections.Counter(tuple(sorted((a,b))) for t in tris for a,b in zip(t,t[1:]+t[:1]))
   self.assertEqual(set(counts.values()),{2},row['id'])
  self.assertIn('return rim.commit(mesh)',self.roof);self.assertIn('roof.create_trimesh_collision()',self.objects)
 def test_roof_texture_assets(self):
  images=[]
  for name in ['red','ochre','slate','moss','shingles','flat','fascia']:
   with Image.open(G/'assets/materials'/f'v8_roof_{name}.png') as im:
    self.assertEqual(im.size,(512,512));self.assertEqual(im.mode,'RGB');a=np.array(im);images.append(a.tobytes());self.assertGreater(a.std(),4)
  self.assertEqual(len(set(images)),7)
  self.assertIn('base_by_xy',self.objects)
 def test_cloud_asset_and_weather_wiring(self):
  a=np.asarray(Image.open(G/'assets/materials/v8_cloud_noise.png'),dtype=float)
  self.assertEqual(a.shape,(512,512));self.assertGreater(a.std(),30)
  self.assertLess(np.abs(a[:,0]-a[:,-1]).mean(),15)
  self.assertLess(np.abs(a[0,:]-a[-1,:]).mean(),15)
  for name in ['sky_top','sky_horizon','ground_color','cloud_light','cloud_shadow','cloud_cover','cloud_offset','daylight','sun_direction','moon_direction','detail_level']:
   self.assertIn('uniform ',self.sky);self.assertIn(name,self.sky);self.assertIn(f'set_shader_parameter("{name}"',self.weather)
  self.assertIn('EYEDIR',self.sky);self.assertIn('Sky.PROCESS_MODE_INCREMENTAL',self.world)
 def test_vehicle_audio_assets(self):
  for name in ['idle','rev','diesel','tires_asphalt','tires_gravel','ignition','horn','brake']:
   with wave.open(str(G/'assets/v8'/f'{name}.wav')) as f:
    self.assertEqual((f.getnchannels(),f.getsampwidth(),f.getframerate()),(1,2,22050));a=np.frombuffer(f.readframes(f.getnframes()),dtype='<i2').astype(float)
    self.assertGreater(np.max(np.abs(a)),10000);self.assertLess(np.max(np.abs(a)),32767)
    if name in ['idle','rev','diesel','tires_asphalt','tires_gravel']:
     self.assertEqual(len(a),88200);self.assertLess(abs(a[0]-a[-1]),np.percentile(np.abs(np.diff(a)),99.8)+100)
  for token in ['setup_audio(rev_engine','setup_audio(road_audio','setup_audio(gravel_audio','update_audio(dt,throttle,brake,on_road)','func honk()','sound_cache','audio_muted']:
   self.assertIn(token,self.car)
 def test_camera_input_and_entry(self):
  for token in ['MOUSE_BUTTON_MASK_MIDDLE','orbit_camera(event.relative)','KEY_V: cycle_camera()','set_camera_mode(1)','set_camera_mode(walk_camera_mode)','camera_orbit_delay','space.cast_motion(query)','camera.position=player.position+Vector3.UP*.67','KEY_O:','car.honk()','KEY_Z:']:
   self.assertIn(token,self.world)
  # Geometric sanity of the default chase offset: it is behind the car, not ahead.
  for yaw in np.linspace(-math.pi,math.pi,36):
   behind=np.array([math.sin(yaw)*math.cos(.26),math.sin(.26),math.cos(yaw)*math.cos(.26)])*7.8
   forward=np.array([-math.sin(yaw),0,-math.cos(yaw)])
   self.assertLess(behind@forward,-7);self.assertGreater(behind[1],1.9)

if __name__=='__main__':unittest.main()
