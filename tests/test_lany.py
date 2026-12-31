"""Offline geometry contracts for the Godot import, no player or author profiles."""
import json
from pathlib import Path
import unittest
import wave
import zlib

import numpy as np
import shapely as sh
import networkx as nx
from scipy.spatial import cKDTree

from tools import lany

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'game/lany'


def unpack(name,stride):
    raw=zlib.decompress((OUT/name).read_bytes())
    return np.frombuffer(raw,'<f4').reshape(-1,stride)


class Lany(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=json.loads((OUT/'map.json').read_text(encoding="utf-8"))
        cls.trees=unpack("trees.bin",5)
        cls.fields={g["id"]:sh.Polygon(g["rings"][0],g["rings"][1:]) for g in cls.data["gardens"]}

    def test_cells(self):
        cells=unpack("banks.bin",51)
        self.assertTrue(np.all(np.isfinite(cells)))
        self.assertEqual(len(cells),len(np.unique(cells[:,0])))
        tiles={int(row[0]):row[1:].reshape(5,5,2) for row in cells}
        for key,p in tiles.items():
            if key+1 in tiles:self.assertTrue(np.array_equal(p[:,-1],tiles[key+1][:,0]))
            if key+900 in tiles:self.assertTrue(np.array_equal(p[-1],tiles[key+900][0]))

    def test_flow_and_launch(self):
        stream=self.data['streams']
        self.assertEqual(sum(r["flight"]>=0 for r in stream),2)
        for seg in stream:
            pts=np.array(seg['rows'])
            self.assertTrue(np.all(np.diff(pts[:,2])<=0),seg['id'])
            self.assertTrue(np.all(np.diff(pts[:,6])>0))
            if seg['flight']<0:continue
            k=seg['flight']
            self.assertLess(float(np.ptp(pts[k-4:k+5,2])),.04)
            self.assertAlmostEqual(pts[k,3],1.37)
            self.assertGreater(cKDTree(self.trees[:,:2]).query(pts[k,:2])[0],5)
        culverts=json.loads((ROOT/'game/generated/culverts.json').read_text())
        for i in [0,1]:
            self.assertLess(sh.Point(stream[i]['rows'][-1][:2]).distance(sh.Point(lany.xz(culverts[i]['ends'][0][0]))),.01)
            self.assertLess(sh.Point(stream[i+1]['rows'][0][:2]).distance(sh.Point(lany.xz(culverts[i]['ends'][1][0]))),.01)
            self.assertGreater(stream[i]['rows'][-1][2],stream[i+1]['rows'][0][2])

    def test_orchards(self):
        self.assertEqual(self.data['grid'],lany.read('generated/world.json')['grid_id'])
        self.assertIn('r4450086.0',self.fields)
        self.assertEqual(len(self.fields['r4450164.0'].interiors),2)
        self.assertEqual(len(self.fields),len(self.data['gardens']))
        self.assertTrue(self.fields['w319908799.0'].contains(sh.Point(310,-435)))
        self.assertTrue(self.fields['r4450164.0'].contains(sh.Point(-301,-70)))
        self.assertTrue(np.all(np.isfinite(self.trees)))
        self.assertGreater(cKDTree(self.trees[:,:2]).query(self.trees[:,:2],k=2)[0][:,1].min(),3.4)
        n=0
        for g in self.data["gardens"]:
            stand=self.trees[n:n+g["count"],:2]
            n+=g["count"]
            self.assertTrue(sh.contains_xy(self.fields[g["id"]],*stand.T).all(),g["id"])
        self.assertEqual(n,len(self.trees))

    @unittest.skipUnless((ROOT/'data/raw/area.osm').is_file(), "Local OSM input is optional for the player")
    def test_origins(self):
        meta,frame,features=lany.inputs()
        planted=self.trees[:,:2]
        sources={q:p for q,_,p in lany.parcels(frame,features)}
        for uid,g in self.fields.items():
            self.assertLess(sh.hausdorff_distance(g,sources[uid]),.002)
        overlaps=lany.obstacles(features,self.data["nav"]).query(sh.points(planted),predicate="intersects")
        self.assertEqual(overlaps.shape[1],0)
        for town,point in [('Žernov',(100,-620)),('Sýkořice',(-130,217))]:
            node=next(p for _,t,p in features if t.get('place')=='village' and t.get('name')==town)
            self.assertLess(sh.distance(node,sh.Point(point)),1.)

    def test_suppressions(self):
        for layer,key in [(lany.decor(),'skip'),(lany.read("generated/vegetation.json"),'fallback')]:
            gone=set(self.data[key])
            xy=np.array([lany.xz(v[1]) for i,v in enumerate(layer) if v[0] in lany.TREES and i not in gone])
            self.assertFalse(sh.contains_xy(sh.union_all(list(self.fields.values())),*xy.T).any())

    def test_dry_graph(self):
        nav=lany.read('npc/navigation.json')
        patch=self.data["nav"]
        self.assertEqual(patch["point_count"],len(nav["points"]))
        g=nx.Graph()
        g.add_edges_from(nav["edges"])
        g.remove_edges_from(patch["block"])
        for src,dst,bends in patch["links"]:
            ids=[src]
            for p in bends:
                ids.append(len(nav["points"]))
                nav["points"].append(p)
            nx.add_path(g,ids+[dst])
        main=nx.node_connected_component(g,nav["exit"])
        self.assertTrue(all(d["node"] in main for d in nav["doors"].values()))
        edges=sh.linestrings(np.array(nav['points'])[np.array(list(g.edges))])
        for r in self.data["streams"]:
            if r["bridge"]:continue
            line=sh.LineString(np.array(r["rows"])[:,:2])
            self.assertFalse(sh.intersects(edges,line.buffer(1.84)).any(),r['id'])

    def test_foley(self):
        for key in ["pad","proud","listi","drevo","splash"]:
            path=OUT/(key+'.wav')
            with wave.open(str(path)) as clip:
                self.assertEqual((clip.getnchannels(),clip.getsampwidth(),clip.getframerate()),(1,2,24000))
                data=np.frombuffer(clip.readframes(clip.getnframes()),'<i2')
                self.assertGreater(data.std(),100)
                self.assertLess(np.abs(data).max(),32767)
                if key not in ["drevo","splash"]:self.assertEqual(len(data),156000)
            self.assertIn("compress/mode=0",Path(str(path)+'.import').read_text())
