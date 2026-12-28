"""Audit projected geometry against exported vertices and OSM node identities."""

import math
from collections import Counter

import numpy as np
from shapely.geometry import Point

from .geo import forward, inverse


def audit(terrain, homes, models, network, area, anchors):
    ids = [m["id"] for m in models]
    if len(set(ids)) != len(ids):
        raise ValueError("Duplicitní ID budovy")
    residual = 0.0
    model_by_id = {m["id"]: m for m in models}
    for uid, _, g in homes:
        m = model_by_id[uid]
        for x, _, z in m["mesh"]["foundation"]:
            point = Point(x + terrain.cx, terrain.cy - z)
            residual = max(residual, g.boundary.distance(point))
    if residual > 0.002:
        raise ValueError("Půdorys neodpovídá zdrojové geometrii")
    refs = {}
    usage = Counter()
    for road in network:
        for node, xy in zip(road["node_ids"], road["original_xy"], strict=True):
            if node in refs and refs[node] != xy:
                raise ValueError("Rozpadlý uzel OSM " + node)
            refs[node] = xy
            if area.covers(Point(xy)):
                usage[node] += 1
    max_error = 0.0
    for lon, lat in anchors:
        x, y = forward.transform(lon, lat)
        a, b = inverse.transform(x, y)
        max_error = max(
            max_error, math.hypot(*(np.array(forward.transform(a, b)) - [x, y]))
        )
    return {
        "max_footprint_residual_m": residual,
        "shared_road_nodes": sum(v > 1 for v in usage.values()),
        "roundtrip_m": max_error,
        "source_buildings": dict(Counter(t["source"] for _, t, _ in homes)),
        "unique_building_ids": len(ids),
        "sample_step_m": terrain.step,
        "axes": "X east, -Z grid north, Y Bpv",
    }
