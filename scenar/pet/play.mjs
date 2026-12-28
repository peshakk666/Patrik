import {initial,view,step,save,restore} from './engine.mjs';
import {createInterface} from 'node:readline/promises';
import {readFileSync,writeFileSync,existsSync,renameSync} from 'node:fs';
const path='patrik-save.json',rl=createInterface({input:process.stdin,output:process.stdout});
let s=existsSync(path)?restore(readFileSync(path,'utf8')):initial();
const lines=rl[Symbol.asyncIterator]();
try{
 while(true){
 const v=view(s);
 console.log('\n'+v.place+'   '+v.flames+'/5   '+v.goal);
 for(const l of v.lines)console.log(l.speaker+' — '+l.text+(l.page?' (ELOHIM, s. '+l.page+')':''));
 if(v.complete)break;
 v.choices.forEach((c,i)=>console.log((i+1)+'. '+c.label));
 process.stdout.write('Volba (q = konec) > '); const line=await lines.next(); if(line.done) break; const input=line.value.trim();
 if(input==='q')break;
 const c=v.choices[Number(input)-1];if(!c)continue;
 s=step(s,c.id,v.place,v.revision);
 writeFileSync(path+'.tmp',save(s));renameSync(path+'.tmp',path);
 }
}finally{rl.close()}
