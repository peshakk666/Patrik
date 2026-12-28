from pathlib import Path
import json, csv, os
from collections import defaultdict
from html import escape
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.pagesizes import A4
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,KeepTogether
def export(lines,out):
    out.mkdir(exist_ok=True)
    records=list(lines.values())
    (out/'repliky.json').write_text(json.dumps(lines,ensure_ascii=False,indent=2),encoding='utf8')
    with (out/'repliky.csv').open('w',encoding='utf-8-sig',newline='') as stream:
        writer=csv.DictWriter(stream,fieldnames=records[0].keys(),delimiter=';',extrasaction='ignore')
        writer.writeheader(); writer.writerows(records)
    names=['C:/Windows/Fonts/arial.ttf','/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf']
    pdfmetrics.registerFont(TTFont("Actors",next(str(p) for p in names if Path(p).exists())))
    def p(t,size=11,colour='#161928',lead=0):
        return Paragraph(escape(t).replace('\n','<br/>'),ParagraphStyle("Body",fontName="Actors",fontSize=size,leading=size*1.35,spaceBefore=lead,textColor=colour))
    def make(key,who,rows):
        doc=SimpleDocTemplate(str(out/(key+'.pdf')),pagesize=A4,leftMargin=48,rightMargin=48,topMargin=60,bottomMargin=60,title='Patrik • '+who)
        def page(c,d):
            c.setFillColorRGB(.11,.18,.27);c.rect(0,796,596,46,fill=1,stroke=0)
            c.setFillColorRGB(.95,.8,.54);c.setFont("Actors",10)
            c.drawString(48,814,"P A T R I K     /     CESTA ZA ELOHIM       •       "+who)
            c.setFillColorRGB(.24,.32,.4);c.setFont("Actors",9);c.drawString(48,33,"DABING      /      samostatný soubor pro každé ID     ·     WAV, mono, 48 kHz")
            c.drawRightString(545,33,str(d.page))
        queue=[p(who,21),p(f'{len(rows)} replik    /    Každé ID nahrajte jednou. Společné pasáže jsou označeny u první varianty.',9,'#516178',6)]
        last=None
        for r in rows:
            block=[]
            if last!=r['scene']:
                last=r['scene'];block.append(p(last,14,'#88552b',16))
            block.append(p(r["name"]+'    /    '+r['id']+'     ·     '+r['audio'],9,'#216760',10))
            if r.get("previous"):
                block.append(p('Po  '+r["previous"]+'     '+r['context'],8,'#5e6880',4))
            block.append(p(r['text'],12,'#181928',4))
            block.append(p("   ·   ".join([r['emotion'],r['style'],r["tempo"],r["intonation"]]),9,"#594028",4))
            block.append(p(r['note'],9,"#42526a",2))
            ref=r['source']+('   /   s. '+str(r["page"]) if r["page"] else '')
            block.append(p(r["condition"]+'    ·    '+r["kind"]+'   /   '+ref,8,'#416762',3))
            block.append(Spacer(1,6))
            queue.append(KeepTogether(block))
        doc.build(queue,onFirstPage=page,onLaterPages=page)
    make("Patrik-dabing","Scénář v pořadí scén",records)
    roles=defaultdict(list)
    for r in records:roles[r["actor"]].append(r)
    for k,rows in roles.items():make(k,rows[0]['name'],rows)
    print(len(records),'replik',len(roles),'rolí')
