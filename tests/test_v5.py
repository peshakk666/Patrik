"""V5 geographic invariance, decoration, resource and raster checks. No Godot runtime claim."""
import unittest,json,hashlib,re
from pathlib import Path
from collections import Counter
import numpy as np
from PIL import Image,ImageDraw
from shapely.geometry import MultiPoint
from tools.v5_art import TREES,FLOWERS
GAME=Path(__file__).resolve().parents[1]/'game';G=GAME/'generated';V5=GAME/'assets/v5';V4=GAME/'assets/v4'
class V5Assets(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.world=json.loads((G/'world.json').read_text());cls.d=json.loads((V5/'decor.json').read_text());cls.v4=json.loads((V4/'decor.json').read_text());cls.water=np.asarray(Image.open(V5/'water.png').convert('RGBA'));cls.wet=cls.water[:,:,3]>0;cls.oldwater=np.asarray(Image.open(G/'water.png').convert('RGBA'))[:,:,3]>0;cls.roads=np.asarray(Image.open(G/'roads.png').convert('RGBA'))[:,:,3]>0;cls.trails=np.asarray(Image.open(V4/'trails.png'))>0;cls.H,cls.W=cls.wet.shape;cls.sx=(cls.world['nx']-1)*cls.world['step'];cls.sz=(cls.world['nz']-1)*cls.world['step'];cls.extra=np.array([r[1] for r in cls.d['extra']]);cls.kind=np.array([r[0] for r in cls.d['extra']]);cls.px,cls.py=cls.pixel(cls.extra[:,0],cls.extra[:,2]);im=Image.new('L',(cls.W,cls.H));draw=ImageDraw.Draw(im)
        for row in json.loads((G/'buildings.json').read_text()):
            hull=MultiPoint([(p[0],p[2]) for p in (row['mesh']['foundation'] or row['mesh']['walls'])]).convex_hull
            if hull.geom_type=='Polygon':draw.polygon([tuple(int(v) for v in cls.pixel(x,z)) for x,z in hull.exterior.coords],fill=255)
        cls.building=np.asarray(im)>0
    @classmethod
    def pixel(cls,x,z):return np.asarray((np.asarray(x)/cls.sx+.5)*cls.W,dtype=int),np.asarray((np.asarray(z)/cls.sz+.5)*cls.H,dtype=int)
    def test_geography_hashes(self):
        manifest=json.loads((V5/'source_hashes.json').read_text());self.assertEqual(set(manifest),{p.name for p in G.iterdir() if p.is_file() and p.suffix!=".import"})
        for k,v in manifest.items():self.assertEqual(hashlib.sha256((G/k).read_bytes()).hexdigest(),v,k)
    def test_counts_and_species(self):
        self.assertEqual(self.d['source_grid_id'],self.world['grid_id']);self.assertEqual(Counter(self.kind),self.d['counts']);self.assertEqual(Counter(r[0] for r in self.d['extra']+self.d['vegetation']),self.d['all_counts']);self.assertGreater(len(self.d['extra']),70000);self.assertTrue(all(self.d['all_counts'].get(t,0)>0 for t in TREES+FLOWERS));self.assertEqual(self.d['trail_loops'],self.v4['trail_loops'])
    def test_water_growth_no_new_obstacles(self):
        new=self.wet&~self.oldwater;self.assertTrue(np.all(self.wet[self.oldwater]));self.assertFalse(np.any(new&(self.building|self.roads|self.trails)));self.assertGreater(int(self.wet.sum()),int(self.oldwater.sum())*2);self.assertEqual(int(self.wet.sum()),self.d['expanded_water_pixels']);self.assertTrue(np.all(self.water[:,:,0][self.wet]>0))
    def test_new_plants_safe(self):
        self.assertTrue(np.all((self.px>=0)&(self.px<self.W)&(self.py>=0)&(self.py<self.H)));self.assertFalse(np.any((self.building|self.roads|self.trails)[self.py,self.px]));self.assertTrue(np.array_equal(self.wet[self.py,self.px],self.kind=='water_lily'))
    def test_height_sampling(self):
        h=np.fromfile(G/'height.f32',dtype='<f4').reshape(self.world['nz'],self.world['nx']);gx=self.extra[:,0]/self.world['step']+(self.world['nx']-1)/2;gz=self.extra[:,2]/self.world['step']+(self.world['nz']-1)/2;i=np.clip(np.floor(gx).astype(int),0,self.world['nx']-2);j=np.clip(np.floor(gz).astype(int),0,self.world['nz']-2);u=gx-i;v=gz-j;expect=np.where(u+v<=1,h[j,i]*(1-u-v)+h[j,i+1]*u+h[j+1,i]*v,h[j+1,i+1]*(u+v-1)+h[j,i+1]*(1-v)+h[j+1,i]*(1-u));self.assertLess(float(np.max(np.abs(expect-self.extra[:,1]))),.01)
    def test_grass_and_map(self):
        with Image.open(V5/'grass_mask.png') as im:self.assertFalse(np.any(np.asarray(im)[self.wet]))
        with Image.open(V5/'map.png') as im:self.assertEqual(im.size,(900,1350))
    def test_new_assets_connected(self):
        for n in ['stonewall','cobbles','shakes','brickwork','logs','plaster_green']:
            with Image.open(GAME/'assets/materials'/f'{n}.png') as im:im.verify();self.assertEqual(im.size,(512,512))
        self.assertIn('res://lany/scenery.gd',(GAME/'world.gd').read_text())
        for n in ['lany/scenery.gd','terrain.gd','map_ui.gd']:self.assertIn('res://assets/v5/',(GAME/n).read_text())
        src=(GAME/'assets/v5_art.gd').read_text()
        for k in TREES+FLOWERS:self.assertIn('"'+k+'"',src)
        self.assertIn('V5.tree(key)',(GAME/'objects.gd').read_text());self.assertIn('V5.plant(key)',(GAME/'objects.gd').read_text())
if __name__=='__main__':unittest.main()
