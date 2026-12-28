"""Data-side checks for the new V4 art bake. Does not replace Godot runtime tests."""
import json
from pathlib import Path
import unittest
import wave
import re
from collections import Counter
import numpy as np
from PIL import Image,ImageDraw
from shapely.geometry import MultiPoint

GAME=Path(__file__).resolve().parents[1]/'game'
G=GAME/'generated'; A=GAME/'assets/v4'

class V4Assets(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.w=json.loads((G/'world.json').read_text());cls.d=json.loads((A/'decor.json').read_text())
        cls.roads=np.asarray(Image.open(G/'roads.png').convert('RGBA'))[:,:,3]>0
        cls.water=np.asarray(Image.open(G/'water.png').convert('RGBA'))[:,:,3]>0
        cls.trails=np.asarray(Image.open(A/'trails.png'))>0
        cls.grass=np.asarray(Image.open(A/'grass_mask.png'))
        cls.H,cls.W=cls.roads.shape;cls.sx=(cls.w['nx']-1)*cls.w['step'];cls.sz=(cls.w['nz']-1)*cls.w['step']
        cls.extra=np.array([r[1] for r in cls.d['extra']]);cls.kind=np.array([r[0] for r in cls.d['extra']]);cls.px,cls.py=cls.pixel(cls.extra[:,0],cls.extra[:,2])
        im=Image.new('L',(cls.W,cls.H));draw=ImageDraw.Draw(im)
        for row in json.loads((G/'buildings.json').read_text()):
            pts=row['mesh']['foundation'] or row['mesh']['walls'];hull=MultiPoint([(p[0],p[2]) for p in pts]).convex_hull
            if hull.geom_type=='Polygon':draw.polygon([tuple(int(v) for v in cls.pixel(x,z)) for x,z in hull.exterior.coords],fill=255)
        cls.building=np.asarray(im)>0

    @classmethod
    def pixel(cls,x,z):
        return np.asarray((np.asarray(x)/cls.sx+.5)*cls.W,dtype=int),np.asarray((np.asarray(z)/cls.sz+.5)*cls.H,dtype=int)

    def test_grid_identity_counts_and_gardens(self):
        self.assertEqual(self.d['source_grid_id'],self.w['grid_id'])
        self.assertEqual(dict(Counter(self.kind)),self.d['counts'])
        self.assertGreater(self.d['counts']['pine']+self.d['counts']['oak'],10000)
        self.assertGreater(self.d['counts']['garden_bed'],150)
        self.assertGreater(self.d['counts']['garden_crop'],1000)
        self.assertTrue(np.all((self.px>=0)&(self.px<self.W)&(self.py>=0)&(self.py<self.H)))

    def test_new_objects_off_obstacles(self):
        self.assertFalse(np.any((self.roads|self.water|self.building)[self.py,self.px]))
        self.assertFalse(np.any(self.trails[self.py,self.px]))

    def test_all_new_heights_follow_original_triangles(self):
        h=np.fromfile(G/'height.f32',dtype='<f4').reshape(self.w['nz'],self.w['nx'])
        gx=self.extra[:,0]/self.w['step']+(self.w['nx']-1)/2;gz=self.extra[:,2]/self.w['step']+(self.w['nz']-1)/2
        i=np.clip(np.floor(gx).astype(int),0,self.w['nx']-2);j=np.clip(np.floor(gz).astype(int),0,self.w['nz']-2);u=gx-i;v=gz-j
        expect=np.where(u+v<=1,h[j,i]*(1-u-v)+h[j,i+1]*u+h[j+1,i]*v,h[j+1,i+1]*(u+v-1)+h[j,i+1]*(1-v)+h[j+1,i]*(1-u))
        self.assertLess(float(np.max(np.abs(expect-self.extra[:,1]))),.01)

    def test_trails_connect_and_avoid_water_buildings(self):
        self.assertGreaterEqual(len(self.d['trail_loops']),10)
        self.assertFalse(np.any(self.trails & (self.water|self.building)))
        for loop in self.d['trail_loops']:
            for x,z in [loop[0],loop[-1]]:
                px,py=self.pixel(x,z)
                self.assertTrue(self.roads[max(0,py-2):py+3,max(0,px-2):px+3].any())

    def test_grass_excludes_obstacles(self):
        self.assertEqual(self.grass.shape,self.roads.shape)
        self.assertEqual(set(np.unique(self.grass)),{0,100,255})
        self.assertFalse(np.any(self.grass[self.roads|self.water|self.trails|self.building]))

    def test_materials_and_audio(self):
        names=['meadow','forest_floor','gravel','asphalt','dirt','rock','limewash','tiles','tiles_slate','tiles_moss','boards','masonry','sash','sash_night','entry']
        for name in names:
            with Image.open(GAME/'assets/materials'/f'{name}.png') as im:
                im.verify();self.assertGreaterEqual(im.width,256)
        with Image.open(A/'map.png') as im:self.assertEqual(im.size,(900,1350))
        for n in ['wind','birds','night','rain','thunder']:
            with wave.open(str(GAME/'assets/audio'/f'{n}.wav')) as wav:
                self.assertEqual((wav.getnchannels(),wav.getsampwidth(),wav.getframerate()),(1,2,22050))
                self.assertGreater(np.max(np.abs(np.frombuffer(wav.readframes(wav.getnframes()),dtype='<i2'))),100)

    def test_static_resource_references_and_global_uniforms(self):
        project=(GAME/'project.godot').read_text()
        for path in list(GAME.rglob('*.gd'))+list(GAME.rglob('*.gdshader')):
            s=path.read_text()
            for ref in re.findall(r'(?:preload|load)\("res://([^"+]+)"\)',s):
                if ref=='custom/additions.tscn' and 'ResourceLoader.exists' in s: continue
                self.assertTrue((GAME/ref).exists(),f'{path}: {ref}')
            for uniform in re.findall(r'global uniform \w+ (\w+)',s):self.assertIn(uniform+'={',project)
        self.assertTrue((GAME/'world.tscn').exists())

if __name__=='__main__':unittest.main()
