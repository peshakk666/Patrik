"""Offline cross-reference checks for the shipped catalogue, maps and recording sheets."""
import csv,json,unittest,re
from pathlib import Path
BASE=Path(__file__).resolve().parents[1]
def read(name):return json.loads((BASE/name).read_text(encoding="utf-8"))
class Integration(unittest.TestCase):
    def test_map(self):
        points=read("game/rpg/atlas.json")["points"]
        self.assertEqual(len(points),len({x["id"] for x in points}))
        names={p['name'] for p in points if p['kind']=='town'}
        self.assertTrue({'Sýkořice','Žernov','Rovensko pod Troskami'}<=names)
        for p in points:
            x,z=p['at']
            self.assertTrue(-1056<x<4128 and -6048<z<1056)
            if p['kind']=='address':
                self.assertTrue(p['number'].isdecimal() and p['ref'].isdecimal())
                self.assertEqual(p['source'],'osm')
    def test_dungeon(self):
        doc=read("game/byti/project.json")
        lines=read("game/rpg/lines.json")
        ids=[k for k in doc["scenes"] if k.startswith("coop.")]
        self.assertEqual(len(ids),16)
        for k in ids:
            for l in doc["scenes"][k]["lines"]:
                if l["speaker"] in ("Deník","Režie"):self.assertNotIn(l["id"],lines)
                else:self.assertEqual(lines[l["id"]]["text"],l["text"])
        self.assertEqual(doc["objects"]["coop.latch"]["zone"],"hrad")
    def test_graph(self):
        graph=read("game/rpg/content.json")
        places=(BASE/"game/wild/index.gd").read_text(encoding="utf-8").count("Vector2(")
        self.assertEqual(places,52)
        self.assertNotIn('coop',graph['quests'])
        self.assertTrue({'scope','sticks','pip','letter'}<=set(graph['items']))
        for q in graph['quests'].values():
            self.assertTrue(set(q['reward'])<=set(graph['items']))
            for phase in q['steps']:
                self.assertTrue(0<=phase[2]<places)
                if len(phase)>3:self.assertTrue(set(phase[3])<=set(graph['items']))
    def test_voice(self):
        doc=read("game/rpg/lines.json")
        with (BASE/"Dabing-V/repliky.csv").open(encoding="utf-8-sig",newline="") as stream:
            rows=list(csv.DictReader(stream,delimiter=";"))
        self.assertEqual(len(rows),200)
        self.assertEqual(len({r["id"] for r in rows}),200)
        for row in rows:
            key=row['id']
            self.assertRegex(key,r'^[a-zA-Z0-9._-]+$')
            self.assertEqual(doc[key]["text"],row["text"])
            self.assertEqual(row["audio"],"vo/"+key+".wav")
            self.assertTrue((BASE/"Dabing-V"/(row["actor"]+".pdf")).read_bytes().startswith(b"%PDF-"))
        self.assertEqual(read("Dabing-V/repliky.json"),{row["id"]:doc[row["id"]] for row in rows})
