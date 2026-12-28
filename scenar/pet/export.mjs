import {writeFileSync} from 'node:fs';
import {hints,resolveLine} from './engine.mjs';
import graph from './quest.json' with {type:'json'};
import p from './project.json' with {type:'json'};
const csv=[['ID','Postava','Replika','ELOHIM strana']];
let md='# Patrik II • Pět plamenů bytí\n\nScénář po herních uzlech. U voleb jsou uvedeny cílové scény. Znak ! znamená, že podmínka nesmí platit.\n\n';
let count=0;
for(const [id,v] of Object.entries(graph)){
 md+='## '+id+' · '+v.place+'\n\n**'+(p.goals?.[id]??v.goal)+'**\n\n';
 for(const l of v.lines){
  if(!l.ref&&!l.page)l.text=p.texts?.[l.id]??l.text;
  if(l.ref){resolveLine(l);if(l===v.lines.find(x=>x.ref))md+='Společné pokračování od repliky '+l.ref+' včetně až po poslední repliku dané scény.\n\n';continue}
  if(!['Režie','Deník'].includes(l.speaker))csv.push([l.id,l.speaker,l.text,l.page??'']);
  md+=(l.speaker==='Režie'?'*'+l.text+'*':'**'+l.speaker+'**  '+l.text)+(l.page?'  *(ELOHIM, s. '+l.page+')*':'')+'\n\n';
 }
 for(const e of v.choices){md+='- '+e.label+' → '+e.to+(e.when.length?'  [ '+e.when.join(', ')+' ]':'')+'\n';count++}
 md+='\n';
}
md+='## Rady u ohně\n\n';
hints.forEach((s,i)=>{s=p.texts?.['jan.hint.'+(i+1)]??s;csv.push(['jan.hint.'+(i+1),'Jan',s,'']);md+=(i+1)+'. '+s+'\n'});
writeFileSync('SCENAR.md',md);
writeFileSync('dabing.csv','\uFEFF'+csv.map(r=>r.map(t=>'"'+String(t).replaceAll('"','""')+'"').join(';')).join('\r\n')+'\r\n');
console.log(csv.length-1,'replik',count,'voleb');
