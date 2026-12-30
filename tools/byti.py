"""Compile the authored scene registry; preserve the supplied IDs and Czech text."""
import json,re,csv,sys
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]
src=ROOT/'scenar/pet'
game=ROOT/'game'
def load(p):return json.loads(p.read_text(encoding="utf-8-sig"))
def write(p,x):p.write_text(json.dumps(x,ensure_ascii=False,indent=1),encoding='utf-8')
from vazby import compile_project,upgrade
def initial():return load(src/'project.json')
def compile_data(config,pdf=True):
    config=upgrade(config)
    doc=compile_project(config)
    lines={};old=load(ROOT/'scenar/v3.json')
    refs=load(src/'quest.json')
    def add(id,speaker,text,note,sc,k,page='',prev='',link=''):
        assert id not in lines and text.strip()
        lines[id]=dict(id=id,dialog=k,actor=speaker.lower(),name=speaker,text=text,
        emotion={'Jan':'tiché zaujetí','Patrik':'zvědavost','Ornithus':'důstojné zamyšlení','Martin':'hravost'}.get(speaker,'soustředění'),
        style={'Martin':'v rytmu, s prostorem pro odpověď','Jan':'civilně, s důvěrou','Patrik':'s vážnou tváří','Ornithus':'profesorsky, dopřát pochybnosti čas'}.get(speaker,'přirozeně'),
        scene=sc,note=note,audio=doc['audio'][id],status='čeká na záznam',condition=k,link=link,ref='',
        source='ELOHIM • podle scénáře' if page else 'Pět plamenů bytí',page=page,kind='výrok' if page else 'herní dialog',
        previous=prev,context=lines[prev]['text'] if prev else sc,tempo='s odmlkou' if page else 'volné',intonation='tiše uzavřít' if text.endswith('.') else 'nechat doznít')
    assert set(doc['scenes'])==set(refs)
    for k,v in doc['scenes'].items():
        assert v['object'] in doc['objects'] and v['place']==refs[k]['place'] and v['choices']==refs[k]['choices']
        assert v['goal'].strip() and all(x['text'].strip() for x in v['lines'])
        prev=''
        note=v['goal']
        spoken=[x for x in v['lines'] if x['speaker'] not in ['Deník','Režie']]
        for l in v['lines']:
            if l not in spoken:note=l['text'];continue
            i=spoken.index(l)
            if l["id"] in lines:
                assert lines[l["id"]]["text"]==l["text"] and lines[l["id"]]["name"]==l["speaker"]
                prev=l["id"]
                continue
            add(l['id'],l['speaker'],l['text'],note,'%02d   /   %s   ·   %s'%(v['number'],v['chapter'],v['goal']),k,l.get('page',''),prev,spoken[i+1]['id'] if i<len(spoken)-1 else ', '.join(c['to'] for c in v['choices']))
            prev=l['id']
    for i,h in enumerate(doc['hints'],1):add('jan.hint.'+str(i),'Jan',h,'Poutník se vrátil pro radu.','Rady u ohně','Q'+str(i))
    assert len(lines)==200 and set(lines)==set(doc['audio']) and all(x.strip() for x in doc["hints"])
    for k,entry in lines.items():
        uses=doc["uses"].get(k,[])
        entry["used_by"]=", ".join(uses)
        if len(uses)>1:entry["note"]+='  Společná nahrávka pro scény '+', '.join(str(doc['scenes'][key]['number']) for key in uses)+'. Natočte jednou.'
    if pdf:
        from recording_pdf import export
        export(lines,ROOT/'Dabing-V')
    write(game/'byti/project.json',doc)
    allow=('kruh.','list.','cesta.','pero.','ozvena.','ves.','duch.','hlas.jan.')
    for k,x in old.items():
        if not k.startswith(allow) or k=="hlas.jan.doubt":continue
        if k.startswith('hlas.jan.') and not re.fullmatch(r'hlas\.jan\.([pj][0-3][01]|alive(R?[AB])?|dawn|night|rain|sky|silence|away|martin|feathers|return|trust|repaired|page|refuse|space|letter|lostR?|jes|mal|nec)',k):continue
        if k=='ozvena.1.1':x['text']='Pírko v zobáku. Martin čeká na můj úder. Co když se rozhodnu jenom poslouchat?'
        assert k not in lines
        lines[k]=x
    for row in lines.values():
        if row.get('previous') and row['previous'] not in lines:
            row.update(previous='',context=row['scene'])
        if row["link"] and row["id"] in old:
            row["link"]='|'.join(t if t.startswith('@') or t in lines else '@scéna' for t in row["link"].split('|'))
    from ozveny import extend
    extend(lines,ROOT,pdf)
    write(game/'rpg/lines.json',lines)
    import runpy
    pages=runpy.run_path(str(src/'web.py'))['render'](config)
    for name,value in pages.items():
        (ROOT/name).write_text(value,encoding="utf8")
        (src/name).write_text(value,encoding="utf8")
    write(src/'project.json',config)
if __name__=='__main__':compile_data(load(Path(sys.argv[1])) if len(sys.argv)>1 else initial())
