"""Overlay edits from the voice studio while retaining shared IDs and original quotes."""
from byti import *
source=Path(sys.argv[1]) if len(sys.argv)>1 else src/'project.json'
doc=load(source)
if 'scenes' not in doc:
    studio=doc.get('edits',doc)
    doc=initial()
    data=compile_project(doc)
    for row in data['scenes'].values():
        for l in row['lines']:
            if not l.get('page') and l['id'] in studio and 'text' in studio[l['id']]:
                doc.setdefault('texts',{})[l['id']]=studio[l['id']]['text']
    for i in range(1,6):
        key='jan.hint.'+str(i)
        if 'text' in studio.get(key,{}):doc.setdefault('texts',{})[key]=studio[key]['text']
compile_data(doc)
