"""Offline UTM bake for the two villages. Does not rewrite the V5–V7 layers."""
import json
import math
import re
import zlib
from pathlib import Path

import numpy as np
import shapely as sh
from shapely.affinity import affine_transform
from shapely.ops import polygonize
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt
from scipy.spatial import cKDTree

from .geo import ROOT, dump
from .vectors import osm, parts
from .water import water
from .village import read, xz
from .tisovka import bake_water

GAME = ROOT / "game"
OUT = GAME / "lany"
REPORT = ROOT / "docs/qa/lany"
TREES = set("tree pine oak beech birch maple linden spruce fir scots_pine willow alder apple cherry rowan".split())


def inputs():
    meta = read("generated/world.json")
    x, n = meta["origin"]
    w, h = [(meta[i] - 1) * meta["step"] / 2 for i in ("nx", "nz")]
    assert (x, n, w, h) == (519000, 5599950, 900, 1350)
    frame = sh.box(-w, -h, w, h)
    raw = osm(ROOT / "data/raw/area.osm", sh.box(x-w, n-h, x+w, n+h), [])
    return meta, frame, [(uid, t, affine_transform(g, [1, 0, 0, -1, -x, n]))
                         for uid, t, g, _ in raw]


def parcels(frame, features):
    # Administrative ways are incomplete outside the tile. Close on its border.
    edges = [g.intersection(frame) for _, t, g in features if t.get("boundary") == "administrative"]
    towns = [next(g for _, t, g in features if t.get("name") == name and t.get("place") == "village")
             for name in ("Žernov", "Sýkořice")]
    county = next(p for p in polygonize(sh.union_all([frame.boundary]+edges))
                  if all(p.contains(q) for q in towns))
    occupied = sh.Polygon()
    for uid, t, g in sorted(features):
        if t.get("landuse") != "orchard":
            continue
        clipped = sh.make_valid(g).intersection(county).difference(occupied)
        for i, p in enumerate(parts(clipped, "Polygon")):
            if p.area < 1:
                continue
            # This labels orchard groups, not administrative subdivisions.
            village = int(towns[1].distance(p) < towns[0].distance(p))
            yield uid+"."+str(i), village, p
        occupied = occupied.union(clipped)


def decor():
    d, e, f = [read(f"assets/{s}") for s in ("v5/decor.json", "v6/world.json", "v7/world.json")]
    skip = set(e["suppress_v5"])
    return [r for i, r in enumerate(d["vegetation"]+d["extra"]) if i not in skip]+e["extra"]+f["extra"]


