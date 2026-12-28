"""Resolve authored bindings to the physical actors used by Godot."""
from pathlib import Path
import copy, json, re
from collections import defaultdict

src=Path(__file__).resolve().parents[1]/'scenar/pet'
def load(p):return json.loads(p.read_text(encoding="utf-8-sig"))
def require(ok,where):
    if not ok:raise ValueError("Neplatná vazba: "+str(where))

def registry():
    places={}
    for line in (src/'sceny.txt').read_text(encoding='utf8').splitlines():
        no,q,k,place,obj=line.split()
        places[obj]=place
    places.update({'npc.ornithus':'skaly.kurnik','npc.chick':'sykorice.sad','coop.exit':'skaly.kurnik',
                   'fire.echo':'trosky.fire','fire.courier':'trosky.fire','fire.hen':'trosky.fire','fire.soil':'trosky.fire',
                   'coop.threshold':'skaly.kurnik','pond.stone':'zernov.pond','npc.necach':'sykorice.sad'})
    out={}
    for line in (src/'mista.txt').read_text(encoding='utf8').splitlines():
        k,zone,x,z,label=line.split(' ',4)
        require(k not in out,k)
        out[k]=dict(zone=zone,x=float(x),z=float(z),label=label,place=places[k])
    return out

def actor(scene,physical,place):
    if physical=='npc.ornithus':
        if place=='trosky.fire':return 'fire.hen'
        if scene in ('coop.spolu','coop.sama','coop.doma'):return 'coop.threshold'
    if physical=='npc.chick' and place=='trosky.fire':return 'fire.courier'
    if scene=='coop.sun' and physical=='coop.exit':return 'coop.latch'
    return physical

def upgrade(doc):
    base=load(src/'defaults.json')
    if doc.get('version')==1:
        if 'objects' in doc:
            old=load(src.parent/'archiv4/compiled.json')
            require(doc['scenes'].keys()==old['scenes'].keys(),'scény IV')
            for k,v in doc['scenes'].items():
                require(v['choices']==old['scenes'][k]['choices'],k)
                if old['scenes'][k]['goal']!=v['goal']:base.setdefault('goals',{})[k]=v['goal']
                for l,o in zip(v['lines'],old['scenes'][k]['lines'],strict=True):
                    if l!=o and l['id'] not in load(src/'aliases.json'):base.setdefault('texts',{})[l['id']]=l['text']
            base['side']=[]
            for q in doc['side']:
                a=q['after']
                base['side'].append(dict(id=q['id'],title=q['name'],enabled=q['enabled'],mode='after' if a else 'anytime',
                 requires=a,giver=q['giver'],place=registry()[q['giver']]['place'] if q['giver'] else '',
                 steps=[dict(label=x['text'],place=registry()[x['target']]['place'],target=x['target']) for x in q['steps']]))
            for i,h in enumerate(doc['hints'],1):base.setdefault('texts',{})['jan.hint.'+str(i)]=h
            base['positions']={k:x for k,x in doc['objects'].items() if x!=old['objects'][k]}
        else:
            for k in ('events','bindings','scenes','side','main','audio'):
                if k in doc:base[k]=doc[k]
        doc=base
    require(doc.get('version')==2,'verze')
    for key in load(src/'aliases.json'):doc['audio'].pop(key,None)
    return doc

def compile_project(input_doc):
    p=upgrade(copy.deepcopy(input_doc))
    d=load(src/'defaults.json')
    graph=load(src/'quest.json')
    hints=re.findall("'(.*?)'",(src/'engine.mjs').read_text(encoding='utf8').split('const hints=[')[1].split('];')[0])
    objects=registry()
    for k,obj in p.get('positions',{}).items():
        require(k in objects and obj.get('zone',objects[k]['zone'])==objects[k]['zone'],k)
        for key in ('x','z'):
            require(type(obj[key]) in (int,float) and abs(obj[key])<8000,k)
            objects[k][key]=obj[key]
        if 'label' in obj:objects[k]['label']=obj['label']
    for group in ('audio','events','scenes'):require(set(p[group])==set(d[group]),group)
    require(p['main']==d['main'],'hlavní úkoly')
    bindings=p['bindings']
    require(set(bindings)>=set(d['bindings']) and all(isinstance(s,str) and s.strip() for s in bindings.values()),'bindings')
    require(bindings['npc.jan']==bindings.get('npc.honza','npc.jan')=='npc.jan','Jan / Honza')
    for pl in {x['place'] for x in objects.values()}:require(bindings[pl]==pl,pl)
    for k,v in p['audio'].items():
        require(isinstance(v,str) and re.fullmatch(r'vo/(?:[\w .-]+/)*[\w .-]+\.(wav|ogg|mp3)',v,re.I) and not set(v.split('/'))&{'.','..'},k)
    index={l['id']:l for scene in graph.values() for l in scene['lines'] if 'id' in l}
    for key,t in p.get('texts',{}).items():
        require(isinstance(t,str) and t.strip(),key)
        if key in index:
            require(not index[key].get('page') or index[key]['text']==t,key)
            index[key]['text']=t
        elif key.startswith('jan.hint.') and key in p['audio']:hints[int(key[-1])-1]=t
        else:raise ValueError(key)
    events={}; uses=defaultdict(list)
    for k,sc in graph.items():
        meta=p['scenes'][k]
        require(all(meta[x]==d['scenes'][k][x] for x in ('quest','number','place')),k)
        place=sc['place']
        def resolve(key):
            real=actor(k,bindings[key],place)
            require(real in objects and objects[real]['place']==place,(k,key,real))
            require(objects[real]['zone']==objects[actor(k,d['scenes'][k]['anchor'],place)]['zone'],(k,'oblast'))
            return real
        sc.update(number=meta['number'],chapter=meta['quest'],object=resolve(meta['anchor']),anchor=meta['anchor'])
        sc['goal']=p.get('goals',{}).get(k,sc['goal'])
        require(sc['goal'].strip(),k)
        rows=[]
        for raw in sc['lines']:
            line=index[raw['ref']] if 'ref'in raw else raw
            uses[line['id']].append(k)
            rows.append(line)
        sc['lines']=rows
        for e in sc['choices']:
            eid=k+'/'+e['id']
            event=p['events'][eid]
            kind=event['type']
            require(kind==d['events'][eid]['type'],eid)
            target=resolve(event['target'])
            if kind in ('turnin','accept'):require(target==sc['object']=='npc.jan',eid)
            events[eid]=dict(type=kind,target=target,place=place,logical=event['target'])
    side=[];known=set();prior=[q['id'] for q in p['main']]
    for q in p['side']:
        k=q['id']
        require(re.fullmatch(r'S\d{2,}',k) and k not in known and type(q['enabled']) is bool,k)
        known.add(k)
        after=q['requires']
        if q['enabled']:
            require(q['title'].strip() and q['mode'] in ('anytime','after') and isinstance(after,list) and bool(after)==(q['mode']=='after'),k)
            require(all(x in prior for x in after) and q['steps'],k)
            for x in [dict(target=q['giver'],place=q['place'],label=q['title'])]+q['steps']:
                require(x['target'] in objects and objects[x['target']]['place']==x['place'] and x['label'].strip(),(k,x))
            prior.append(k)
        side.append(dict(id=k,name=q['title'],enabled=q['enabled'],mode=q['mode'],giver=q['giver'],place=q['place'],after=after,
                         steps=[dict(target=x['target'],place=x['place'],text=x['label']) for x in q['steps']]))
    return dict(version=2,main=p['main'],bindings=bindings,scenes=graph,events=events,objects=objects,hints=hints,side=side,audio=p['audio'],uses=uses)
