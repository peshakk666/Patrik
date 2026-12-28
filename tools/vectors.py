import xml.etree.ElementTree as ET

import numpy as np
from shapely import make_valid, union_all
from shapely.geometry import LineString, Point, Polygon
from shapely.ops import polygonize

from .geo import forward


def parts(geometry, kind):
    if geometry.is_empty:
        return
    if geometry.geom_type == kind:
        yield geometry
    elif hasattr(geometry, "geoms"):
        for member in geometry.geoms:
            yield from parts(member, kind)


def tags(node):
    return {t.get("k"): t.get("v") for t in node.findall("tag")}


def osm(path, area, errors):
    root = ET.parse(path).getroot()
    nodes = {}
    for n in root.findall("node"):
        p = forward.transform(float(n.get("lon")), float(n.get("lat")))
        nodes[n.get("id")] = p
        if tags(n) and area.covers(Point(p)):
            yield "n" + n.get("id"), tags(n), Point(p), []
    ways = {}
    for w in root.findall("way"):
        refs = [r.get("ref") for r in w.findall("nd")]
        if len(refs) < 2 or not all(i in nodes for i in refs):
            continue
        coords = [nodes[i] for i in refs]
        line = LineString(coords)
        ways[w.get("id")] = line
        t = tags(w)
        if not t or not line.envelope.intersects(area):
            continue
        g = line
        if (
            refs[0] == refs[-1]
            and len(refs) > 3
            and any(
                k in t
                for k in ("building", "landuse", "natural", "water", "leisure", "area")
            )
        ):
            g = Polygon(coords)
        if not g.is_valid:
            errors.append("opraveno w" + w.get("id"))
            g = make_valid(g)
        yield "w" + w.get("id"), t, g, refs
    for r in root.findall("relation"):
        t = tags(r)
        if t.get("type") != "multipolygon":
            continue
        groups = {"outer": [], "inner": []}
        for m in r.findall("member"):
            role = m.get("role") or "outer"
            if role in groups and m.get("ref") in ways:
                groups[role].append(ways[m.get("ref")])
        outer = union_all(list(polygonize(groups["outer"])))
        g = outer.difference(union_all(list(polygonize(groups["inner"]))))
        if g.intersects(area):
            yield "r" + r.get("id"), t, g, []


def cadastral(path):
    root = ET.parse(path).getroot()
    if root.get("numberReturned") != root.get("numberMatched"):
        raise ValueError("Neúplná odpověď ČÚZK")
    for item in root.findall(".//{*}Building"):
        uid = item.findtext(".//{*}localId")
        t = {"building": "yes", "source": "ČÚZK INSPIRE BU"}
        use = item.find(".//{*}CurrentUse/{*}currentUse")
        if use is not None:
            t["building"] = use.get(
                "{http://www.w3.org/1999/xlink}title", "yes"
            ).lower()
        floors = item.findtext(".//{*}numberOfFloorsAboveGround")
        if floors:
            t["building:levels"] = floors
        height = item.findtext(".//{*}HeightAboveGround/{*}value")
        if height:
            t["height"] = height
        shapes = []
        for poly in item.findall(".//{*}geometry2D//{*}Polygon"):
            if not poly.get("srsName", "").endswith("32633"):
                raise ValueError("GML musí být v EPSG:32633")
            rings = [
                np.fromstring(node.text, sep=" ").reshape(-1, 2)
                for node in poly.findall(".//{*}posList")
            ]
            if rings:
                shapes.append(make_valid(Polygon(rings[0], rings[1:])))
        if shapes:
            yield uid, t, union_all(shapes)