def detours(streams, actual):
    """Cut obsolete shortcuts through the stream. Retain the old door/road IDs."""
    nav = read('npc/navigation.json')
    pts = np.array(nav['points'])
    edges = np.array(nav['edges'])[:, :2]
    shapes = [sh.LineString(np.array(row['rows'])[:, :2]).buffer(1.85)
              for row in streams if not row['bridge']]
    wet = sh.union_all(shapes)
    banned = edges[sh.intersects(sh.linestrings(pts[edges]),wet)]
    barriers = [sh.MultiPoint([xz(p) for p in h['mesh']['roof']]).convex_hull.buffer(.36)
                for h in read('generated/buildings.json')]
    barriers += [sh.LineString([xz(a),xz(b)]).buffer(.54)
                 for a,b,*_ in read("assets/v6/world.json")["fences"]]
    barriers += [sh.Point(xz(r[1])).buffer(.82,quad_segs=3) for r in actual if r[0] in TREES]
    idx=sh.STRtree(barriers)
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    dry=edges[~sh.intersects(sh.linestrings(pts[edges]),wet)]
    _,label=connected_components(coo_matrix((np.ones(len(dry)),dry.T),shape=(len(pts),)*2),directed=False)
    roads=np.where(label==np.argmax(np.bincount(label)))[0]
    # Choose the closest visible dry road for each severed driveway. A visibility
    # graph round buildings is only generated inside a local search window.
    from scipy.sparse.csgraph import dijkstra
    links=[]
    for src in [4303,4328,4430,3955]:
        if src not in banned:raise ValueError("Changed navigation index, check the Tisovka approaches")
        p=pts[src]
        size=310 if src==3955 else 83
        nodes=roads[np.linalg.norm(pts[roads]-p,axis=1)<size]
        bounds=sh.box(*(p-size),*(p+size)).intersection(sh.box(-899,-1349,899,1349))
        # A regular lattice, then prune the line of sight to remove stair steps.
        step=2.3 if size>200 else .61
        grid=np.mgrid[-size:size:step,-size:size:step].reshape(2,-1).T+p
        grid=grid[sh.contains_xy(bounds,*grid.T)]
        hit=idx.query(bounds)
        limits=[wet.intersection(bounds.buffer(3))]+[barriers[i] for i in hit if barriers[i].distance(sh.Point(p))>.1]
        shapes=sh.STRtree(limits)
        v=np.vstack((p,pts[nodes],grid))
        pairs=cKDTree(v).query_pairs(step*1.58,output_type='ndarray')
        block=sh.STRtree(sh.linestrings(v[pairs])).query(limits,predicate="intersects")[1]
        good=np.delete(pairs,block,axis=0)
        costs=np.linalg.norm(v[good[:,0]]-v[good[:,1]],axis=1)
        graph=coo_matrix((costs,good.T),shape=(len(v),len(v)))
        dist,prev=dijkstra(graph,directed=False,indices=0,return_predecessors=True)
        j=dist[1:len(nodes)+1].argmin()+1
        assert np.isfinite(dist[j]),src
        dest=int(nodes[j-1])
        route=[j]
        while j!=0:
            j=prev[j]
            route.append(j)
        bends=[]
        while len(route)>1:
            i=next(i for i in range(1,len(route))
                   if not len(shapes.query(sh.LineString([v[route[-1]],v[route[i-1]]]),predicate="intersects")))
            route=route[:i]
            if len(route)>1:bends.append(v[route[-1]].round(3).tolist())
        print("route",src,dest,bends,flush=True)
        links.append([src,dest,bends])
    return dict(block=banned.tolist(),links=links,point_count=len(pts))


def tint(gardens,pts):
    mask=Image.new("RGBA",(900,1350))
    pen=ImageDraw.Draw(mask)
    for g in gardens:
        for i,coords in enumerate(g["rings"]):
            pen.polygon([((x+900)*.5,(z+1350)*.5) for x,z in coords],
                        fill=(170,211,255,75) if not i else (0,0,0,0))
    # Blue stores distance to the nearest trunk. Alpha and red/green form the atlas.
    channels=np.array(mask)
    z,x=np.nonzero(channels[:,:,3])
    d=cKDTree(pts[:,:2]).query(np.stack((2*x-899,2*z-1349),1))[0]
    channels[z,x,2]=np.minimum(255,87*d).astype(np.uint8)
    Image.fromarray(channels).save(OUT/"parcely.png")


