"""Profile and adaptive 0.5 m bank patches. Coarse tile edges retain the exact DMR."""
import numpy as np
import shapely as sh
from shapely.ops import substring
from scipy.ndimage import gaussian_filter1d
from scipy.spatial import cKDTree

from .village import read


def height(h, pos):
    p=(pos+[900,1350])*.5
    i=np.clip(np.floor(p).astype(int),[0,0],[899,1349])
    x,z=i.T
    u,v=(p-i).T
    return np.where(u+v<=1,h[z,x]*(1-u-v)+h[z,x+1]*u+h[z+1,x]*v,
                    h[z+1,x+1]*(u+v-1)+h[z,x+1]*(1-v)+h[z+1,x]*(1-u))


def profile(key,g,h,bridge):
    # Equal arc lengths, with a lightly rounded plan to prevent folded strip corners.
    d=np.linspace(0,g.length,int(g.length/.36)+1)
    q=sh.get_coordinates(sh.line_interpolate_point(g,d))
    q[2:-2]=gaussian_filter1d(q,2.4,axis=0)[2:-2]
    base=height(h,q)
    z=gaussian_filter1d(base,9)-.195
    radius=1.36+.07*np.sin(d*.39)+.045*np.sin(d*.73)
    if bridge:
        z[:]=np.linspace(301.46,300.98,len(d)) if bridge==2 else np.linspace(295.91,295.46,len(d))
        radius[:]=1.7 if bridge==2 else 1.08
    if key=="w319241457":
        z=np.maximum(z,332.64)
        z[-1]=332.64
    if key=="w195420742":
        z=np.clip(z,317.25,332.50)
        z[-1]=317.25
    if key=="w195420739":
        # DMR contains the road embankment, not the invert. A terraced lip,
        # plunge pool and level launch shelf take up the fall below the drain.
        z[d<44]=np.interp(d[d<44],[0,2,2.85,4,4.7,6,6.85,9,16,27,44],
                          [317.12,316.98,315.86,315.73,313.94,313.75,311.23,311.16,311.1,310.91,310.46])
        radius+=.52*np.exp(-((d-8.8)/2.3)**2)
    if not bridge:
        z=np.minimum.accumulate(z+d*.001)-d*.001
    flight=14.6 if key=="w195420739" else g.length-45 if key=="w319241457" else -100
    radius[np.abs(d-flight)<4.0]=1.37
    if flight>0:
        k=np.argmin(abs(d-flight))
        ix=np.abs(d-flight)<5
        z[ix]=np.clip(z[k]+(d[ix]-flight)*(-.003),z[k]+(-.015),z[k]+.015)
        z=np.minimum.accumulate(z)
    axis=np.gradient(q,axis=0)
    axis/=np.linalg.norm(axis,axis=1)[:,None]
    n=np.column_stack([axis[:,1],-axis[:,0]])
    gap=np.gradient(-z,d)
    return np.column_stack([q,z,radius,n,d,gap]),int(np.argmin(abs(d-flight))) if flight>0 else -1


def bake_water(features,h,frame):
    ways={i:g.intersection(frame) for i,t,g in features if t.get('waterway') or t.get('bridge')}
    streams=[]
    samples=[]
    for key,bridge in [('w319241457',0),('w195420742',0),('w195420739',0),
                        ('w314976131',1),('w319241520',2)]:
        line=ways[key]
        if bridge:
            link=ways['w164730486' if bridge==1 else 'w319241343']
            mid=line.project(line.intersection(link))
            line=substring(line,mid-23,mid+23)
        rows,fly=profile(key,line,h,bridge)
        samples.append(rows)
        streams.append(dict(id=key,flight=fly,bridge=bridge,rows=rows[::2].round(4).tolist()))
        if (len(rows)-1)%2:streams[-1]["rows"].append(rows[-1].round(4).tolist())
        if fly>=0:streams[-1]['flight']=fly//2
    pts=np.vstack(samples)
    tree=cKDTree(pts[:,:2])
    squares=np.indices((1350,900)).reshape(2,-1)[::-1].T
    # Deliberately keep an unchanged coarse cell as a margin around sculpted bed.
    center=squares*2-[899,1349]
    mask=tree.query(center,distance_upper_bound=8.)[0]<8
    for width,line in read('generated/bridges.json'):
        for end in [line[0],line[-1]]:
            mask |= ((center[:,0]-end[0])**2+(center[:,1]-end[2])**2<8.8**2)
    squares=squares[mask]
    fine=np.indices((5,5)).reshape(2,-1)[::-1].T
    grid=(squares[:,None,:]*4+fine).reshape(-1,2)
    q,inv=np.unique(grid,axis=0,return_inverse=True)
    q=q*.5-[900,1350]
    dist,index=tree.query(q)
    cx,cz,y,r,nx,nz,d,slope=pts[index].T
    x,z=q.T
    lateral=(x-cx)*nx+(z-cz)*nz
    along=(x-cx)*(-nz)+(z-cz)*nx
    y=y-slope*np.clip(along,-.21,.21)
    bed=y-(.36+.09*np.sin(.76*d))*(1.-np.minimum(1,dist/r)**2)
    bed+=np.maximum(0,dist-r)*.29
    # Level landing areas well beyond the water edge.
    shelf=np.zeros(len(q),bool)
    for s in streams:
        if s['flight']<0:continue
        row=s['rows'][s['flight']]
        shelf |= ((x-row[0])**2+(z-row[1])**2 < 5.3**2)
    bed=np.where(shelf,np.minimum(bed,y+.118),bed)
    original=height(h,q)
    weight=np.clip((np.where(shelf,5.9,5.2)-dist)/np.where(shelf,1.3,3.25),0,1)
    # End at the face of each culvert. Do not cut under adjacent approaches.
    for s in streams:
        for i,k in [(0,1),(-1,-1)]:
            row=s['rows'][i]
            end=((x-row[0])*(-row[5])+(z-row[1])*row[4])*k
            near=(x-row[0])**2+(z-row[1])**2<8**2
            weight[near]*=np.clip(1.0+end[near]/1.25,0,1)
    for s in streams[-2:]:
        row=s['rows'][len(s['rows'])//2]
        # Gentle shoulders meet the piers. The deck spans the incision.
        near=(x-row[0])**2+(z-row[1])**2<10**2
        if s['bridge']==1:weight[near]*=np.clip((2.02-dist[near])/.70,0,1)
    final=original+(bed-original)*weight
    # Grade the approaches to the *actual* top of the tilted roadway. A narrow
    # buried lip keeps the capsule clear of the vertical edge of the deck.
    for width,line in read('generated/bridges.json'):
        for end,inner in [(line[0],line[1]),(line[-1],line[-2])]:
            outward=np.subtract(end,inner)[[0,2]]
            outward/=np.linalg.norm(outward)
            ex=x-end[0]
            ez=z-end[2]
            forward=ex*outward[0]+ez*outward[1]
            side=np.abs(ex*outward[1]-ez*outward[0])
            pad=np.clip((width*.5+1.55-side)/1.5,0,1)*np.clip((forward+1.13)/.72,0,1)
            pad*=np.clip((3.75-forward)/2.98,0,1)
            final+=pad*(end[1]+.098-final)
    damp=np.clip((r+1.6-dist)/1.8,0,1)*weight
    # Encode one record per replaced terrain quad, including edge vertices.
    patches=np.column_stack([squares[:,1]*900+squares[:,0],
          np.column_stack([final,damp]).astype('f')[inv.ravel()].reshape(len(squares),50)])
    return streams,patches,pts[:,:2]
