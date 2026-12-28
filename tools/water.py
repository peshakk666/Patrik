def water(t, g):
    if (
        t.get("natural") == "water"
        or t.get("water")
        or t.get("landuse") in ("reservoir", "basin")
    ):
        return g if g.area else None
    if (
        t.get("waterway") in ("stream", "ditch", "river", "drain", "canal")
        and g.length
        and not g.area
    ):
        try:
            width = float(t.get("width", 5 if t["waterway"] == "river" else 1.5))
        except ValueError:
            width = 1.5
        return g.buffer(max(0.3, width / 2))
