"""Rebuild map labels from the same five cached OSM extracts as the two maps."""
import xml.etree.ElementTree as ET
import json
from collections import Counter
from geo import forward, ROOT, dump
base=ROOT/'game'
rows={}
roads={}
def pos(n):
    x,y=forward.transform(float(n.get("lon")),float(n.get("lat")))
    return [round(x-516356,1),round(5596086-y,1)]
def register(n,p,t):
    x,y=p
    if not (-1056<x<4128 and -6048<y<1056):return
    key=n.tag[0]+n.get("id")
    name=t.get("name","")
    number=t.get("addr:conscriptionnumber","")
    ref=t.get("ref:ruian:addr","")
    kind="landmark";priority=41;zoom=.56
    if number and ref and number.isnumeric():
        kind="address";priority=17;zoom=3.3;name="čp. "+number
    elif not name:return
    elif t.get("place") in ("village","town","hamlet","suburb"):
        zoom=.045 if name in ["Žernov","Sýkořice","Rovensko pod Troskami"] else .21
        priority=91 if zoom<.1 else 68;kind="town"
    elif "highway" in t:
        kind="street";priority=32;zoom=1.55
    elif name=="Trosky" and "historic" in t:priority=90;zoom=.045
    elif not {"historic","amenity","tourism","natural","place","waterway","railway","leisure","man_made"}.intersection(t):return
    if kind!="address" and (len(name)>42 or "shop" in t or "office" in t):return
    rows[key]=dict(id=key,name=name,kind=kind,at=p,number=number,info=" ".join([t.get("addr:place",""),t.get("addr:street","")]).strip(),ref=ref,source="osm",priority=priority,zoom=zoom)
for src in ("m00","m10","m01","m11","area.osm"):
    nodes={}
    for n in ET.parse(ROOT/"data/raw"/src).getroot():
        if n.tag not in ("node","way"):continue
        if n.tag=="node":nodes[n.get("id")]=pos(n)
        if not len(n):continue
        t={i.get("k"):i.get("v") for i in n.findall("tag")}
        if n.tag=="node":register(n,nodes[n.get("id")],t);continue
        pts=[nodes.get(i.get("ref")) for i in n.findall("nd") if i.get("ref") in nodes]
        if len(pts)<2:continue
        if "highway" in t and t["highway"] not in ("proposed","construction"):roads[n.get("id")]=pts
        if "name" in t:register(n,pts[len(pts)//2],t)
buildings=[]
for h in json.loads((base/'generated/buildings.json').read_text()):
    fac=h["mesh"]["foundation"]
    poly=[]
    for x,y,z in fac:
        p=[round(x+2644,2),round(z-3864,2)]
        if p not in poly:poly.append(p)
    if len(poly)>2:buildings.append([h["id"],poly])
print(Counter(r['kind'] for r in rows.values()),len(buildings),Counter(r['info'].split(' ')[0] for r in rows.values() if r['kind']=='address').most_common(10))
print([r['name'] for r in rows.values() if r['priority']>=90])
dump(base/'rpg/atlas.json',dict(points=sorted(rows.values(),key=lambda r:-r['priority']),roads=list(roads.values()),buildings=buildings))
