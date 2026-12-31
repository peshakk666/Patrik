"""North-up illustrated field guide. Everything is drawn from metre coordinates."""
from pathlib import Path
import json
import numpy as np
from PIL import Image,ImageFont,ImageDraw
from scipy.ndimage import gaussian_filter
from shapely.geometry import MultiPoint,LineString,box

ROOT=Path(__file__).resolve().parents[2]
GAME=ROOT/'game'
DATA=json.loads((GAME/'lany/map.json').read_text())
S=2
W,H=1560,1880
paper='#101d22'
gold='#ffcf79'
ivory='#fff4dc'
teal='#79cdc5'
border='#72958d'
canvas=Image.new("RGB",(W*S,H*S),paper)
pen=ImageDraw.Draw(canvas)

def font(size,family="Sans"):
    return ImageFont.truetype("DejaVu"+family+".ttf",size*S)

def label(point,value,size,color=ivory,family='Sans',anchor="lm",outline=0):
    pen.text(tuple(i*S for i in point),value,font=font(size,family),fill=color,anchor=anchor,
             stroke_width=S*outline,stroke_fill=paper)

def line(points,color,width=1):
    pen.line([(int(x*S),int(y*S)) for x,y in points],fill=color,width=int(S*width),joint='curve')

def disk(x,y,r,c):
    pen.ellipse(((x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S),fill=c)

def xy(x,z):return 60+(x+900)*.8,194+(z+1350)*.8

def frame(rect,fill,edge=border,r=12):
    pen.rounded_rectangle(tuple(i*S for i in rect),radius=r*S,fill=fill,outline=edge,width=2*S)

label((58,44),"P A T R I K     /     V I I I      •      P R Ů V O D C E   K R A J I N O U",22,teal,'Sans-Bold')
label((56,118),"Kde najdu jabloně?",71,ivory,'Serif')
label((1500,115),"Žernov  ·  Sýkořice",34,gold,'Serif','rm')
# Hypsometry and soft relief from the same 2 m raster as the game.
h=np.fromfile(GAME/'generated/height.f32','<f').reshape(1351,901)[:880,:900]
dz,dx=np.gradient(gaussian_filter(h,3))
relief=27*(dx+dz)+.32*(h-350)
relief=np.clip(relief,-22,35)+3*np.sin(h*.12)
relief[ (h%10)<.5 ]+=7
rgb=(relief[:,:,None]*[.56,.81,.76]+np.array([35,62,62])).astype('uint8')
canvas.paste(Image.fromarray(rgb).resize((1440*S,1408*S)),(60*S,194*S))
clip=box(-900,-1350,900,410)
for field in DATA["gardens"]:
    inside=Image.new("1",canvas.size)
    face=ImageDraw.Draw(inside)
    for i,ring in enumerate(field['rings']):
        face.polygon([(S*x,S*y) for x,y in (xy(*p) for p in ring)],int(i==0))
    paint=Image.new("RGB",canvas.size,"#517544" if not field["town"] else "#477b52")
    detail=ImageDraw.Draw(paint)
    a=field['angle']
    direction=np.array([np.cos(a),np.sin(a)])
    for d in range(-1700,1700,9):
        pair=[end*direction+np.array([-direction[1],direction[0]])*d for end in (-2000,2000)]
        detail.line([(S*x,S*y) for x,y in (xy(*p) for p in pair)],fill='#7da657',width=3*S)
    canvas.paste(paint,(0,0),inside)
    for r in field['rings']:line([xy(*p) for p in r],"#bfd683",2)

def project(line_geo,color,width):
    result=line_geo.intersection(clip)
    for g in getattr(result,"geoms",[result]):
        if g.is_empty or g.geom_type!="LineString":continue
        line([xy(*p) for p in g.coords],color,width)

for s in DATA['streams']:
    project(LineString([a[:2] for a in s['rows']]),'#7cd5ee',4.2)
for road in json.loads((GAME/'generated/network.json').read_text()):
    if road['tags'].get('highway')=='proposed':continue
    g=LineString([(x-519000,5599950-y) for x,y in road["clipped_xy"]])
    project(g,"#dfc99e" if road['width']>=4 else "#829080",max(1.7,road['width']*.75))
for b in json.loads((GAME/'generated/buildings.json').read_text()):
    geom=MultiPoint([(p[0],p[2]) for p in b['mesh']['roof']]).convex_hull
    if clip.contains(geom) and geom.geom_type=="Polygon":
        pen.polygon([(x*S,y*S) for x,y in (xy(*p) for p in geom.exterior.coords)],fill="#bd8f68",outline="#18252b",width=S)
# Physics walks from trasa.gd, simplified to 1 m for this scale.
walks=[[(114.0, -617.9), (110.7, -587.8), (123.6, -577.8), (131.7, -577.9), (155.4, -553.6), (192.1, -537.1), (193.0, -536.6), (194.9, -535.8), (192.8, -535.9), (192.2, -536.7), (192.1, -537.7), (196.1, -537.6), (201.7, -533.1), (222.3, -523.9), (257.7, -474.8), (277.0, -460.8), (278.8, -461.1), (292.5, -448.6), (307.5, -438.0)], [(-146.1, 174.0), (-158.3, 174.5), (-170.7, 162.1), (-178.2, 137.5), (-182.2, 129.3), (-255.0, -7.1), (-299.2, -67.5)]]
for path in walks:
    ribbon=[xy(*p) for p in path]
    line(ribbon,paper,10)
    line(ribbon,'#ff815e',6)
    disk(*ribbon[0],8,'#ff815e')
pen.rectangle((60*S,194*S,1500*S,1602*S),outline=border,width=2*S)
label((1439,265),"S",26,ivory,'Sans-Bold','mm',2)
line([(1439,348),(1439,299)],ivory,3)
line([(1428,314),(1439,290),(1450,314)],ivory,3)
for text,pos,delta in [('Žernov',(100,-620),(-46,4)),('Sýkořice',(-130,217),(40,21))]:
    x,y=xy(*pos)
    disk(x,y,10,paper);disk(x,y,6,ivory)
    label((x+delta[0],y+delta[1]),text,40,ivory,'Serif-Bold','rm' if delta[0]<0 else 'lm',3)
label((820,378),"Tisovka",25,"#9fddfb",'Serif-Italic','lm',2)
def camera(p,k,title,subtitle,cx,cy):
    x,y=xy(*p)
    ex=cx if x<cx else cx+384
    line([(x,y),(ex,cy+56)],paper,8)
    line([(x,y),(ex,cy+56)],gold,3)
    disk(x,y,28,gold);disk(x,y,24,paper)
    label((x,y),k,26,gold,"Sans-Bold","mm")
    frame((cx,cy,cx+384,cy+112),paper,gold)
    label((cx+21,cy+34),title,29,ivory,"Serif-Bold")
    label((cx+21,cy+77),subtitle,20,gold)
camera((310,-435),'1','Žernovské řady','210 m na východ, 185 m jižně',1080,786)
camera((-301,-70),'2','Sýkořický sad','155 m na západ, 244 m severně',117,1013)
x,y=xy(-146,174)
disk(x,y,9,teal)
line([(x,y),(x-83,y+52)],teal,3)
label((x-91,y+52),"Rozcestí",28,teal,'Sans-Bold','rm',2)
x,y=xy(-135.33,180.88)
line([(x,y),(x+84,y-50)],'#7cd5ee',3)
label((x+94,y-50),"Kaskáda",26,"#9fddfb",'Sans-Bold','lm',2)
line([(1210,1561),(1410,1561)],ivory,3)
for x in [1210,1310,1410]:line([(x,1551),(x,1568)],ivory,3)
label((1310,1530),"250 m",23,ivory,"Sans","mm")
frame((61,1642,91,1672),'#70904e','#c3db92',4)
label((111,1658),"Jabloňové sady",24)
disk(411,1658,15,gold);disk(411,1658,11,paper)
label((441,1658),"Místa snímků",24)
line([(714,1659),(765,1659)],"#dfc99e",5)
label((786,1658),"Cesty",24)
line([(973,1659),(1024,1659)],"#7cd5ee",5)
label((1046,1658),"Tisovka",24)
frame((1258,1644,1290,1672),"#bd8f68","#bd8f68",2)
label((1310,1658),"Budovy",24)
line([(60,1710),(1500,1710)],border)
line([(62,1756),(120,1756)],'#ff815e',7)
label((140,1756),"Pěšky do sadu",25,'#ff9475','Sans-Bold')
label((421,1756),"1   Ze Žernova na jihovýchod.     2   Z rozcestí na západ a pak na severozápad.",24,ivory,'Sans-Bold')
label((60,1824),"Herní mapa  •  © OpenStreetMap contributors, ODbL  /  ČÚZK, CC BY 4.0  •  Rozestupy řad jsou schematické.",21,'#b3c9c4')
canvas.resize((W,H),Image.Resampling.LANCZOS).save(ROOT/'docs/qa/lany/Kde-jsou-sady.jpg',quality=95,subsampling=0)