def obstacles(features, nav_patch):
    paths = []
    for r in read("generated/network.json"):
        line = sh.LineString([(x-519000,5599950-y) for x,y in r["clipped_xy"]])
        paths.append(line.buffer(r["width"]/2+2.35))
    nav = read("npc/navigation.json")
    paths += [sh.LineString([nav["points"][i],nav["points"][j]]).buffer(1.55,quad_segs=2)
              for i,j in nav["edges"]]
    for start,end,bends in nav_patch['links']:
        paths.append(sh.LineString([nav['points'][start],*bends,nav['points'][end]]).buffer(1.55))
    paths += [sh.Point(d["door"]).buffer(4) for d in nav["doors"].values()]
    for h in read("generated/buildings.json"):
        paths.append(sh.MultiPoint([xz(p) for p in h["mesh"]["roof"]]).convex_hull.buffer(3.2))
    for a,b,*_ in read("assets/v6/world.json")["fences"]:
        paths.append(sh.LineString([xz(a),xz(b)]).buffer(2))
    for uid,t,g in features:
        if t.get("highway") and t["highway"]!="proposed":
            paths.append(g.buffer(2))
        if (t.get("landuse") in ["farmland","forest","farmyard","meadow","residential","grass"]
                or t.get("natural")=="wood" or t.get("leisure")=="garden") and g.area:
            paths.append(g.buffer(1.5))
        wet = water(t,g)
        if wet is not None:
            paths.append(wet.buffer(5))
    for d in read("byti/project.json")["objects"].values():
        if d["zone"]=="obec":
            paths.append(sh.Point(d["x"],d["z"]).buffer(10))
    for x,z in re.findall(r'true,Vector2\(([-.\d]+),([-.\d]+)\)', (GAME/"wild/index.gd").read_text()):
        paths.append(sh.Point(float(x),float(z)).buffer(10))
    return sh.STRtree(paths)


def direction(p, heights):
    rect = np.array(p.minimum_rotated_rectangle.exterior.coords)
    sides = np.diff(rect,axis=0)
    v = sides[np.argmax(np.linalg.norm(sides,axis=1))]
    a = np.arctan2(v[1],v[0])
    x,z = np.rint((np.array(p.centroid.coords[0])+[900,1350])/2).astype(int)
    block=heights[max(0,z-10):z+11,max(0,x-10):x+11]
    dz,dx = [float(arr.mean()) for arr in np.gradient(block)]
    turn = (math.atan2(dx,-dz)-a+math.pi/2)%math.pi-math.pi/2
    return a+np.clip(turn,-.23,.23)


def ring(coords):
    return np.round(coords,3).tolist()


def orchards(features, frame, h, nav_patch):
    actual=decor()
    trees = [r for r in actual if r[0] in TREES]
    xy=np.array([xz(r[1]) for r in trees])
    species=np.array([r[0] for r in trees])
    blockers=obstacles(features, nav_patch)
    arr=np.array(Image.open(GAME/"assets/v4/trails.png").convert("L"))
    trails=distance_transform_edt(arr==0)*(1800/arr.shape[1])
    output=[]
    shapes=[]
    planted=[]
    report=[]
    for uid,town,p in parcels(frame,features):
        old=town==1 or p.area<20000
        margin=2.55 if old else 2.12
        hits=blockers.query(p,predicate="intersects")
        use=p.buffer(-margin).difference(sh.union_all(blockers.geometries[hits]))
        a=direction(p,h)
        c,s=math.cos(a),math.sin(a)
        R=np.array([[c,-s],[s,c]])
        center=np.array(p.centroid.coords[0])
        box=(np.asarray(p.exterior.coords)-center)@R
        along,across=(5.05,6.85) if old else (4.25,5.9)
        rng=np.random.default_rng(zlib.crc32(uid.encode()))
        lo,hi=box.min(0),box.max(0)
        gx,gz=np.meshgrid(np.arange(lo[0],hi[0],along),np.arange(lo[1],hi[1],across))
        pts=np.column_stack([gx.ravel(),gz.ravel()])
        pts+=rng.uniform(-1,1,pts.shape)*([.46,.32] if old else [.16,.105])
        pts=pts@R.T+center
        sh.prepare(use)
        pts=pts[sh.contains_xy(use,*pts.T)]
        tx,tz=((pts+[900,1350])*(arr.shape[1]/1800)).astype(int).T
        pts=pts[trails[tz,tx]>2.0].round(3)
        mask=sh.contains_xy(p,*xy.T)
        report.append([uid,town,round(p.area),round(use.area),int(mask.sum()),
                       int(np.sum(mask & (species=="apple"))),len(pts),len(p.interiors)])
        if not len(pts):
            continue
        variant=rng.choice(4,len(pts),p=[.12,.18,.38,.32] if old else [.24,.46,.18,.12])
        scales=rng.uniform(.85,1.08,len(pts))
        planted.append(np.column_stack([pts,variant,scales,rng.uniform(0,math.tau,len(pts))]))
        shapes.append(p)
        output.append(dict(id=uid,town=town,angle=round(a,4),spacing=[along,across],
                           rings=[ring(r.coords) for r in [p.exterior,*p.interiors]],count=len(pts)))
    positions=np.vstack(planted)
    # Reject only the plants that interfere. Preserve the order of V5 suppressions.
    garden=sh.union_all(shapes)
    sh.prepare(garden)
    return output,positions,report,actual,garden


