import assert from 'node:assert/strict';
import {resolveLine,initial,view,step,save,restore} from './engine.mjs';
import graph from './quest.json' with {type:'json'};
const go=(s,id)=>step(s,id,view(s).place,s.history.length);
const seen=new Set(),edges=new Set(),ids=new Set();
for(const [k,v] of Object.entries(graph)){
 for(const l of v.lines){if(l.ref){assert.equal(resolveLine(l).id,l.ref);continue}assert(!ids.has(l.id));ids.add(l.id)}
 for(const e of v.choices){assert(graph[e.to]);assert(!edges.has(k+'/'+e.id));edges.add(k+'/'+e.id)}
}
function testPath(order,variant,extra){
 let s=initial(),i=0;
 while(!view(s).complete){
  const v=view(s),k=s.node,cs=v.choices.map(x=>x.id).filter(x=>x!=='hint');
  assert(cs.length&&s.history.length<120,k);
  if(!seen.has(k)){
   assert.deepEqual({...view(restore(save(s))),revision:v.revision},v);
   if(v.place!=='trosky.fire'){
    let h=restore(save(go(s,'hint')));assert.equal(view(h).place,'trosky.fire');assert.equal(go(h,'resume').node,k)
   }
  }
  seen.add(k);
  let id=cs[0];
  if(k==='martin.volba'){
   if(i<order.length)id=order[i++];
   else id=cs.includes('secret')?'secret':cs.includes('after')?'after':'crack';
  } else if(k==='martin.ticho'&&extra){id='stop';extra=false;i--;}
  else if(['voda.hlubina','martin.ticho','martin.hra','martin.navrat','coop.dvere','coop.stin','coop.prah','sad.volba','byti.ticho','byti.volba','elohim.epilog'].includes(k))
   id=cs[(k==='byti.ticho'?Math.floor(variant/2):variant)%(k==='martin.ticho'?2:cs.length)];
  if(/^accept/.test(id)){
   assert.equal(v.place,'trosky.fire');assert.equal(Number(id.slice(-1)),v.flames+1);
   assert.throws(()=>step(s,id,'skaly.kruh',v.revision));
  }
  edges.delete(k+'/'+id);
  const a=go(s,id);
  if(view(a).flames!==v.flames)assert.equal(v.place,'trosky.fire');
  s=a
 }
 seen.add(s.node);assert.equal(view(s).flames,5);assert.equal(s.flags.includes('dance'),order.length===3);
 assert.equal(s.flags.includes('stay'),s.flags.includes('letter'));
 assert(s.flags.includes('checked'));assert.deepEqual(restore(save(s)).flags,s.flags);
 assert.deepEqual(s.history.filter(k=>k.startsWith('accept')),['accept1','accept2','accept3','accept4','accept5']);
 assert.throws(()=>go(s,'welcome'));
}
let runs=0;
function walk(a){
 if(a.length)for(let i=0;i<60;i++){testPath(a,i,i%2);runs++}
 for(const k of ['matter','silence','free'])if(!a.includes(k))walk([...a,k])
}
walk([]);
assert.throws(()=>restore('{"version":1,"history":["welcome"],"visiting":false}'));
assert.throws(()=>step(initial(),'talk','trosky.fire',99));
console.log(runs,'průchodů,',seen.size,'scén, neprošlé volby',Array.from(edges));
assert.equal(seen.size,Object.keys(graph).length);assert.equal(edges.size,0);
