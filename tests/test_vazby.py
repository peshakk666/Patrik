"""The production graph is fixed. These checks operate on copies only."""
import unittest
from tools.vazby import compile_project,load,src

class Bindings(unittest.TestCase):
    def setUp(self):
        self.p=load(src/'defaults.json')
    def test_baked(self):
        d=compile_project(load(src/'project.json'))
        self.assertEqual(d,load(src.parents[1]/'game/byti/project.json'))
        self.assertEqual((len(d['scenes']),len(d['events']),len(d['audio'])),(90,146,200))
        for k,e in d['events'].items():
            self.assertEqual(d['objects'][e['target']]['place'],e['place'],k)
            if e['type'] in ('accept','turnin'):self.assertEqual((e['target'],e['place']),('npc.jan','trosky.fire'))
    def test_author(self):
        d=compile_project(self.p)
        self.assertEqual(d['scenes']['coop.doma']['number'],48)
        self.assertEqual(d['objects'][d['scenes']['coop.doma']['object']]['zone'],'cave')
        self.assertEqual(d['scenes']['byti.vzpominka']['object'],'fire.embers')
        self.assertEqual(d['events']['voda.breh/light']['target'],'pond.stone')
        self.assertEqual(d['events']['sad.mapa/speak']['target'],'npc.necach')
        self.assertFalse(any(q['enabled'] for q in d['side']))
        self.assertEqual(sum(len(x)-1 for x in d['uses'].values()),12)
    def test_unavailable(self):
        self.p['events']['voda.breh/light']['target']='npc.jan'
        with self.assertRaises(ValueError):compile_project(self.p)
    def test_audio(self):
        self.p['audio']['ohen.intro.1']='vo/../abc.ogg'
        with self.assertRaises(ValueError):compile_project(self.p)
    def test_legacy(self):
        old=load(src.parent/'archiv4/compiled.json')
        migrated=compile_project(old)
        template=compile_project(self.p)
        self.assertEqual({k:v for k,v in migrated.items() if k!='side'},{k:v for k,v in template.items() if k!='side'})
        self.assertFalse(any(q['enabled'] for q in migrated['side']))
        self.assertEqual(migrated['side'][0]['giver'],old['side'][0]['giver'])
        self.p['version']=1
        self.p['audio']['martin.all.1']='vo/moje.wav'
        self.p['audio']['martin.none.1']='vo/stara.wav'
        d=compile_project(self.p)
        self.assertEqual(d['audio']['martin.all.1'],'vo/moje.wav')
        self.assertNotIn('martin.none.1',d['audio'])
        self.assertIn('martin.none.1',self.p['audio'])
    def test_duplicate(self):
        self.p['side'][1]['id']='S01'
        with self.assertRaises(ValueError):compile_project(self.p)
    def test_immutable(self):
        line=next(l for s in load(src/'quest.json').values() for l in s['lines'] if l.get('page'))
        self.p['texts']={line['id']:'Přepis citátu'}
        with self.assertRaises(ValueError):compile_project(self.p)
