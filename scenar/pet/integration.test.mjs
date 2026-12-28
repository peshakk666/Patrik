import assert from 'node:assert/strict';
import {create} from './runtime.mjs';
import defaults from './defaults.json' with {type:'json'};
import {initial,save} from './engine.mjs';
const main=create(defaults);
assert.equal(main.screen(main.start()).journal.length,7);
assert.equal(main.decode(save(initial())).main.node,'ohen.intro');
const sample=structuredClone(defaults);
sample.side=Array.from({length:3},(_,i)=>({
 id:'S0'+(i+1),title:'Pouze test '+i,enabled:true,giver:'npc.jan',place:'trosky.fire',
 mode:i?'after':'anytime',requires:[[],['S01','Q0'],['S02','Q6']][i],
 steps:[{place:'skaly.kruh',target:'rock.crack',label:'Prohlédnout průrvu'}]
}));
for(const bad of [p=>p.side[1].requires=['S03'],p=>p.events['plamen.vnimani/accept1'].target='npc.martin',p=>p.bindings['npc.jan']='npc.honza',p=>delete p.audio['jan.hint.1']]){
 const c=structuredClone(sample);bad(c);assert.throws(()=>create(c));
}
const api=create(sample);
let state=api.start();
const ui=()=>api.screen(state);
const phase=id=>ui().journal.find(q=>q.id===id).status;
let once=new Set();
function use(id){
 const v=ui(),e=v.choices.find(e=>e.id===id);
 assert(e,id);
 assert.deepEqual(v,ui());
 const msg={...e,revision:v.revision},old=state;
 for(const k of ['id','place','target','type','revision'])assert.throws(()=>api.apply(state,{...msg,[k]:'wrong'}));
 const result=api.apply(state,msg);state=result.state;
 if(e.type==='side')assert.deepEqual(result.lines,[]);
 for(const key of result.completed){assert(!once.has(key));once.add(key)}
 assert.throws(()=>api.apply(old,msg));assert.throws(()=>api.apply(state,msg));
 const prior=state,serial=api.encode(state);
 state=api.decode(serial);
 assert.throws(()=>api.apply(prior,{...ui().choices[0],revision:prior.revision}));
 assert.deepEqual(api.screen(prior),{...ui(),revision:prior.revision});
 return result;
}
assert.equal(phase('S02'),'locked');
use('S01/-1');
const invalid=structuredClone(sample);invalid.side[0].steps[0].target='rock.quartz';
assert.throws(()=>create(invalid).decode(api.encode(state)));
use('S01/0');assert.equal(phase('S01'),'turnin');use('S01/1');
assert.equal(phase('S02'),'locked');
let hint=false,steps=0;
while(!ui().complete){
 assert(++steps<120);
 const v=ui(),key=v.node;
 if(key==='voda.binah'&&!hint){
  hint=true;assert.equal(phase('S02'),'available');use('S02/-1');
  for(let n=0;n<2;n++){
   assert.equal(use(key+'/hint').lines[0].id,'jan.hint.1');
   assert.equal(ui().anchor,'npc.jan');assert.equal(ui().place,'trosky.fire');
   assert.deepEqual(use(key+'/resume').lines,[]);
  }
  continue;
 }
 const list=v.choices.filter(x=>x.type!=='side'&&x.type!=='hint');
 if(list[0].type==='turnin')assert.equal(phase(v.journal.find(x=>x.status==='turnin').id),'turnin');
 for(const line of v.lines)if(!['Režie','Deník'].includes(line.speaker))assert.equal(line.audio,'vo/'+line.id+'.wav');
 use(list[0].id);
}
assert.equal(ui().node,'world.free');
assert.equal(phase('S02'),'active');assert.equal(phase('S03'),'locked');
use('S02/0');use('S02/1');use('S03/-1');use('S03/0');use('S03/1');
assert.equal(once.size,10);assert.equal(ui().choices.length,0);
assert(ui().journal.every(q=>q.status==='done'));
console.log('OK · Q0–Q6 a tři dočasné úkoly, obnova, rady, revize, odměny, volná hra');
