<!doctype html><html lang="cs"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Patrik II · Pět plamenů bytí</title>
<style>
*{box-sizing:border-box}body{margin:0;background:radial-gradient(ellipse at 50% 0,#343327,transparent 58%),#101c1c;color:#f6efdb;min-height:100vh;font:18px/1.53 Georgia,serif}main{max-width:730px;padding:4vh 5vw 6vh;margin:auto}header,footer{display:flex;align-items:center;justify-content:space-between;gap:12px;color:#dab87d;font:13px system-ui}header{letter-spacing:1px;border-bottom:1px solid #625645;padding-bottom:17px}h1{font-size:clamp(26px,5vw,36px);line-height:1.15;margin:14px 0}#where,b{font:600 12px system-ui;letter-spacing:1px;color:#f2bd79;text-transform:uppercase}#where{margin-top:30px;color:#99c5b5}#goal{color:#d5c9b3;font:16px/1.45 system-ui}article{padding:2px 0 8px}b{display:block;margin-bottom:3px}i{color:#b4c9bf}button{cursor:pointer;background:#213632;color:#fff4db;font:16px/1.4 system-ui;border:1px solid #52695e;border-radius:7px;padding:12px 16px;text-align:left}nav button{display:block;width:100%;margin-bottom:8px}button:hover,button:focus-visible{background:#374739;border-color:#ffc378}footer{margin-top:28px;color:#acbdb4}footer button{font-size:13px;background:none;padding:7px 12px}#flames{white-space:nowrap;font-size:19px;color:#ffc581}
</style>
<main><header>PATRIK II · PĚT PLAMENŮ BYTÍ <span id="flames"></span></header>
<div id="where"></div><h1></h1><div id="goal"></div><article aria-live="polite"></article><nav></nav>
<footer><span id="status"></span><button id="restart">Nová hra</button></footer></main>
<script>
/*DATA*/
const $=q=>document.querySelector(q),key='patrik2.plameny.v1';
let state=initial(),available=true;
try{const raw=localStorage.getItem(key);if(raw)state=restore(raw)}catch{available=false}
const places={'trosky.fire':'Trosky · u ohně','zernov.pond':'Žernov · tůň','skaly.kruh':'Skály · kruh','skaly.kurnik':'Skály · kurník','sykorice.sad':'Sýkořice · sad'};
function render(){
 const v=view(state),sc=project.scenes[v.node];
 $('#flames').textContent='◆'.repeat(v.flames)+'◇'.repeat(5-v.flames);
 $('#where').textContent=places[v.place]+'   /   '+(state.visiting?'Janova rada':'Scéna '+sc.number);
 $('h1').textContent=project.main.find(q=>q.id===sc.quest).title;
 $('#goal').textContent=v.goal;
 $('article').replaceChildren();$('nav').replaceChildren();
 for(const l of v.lines){
 const a=document.createElement('p'),d=l.speaker==='Režie',b=document.createElement(d?'i':'b');
 const txt=project.texts?.[l.id]??l.text;b.textContent=d?txt:l.speaker;a.append(b);if(!d)a.append(txt);$('article').append(a)}
 for(const e of v.choices){
 const btn=document.createElement('button');btn.textContent=e.label;
 btn.onclick=()=>{if(v.revision!==state.history.length)return;state=step(state,e.id,v.place,v.revision);render();window.scrollTo(0,0)};$('nav').append(btn)}
 if(available)try{localStorage.setItem(key,save(state))}catch{available=false}
 $('#status').textContent=available?'Postup uložen v tomto prohlížeči':'Automatické ukládání není dostupné';
}
$('#restart').onclick=()=>{if(confirm('Začít od začátku a nahradit uložený postup?')){state=initial();available=true;render()}};
render();
</script></html>
