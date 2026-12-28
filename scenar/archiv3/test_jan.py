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
OLD=read('scenar/v2.json')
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
        for line in L.values():
            if line['kind']!='herní dialog':
                self.assertEqual(line['text'],REF[line['ref']]['text'])
                self.assertEqual(line['page'],REF[line['ref']]['page'])
        self.assertEqual(L["plamen.end"]['text'],"Světlo přichází s imaginací pochopení téhož.")
    def test_catalogue(self):
        self.assertLessEqual(set(OLD),set(L))
        for k,v in L.items():
            self.assertTrue(all(v[x] for x in ('scene','name','condition','context','intonation','note','tempo','style','emotion','link','source','text')),k)
            for x in v['link'].split('|'):
                self.assertTrue(x.startswith('@') or x in L,(k,x))
            if v['previous']: self.assertIn(v['previous'],L)
            if v['ref'].startswith('s'):self.assertTrue(SONG['songs'][int(v['ref'][1:])])
            elif v['ref']:self.assertIn(v['ref'],REF)
        with (BASE/'Dabing/nahrat.csv').open(encoding='utf-8-sig',newline='') as f:
            self.assertEqual({x['id'] for x in csv.DictReader(f,delimiter=';')},{k for k,v in L.items() if v['text']!=OLD.get(k,{}).get('text')})
    def test_coop_paths(self):
        routes=[]
        def walk(k,path):
            if k in ('unlock','sky'):
                routes.append(path)
                return
            self.assertNotIn(k,path)
            for to in L['coop.'+k]['link'].split('|'):
                walk(to.split('.')[-1].removeprefix('@'),path+[k])
        walk('meet',[])
        walk('sun',[])
        self.assertEqual(len(routes),5)
        for k in ['hand','test','stay','edge']:
            self.assertEqual(sum(k in r for r in routes),1)
        for k in ('thread','window'):
            self.assertIn('hlas.jan.'+k+'J',L)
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
        page=(BASE/'Dabing/Jan.html').read_text(encoding='utf8')
        data=json.loads(re.search('<script type="application/json" id="data">(.*?)</script>',page,re.S).group(1))
        self.assertEqual(data['lines'],L)
        self.assertEqual(data["topics"],GAME["topics"])
        self.assertEqual(data['quests']['hen'],read('game/rpg/coop.json'))
        self.assertEqual(data['quests']['flames'],read('game/flames/plameny.json')['trials'])
