"""Bake pedestrian routes from V8's rendered doors, OSM paths and collision footprints."""
import argparse
import collections
import heapq
import json
import math
from pathlib import Path
import numpy as np
from shapely import STRtree, union_all
from shapely.geometry import LineString, Point, Polygon

ROOT=Path(__file__).resolve().parents[1]/"game"
def read(path):
    return json.loads((ROOT/path).read_text(encoding="utf8"))
def write(path,data):
    (ROOT/path).write_text(json.dumps(data,ensure_ascii=False,separators=(",",":")),encoding="utf8")
def xz(p): return (p[0],p[2])

def bake():
    world=read("generated/world.json")
    houses=read("generated/buildings.json")
    obstacles=[]
    for h in houses:
        roof=h["mesh"]["roof"]
        triangles=[Polygon([xz(p) for p in roof[i:i+3]]) for i in range(0,len(roof),3)]
        obstacles.append(union_all(triangles).buffer(.43))
    v5=read("assets/v5/decor.json"); v6=read("assets/v6/world.json"); v7=read("assets/v7/world.json")
    skip=set(v6["suppress_v5"])
    plants=[r for i,r in enumerate(v5["vegetation"]+v5["extra"]) if i not in skip]+v6["extra"]+v7["extra"]
    for row in plants:
        if row[0] in ("tree","spruce","birch","pine","oak","beech","linden","fir","willow","apple"):
            obstacles.append(Point(xz(row[1])).buffer(.45+.28*row[2]))
    for a,b,*_ in v6["fences"]+read("generated/fences.json"):
        obstacles.append(LineString([xz(a),xz(b)]).buffer(.51))
    tree=STRtree(obstacles)
    def clear(a,b): return not len(tree.query(LineString([a,b]),predicate="intersects"))
    nodes=[]; lookup={}; adj=collections.defaultdict(set)
    def node(p):
        key=tuple(round(float(x),3) for x in p)
        if key not in lookup: lookup[key]=len(nodes);nodes.append(key)
        return lookup[key]
    def edge(a,b):
        if a!=b: adj[a].add(b);adj[b].add(a)
    for road in read("generated/network.json"):
        path=[(x-world["origin"][0],world["origin"][1]-y) for x,y in road["clipped_xy"]]
        for a,b in zip(path,path[1:]):
            prev=a
            for i in range(1,(n:=max(1,math.ceil(math.dist(a,b)/5)))+1):
                cur=tuple(u+(v-u)*i/n for u,v in zip(a,b))
                if clear(prev,cur): edge(node(prev),node(cur))
                prev=cur
    pending=set(adj); components=[]
    while pending:
        stack=[pending.pop()]; comp=set(stack)
        while stack:
            found=pending & adj[stack.pop()];pending-=found;comp.update(found);stack.extend(found)
        components.append(comp)
    roads=sorted(max(components,key=len)); xy=np.array([nodes[i] for i in roads])
    doors={}; overrides=read("custom/residents.json")["doors"]
    for h in houses:
        d=next((v for v in h["details"] if v[0]=="door"),None)
        if not d: continue
        opt=overrides.get(h["id"],{})
        d=[d[0],opt.get("position",d[1]),opt.get("angle",d[2])]
        p=xz(d[1]); angle=d[2]
        dirs=[(math.sin(angle)*s,math.cos(angle)*s) for s in (1,-1)]
        opt=overrides.get(h["id"],{})
        start=tuple(opt["front"]) if "front" in opt else next(((p[0]+u*1.1,p[1]+v*1.1) for u,v in dirs if not len(tree.query(Point(p[0]+u*1.1,p[1]+v*1.1),predicate="intersects"))),None)
        if not start: continue
        # Find a collision-free garden approach on a local 1.5 m lattice.
        nearest=np.argsort(np.linalg.norm(xy-start,axis=1))[:16]
        goals=[roads[k] for k in nearest]
        target=nodes[goals[0]]; queue=[(0,0,start)]; parents={start:None};cost={start:0};finish=None
        while queue and len(cost)<650:
            _,g,at=heapq.heappop(queue)
            if g!=cost[at]:continue
            end=next((n for n in goals if clear(at,nodes[n])),None)
            if end is not None: finish=(at,end);break
            for u,v in [(1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)]:
                nxt=(round(at[0]+1.5*u,5),round(at[1]+1.5*v,5));ng=g+math.hypot(u,v)*1.5
                if ng<cost.get(nxt,math.inf) and clear(at,nxt):
                    cost[nxt]=ng;parents[nxt]=at;heapq.heappush(queue,(ng+math.dist(nxt,target),ng,nxt))
        if not finish:continue
        at,end=finish;road=end
        while at is not None:
            k=node(at);edge(k,end);end=k;at=parents[at]
        doors[h["id"]]={"node":end,"road":road,"door":p,"door_y":d[1][1],"kind":h["attributes"]["building"],"bell":len(doors)%3!=0}
    write("npc/navigation.json",{"points":nodes,"edges":[[a,b] for a in sorted(adj) for b in sorted(adj[a]) if a<b],"doors":doors,"exit":min(roads,key=lambda i:min(900-abs(nodes[i][0]),1350-abs(nodes[i][1])))})
    print(len(nodes),"uzlů,",len(doors),"přístupných vchodů")
if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--assign",nargs=3,metavar=("ID","DŮM","JMÉNO"))
    parser.add_argument("--homes",action="store_true")
    args=parser.parse_args()
    if args.homes or args.assign:
        homes=[k for k,d in read("npc/navigation.json")["doors"].items() if d["kind"] in ("individualresidence","residential","house","collectiveresidence")]
        if args.homes:print("\n".join(homes))
        if args.assign:
            uid,home,name=args.assign
            if home not in homes:parser.error("Vyberte obytnou budovu z --homes")
            custom=read("custom/residents.json");custom["people"].setdefault(uid,{}).update(home=home,first=name);write("custom/residents.json",custom)
    else:bake()
