/** Spatial adapter for the reference story. The caller supplies real world events. */
import {initial,view,step,save,restore,resolveLine} from './engine.mjs';
import defaults from './defaults.json' with {type:'json'};
import {isDeepStrictEqual} from 'node:util';
import project from './project.json' with {type:'json'};
import graph from './quest.json' with {type:'json'};
import aliases from './aliases.json' with {type:'json'};
const fail=id=>{throw new Error('Neplatná vazba nebo akce — '+id)};
const speakerSet=new Set(['Režie','Deník']);
const valid=x=>typeof x==='string' && x.trim().length>0;
const signature=q=>JSON.stringify([q.place,q.giver,...q.steps.map(s=>[s.place,s.target])]);
const fire='trosky.fire';
export function create(input=project){
 const p=structuredClone(input),bind=x=>valid(p.bindings[x])?p.bindings[x]:fail(x);
 if(p.version===1){p.version=2;p.side??=[]}
 if(p.version!==2||!Array.isArray(p.side)||!isDeepStrictEqual(p.main,defaults.main))fail('verze');
 for(const [old,id] of Object.entries(aliases))delete p.audio[old];
 if(bind('npc.jan')!=='npc.jan'||(p.bindings['npc.honza']&&bind('npc.honza')!=='npc.jan'))fail('Jan');
 const names=new Set();
 for(const [key,g] of Object.entries(graph)){
  const s=p.scenes[key];
  if(s?.number!==defaults.scenes[key].number||s.place!==g.place||s.quest!==defaults.scenes[key].quest)fail(key);
  bind(s.place);bind(s.anchor);
  for(const c of g.choices){
   const id=key+'/'+c.id, e=p.events[id];names.add(id);
   if(!e||e.type!==defaults.events[id].type)fail(id);
   bind(e.target);
   if(['accept','turnin'].includes(e.type)&&(s.place!==fire||bind(s.anchor)!=='npc.jan'||bind(e.target)!=='npc.jan'))fail(id);
  }
  for(const l of g.lines){
   const line=resolveLine(l);
   if(!speakerSet.has(line.speaker)&&!valid(p.audio[line.id]))fail(line.id);
  }
 }
 if(Object.keys(p.events).length!==names.size||Object.keys(p.scenes).length!==90)fail('počet vazeb');
 for(const id of Object.keys(defaults.audio)){
  const path=p.audio[id];
  if(!valid(path)||!/^vo\/[^:\\]+\.(wav|mp3|ogg)$/i.test(path)||path.split('/').some(v=>!v||v==='..'||v==='.'))fail(id);
 }
 if(Object.keys(p.audio).length!==200)fail('počet nahrávek');
 for(const v of Object.values(graph))for(const l of v.lines){
  if(l.page&&l.id in (p.texts??{})&&p.texts[l.id]!==l.text)fail(l.id);
 }
 const ids=new Set(),available=new Set(p.main.map(q=>q.id)),side=p.side.filter(q=>q.enabled);
 for(const q of p.side){
  if(!/^S\d{2,}$/.test(q.id)||ids.has(q.id)||typeof q.enabled!=='boolean')fail(q.id);
  ids.add(q.id);if(!q.enabled)continue;
  if(![q.giver,q.title,q.place].every(valid)||!q.steps.length||!q.steps.every(x=>[x.target,x.label,x.place].every(valid)))fail(q.id);
  if(!['anytime','after'].includes(q.mode)||!Array.isArray(q.requires)||(q.mode==='after')!==Boolean(q.requires.length)||q.requires.some(k=>!available.has(k)))fail(q.id);
  available.add(q.id);
 }
 let serial=0;
 let current;
 function stamp(main,steps){
  const state={version:2,main,steps,revision:++serial};
  return state;
 }
 const start=()=>current=stamp(initial(),{});
 function journal(state){
  const {main:m,steps}=state,sc=p.scenes[m.node];
  const rows=p.main.map(q=>{
   const n=+q.id.slice(1), done=n===0?sc.quest!=='Q0':n===6?m.flags.includes('witness'):m.flags.includes('f'+n);
   const turning=graph[m.node].choices.some(e=>p.events[m.node+'/'+e.id].type==='turnin');
   const phase=done?'done':sc.quest!==q.id?'locked':turning?'turnin':n>0&&n<6&&!m.flags.includes('q'+n)?'available':'active';
   return {id:q.id,title:q.title,status:phase,goal:q.id===sc.quest?(p.goals?.[m.node]??graph[m.node].goal):''};
  });
  for(const q of side){
   const n=steps[q.id]??-1, unlocked=q.mode==='anytime'||q.requires.every(k=>rows.some(r=>r.id===k&&r.status==='done'));
   const status=!unlocked?'locked':n<0?'available':n===q.steps.length?'turnin':n>q.steps.length?'done':'active';
   rows.push({id:q.id,title:q.title,status,goal:q.steps[n]?.label??(status==='turnin'?'Vrať se k zadavateli.':'')});
  }
  return rows;
 }
 function screen(s){
  const v=view(s.main),k=v.node,m=p.scenes[k],visiting=s.main.visiting,j=journal(s);
  const choices=v.choices.map(c=>{
   const id=k+'/'+c.id;
   const evt=['hint','resume'].includes(c.id)?{target:'npc.jan',type:c.id}:p.events[id];
   return {id,label:c.label,place:bind(evt.type==='hint'||visiting?fire:m.place),target:bind(evt.target),type:evt.type};
  });
  for(const q of side){
   if(['locked','done'].includes(j.find(row=>row.id===q.id).status))continue;
   const n=s.steps[q.id]??-1,item=q.steps[n];
   choices.push({id:q.id+'/'+n,label:item?.label??(n<0?'Přijmout ':'Odevzdat ')+q.title,place:item?.place??q.place,target:item?.target??q.giver,type:'side'});
  }
  const lines=v.lines.map(l=>({...l,text:p.texts?.[l.id]??l.text,audio:p.audio[l.id]??null}));
  return structuredClone({...v,goal:p.goals?.[k]??v.goal,revision:s.revision,journal:j,anchor:bind(visiting?'npc.jan':m.anchor),place:bind(v.place),lines,choices,flags:s.main.flags});
 }
 function apply(state,event){
  if(current!==state||event?.revision!==state.revision)fail('revize');
  const before=screen(state);
  const action=before.choices.find(e=>['id','type','place','target'].every(k=>event[k]===e[k]));
  if(!action)fail(event.id);
  const [key,id]=action.id.split('/');
  let m=state.main;const steps={...state.steps};
  if(action.type==='side')steps[key]=Number(id)+1;
  else m=step(m,id,view(m).place,m.history.length);
  const next=stamp(m,steps),ui=screen(next);
  const completed=ui.journal.filter((r,i)=>r.status==='done'&&before.journal[i].status!=='done').map(r=>r.id);
  current=next;
  return {state:next,completed,lines:action.type==='side'?[]:ui.lines};
 }
 const encode=s=>JSON.stringify({version:2,main:JSON.parse(save(s.main)),steps:s.steps,signatures:Object.fromEntries(side.filter(q=>q.id in s.steps).map(q=>[q.id,signature(q)]))});
 function decode(raw){
  const d=JSON.parse(raw);
  if(d?.version===1)return current=stamp(restore(raw),{});
  if(d?.version!==2||!d.steps||typeof d.steps!=='object'||Array.isArray(d.steps))fail('uložení');
  const state=stamp(restore(JSON.stringify(d.main)),structuredClone(d.steps)),j=journal(state);
  for(const [id,n] of Object.entries(d.steps)){
   const q=side.find(x=>x.id===id);
   if(!q||!Number.isInteger(n)||n<0||n>q.steps.length+1||d.signatures?.[id]!==signature(q)||j.find(x=>x.id===id).status==='locked')fail(id);
  }
  return current=state;
 }
 return {start,screen,apply,encode,decode};
}
