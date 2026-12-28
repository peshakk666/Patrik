"""One catalogue for Godot, the rehearsal page and the recording booth."""
import json,re,csv
from pathlib import Path
BASE=Path(__file__).resolve().parents[1]
G=BASE/'game/flames'
S=BASE/'scenar'
O=BASE/'Dabing'
def read(p):return json.loads(p.read_text(encoding="utf-8-sig"))
def write(p,d):p.write_text(json.dumps(d,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
def table(p,rows):
 with p.open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=rows[0],delimiter=';')
  w.writeheader();w.writerows(rows)
def extend(lines,add):
 refs=read(G/'prameny.json')
 book=read(G/'plameny.json')
 song=read(G/'pout.json')
 roles={'jan':'Jan','patrik':'Patrik'}
 graph={}
 groups=['Jan a oheň','Kdo se ptá','Svět pod hvězdami','Elohim a ticho','Svoboda a blízkost','Život a odchod']
 conditions={'dawn':'Svítání','night':'Měsíční nebo magická noc','rain':'Vzpomínka na déšť','sky':'Rozhovor o hvězdách','silence':'U ohně po delším tichu','away':'Po více než třech minutách v krajině','martin':'Po setkání s Martinem','feathers':'Po čtvrtém peru','water':'Po úpravě náhonu','trust':'Po čtyřech tématech','alive':'Téma života a dva plameny','hen':'Po návratu z kurníku a rozloučení s Ornithus','return':'Další návštěva'}
 def line(k,person,text,scene,ref,note,feel='soustředění',when='U ohně',prev='',to=''):
  add(k,person,text,feel,note,'důvěrně' if person=='Jan' else 'civilně',when,to)
  lines[k].update(scene=scene,ref=ref,previous=prev)
 for block in (S/'ohniste.txt').read_text(encoding='utf8').strip().split('\n\n'):
  data=block.splitlines()
  key,cat,ref,title,note=data[0].split('|')
  assert key not in graph and ref in refs
  pre='kruh.'+key
  scene=groups[int(cat)]+' • '+title
  t=graph[key]=dict(id=key,group=int(cat),title=title,ref=ref,spoken=key in ('mysl','realita','jmeno','hvezdy','maly','cas','prazdno','svoboda','zidle','smrt'),ask=pre+'.ask',open=pre+'.open',edges={})
  line(t['ask'],'Patrik',title,scene,ref,'Zvolíš si téma, Jan tě k němu nenutí.','zájem','Volba tématu','',t['open'])
  line(t['open'],'Jan',data[1],scene,ref,note,'vzpomínka','Po otázce',t['ask'])
  prior=None
  for i,s in enumerate(data[2:]):
   depth=s.startswith('>'); op=s.startswith('!')
   q,a=s.lstrip('>!').split('|')
   stem=pre+'.'+('proti' if op else ('dal' if depth else str(i)))
   parent=prior if depth else t['open']
   k=stem+'.p';r=stem+'.j'
   line(k,'Patrik',q,scene,ref,'Oprav ho, i když ho máš rád.' if op else ('Navazuj na poslední slova, nespěchej.' if depth else 'Reaguj na to, co právě řekl. Zachovej vlastní zkušenost.'),'námitka' if op else 'zvědavost' if i<2 else 'důvěra','Hráč vybere tuto odpověď',parent,r)
   line(r,'Jan',a,scene,ref,'Dopřej námitce čas. Uznat omyl tě něco stojí.' if op else note,'překvapení' if op else 'ztišení' if depth else 'blízkost','Po Patrikově volbě',k)
   if parent==t['open'] and t['spoken']:
    lines[k]['cue']=refs[ref]['text']
   prior=r
   t['edges'].setdefault(parent,[]).append([k,r])
  for n in [t['open']]+[r for edges in t['edges'].values() for _,r in edges]:
   lines[n]['link']='|'.join([k for k,_ in t['edges'].get(n,[])]+['list.'+ref,t['open'],'@mlcet','@odejit'])
 for k,d in refs.items():
  line('list.'+k,'Jan',d['text'],'Listy • '+d['chapter'],k,'Přečti ze zápisníku bez důrazu na autoritu. '+d['context'],'zahloubání','Otevřený list nebo úvod kapitoly','','@zpět')
 for s in (S/'ozveny.txt').read_text(encoding='utf8').splitlines():
  k,who,ref,text,note=s.split('|')
  line('hlas.jan.'+k,who,text,'U ohně • '+conditions.get(k,'Setkání na cestě'),ref,note,'pobavení' if k in ['night','return','stepback'] else 'ztišení',conditions.get(k,note))
 for i,t in enumerate(book['trials']):
  base='plamen.'+t['id']
  for k,v in lines.items():
   if k.startswith(base+'.'):
    v['scene']=t['title']+' • '+t['name'];v['ref']=t['citation']
    v['condition']=('Po rozhodnutí '+k[-1] if '.reflect' in k or '.effect' in k else 'Plamen '+str(i+1)+' • '+t['idea'])
  for j in range(2):
   a=base+f'.p{j}.0';b=base+f'.p{j}.1'
   lines[a].update(previous=base+'.start',link=b)
   lines[b].update(previous=a,link='list.'+t['citation']+'|'+base+'.goal')
   lines[base+f'.effect{j}'].update(previous=base+'.scene',link=base+f'.reflect{j}',note=t['choices'][j]['action'])
   lines[base+f'.reflect{j}'].update(previous=base+f'.effect{j}',link=base+'.lesson')
  lines[base+'.goal']['link']=base+'.find'
  lines[base+'.find']['link']='@průzkum|'+base+'.scene'
  lines[base+'.scene']['link']=base+'.effect0|'+base+'.effect1'
  lines[base+'.start']['link']='|'.join([base+f'.p{j}.0' for j in range(2)])
  lines[base+'.lesson']['link']=base+'.answer|@vlastní|@mlčet'
  line(base+'.reading','Jan',t['reading']['jan'],t['title']+' • Návrat',t['citation'],'Vyprávěj s odstupem.','vzpomínka','Po uzavření plamene')
  for v in t['voices']:
   for field in ('quote','extra'):
    record=lines['hlas.'+v['id']+'.'+field]
    matches=[r for r,d in refs.items() if d['text']==record['text'] and d['page']==v[field]['page']]
    if matches:record['ref']=matches[0]
 for i,q in enumerate(song['quests']):
  stem='pero.'+str(i)+'.'
  for field,role in [('objection','Patrik'),('second','Strážce úsvitu'),('discovery0','Patrik'),('discovery1','Patrik')]:
   text=q['discovery'][int(field[-1])] if field.startswith('discovery') else q[field]
   line(stem+field,role,text,'Pouť peří • '+q['name'],'s'+str(i*2+1),q['probe'],'rozpaky' if role=='Patrik' else 'něha','Pero '+str(i+1))
  lines[stem+'start']['link']=stem+'scene'
  lines[stem+'scene']['link']=stem+'discovery0|'+stem+'discovery1'
  for j in range(2):
   lines[stem+'discovery'+str(j)]['link']=stem+'result0|'+stem+'result1'
   lines[stem+'result'+str(j)]['link']=stem+'answer'+str(j)
   lines[stem+'answer'+str(j)]['link']=stem+'objection'
  lines[stem+'objection']['link']=stem+'second'
 walks=read(S/'vypravy.json')
 for key,name,ref,hint,reward in walks:
  line('cesta.'+key,'Jan',reward,'Výprava • '+name,ref,'Poslouchej, co přinesl z výpravy.','radost',hint)
 for k,d in read(G.parent/'rpg/coop.json').items():
  lines['coop.'+k]['link']='|'.join('coop.'+x if x not in ('unlock','sky') else '@'+x for x in (d[4] if isinstance(d[4],dict) else [d[4]]))
  part=k in ('sun','horizon','lesson','promise','flight')
  lines['coop.'+k].update(condition='Na světle po doprovodu' if part else 'Ornithus v jeskyni',scene='Platónův kurník • '+('první den' if part else 'komnata'))
 root='hlas.jan.'
 conditions.update(repaired='Po opravě v sadu',duet='Čtyři pera a Čtvrtý svazek',prologue='První návštěva bez plamene',end='Pátý plamen a vlastní odpověď')
 def route(a,bs):
  lines[root+a]['link']='|'.join(root+b for b in bs.split())
 for a,bs in {'prolog':'firststep unsure','firststep':'stepback','unsure':'grain','alive':'aliveA aliveB','aliveA':'aliveRA','aliveB':'aliveRB','hen':'coop','coop':'margin','margin':'thread window','page4':'thread window','thread':'threadJ','window':'windowJ','page':'offer lost space','offer':'refuse','lost':'lostR','refuse':'space','space':'letter','after':'echo','binah':'chochma'}.items():route(a,bs)
 for start,follow in [('lamps','crossing'),('screen','desk'),('desk','chalk')]:
  route(start,follow)
  for fragment in (start,follow):
   lines[root+fragment].update(scene='Pouť a čtvrtý svazek',condition=conditions['duet']+' • '+('lucerny' if start=='lamps' else 'deska'))
 for k in ['door','wing','lamp','stay','edge']:
  route(k,'hen')
  lines[root+k]['condition']='Po rozloučení s Ornithus • '+k
 for k in ('page4','thread','window','threadJ','windowJ'):
  lines[root+k].update(scene='Platónův kurník • čtvrtý svazek',condition='Po návratu do prázdné komnaty' if k=='page4' else 'Doslov • '+k)
 lines[root+'echo']['link']='plamen.end'
 for i,q in enumerate(song['quests']):
  for n in range(2):
   num=f'{i}{n}'
   route('p'+num,'j'+num)
   for ch in 'pj':
    lines[root+ch+num].update(scene='Návrat k ohni • '+q['name'],condition=q['actions'][n])
   lines[root+'p'+num]['previous']=f'pero.{i}.answer{n}'
 for k,v in lines.items():
  if k.startswith('ohen.') and v['link']:
   dest='ohen.'+v['link']
   v['link']=dest if dest in lines else '@'+v['link']
   base=k.split('.ask')[0]
   if base in lines and base!=k:
    lines[base]['link']='|'.join(x for x in lines if x.startswith(base+'.ask'))
  if k.startswith('hlas.') and '.p' in k and k.endswith('.0') and k[:-1]+'1' in lines:v['link']=k[:-1]+'1'
  if k.startswith('pero.') and k.split('.')[1].isdigit():
   i=int(k.split('.')[1])
   if not k.startswith(f'pero.{i}.start'):v['ref']='s'+str(i*2+1)
   else:v['ref']='s'+str(i*2)
   v['scene']='Pero '+str(i+1)+' • '+song['quests'][i]['name']
  if k.startswith('ozvena.'):v['ref']='s'+str(int(song['links'][int(k.split('.')[1])])*2+1)
 for k,v in lines.items():
  for dest in v['link'].split('|'):
   if dest in lines and not lines[dest].get('previous'):lines[dest]['previous']=k
 for k,v in lines.items():
  ref=v.get('ref','')
  if k=='plamen.end':ref='q38'
  if k.startswith('hlas.jan.') and k[9:] in ('page4','thread','window','threadJ','windowJ','hen','door','lamp','wing','edge','stay','margin','coop'):
   if not v['scene'].startswith('Platónův'):v['scene']='U ohně • Ornithus'
  if k=='hlas.jan.repaired':v['condition']=conditions['repaired']
  if k.startswith('pero.') and not ref:ref='s'+str(int(k.split('.')[1])*2+1) if k.split('.')[1].isdigit() else 's7'
  r=refs.get(ref,{})
  if ref and ref.startswith('s'):source='In Nomine Patrik • '+song['songs'][int(ref[1:])][0]
  elif r:source='ELOHIM • '+r['chapter']
  elif k.startswith('coop.'):source='Platónův kurník • herní fikce'
  else:source='Patrik II • původní hra'
  prev=v.get('previous','')
  v.update(ref=ref,source=source,page=r.get('page',''),kind=r['kind'] if r and r['text']==v['text'] else 'herní dialog',previous=prev,context=lines[prev]['text'] if prev in lines else v['scene'],tempo='volné, s nádechem' if v['name']=='Jan' else 'hovorové',intonation='tázavě, dát prostor odpovědi' if v['text'].endswith('?') else 'ztlumit závěr' if v['name']=='Jan' else 'přirozeně doznít')
  if 'cue' in v:v['context']+='   /   '+v.pop('cue')
  if k.startswith('kruh.') and v['name']=='Patrik':
   if v['text'].startswith(('Já někdy','Bojím','Nechci','Třeba jsem','Nejdřív mě')):v.update(emotion='nejistota',tempo='s odmlkou')
   if k.endswith('.proti.p'):v.update(style='přímo, bez posměchu',intonation='pevně, ponech prostor námitce')
  if k.endswith('.proti.j'):v.update(tempo='po odmlce',intonation='bez obranného tónu')
  if not v['condition']:v['condition']=v['scene']
  if not v['note']:v['note']='Vybav si místo. '+v['scene']
  if not v['link']:v['link']='@scéna'
 write(G/'rozhovory.json',dict(groups=groups,topics=graph,conditions=conditions,walks=walks))
def publish(lines):
 old=read(S/'v2.json')
 changes=[dict(id=k,role=v['name'],change='nová' if k not in old else 'změněná',before=old.get(k,{}).get('text',''),text=v['text'],audio=v['audio']) for k,v in lines.items() if v['text']!=old.get(k,{}).get('text')]
 assert set(old)<=set(lines)
 table(O/'zmeny.csv',changes)
 table(O/'nahrat.csv',[{k:v for k,v in lines[c['id']].items()} for c in changes])
 table(O/'vetve.csv',[{k:v[k] for k in ('scene','previous','id','link','condition','ref')} for v in lines.values()])
 d=read(G/'rozhovory.json')
 for key in ['conditions','topics','walks']:write(O/(key+'.json'),d[key])
 write(O/'kapitoly.json',dict(prolog='Než vzniklo slovo',flames=read(G/'plameny.json')['trials'],feathers=read(G/'pout.json')['quests'],hen=read(G.parent/'rpg/coop.json'),epilog='Poslední myšlenka'))
 write(O/'prameny.json',read(G/'prameny.json'))
 template=BASE/'tools/nahled.html'
 if template.exists():
  import base64
  data=dict(**d,lines=lines,quests=read(O/'kapitoly.json'),song=read(G/'pout.json')['songs'])
  img=base64.b64encode((G.parent/'pilgrimage/Dvojice.png').read_bytes()).decode()
  html=template.read_text(encoding='utf8').replace('@@ART@@',img).replace('@@DATA@@',json.dumps(data,ensure_ascii=False).replace('</','<\\/'))
  (O/'Jan.html').write_text(html,encoding='utf8')
 print('Změny',len(changes),'Témata',len(d['topics']))
