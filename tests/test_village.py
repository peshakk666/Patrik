import json
import unittest
from pathlib import Path
from shapely.geometry import LineString, Point
from shapely import STRtree

GAME=Path(__file__).resolve().parents[1]/"game"
def read(path):
    return json.loads((GAME/path).read_text(encoding="utf8"))

class PedestrianNetwork(unittest.TestCase):
    def test_connections_and_doors(self):
        nav=read("npc/navigation.json")
        pts=nav["points"]
        neighbors=[set() for _ in pts]
        for a,b in nav["edges"]:
            self.assertNotEqual(a,b)
            neighbors[a].add(b); neighbors[b].add(a)
        seen={nav["exit"]};todo=list(seen)
        while todo:
            new=neighbors[todo.pop()]-seen
            todo.extend(new);seen.update(new)
        buildings={b["id"]:b for b in read("generated/buildings.json")}
        for key,d in nav["doors"].items():
            self.assertIn(d["node"],seen)
            self.assertIn(d["road"],seen)
            self.assertTrue(any(x[0]=="door" and x[1][::2]==d["door"] for x in buildings[key]["details"]))
    def test_fence_clearance(self):
        nav=read("npc/navigation.json")
        fences=read("assets/v6/world.json")["fences"]
        obstacles=STRtree([LineString([a[::2],b[::2]]) for a,b,*_ in fences])
        pts=nav["points"]
        paths=[LineString([pts[a],pts[b]]) for a,b in nav["edges"]]
        self.assertEqual(obstacles.query(paths,predicate="dwithin",distance=.49).size,0)
