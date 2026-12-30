"""Append the standalone VIII scenes without touching the 200 campaign takes."""
import json

def extend(lines, root, pdf):
    records = {}
    for key, (name, text, emotion, note) in json.loads((root/'scenar/ozveny.json').read_text(encoding='utf8')).items():
        actor = key.split('.')[0]
        uid = 'kraj.' + key
        scene = 'Cestou zpátky' if key in ['jan.back','jan.shoot','jan.boot'] else {'jan':'Žízeň kořenů', 'martin':'Martin a poslední doba'}.get(actor, 'Hlasy na stezce')
        assert uid not in lines and text.strip() and text not in [r['text'] for r in records.values()]
        records[uid] = dict(id=uid, dialog='kraj.'+actor, actor=actor, name=name, text=text,
            emotion=emotion, style='civilně, s lehkostí' if actor=='martin' else 'tiše, přímo k Patrikovi',
            scene=scene, note=note, audio='vo/'+uid+'.wav', status='čeká na záznam', condition=key,
            link='@volba', ref='', source='Ozvěny krajiny • původní herní text', page='', kind='herní dialog',
            previous='', context=note, tempo='volné', intonation='nechat otázku otevřenou' if text.endswith('?') else 'nechat doznít', used_by=scene)
    if pdf:
        from recording_pdf import export
        export(records,root/'Dabing-VIII')
    lines.update(records)
