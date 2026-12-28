import hashlib
import itertools
import json
import math

import numpy as np
from PIL import Image, ImageColor
from rasterio.features import rasterize
from rasterio.transform import from_origin

from .buildings import buildings, model
from .geo import ROOT, dump, inverse
from .preview import annotate
from .roads import roads
from .terrain import Terrain
from .validation import audit
from .vectors import osm, parts
from .vegetation import COLORS, land, vegetation
from .water import water


def build(cfg, area, out, only):
    out.mkdir(parents=True, exist_ok=True)
    source = {k: ROOT / v for k, v in cfg["sources"].items() if v}
    for key, path in source.items():
        sidecar = path.with_suffix(path.suffix + ".source.json")
        if sidecar.exists():
            from shapely.geometry import box

            info = json.loads(sidecar.read_text(encoding="utf8"))
            if not box(*info["bounds"]).covers(area):
                raise ValueError(f"{key}: zdroj nepokrývá hranice, spusťte fetch")
    step = cfg["spacing_m"]
    terrain = Terrain(source["dem"], area, step)
    fingerprint = hashlib.sha256(
        json.dumps([area.bounds, step, cfg["sector_m"], cfg["texture_m"]]).encode()
    ).hexdigest()
    if only != "all" and (
        not (out / "world.json").exists()
        or json.loads((out / "world.json").read_text())["grid_id"] != fingerprint
    ):
        raise ValueError("Po změně souřadnicové sítě spusťte úplnou generaci")
    errors = []
    features = list(osm(source["osm"], area, errors))
    overrides = json.loads(
        (ROOT / "game/custom/overrides.json").read_text(encoding="utf8")
    )
    features = [
        (i, t | overrides.get(i, {}), g, r)
        for i, t, g, r in features
        if not overrides.get(i, {}).get("hide")
    ]
    modules = cfg["modules"]
    homes = (
        buildings(source.get("buildings"), features, area, overrides)
        if modules["buildings"]
        else []
    )
    network = list(roads(features, area)) if modules["roads"] else []
    lands = list(land(features, area))
    waters = []
    fences = []
    culverts = []
    for uid, t, g, _ in features:
        if modules["water"] and t.get("tunnel") == "culvert":
            for pipe in parts(g.intersection(area), "LineString"):
                pts = list(pipe.coords)
                culverts.append(
                    {
                        "id": uid,
                        "tags": t,
                        "ends": [
                            [terrain.local(*a), terrain.local(*b)]
                            for a, b in [(pts[0], pts[1]), (pts[-1], pts[-2])]
                        ],
                    }
                )
            continue
        shape = water(t, g) if modules["water"] else None
        if shape is not None and not shape.is_empty:
            waters.append(shape.intersection(area))
        if modules["fences"] and t.get("barrier") == "fence":
            for line in parts(g.intersection(area), "LineString"):
                pts = list(line.segmentize(4).coords)
                fences.extend(
                    [
                        [terrain.local(*a), terrain.local(*b)]
                        for a, b in itertools.pairwise(pts)
                    ]
                )
    # Partial runs rebuild dependent products when their inputs changed.
    hashes = {k: hashlib.sha256(p.read_bytes()).hexdigest() for k, p in source.items()}
    keys = {
        "terrain": [hashes["dem"]],
        "land": [hashes["osm"]],
        "water": [hashes["osm"], hashes["dem"], modules["water"]],
        "roads": [hashes["osm"], hashes["dem"], modules["roads"]],
        "buildings": [hashes, modules["buildings"], cfg["seed"]],
        "fences": [hashes["osm"], hashes["dem"], modules["fences"]],
        "vegetation": [hashes, modules, cfg["seed"], cfg["trees_per_hectare"]],
    }
    stamps = {
        k: hashlib.sha256(
            json.dumps(
                [v, overrides if k != "terrain" else {}], sort_keys=True
            ).encode()
        ).hexdigest()
        for k, v in keys.items()
    }
    previous = (
        json.loads((out / "layers.json").read_text())
        if (out / "layers.json").exists()
        else {}
    )

    def active(name):
        return only in ("all", name) or stamps[name] != previous.get(name)

    if active("terrain"):
        terrain.grid.astype("<f4").tofile(out / "height.f32")
    if active("buildings"):
        dump(
            out / "buildings.json",
            [model(i, t, g, terrain, cfg["seed"]) for i, t, g in homes],
        )
    if active("vegetation"):
        excluded = [r["polygon"] for r in network] + [g for _, _, g in homes] + waters
        dump(
            out / "vegetation.json",
            vegetation(
                features,
                lands,
                excluded,
                cfg["trees_per_hectare"],
                cfg["seed"],
                terrain,
            )
            if modules["vegetation"]
            else [],
        )
    if active("water"):
        dump(out / "culverts.json", culverts)
    if active("fences"):
        dump(out / "fences.json", fences)
    road_colors = ["#636766", "#ac9476", "#a4a39a"]
    road_shapes = []
    bridges = []
    for r in network:
        surf = r["surface"]
        color = (
            1
            if surf in ("asphalt", "paved", "concrete")
            else 3
            if surf in ("paving_stones", "sett", "cobblestone")
            else 2
        )
        road_shapes.append((r["polygon"], color))
        if r["tags"].get("bridge", "no") != "no":
            pts = list(r["line"].segmentize(2).coords)
            a, b = pts[0], pts[-1]
            heights = np.linspace(
                terrain.height(*a) + 0.15, terrain.height(*b) + 0.15, len(pts)
            )
            bridges.append(
                [
                    r["width"],
                    [
                        terrain.local(*p, max(h, terrain.height(*p) + 0.12))
                        for p, h in zip(pts, heights)
                    ],
                ]
            )
    if active("roads"):
        dump(out / "bridges.json", bridges)
        dump(
            out / "network.json",
            [
                {
                    **{
                        k: r[k]
                        for k in (
                            "id",
                            "part",
                            "tags",
                            "width",
                            "surface",
                            "node_ids",
                            "original_xy",
                        )
                    },
                    "clipped_xy": list(r["line"].coords),
                }
                for r in network
            ],
        )
    pixel = cfg["texture_m"]
    w, s, e, n = area.bounds
    shape = (math.ceil((n - s) / pixel), math.ceil((e - w) / pixel))

    def mask(items):
        return (
            rasterize(
                items,
                out_shape=shape,
                transform=from_origin(w, n, pixel, pixel),
                dtype="uint8",
            )
            if items
            else np.zeros(shape, np.uint8)
        )

    def colored(items, colors):
        a = Image.fromarray(mask(items)).convert("P")
        a.putpalette([v for c in colors for v in ImageColor.getrgb(c)])
        return a

    land_img = colored(
        [
            (g, list(COLORS).index(k) + 1)
            for _, k, g in sorted(lands, key=lambda x: -x[2].area)
        ],
        ["#94a56e", *COLORS.values()],
    )
    road_img = colored(road_shapes, ["#000000", *road_colors])
    water_img = colored([(g, 1) for g in waters], ["#000000", "#5f98a2"])
    for layer, img in [("land", land_img), ("water", water_img), ("roads", road_img)]:
        if active(layer):
            if layer != "land":
                img.info["transparency"] = 0
            img.save(out / (layer + ".png"))
    preview = land_img.convert("RGB")
    for img in (water_img, road_img):
        preview.paste(
            img.convert("RGB"),
            mask=Image.fromarray((np.asarray(img) > 0).astype("uint8") * 255),
        )
    home_mask = mask([(g, 1) for _, _, g in homes])
    preview.paste(
        "#944f3e",
        (0, 0, preview.width, preview.height),
        Image.fromarray(home_mask * 255),
    )
    preview.thumbnail((1200, 1200))
    annotate(preview, terrain, cfg, out / "preview.png")
    middle = inverse.transform(terrain.cx, terrain.cy)
    from .geo import forward

    # Local Jacobian maps small longitude/latitude offsets to UTM metres.
    dx = (
        np.subtract(
            forward.transform(middle[0] + 0.0001, middle[1]), [terrain.cx, terrain.cy]
        )
        * 10000
    )
    dy = (
        np.subtract(
            forward.transform(middle[0], middle[1] + 0.0001), [terrain.cx, terrain.cy]
        )
        * 10000
    )
    cells = int(cfg["sector_m"] / step)
    if cells < 1 or cells * step != cfg["sector_m"]:
        raise ValueError("Sektor musí být násobkem kroku")
    nz, nx = terrain.grid.shape
    from shapely.geometry import Point

    spawn_target = Point(forward.transform(*cfg["anchors_lon_lat"][0]))
    spawn = next(
        (
            r["line"].interpolate(0.5, normalized=True)
            for r in sorted(network, key=lambda r: r["line"].distance(spawn_target))
            if r["tags"]["highway"] in ("residential", "tertiary", "service")
        ),
        area.centroid,
    )
    dump(
        out / "world.json",
        {
            "name": cfg["name"],
            "grid_id": fingerprint,
            "origin": [terrain.cx, terrain.cy],
            "lonlat": middle,
            "dx": dx.tolist(),
            "dy": dy.tolist(),
            "nx": nx,
            "nz": nz,
            "step": step,
            "cells": cells,
            "spawn": terrain.local(spawn.x, spawn.y),
            "quality": cfg["quality"],
            "fog": cfg["fog"],
        },
    )
    report = {
        "area_km2": area.area / 1e6,
        "bounds_utm": area.bounds,
        "buildings": len(homes),
        "road_km": sum(r["line"].length for r in network) / 1000,
        "sectors": math.ceil((nx - 1) / cells) * math.ceil((nz - 1) / cells),
        "min_m_Bpv": float(terrain.grid.min()),
        "max_m_Bpv": float(terrain.grid.max()),
        "input_sha256": hashes,
        "missing": {
            k: sum(k not in t for _, t, _ in homes)
            for k in ("height", "building:levels", "roof:shape")
        },
        "estimates": [
            "Výšky a střechy podle atributů jednotlivých budov",
            "Fasády, otvory, komíny",
            "Stromy mimo mapované body",
            "Šířky cest bez značky width",
        ],
        "geometry_repairs": errors,
        "licenses": [
            "© OpenStreetMap contributors – ODbL 1.0",
            "ČÚZK, 2026 – DMR 5G a INSPIRE BU, CC BY 4.0, viz docs/zdroje.md",
        ],
    }
    report["sources"] = {}
    for k, path in source.items():
        sidecar = path.with_suffix(path.suffix + ".source.json")
        report["sources"][k] = (
            json.loads(sidecar.read_text(encoding="utf8"))["url"]
            if sidecar.exists()
            else str(cfg["sources"][k])
        )
    dump(out / "layers.json", stamps)
    models = json.loads((out / "buildings.json").read_text(encoding="utf8"))
    report["validation"] = audit(
        terrain, homes, models, network, area, cfg["anchors_lon_lat"]
    )
    report["bridges"] = len(bridges)
    report["culverts"] = len(culverts)
    dump(out / "report.json", report)
    return report
