"""Reproduce the two offline pages without a server or a network dependency."""
import json,re
from pathlib import Path
src=Path(__file__).resolve().parent
def read(n):return (src/n).read_text(encoding="utf-8-sig")
def literal(x):return json.dumps(x,ensure_ascii=False,indent=2).replace('<',r'\u003c')
def render(p=None):
    if p is None:p=json.loads(read('project.json'))
    g=json.loads(read('quest.json'))
    engine=read('engine.mjs').split('\n',1)[1].split('export {initial')[0]
    editor=read('editor.tpl').replace('/*CONFIG*/','const G='+literal(g)+',original='+literal(p)+',aliases='+literal(json.loads(read('aliases.json'))))
    for k,v in g.items():
        v['goal']=p.get('goals',{}).get(k,v['goal'])
        for line in v['lines']:
            if 'id'in line and not line.get('page'):line['text']=p.get('texts',{}).get(line['id'],line['text'])
    web=read('play.tpl').replace('/*DATA*/','const graph='+literal(g)+',project='+literal(p)+';\n'+engine)
    return {'Editor.html':editor,'Patrik_II_Hrat.html':web}
if __name__=='__main__':
    for n,body in render().items():(src/n).write_text(body,encoding='utf8')
