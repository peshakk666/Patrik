import random

from shapely import STRtree
from shapely.geometry import Point

from .vectors import parts

COLORS = {
    "forest": "#52734b",
    "wood": "#52734b",
    "meadow": "#94a965",
    "grass": "#83a565",
    "farmland": "#b9a16c",
    "farmyard": "#ac9b7c",
    "garden": "#7fa566",
    "orchard": "#91a765",
    "scrub": "#708c58",
    "grassland": "#9fae6b",
    "residential": "#a8ac83",
}


def land(features, area):
    for uid, t, g, _ in features:
        key = t.get("landuse", t.get("natural", t.get("leisure", "")))
        if key in COLORS and g.area:
            for p in parts(g.intersection(area), "Polygon"):
                yield uid, key, p


def vegetation(features, lands, excluded, density, seed, terrain):
    tree = STRtree(excluded)
    result = []
    occupied = set()

    def plant(pt, kind, rng):
        cell = (int((pt.x - terrain.w) // 3), int((pt.y - terrain.s) // 3))
        if cell in occupied or len(tree.query(pt.buffer(2.5), predicate="intersects")):
            return
        occupied.add(cell)
        result.append(
            [kind, terrain.local(pt.x, pt.y), round(rng.uniform(0.78, 1.22), 3)]
        )

    for uid, t, g, _ in features:
        if g.geom_type == "Point" and t.get("natural") in ("tree", "shrub"):
            plant(g, t["natural"], random.Random(f"{seed}/{uid}"))
    for uid, key, p in lands:
        ratio = {
            "forest": 1,
            "wood": 1,
            "scrub": 0.7,
            "orchard": 0.45,
            "garden": 0.12,
        }.get(key, 0)
        if not ratio:
            continue
        rng = random.Random(f"{seed}/{uid}")
        w, s, e, n = p.bounds
        for _ in range(round((e - w) * (n - s) * density * ratio / 10000)):
            pt = Point(rng.uniform(w, e), rng.uniform(s, n))
            if p.contains(pt):
                plant(
                    pt,
                    "shrub" if key == "scrub" or rng.random() < 0.14 else "tree",
                    rng,
                )
    return result
