from .buildings import number
from .vectors import parts


def roads(features, area):
    widths = {
        "primary": 7,
        "secondary": 6.5,
        "tertiary": 6,
        "residential": 5,
        "service": 3,
        "track": 3,
        "path": 1.2,
        "footway": 1.6,
        "steps": 1.4,
        "cycleway": 2.5,
    }
    for uid, t, g, refs in features:
        if not t.get("highway") or g.geom_type != "LineString":
            continue
        category = t["highway"]
        width = max(0.5, number(t.get("width"), widths.get(category, 4)))
        surface = t.get(
            "surface",
            "ground" if category in ("path", "track", "bridleway") else "asphalt",
        )
        for idx, line in enumerate(parts(g.intersection(area), "LineString")):
            yield {
                "id": uid,
                "part": idx,
                "tags": t,
                "width": width,
                "surface": surface,
                "line": line,
                "node_ids": refs,
                "original_xy": list(g.coords),
                "polygon": line.buffer(width / 2),
            }
