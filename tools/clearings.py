"""Recompute the clearings. Review the coordinates before updating a published world."""
from pathlib import Path
import json
import numpy as np
from scipy.spatial import cKDTree
from PIL import Image

GAME=Path(__file__).resolve().parents[1]/"game"
def read(path):
    return json.loads((GAME/path).read_text(encoding="utf-8"))

def village():
    nav=cKDTree(read('npc/navigation.json')['points'])
    v=read('assets/v7/world.json')
    obstacles=[pt[::2] for h in read('generated/buildings.json') for pt in h['mesh']['foundation']]
    obstacles.extend(r[1][::2] for r in read('generated/vegetation.json'))
    obstacles.extend(r['position'][::2] for r in v['cars'])
    for group in ('props','extra'):
        obstacles.extend(row[1][::2] for row in v[group])
    obs=cKDTree(obstacles)
    height=np.fromfile(GAME/'generated/height.f32',dtype='<f4').reshape(1351,901)
    spots=[[70,-717],[-167,203],[62,-759],[-173,227],[39,-745],[-140,224],[82,-754],[98,-725],[-165,186]]
    roads=np.array(Image.open(GAME/'generated/roads.png').convert("RGBA"))[:,:,3]
    water=np.array(Image.open(GAME/'assets/v5/water.png').convert("RGBA"))[:,:,3]
    chosen=[]
    for c in [(-155,214),(-180,130),(-254,223),(-105,298),(91,-780),(51,-703),(-88,-750),(202,-663),(148,-492),(-112,-321),(317,23),(-428,635),(124,760),(-454,-98),(373,-993),(-105,1080)]:
        pts=np.indices((200,200)).reshape(2,-1).T-100+c
        d=nav.query(pts)[0]
        pts=pts[(d>10)&(d<24)&(obs.query(pts)[0]>9)&(cKDTree(spots).query(pts)[0]>20)]
        good=[]
        for p in pts[::2]:
            i,j=(p+[900,1350])//2
            def marked(mask):
                x,y=np.round((p+[900,1350])/[1800,2700]*mask.shape[::-1]).astype(int)
                return mask[y-6:y+7,x-6:x+7].max()>60
            if marked(roads) or marked(water):continue
            slope=np.ptp(height[j-4:j+5,i-4:i+5])
            if slope<3.35:good.append((float(np.linalg.norm(p-c)*.026+slope),p.tolist()))
        if not good: continue
        pos=min(good)[1]
        chosen.append(pos);spots.append(pos)
    return chosen

def wild():
    height=np.fromfile(GAME/'echo/map/dmr.bin',dtype='<u2').reshape(2369,1729)
    route=np.array(read('echo/map/world.json')['route'])
    weights=np.arange(0.,1.,.04)
    trail=cKDTree(np.concatenate([route[:-1]+t*np.diff(route,axis=0) for t in weights]))
    exc=np.array(Image.open(GAME/"echo/map/exclude.png"))
    cover=np.array(Image.open(GAME/"echo/map/soil.png"))
    used=[[1691,-1661],[2040,-2933],[2092,-2839],[-72,-98],[-30,-106],[23,-139],[0,0]]
    targets=list(route[3:-8:11])+[(318,-227),(600,-425),(-284,-480),(-172,-884),(802,-1510),(1280,-2340),(3041,-3757),(2467,-3080),(3200,-4900),(1500,-3832),(-368,218),(2625,-5184)]
    result=[]
    for idx,target in enumerate(targets):
        t=np.asarray(target)
        extra=idx>=len(targets)-12
        radius=60 if extra else 24
        grid=(np.indices((radius*2,radius*2)).reshape(2,-1).T-radius)*3+np.round(t/3).astype(int)*3
        grid=grid[(grid[:,0]>-1010)&(grid[:,1]>-1010-5000)&(grid[:,0]<4070)&(grid[:,1]<998)]
        grid=grid[(cKDTree(used).query(grid)[0]>85)&(trail.query(grid)[0]>12)]
        good=[]
        for a,b in grid:
            x,z=(a+1056)//3,(b+6048)//3
            if exc[2*z-6:2*z+7,2*x-6:2*x+7].max()>50 or cover[2*z,2*x,2]>164:continue
            diff=np.ptp(height[z-2:z+3,x-2:x+3])*.01
            if diff>3.1:continue
            score=diff+np.linalg.norm(t-[a,b])*(.012 if extra else .061)+(0 if cover[2*z,2*x,1]>128 else 1.65)
            good.append((score,[int(a),int(b)]))
        if not good:continue
        pos=min(good)[1]
        used.append(pos);result.append(pos)
    return result

if __name__=="__main__":
    print(json.dumps(dict(village=village(),wild=wild())))
