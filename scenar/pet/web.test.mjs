import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {runInNewContext} from 'node:vm';
const html=readFileSync(new URL('Patrik_II_Hrat.html',import.meta.url),'utf8').split('<script>')[1].split('</script>')[0];
class Element {
 children=[];textContent='';
 append(v){this.children.push(v)}
 replaceChildren(){this.children=[]}
}
function browser(storage){
 const elements={},document={querySelector:id=>elements[id]??=new Element(),createElement:()=>new Element()};
 const ctx={document,structuredClone,window:{scrollTo(){}},confirm:()=>true,localStorage:storage};
 runInNewContext(html+'\nglobalThis.current=()=>view(state);globalThis.redraw=render;',ctx);
 return {el:elements,current:ctx.current,redraw:ctx.redraw};
}
let raw;
const store={getItem:()=>raw,setItem:(_,s)=>raw=s};
let b=browser(store);
function click(id){
 const v=b.current(),btn=b.el.nav.children[v.choices.findIndex(e=>e.id===id)];
 assert(btn,v.node+' / '+id);
 btn.onclick();const saved=raw;btn.onclick();assert.equal(raw,saved);
 b.redraw();assert.equal(raw,saved);
}
click('talk');
click('who');
click(b.current().choices[0].id);
assert.equal(b.el.article.children.length,0);
b=browser(store);assert.equal(b.el.article.children.length,0);assert(b.el.nav.children.length);
let n=0,advice=false;
while(!b.current().complete){
 const v=b.current();assert(++n<120);
 if(v.node==='voda.binah'&&!advice){
  click('hint');b=browser(store);assert.equal(b.current().lines[0].id,'jan.hint.1');
  click('resume');assert.equal(b.el.article.children.length,0);advice=true;
 }else click(v.choices[0].id);
}
assert.equal(b.el['#flames'].textContent,'◆◆◆◆◆');
assert.equal(browser(store).current().node,'world.free');
b.el['#restart'].onclick();assert.equal(browser(store).current().node,'ohen.intro');
for(const storage of [{getItem(){throw Error()}},{getItem(){},setItem(){throw Error()}},{getItem:()=>'{',setItem(){throw Error()}}]){
 const t=browser(storage);t.el.nav.children[0].onclick();
 assert.match(t.el['#status'].textContent,/není dostupné/);assert.equal(t.current().node,'ohen.ask');
}
console.log('OK · offline HTML, obousměrné návraty, obnova, staré callbacky, výpadek úložiště, epilog');
