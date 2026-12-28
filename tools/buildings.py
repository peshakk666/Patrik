import hashlib
import itertools
import math

import numpy as np
from shapely import STRtree, constrained_delaunay_triangles
from shapely.geometry import LineString
from shapely.ops import split

from .vectors import cadastral, parts


def number(value, default):
    try:
        return float(str(value).strip().removesuffix(" m"))
    except ValueError:
        return default


def buildings(path, features, area, overrides):
    records = (
        [(i, t, g) for i, t, g in cadastral(path) if g.intersects(area)] if path else []
    )
    shapes = [r[2] for r in records]
    tree = STRtree(shapes)
    for i, t, g, _ in features:
        if not t.get("building") or g.area <= 0:
            continue
        matches = tree.query(g, predicate="intersects")
        if len(matches):
            best = max(matches, key=lambda j: g.intersection(shapes[j]).area)
            if g.intersection(shapes[best]).area > 0.3 * min(g.area, shapes[best].area):
                target = records[best][1]
                for key in ("height", "roof:shape", "building:levels", "building"):
                    if t.get(key) and (
                        key not in target
                        or target[key] == "yes"
                        or (
                            key == "building"
                            and target[key] in ("ancillary", "agriculture")
                            and t[key] != "yes"
                        )
                    ):
                        target[key] = t[key]
                        target.setdefault("osm_fields", {})[key] = i
                continue
        records.append((i, dict(t, source="OSM"), g))
    return [
        (
            i,
            t | overrides.get(i, {}) | {"manual_fields": list(overrides.get(i, {}))},
            g.intersection(area),
        )
        for i, t, g in records
        if not overrides.get(i, {}).get("hide")
    ]


