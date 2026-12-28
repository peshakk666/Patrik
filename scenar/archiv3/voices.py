"""Build the recording manifest. IDs follow immutable story nodes, never text hashes."""
from pathlib import Path
import json,re,sys,unicodedata,csv
from collections import defaultdict
BASE=Path(__file__).resolve().parents[1]
G=BASE/'game'
def read(p):return json.loads((G/(p+'.json')).read_text(encoding="utf-8"))
def slug(text):return re.sub('[^a-z0-9]+','-',unicodedata.normalize("NFKD",text.lower()).encode('ascii','ignore').decode()).strip('-')
lines={}
def add(id,person,text,feel="",note="",style="",needs="",next_=""):
    if not text or not isinstance(text,str):return
    assert id not in lines,id
    lines[id]=dict(id=id,dialog=id.split('.')[0],actor=slug(person),name=person,text=text,emotion=feel or ("zvědavost" if text.endswith("?") else "klid"),style=style or ("civilní, bez patosu" if person=="Patrik" else "důvěrný, pomalejší"),scene=scene,note=note,audio=id+'.wav',status='čeká na záznam',condition=needs,link=str(next_))
def paths(key,person,rows):
    for i,row in enumerate(rows):
        for j,t in enumerate(row):add(f"{key}.p{i}.{j}",person if j%2 else "Patrik",t,needs=f"větev {i+1}")
scene="Trosky • první setkání"
d=read('echo/story')
for k,v in d.items():
    if k=='villagers':continue
    if k!='questions':add('ohen.'+k,'Jan',v[0])
    for j,(text,to) in enumerate(v if k=='questions' else v[1]):add(f'ohen.{k}.ask{j}','Patrik',text,next_=to)
book=read('flames/plameny')
for i,t in enumerate(book['trials']):
    scene="Plamen "+str(i+1)+" • "+t['name'];key='plamen.'+t['id']
    add(key+'.start','Jan',t['jan']['start'])
    paths(key,'Jan',t['jan']['paths'])
    add(key+'.goal','Jan',t['question'])
    add(key+'.find','Vypravěč',t['item']['find'])
    add(key+'.scene','Vypravěč',t['scene'])
    for v in t["voices"]:
        k='hlas.'+v["id"]
        for field in ("life","before","after","return_line"):add(k+'.'+field,v['name'],v.get(field),"vzpomínka",v['role'])
        for field in ("quote","extra"):add(k+'.'+field,v['name'],v[field]['text'],"zamyšlení","ELOHIM, s. "+str(v[field]["page"]))
        paths(k,v['name'],v['paths'])
    for j,ch in enumerate(t['choices']):
        add(f'{key}.effect{j}','Vypravěč',ch['effect'])
        add(f'{key}.reflect{j}','Jan',ch['reflection'])
    add(key+'.lesson','Jan',t['lesson'])
    add(key+'.answer','Patrik',t['answer'])
scene="Jan • poslední myšlenka"
add('plamen.end','Jan',book['guide']['ending']['text'])
scene="Martin • pochybnost"
add('martin.intro','Martin',book['martin']['intro'])
paths('martin','Martin',book['martin']['paths'])
scene="Martin • třetí tón"
for i,t in enumerate(re.findall(r'"([^"\n]{16,})"',(G/'pilgrimage/tracker.gd').read_text(encoding='utf8').split('func martin():')[1].split('func leaves():')[0])):
    if t.startswith(('Martin   ','Třetí tón','res://','Pokračovat','Uložit vzpomínku','Martin uložil','Martin zapískal')):continue
    add(f'ton.s{i}',"Patrik" if t.startswith(('Beru','Nech si','Přidáme')) else ('Vypravěč' if t.startswith(('Ve větru','Křišťál','Ametyst')) else "Martin"),t.replace('\\n','\n'),'stesk')
p=read('flames/pout')
for i,v in enumerate(p['quests']):
    scene="Pero "+str(i+1)+" • "+v['name']
    add(f'pero.{i}.start','Strážce úsvitu',v['start'])
    add(f'pero.{i}.scene','Vypravěč',v['scene'])
    for j in range(2):
        add(f'pero.{i}.result{j}','Patrik',v['results'][j])
        add(f'pero.{i}.answer{j}','Strážce úsvitu',v['reply'][j])
