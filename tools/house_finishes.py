"""Rebuild the original, tileable V11 house materials (RGB albedo and tangent-space normals)."""
from pathlib import Path
import numpy as np
from PIL import Image

SIZE = 384
OUT = Path(__file__).resolve().parents[1] / "game/assets/v11"
V, U = np.mgrid[0:SIZE, 0:SIZE] / SIZE
TAU = np.pi * 2


def noise(x, y, cols, rows, seed):
    """Periodic value noise, also valid for coordinates outside the unit square."""
    table = np.random.default_rng(seed).uniform(-1, 1, (rows, cols))
    xx, yy = x * cols, y * rows
    fx, fy = xx % 1, yy % 1
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    i, j = np.floor(xx).astype(int) % cols, np.floor(yy).astype(int) % rows
    a = table[j, i] * (1 - fx) + table[j, (i + 1) % cols] * fx
    b = table[(j + 1) % rows, i] * (1 - fx) + table[(j + 1) % rows, (i + 1) % cols] * fx
    return a * (1 - fy) + b * fy


def indexed(col, row, cols, rows, seed):
    table = np.random.default_rng(seed).uniform(-1, 1, (rows, cols))
    return table[np.asarray(row, int) % rows, np.asarray(col, int) % cols]


def save(name, base, variation, height, strength, tint=(1, 1, 1)):
    rgb = np.asarray(base) + variation[..., None] * np.asarray(tint)
    Image.fromarray(np.uint8(np.clip(rgb, 0, 255))).save(OUT / (name + ".png"), optimize=True)
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * -strength
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * strength
    normals = np.stack((dx, dy, np.ones_like(dx)), axis=-1)
    normals /= np.linalg.norm(normals, axis=-1)[..., None]
    Image.fromarray(np.uint8((normals + 1) * 127.5)).save(OUT / (name + "_n.png"), optimize=True)


def finishes():
    OUT.mkdir(exist_ok=True, parents=True)
    grain = noise(U, V, 99, 99, 104)
    cloud = noise(U, V, 5, 5, 21)
    fine = noise(U, V, 29, 29, 12)
    plaster = cloud * 7 + fine * 4 + grain * 2
    save("lime", (213, 203, 177), plaster, fine * .32 + grain * .18, .45)
    # Uneven courses of river stone and pale lime mortar.
    warped = (V + .007 * noise(U, V, 10, 7, 42)) * 9
    row, v = np.floor(warped), warped % 1
    shift = indexed(0, row, 1, 9, 8)
    col_coord = (U + .012 * fine) * 6 + shift
    col, u = np.floor(col_coord), col_coord % 1
    d = np.minimum(np.minimum(u, 1-u), np.minimum(v, 1-v) * .75)
    stone = np.clip((d-.025)/.07, 0, 1)
    rubble = 17 + stone * (indexed(col, row, 6, 9, 33) * 23 - 22) + 10 * fine + 5 * grain
    save("fieldstone", (133, 129, 111), rubble, stone * 1.6 + fine * .24, 1.45)
    # Sawn boards have distinct hue, a narrow rebate, knots and bent growth rings.
    for name, x, y, rows in [("boarding", U, V, 12), ("logs", V, U, 10)]:
        k = np.floor(x * rows)
        across = x * rows % 1
        knot_y = .5 + .38 * indexed(0, k, 1, rows, 72)
        dist_y = (y - knot_y + .5) % 1 - .5
        knot = np.exp(-((across-.48)**2/.10 + dist_y**2/.002))
        grain_phase = 7 * across + .39 * np.sin(y * TAU) + knot * 2 + .22 * noise(x, y, rows, 4, 17)
        rings = np.sin(grain_phase * TAU) * .6 + .4 * np.sin(grain_phase * TAU * 2)
        lip = np.clip(np.minimum(across, 1-across) * 18, 0, 1)
        roundness = np.sin(across*np.pi) if name=="logs" else 0
        variation = indexed(0, k, 1, rows, 21)*12 + 6*rings + 8*cloud + 5*roundness - 39*(1-lip) - 16*knot
        save(name, (126, 96, 68) if name=="boarding" else (104,80,62), variation, lip*1.1 + roundness*.9 + rings*.13, .92)
    for name, base, cols, rows in [("clay",(161,84,58),9,7),("shakes",(103,94,77),11,7),("slate",(84,92,94),9,7)]:
        row = np.floor(V * rows)
        u = (U * cols + (row % 2)*.5) % 1
        curve = .32*(2*u-1)**2 if name=="clay" else .06*np.sin(TAU*u)
        # Re-evaluate the earlier course where the rounded tile tail ends.
        reveal = V*rows % 1 > 1-curve
        row = row + reveal
        xx = U * cols + (row % 2)*.5
        col, u = np.floor(xx), xx % 1
        local = V*rows-row
        lower = 1-(.32*(2*u-1)**2 if name=="clay" else .06*np.sin(TAU*u))
        seam = np.clip(np.minimum(u, 1-u)*30, 0, 1)
        bevel = np.clip((lower-local)*16, 0, 1)
        split = noise(U, V, 69 if name=="shakes" else 39, 6 if name=="shakes" else 31, 92)
        tone = indexed(col, row, cols, rows, 102)*15 + 5*split + 4*cloud + 6*local - 21*(1-seam) - 23*(1-bevel)
        save(name, base, tone, seam*.48 + bevel*.93 + local*1.3 + split*.16, 1.12)
    ribs = np.exp(-((np.minimum(U*5%1, 1-U*5%1))/.045)**2)
    save("zinc",(101,109,108),ribs*19 + cloud*5+grain*1.3,ribs*1.7+fine*.03,1.)

