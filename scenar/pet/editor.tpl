<!doctype html><html lang="cs"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Patrik II | Editor vazeb</title>
<style>body{margin:auto;max-width:980px;background:#f8f6f0;color:#153a33;font:16px/1.5 system-ui;padding:20px}h1,h2{font-family:Georgia}button,input,select,textarea{font:inherit;color:inherit;padding:8px;border:1px solid #b1c6bf;border-radius:6px;max-width:100%;box-sizing:border-box}button{background:#185842;color:white;cursor:pointer;margin:3px}input,textarea{width:100%}section{background:white;border-radius:12px;padding:18px;margin:12px 0}label{display:block;margin:10px 0}small{color:#7b4229}nav{background:#f8f6f0;padding:8px 0;position:sticky;top:0}p{margin:8px 0}hr{border:0;border-top:1px solid #ddd}summary{cursor:pointer}</style>
<h1>Patrik II · Editor vazeb</h1>
<p>Uprav přiřazení a stáhni projekt. Při zavření stránky se neexportované změny ztratí. Před nasazením spusť kontrolu podle START.md.</p>
<details><summary>Načíst dříve uložený project.json</summary><input type=file id=file accept=".json"></details>
<nav id=nav></nav><main id=panel></main>
<script>
/*CONFIG*/;let p=structuredClone(original),tab=0,scene=Object.keys(G)[0];
const index = new Map(Object.values(G).flatMap(v=>v.lines.filter(l=>l.id).map(l=>[l.id,l])));
function resolveLine(l){
 if(!l.ref)return l;
 if(!index.has(l.ref))throw Error(l.ref);
 return index.get(l.ref);
}
const validate=o=>{
 if(o?.version!==2||!Array.isArray(o.side)||!o.bindings||!o.events||!o.audio)throw Error('Chybí struktura projektu verze 2.');
 const done=new Set(original.main.map(q=>q.id)),ids=new Set();
 if(o.bindings['npc.jan']!=='npc.jan'||(o.bindings['npc.honza']&&o.bindings['npc.honza']!=='npc.jan'))throw Error('Honza je Jan.');
 for(const [id,t] of Object.entries(o.texts??{})){
  const l=index.get(id);
  if(!t.trim()||(!l&&!/^jan\.hint\.[1-5]$/.test(id))||(l?.page&&t!==l.text))throw Error('Zkontroluj text '+id);
 }
 for(const [k,v] of Object.entries(G)){
  if(o.goals?.[k]!==undefined&&!o.goals[k].trim())throw Error('Chybí cíl '+k);
  const s=o.scenes[k];
  if(!s||!o.bindings[s.anchor]||s.place!==v.place||s.quest!==original.scenes[k].quest||s.number!==original.scenes[k].number)throw Error(k);
  for(const c of v.choices){
   const id=k+'/'+c.id,evt=o.events[id];
   if(!evt||!o.bindings[evt.target]||evt.type!==original.events[id].type)throw Error(id);
   if(['accept','turnin'].includes(evt.type)&&(o.bindings[evt.target]!=='npc.jan'||o.bindings[s.anchor]!=='npc.jan'))throw Error(id);
  }
 }
 for(const id of Object.keys(original.audio))if(!/^vo\/[^:\\]+\.(wav|mp3|ogg)$/i.test(o.audio[id])||o.audio[id].split('/').some(v=>!v||v==='..'||v==='.'))throw Error(id);
 for(const q of o.side){
  if(!/^S[0-9]{2,}$/.test(q.id)||ids.has(q.id))throw Error('Duplicitní nebo chybějící ID');ids.add(q.id);
  if(!q.enabled)continue;
  if(!q.title.trim()||!q.giver.trim()||!q.place.trim()||!q.steps.length||q.steps.some(x=>![x.target,x.label,x.place].every(t=>t.trim())))throw Error('Neúplný úkol '+q.id);
  if(!['anytime','after'].includes(q.mode)||(q.mode==='after')!==Boolean(q.requires.length)||q.requires.some(x=>!done.has(x)))throw Error('Návaznost '+q.id);
  done.add(q.id);
 }
};
const el=(t,s,parent)=>{const a=document.createElement(t);a.textContent=s;parent.append(a);return a};
const button=(s,f,a=nav)=>el('button',s,a).onclick=f;
function field(a,title,o,k,opts){const l=el('label',title+'  ',a),i=el(opts?'select':'input','',l);if(opts)for(const opt of opts)i.add(new Option(opt,opt));i.value=o[k];i.oninput=()=>o[k]=i.value;return i}
function show(){
 panel.replaceChildren();
 if(tab===0){
 const m=el('select','',panel);for(const [k,v] of Object.entries(G))m.add(new Option(p.scenes[k].number+' · '+k+' — '+v.goal,k));m.value=scene;m.onchange=()=>{scene=m.value;show()};
 const s=p.scenes[scene],v=G[scene],a=el('section','',panel);
 el('small',s.quest+' / '+s.place+' / '+p.main.find(t=>t.id===s.quest).title,a);
 const head=el('h2',p.goals?.[scene]??v.goal,a);
 p.goals??={};p.texts??={};
 const goal=el('input','',a);goal.value=p.goals[scene]??v.goal;goal.oninput=()=>head.textContent=p.goals[scene]=goal.value;
 const keys=Object.keys(p.bindings).filter(k=>!['item.','camera.','fx.','sfx.'].some(n=>k.startsWith(n))&&!Object.values(G).some(v=>v.place===k)),lock=v.choices.some(c=>['accept','turnin'].includes(p.events[scene+'/'+c.id].type));
 field(a,'Začátek scény',s,'anchor',keys).disabled=lock;
 for(const raw of v.lines){const l=resolveLine(raw);el('b',l.speaker+' · '+l.id,a);
 const txt=el('textarea','',a);txt.rows=2;txt.style.width='100%';txt.value=p.texts[l.id]??l.text;txt.readOnly=!!l.page||!!raw.ref;txt.oninput=()=>p.texts[l.id]=txt.value;
 if(l.page)el('small','ELOHIM · s. '+l.page+' · citace uzamčena',a);if(raw.ref)el('small','Společná replika · '+l.id,a)}
 for(const c of v.choices){const b=el('section','',panel),k=scene+'/'+c.id,e=p.events[k];el('b',c.label,b);el('p',k+' · '+e.type,b);el('small','Vyžaduje '+(c.when.join(', ')||'—')+'   /   Zapíše '+(c.add.join(', ')||'—'),b);field(b,'Cíl akce',e,'target',keys).disabled=['accept','turnin'].includes(e.type);button('→ '+c.to,()=>{scene=c.to;show();scrollTo(0,0)},b)}
 }else if(tab===1||tab===2){
 const data=tab===1?p.bindings:p.audio,a=el('section','',panel);el('p',tab===1?'Logický klíč vlevo odpovídá ID objektu v projektu. Jan a Honza jsou jedna postava.':'Cesty k nahrávkám jsou návrh. Zvukové soubory nejsou součástí sady.',a);
 const search=el('input','',a);search.placeholder='Hledat ID nebo cestu';let fields=Object.keys(data).map(k=>field(a,k,data,k));search.oninput=()=>fields.forEach(i=>i.parentElement.hidden=!(i.parentElement.textContent+i.value).toLowerCase().includes(search.value.toLowerCase()))
 }else{
 el('p','Vyplň skutečná ID z mapy. Každý krok má vlastní lokaci, cíl a popis. Po posledním kroku se hráč vrátí za zadavatelem. Závislost může vést na Q0 až Q6 nebo dřívější aktivní S úkol.',panel);
 for(const q of p.side){const a=el('section','',panel);el('h2',q.id,a);const z=el('input','',a);z.type='checkbox';z.style.width='auto';z.checked=q.enabled;z.onchange=()=>q.enabled=z.checked;el('span',' Aktivní',a);
 for(const [k,t] of [['title','Název'],['giver','Zadavatel'],['place','Místo']])field(a,t,q,k);
 const mode=field(a,'anytime = kdykoliv, after = po splnění',q,'mode',['anytime','after']);mode.onchange=()=>{q.mode=mode.value;if(q.mode==='anytime')q.requires=[];show()};
 if(q.mode==='after'){const i=field(a,'Požadovaná ID oddělená čárkou',{x:q.requires.join(',')},'x');i.oninput=()=>q.requires=i.value.split(',').map(s=>s.trim()).filter(Boolean)}
 q.steps.forEach((s,j)=>{el('hr','',a);el('b','Krok '+(j+1),a);for(const k of ['label','place','target'])field(a,({label:'Popis',place:'Místo',target:'Cíl'})[k],s,k);button('Odebrat krok',()=>{q.steps.splice(j,1);show()},a)});
 button('Přidat krok',()=>{q.steps.push({label:'',place:'',target:''});show()},a)}
 button('Nová šablona',()=>{p.side.push({enabled:false,title:'',giver:'',place:'',steps:[],requires:[],mode:'anytime',id:'S'+String(p.side.length+1).padStart(2,'0')});show()},panel)
 }}
;['Scény','Objekty','Dabing','Vedlejší úkoly'].forEach((t,i)=>button(t,()=>{tab=i;show()}))
button('Uložit JSON',()=>{try{validate(p)}catch(err){alert(err.message);return}const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(p,null,2)],{type:'application/json'}));a.download='project.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),1000)})
file.onchange=async()=>{const old=p;try{const d=JSON.parse(await file.files[0].text());if(d.version===1){if(d.objects)throw Error('Pro starší projekt IV použij převod nástrojem tools/byti.py.');d.version=2}for(const id of Object.keys(aliases))delete d.audio[id];validate(d);p=d;show()}catch(e){p=old;show();alert('Projekt se nepodařilo načíst. '+e.message)}};show()
</script></html>