scene="Pouť peří • poslední zakokrhání"
for j,t in enumerate(re.findall(r'"([^"\n]+)"',(G/'pilgrimage/journey.gd').read_text(encoding="utf8").split('func ending():')[1])):
    if t.startswith(('Čtyři pera','Takže jsem','Mohl.')):add(f'pero.end{j}',"Patrik" if t.startswith("Takže") else "Strážce úsvitu",t)
for i,e in enumerate(p["echoes"]):
    for j,s in enumerate(e):add(f'ozvena.{i}.{j}','Patrik',s)
scene="Obce • poutníci"
for i,(person,line) in enumerate(d['villagers']):add(f'ves.role{i}',person,line)
v=read('npc/dialogs')
for k in ["greeting","familiar"]:add('ves.'+k,'Obyvatel',v[k])
for i,(q,a) in enumerate(v['topics'].items()):paths('ves.t'+str(i),'Obyvatel',[[q,a]])
for i,a in enumerate(v['tasks']):add('ves.q'+str(i),'Obyvatel',a["request"])
for row in v['branches']:
    add('ves.'+row['id'],'Obyvatel',row['text'])
    for i,ans in enumerate(row['answers']):
        add('ves.'+row['id']+str(i),'Patrik',ans['label'])
        add('ves.'+row['id']+str(i)+'r','Obyvatel',ans.get('text'))
s=(G/'npc/procession.gd').read_text(encoding='utf8')
for k in ['LINES','MEMORIES']:
    for i,t in enumerate(json.loads(s.split('const '+k+'=')[1].split('\nconst ')[0])):
        for j,line in enumerate(t if type(t)==list else [t]):
            add(f'duch.{k.lower()}{i}.{j}','Patrik' if k=='MEMORIES' and j!=1 else 'Duch průvodu',line,'stesk')
scene="Platónův kurník • pod zemí"
for k,(person,text,feel,note,to) in read('rpg/coop').items():
    if k=='sun':scene="Platónův kurník • první den"
    add('coop.'+k,person,text,feel,note,'vznešený, s pauzami' if person=='Ornithus' else 'civilní', 'doprovod' if scene.endswith('den') else 'komnata',to)
if __name__=="__main__":
    from recording_pdf import export
    from ohniste import extend,publish
    extend(lines,add)
    if len(sys.argv)>1:
        path=Path(sys.argv[1])
        custom=json.loads(path.read_text(encoding="utf-8-sig"))
        for k,r in custom.get("edits",custom).items():
            if k in lines and isinstance(r,dict):
                for key in ("text","emotion","style","note","policy"):
                    if key in r and not (key=='text' and lines[k]['kind'] in ('výrok','esej')):lines[k][key]=r[key]
        for k,row in lines.items():
            if row["previous"] in lines:row["context"]=lines[row["previous"]]["text"]
            found=[p.name for p in path.parent.glob(k+".*") if p.stem==k and p.suffix.lower() in (".mp3",".wav",".ogg")]
            if found:
                row["status"]="na disku" if len(found)==1 else "více nahrávek"
                row["audio"]=", ".join(sorted(found))
    else:(G/'rpg/lines.json').write_text(json.dumps(lines,ensure_ascii=False,indent=1),encoding='utf8')
    def order(k):
        for i,prefix in enumerate(['ohen.','hlas.jan.prolog','kruh.','list.','hlas.jan.','plamen.vjem','hlas.vjem','plamen.otazka','martin.','ton.','hlas.otazka','plamen.soucit','hlas.soucit','plamen.cin','hlas.cin','plamen.ted','hlas.ted','plamen.end','cesta.','pero.','ozvena.','coop.']):
            if k.startswith(prefix):return i
        return 99
    coop_order='meet wall proof ask split doubt test lamp hand wing door choice stay edge will resolve sun horizon lesson promise flight'.split()
    def step(k):
        if k.startswith('coop.'):return coop_order.index(k.split('.')[1])
        if k.startswith('list.'):return int(lines[k]['page'])
        if k.startswith('pero.') and k.split('.')[1].isdigit():
            return 10*int(k.split('.')[1])+ 'start scene discovery0 discovery1 result0 answer0 result1 answer1 objection second'.split().index(k.split('.')[2])
        return 99
    lines={k:lines[k] for k in sorted(lines,key=lambda k:(order(k),step(k)))}
    export(lines,BASE/'Dabing')
    publish(lines)