def openings():
    """Paired colour plates for the shared window quad and the night-light shader."""
    x = abs(U-.5)
    y = abs(V-.5)
    edge = np.maximum(x/.5,y/.5)
    rail = (edge>.88) | (x<.02) | (abs(V-.47)<.019)
    reveal = (edge>.85) | (x<.034) | (abs(V-.47)<.034)
    wood = 5*noise(U,V,4,50,5)+3*np.sin(V*TAU*32)
    frame = np.array([96,77,58])[None,None,:]+wood[...,None]
    for name in ["sash","sash_night"]:
        sky = np.array([119,150,155]) if name=="sash" else np.array([221,166,91])
        depth = np.array([42,67,68]) if name=="sash" else np.array([137,88,44])
        landscape = .59+.08*np.sin(U*TAU)+.06*noise(U,V,5,2,7)
        soft = np.clip((V-landscape)*9+.6,0,1)
        panes = sky + (depth-sky)*soft[...,None]
        lace = np.clip((x-.29+.055*np.cos(V*TAU*.8))*10,0,1) * (.55+.13*np.cos(U*TAU*30))
        panes = panes*(1-lace[...,None])+np.array([198,186,159])*lace[...,None]
        panes = np.where(reveal[...,None],panes*.64,panes)
        rgb = np.where(rail[...,None],frame,panes)
        Image.fromarray(rgb.clip(0,255).astype('uint8')).save(OUT/(name+'.png'),optimize=True)
    grain = noise(U,V,40,4,15)*9+np.sin(U*TAU*38+np.sin(V*TAU)*.7)*3
    rgb = np.array([116,84,59])+grain[...,None]
    seam = np.minimum(U*7%1,1-U*7%1)
    rgb -= (np.clip(1-seam*20,0,1)*18)[...,None]
    for left,right,top,bottom in [(.14,.46,.12,.43),(.54,.86,.12,.43),(.14,.46,.54,.88),(.54,.86,.54,.88)]:
        inset = np.minimum(np.minimum(U-left,right-U),np.minimum(V-top,bottom-V))
        rgb -= (np.clip(inset*95,0,1)*15)[...,None]
        rgb += ((inset>0)&(inset<.012))[...,None]*12
    Image.fromarray(rgb.clip(0,255).astype('uint8')).save(OUT/'entry.png',optimize=True)

if __name__=="__main__":
    finishes()
    openings()
