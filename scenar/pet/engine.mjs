import graph from './quest.json' with {type:'json'};
const index = new Map(Object.values(graph).flatMap(v=>v.lines.filter(l=>l.id).map(l=>[l.id,l])));
function resolveLine(l){
 if(!l.ref)return l;
 if(!index.has(l.ref))throw Error(l.ref);
 return index.get(l.ref);
}

const fire='trosky.fire';
const hints=[
'Podívej se týmž hledítkem od vrby, z brodu i z kamene. Pak je odlož.',
'Zkus s Martinem jednu cestu až do konce. Když zbude čas, vyzkoušejte i zbývající dvě. U pukliny se rozhodnete odejít.',
'Šestá doba uvolní páčku. Až otevřeš, počkej také na odpověď té, která má projít.',
'Z prahu je vidět voda, pod listím je slyšet. A sousedům nejlíp porozumíš, když s nimi projdeš cestu.',
'Nikam nespěchám. Můžeš si přisednout.'
];
const initial=()=>({version:1,node:'ohen.intro',flags:[],seen:[],history:[],visiting:false});
function choices(s){
 const has=k=>k==='all'?['matter','silence','free'].every(f=>s.flags.includes(f)):s.flags.includes(k);
 return graph[s.node].choices.filter(e=>e.when.every(k=>k.startsWith('!')?!has(k.slice(1)):has(k)));
}
function view(s){
 const v=graph[s.node],f=s.flags,flames=f.filter(k=>/^f[1-5]$/.test(k)).length;
 const out={node:s.node,revision:s.history.length,flames,place:v.place,goal:v.goal,lines:s.seen.includes(s.node)?[]:v.lines.map(resolveLine),choices:choices(s).map(({id,label})=>({id,label})),complete:f.includes('witness'),
 world:{gate:f.includes('gate'),openExit:f.includes('proof'),ornithus:f.includes('outside')?'outside':f.includes('stay')?'inside':'undecided',solution:['ration','open','garden','council'].find(x=>f.includes(x))??null,seed:!f.includes('seed')?'none':['plant','send','gift'].find(x=>f.includes(x))??'held',abilities:['observation','listening','understanding','creation'].slice(0,flames)}};
 if(s.visiting)Object.assign(out,{place:fire,lines:[{id:'jan.hint.'+(flames+1),speaker:'Jan',text:hints[flames]}],choices:[{id:'resume',label:'Pokračovat v rozdělaném úkolu'}]});
 else if(v.place!==fire)out.choices.push({id:'hint',label:'Vrátit se k ohni pro radu'});
 return structuredClone(out);
}
function step(s,id,place,revision){
 const v=view(s);
 if(place!==v.place||revision!==v.revision||!v.choices.some(c=>c.id===id))throw Error('Neplatná volba, místo nebo verze stavu');
 const next={...s,seen:s.visiting||s.seen.includes(s.node)?s.seen:[...s.seen,s.node],history:[...s.history,id],visiting:id==='hint'};
 if(!['hint','resume'].includes(id)){
  const e=choices(s).find(e=>e.id===id);
  next.node=e.to;next.flags=[...new Set([...s.flags,...e.add])];
 }
 return next;
}
const save=s=>JSON.stringify({version:1,paused:s.seen.includes('martin.ticho'),resumed:s.seen.includes(s.node),history:s.history.filter(id=>!['hint','resume'].includes(id)).reduce((a,id)=>{if(id==='stop')a.pop();else a.push(id);return a},[]),visiting:s.visiting});
function restore(raw){
 const data=JSON.parse(raw);
 if(data?.version!==1||!Array.isArray(data.history)||data.history.length>150||typeof data.visiting!=='boolean')throw Error('Neznámé nebo neplatné uložení');
 let s=initial();
 for(const id of data.history){
  if(['hint','resume'].includes(id))throw Error('Poškozená historie');
  s=step(s,id,graph[s.node].place,s.history.length);
 }
 // Úsporná historie vynechává přerušenou meditaci a návštěvu pro radu.
 if(data.paused===true&&(s.node==='martin.volba'||s.seen.includes('martin.volba'))&&!s.seen.includes('martin.ticho'))s.seen.push('martin.ticho');
 if(data.resumed===true&&!s.seen.includes(s.node)&&graph[s.node].place!==fire)s.seen.push(s.node);
 return data.visiting?step(s,'hint',graph[s.node].place,s.history.length):s;
}


export {initial,choices,view,step,save,restore,resolveLine,hints};
