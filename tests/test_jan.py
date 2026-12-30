"""Audit the game data shipped to players, including the two separate source traditions."""
import json, csv, re, unittest
from collections import Counter
from pathlib import Path
BASE=Path(__file__).resolve().parents[1]
def read(path):
    return json.loads((BASE/path).read_text(encoding="utf-8-sig"))
GAME=read('game/flames/rozhovory.json')
REF=read('game/flames/prameny.json')
SONG=read('game/flames/pout.json')
L=read('game/rpg/lines.json')
read_iii=read('scenar/v3.json')
class TestJan(unittest.TestCase):
    def test_graph(self):
        found=set()
        self.assertEqual(len(GAME['topics']),27)
        self.assertEqual(set(range(len(GAME['groups']))),{t['group'] for t in GAME['topics'].values()})
        for key,t in GAME['topics'].items():
            self.assertIn(t['ref'], REF)
            self.assertEqual(t['title'],L[t['ask']]['text'])
            self.assertEqual(L[t['ask']]['link'],t['open'])
            self.assertIn('kruh.'+key+'.proti.p',[p for p,j in t['edges'][t['open']]])
            self.assertGreater(len(t['edges']),1)
            local={t['ask']}
            def walk(k):
                self.assertNotIn(k,local)
                local.add(k)
                self.assertEqual(L[k]['name'],'Jan')
                for p,j in t['edges'].get(k,[]):
                    self.assertEqual(L[p]['previous'],k)
                    self.assertEqual(L[j]['previous'],p)
                    self.assertEqual(L[p]['name'],'Patrik')
                    self.assertIn(p,L[k]['link'].split('|'))
                    self.assertEqual(L[p]['link'],j)
                    local.add(p)
                    walk(j)
            walk(t['open'])
            self.assertFalse(found & local)
            self.assertTrue(set(t['edges'])<=local)
            found.update(local)
        self.assertEqual(found,{k for k in L if k.startswith('kruh.')})
    def test_sources(self):
        self.assertEqual(Counter(x["kind"] for x in REF.values()),{'výrok':38,'esej':28})
        for k,r in REF.items():
            self.assertEqual(L['list.'+k]['text'],r['text'])
            self.assertIn(r['page'],range(4,39))
            self.assertTrue(set(r['related'])<=set(REF))
        graph=read("scenar/pet/quest.json")
        for key,row in L.items():
            if row["kind"]=="herní dialog": continue
            if row["ref"]:
                self.assertEqual(row["text"],REF[row["ref"]]["text"])
                self.assertEqual(row["page"],REF[row["ref"]]["page"])
            else:
                scene=graph[row["dialog"]]
                self.assertIn({"id":key,"speaker":row["name"],"text":row["text"],"page":row["page"]},scene["lines"])
        self.assertEqual(L["world.free.2"]["text"],"Světlo přichází s imaginací pochopení téhož.")
    def test_catalogue(self):
        graph=read("game/byti/project.json")["scenes"]
        for k,v in L.items():
            self.assertTrue(all(v[x] for x in ('scene','name','condition','context','intonation','note','tempo','style','emotion','source','text')),k)
            if v['previous']: self.assertIn(v['previous'],L)
            if v['dialog'] in graph:
                self.assertTrue(all(t in L or t in graph for t in v['link'].split(', ') if t))
            elif k.startswith('kraj.'):
                row = read('scenar/ozveny.json')[k[5:]]
                self.assertEqual(row, [v[x] for x in ('name','text','emotion','note')])
                self.assertEqual(v['audio'], 'vo/'+k+'.wav')
                self.assertEqual(v['link'], '@volba')
                self.assertFalse(v['page'])
                self.assertNotIn(k,read_iii)
            elif not k.startswith('jan.hint.'):
                self.assertIn(k,read_iii)
                for x in v['link'].split('|'):self.assertTrue(x.startswith('@') or x in L,(k,x))
        extra = {k:v for k,v in L.items() if k.startswith('kraj.')}
        self.assertEqual(set(extra), {'kraj.'+key for key in read('scenar/ozveny.json')})
        self.assertEqual(extra, read('Dabing-VIII/repliky.json'))
        retired={k for k in L if k.startswith(('ton.','plamen.vjem.','hlas.otazka','coop.wall'))}
        self.assertFalse(retired)
    def test_coop_paths(self):
        graph=read("game/byti/project.json")["scenes"]
        opts={q['id']:q['to'] for q in graph['coop.prah']['choices']}
        self.assertEqual(opts,{'guide':'coop.spolu','wait':'coop.sama','leave':'coop.doma'})
        self.assertEqual(graph['coop.tma']['choices'][0]['id'],'restore')
        self.assertEqual(graph['coop.doma']['choices'][0]['to'],'coop.return')
        self.assertEqual(graph['coop.sama']['choices'][0]['to'],'coop.sun')
        self.assertEqual(graph['coop.spolu']['choices'][0]['to'],'coop.sun')
    def test_song(self):
        self.assertEqual(len(SONG['quests']),4)
        self.assertEqual(len(SONG['songs']),8)
        self.assertEqual(len(SONG['links']),5)
        for i,q in enumerate(SONG['quests']):
            for fld in ('tests','discovery','results','actions','reply'):self.assertEqual(len(q[fld]),2)
            for j in range(2):
                k=f'hlas.jan.p{i}{j}'
                self.assertEqual(L[k]['name'],'Patrik')
                self.assertTrue(L[k]['source'].startswith('In Nomine Patrik'))
                self.assertEqual(L[L[k]['link']]['name'],'Jan')
                self.assertEqual(L[k]['condition'],q['actions'][j])
        self.assertEqual(len(GAME['walks']),7)
        for k,title,ref,*_ in GAME['walks']:
            self.assertEqual(L['cesta.'+k]['ref'],ref)
    def test_preview(self):
        page=(BASE/'Editor.html').read_text(encoding='utf8')
        original=json.JSONDecoder().raw_decode(page.split(",original=",1)[1])[0]
        self.assertEqual(original,read("scenar/pet/project.json"))
        data=read("game/byti/project.json")
        self.assertEqual(len(data["scenes"]),90)
        self.assertTrue(all(not q['enabled'] for q in data['side']))
        for key,row in read('scenar/pet/quest.json').items():
            node=data['scenes'][key]
            self.assertEqual(row['choices'],node['choices'])
            self.assertTrue(node['object'] in data['objects'])
            for e in row['choices']:self.assertIn(e['to'],data['scenes'])
            if key.startswith("plamen."):self.assertEqual(node['object'],'npc.jan')