def suppress(rows, garden, river):
    q=np.asarray([xz(r[1]) for r in rows])
    inside=sh.contains_xy(garden,*q.T)
    distance=cKDTree(river).query(q)[0]
    tree=np.array([r[0] in TREES for r in rows])
    # Old V5 water lilies and bank clutter must not float above the cut.
    return np.nonzero((tree & inside) | (distance < np.where(tree,4.8,3.8)))[0].tolist()


def diagram(gardens, pts, info, town):
    rows=[r for r in gardens if r["town"]==town]
    lo=np.min([np.min(r['rings'][0],0) for r in rows],0)
    hi=np.max([np.max(r['rings'][0],0) for r in rows],0)
    scale=min(1600/(hi[0]-lo[0]),1300/(hi[1]-lo[1]))
    img=Image.open(GAME/"assets/v6/map.png").convert("RGB")
    l,t=np.floor((lo+[900,1350])*.5).astype(int)
    r,b=np.ceil((hi+[900,1350])*.5).astype(int)
    img=img.crop((l,t,r,b)).resize((int((r-l)*2*scale),int((b-t)*2*scale)))
    pen=ImageDraw.Draw(img)
    def xy(x,z):return ((x+900-2*l)*scale,(z+1350-2*t)*scale)
    at=0
    for g in gardens:
        if g["town"]==town:
            for i,poly in enumerate(g["rings"]):
                pen.line([xy(*p) for p in poly],fill="#fff6cb" if not i else "#ff9f72",width=3)
            for x,z in pts[at:at+g["count"],:2]:
                a,c=xy(x,z)
                pen.ellipse((a-1,c-1,a+1,c+1),fill="#194530")
        at+=g["count"]
    img.save(REPORT/("sykorice.png" if town else "zernov.png"))


def generate():
    meta,frame,features=inputs()
    h=np.fromfile(GAME/"generated/height.f32","<f").reshape(1351,-1)
    streams,patches,river=bake_water(features,h,frame)
    nav_patch=detours(streams,decor())
    gardens,pts,report,actual,area=orchards(features,frame,h,nav_patch)
    tint(gardens,pts)
    data=dict(nav=nav_patch,grid=meta['grid_id'],gardens=gardens,streams=streams,
              skip=suppress(actual,area,river), fallback=suppress(read("generated/vegetation.json"),area,river))
    dump(OUT/"map.json",data)
    for name,val in [('trees',pts),('banks',patches)]:
        (OUT/(name+'.bin')).write_bytes(zlib.compress(np.asarray(val,dtype='<f4').tobytes(),9))
    for town in (0,1):
        diagram(gardens,pts,report,town)
        print(town,np.sum([r[2:] for r in report if r[1]==town],axis=0))
    columns="osm_id;obec;plocha_m2;vyuzitelne_m2;stromy_pred;jablone_pred;po;vyrezy"
    (REPORT/"sady.csv").write_text(columns+"\n"+"".join(";".join(map(str,row))+"\n" for row in report))
    print("orchard trees",len(pts),"river cells",len(patches))


if __name__ == "__main__":
    generate()