def model(uid, t, geom, terrain, seed):
    key = int.from_bytes(hashlib.sha256(f"{uid}/{seed}".encode()).digest()[:4], "big")
    kind = t["building"]
    small = (
        kind in ("garage", "garages", "shed", "shelter", "carport") or geom.area < 36
    )
    farm = kind in ("agriculture", "barn", "farm_auxiliary", "stable")
    levels = number(
        t.get("building:levels"), 1 if small or farm or geom.area < 170 else 2
    )
    roof = t.get("roof:shape", "flat" if small else "gabled")
    height = number(
        t.get("height"), max(2.4, levels * 2.9) + (0 if roof == "flat" else 2.4)
    )
    rise = 0 if roof == "flat" else min(height * 0.34, 3.8)
    mesh = {"foundation": [], "walls": [], "roof": []}
    details = []

    def tri(group, *pts):
        a, b, c = np.array(pts)
        if np.linalg.norm(np.cross(b - a, c - a)) > 1e-6:
            mesh[group].extend(terrain.local(*p) for p in pts)

    def quad(group, a, b, c, d):
        tri(group, a, b, c)
        tri(group, a, c, d)

    for p in parts(geom, "Polygon"):
        ring = list(p.exterior.coords)
        sampled = p.segmentize(max(terrain.step, 2))
        base = max(terrain.height(*pt) for pt in sampled.exterior.coords) + 0.12
        eave = base + height - rise
        rect = np.array(p.minimum_rotated_rectangle.exterior.coords[:4])
        axes = np.roll(rect, -1, axis=0) - rect
        cross = axes[np.argmin(np.linalg.norm(axes, axis=1))]
        width = np.linalg.norm(cross)
        if width < 0.05:
            continue
        axis = cross / width
        center = rect.mean(axis=0)
        along = np.array([-axis[1], axis[0]])
        span = p.length + 1
        length = max(np.linalg.norm(axes, axis=1))
        planes = [(axis * 2 / width, 1), (-axis * 2 / width, 1)]
        if roof == "flat":
            planes = [(axis * 0, 0)]
        elif roof in ("skillion", "shed"):
            planes = [(axis / width, 0.5)]
        elif roof in ("hipped", "pyramidal"):
            run = width if roof == "hipped" else length
            planes.extend(
                [(along * 2 / run, length / run), (-along * 2 / run, length / run)]
            )

        def top(pt, eave=eave, center=center, planes=planes):
            return eave + rise * max(
                0,
                min(np.dot(np.array(pt) - center, d) + offset for d, offset in planes),
            )

        facets = []
        for idx, (slope, offset) in enumerate(planes):
            pieces = [p]
            for other, (slope2, offset2) in enumerate(planes):
                if idx == other:
                    continue
                normal = slope - slope2
                on_line = center + (offset2 - offset) * normal / np.dot(normal, normal)
                tangent = np.array([-normal[1], normal[0]]) / np.linalg.norm(normal)
                cut = LineString([on_line - span * tangent, on_line + span * tangent])
                pieces = [
                    piece
                    for source in pieces
                    for piece in parts(split(source, cut), "Polygon")
                    if np.dot(
                        np.array(piece.representative_point().coords[0]) - center,
                        normal,
                    )
                    + offset
                    - offset2
                    < 1e-8
                ]
            facets.extend(pieces)
        for half in facets:
            for face in constrained_delaunay_triangles(half).geoms:
                tri("roof", *[(x, y, top((x, y))) for x, y in face.exterior.coords[:3]])
            for a, b in zip(half.exterior.coords, list(half.exterior.coords)[1:]):
                if (
                    LineString([a, b]).distance(p.boundary) < 0.001
                    and p.boundary.distance(
                        LineString([a, b]).interpolate(0.5, normalized=True)
                    )
                    < 0.001
                ):
                    quad("walls", (*a, eave), (*b, eave), (*b, top(b)), (*a, top(a)))
        if kind in ("shelter", "carport", "roof"):
            for x, y in ring[:-1]:
                r = 0.14
                post = [(x - r, y - r), (x + r, y - r), (x + r, y + r), (x - r, y + r)]
                for a, b in zip(post, post[1:] + post[:1]):
                    quad(
                        "walls",
                        (*a, terrain.height(*a) - 0.1),
                        (*b, terrain.height(*b) - 0.1),
                        (*b, eave),
                        (*a, eave),
                    )
            continue
        for loop in [sampled.exterior, *sampled.interiors]:
            for a, b in zip(loop.coords, list(loop.coords)[1:]):
                quad(
                    "foundation",
                    (*a, terrain.height(*a) - 0.6),
                    (*b, terrain.height(*b) - 0.6),
                    (*b, base),
                    (*a, base),
                )
        for loop in [p.exterior, *p.interiors]:
            for a, b in zip(loop.coords, list(loop.coords)[1:]):
                quad("walls", (*a, base), (*b, base), (*b, eave), (*a, eave))
        edges = sorted(itertools.pairwise(ring), key=lambda ab: -math.dist(*ab))
        for facade, (start, end) in enumerate(edges[: 1 if small or farm else 4]):
            a, b = map(np.array, (start, end))
            delta = b - a
            length = np.linalg.norm(delta)
            if facade and length < 4:
                continue
            yaw = math.atan2(delta[1], delta[0])
            count = max(1, min(9, int(length / 3)))
            for k in range(count):
                pt = a + delta * (k + 0.5) / count
                door = facade == 0 and k == count // 2
                details.append(
                    [
                        "door" if door else "window",
                        terrain.local(*pt, base + (1 if door else 1.65)),
                        yaw,
                    ]
                )
                for story in range(1, min(5, int(levels))):
                    h = base + 1.65 + 2.9 * story
                    if h + 0.5 < eave:
                        details.append(["window", terrain.local(*pt, h), yaw])
        if not small and not farm:
            pt = p.representative_point().coords[0]
            details.append(["chimney", terrain.local(*pt, top(pt) + 0.4), yaw])
    anchor = geom.representative_point()
    return {
        "id": uid,
        "attributes": t,
        "anchor": terrain.local(anchor.x, anchor.y),
        "style": t.get(
            "style", "timber" if farm else ["cream", "ochre", "white"][key % 3]
        ),
        "mesh": mesh,
        "details": details,
        "roof": roof,
        "height": height,
        "estimated": [
            k for k in ("height", "building:levels", "roof:shape") if k not in t
        ],
        "manual_fields": t.get("manual_fields", []),
        "replacement": t.get("scene", ""),
    }
