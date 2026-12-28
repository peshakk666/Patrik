"""Small-area public endpoints. Validate cached footprints before reuse."""

import hashlib
import json
import shutil
import xml.etree.ElementTree as ET
from urllib.parse import urlencode
from urllib.request import Request, urlopen

import rasterio
from rasterio.warp import transform_bounds
from shapely.geometry import box

from .geo import ROOT, dump

DMR = "https://ags.cuzk.gov.cz/arcgis2/rest/services/dmr5g/ImageServer"
BU = "https://services.cuzk.gov.cz/wfs/inspire-bu-wfs.asp"
OSM = "https://api.openstreetmap.org/api/0.6/map"


def urls(area, step):
    w, s, e, n = area.bounds
    half = step / 2
    dem_box = (w - half, s - half, e + half, n + half)
    lonlat = transform_bounds(32633, 4326, w, s, e, n)
    csv = lambda a: ",".join(map(str, a))
    return {
        "osm": OSM + "?" + urlencode({"bbox": csv(lonlat)}),
        "dem": DMR
        + "/exportImage?"
        + urlencode(
            {
                "bbox": csv(dem_box),
                "bboxSR": 32633,
                "imageSR": 32633,
                "size": csv((round((e - w) / step) + 1, round((n - s) / step) + 1)),
                "format": "tiff",
                "pixelType": "F32",
                "interpolation": "RSP_BilinearInterpolation",
                "renderingRule": '{"rasterFunction":"None"}',
                "f": "image",
            }
        ),
        "buildings": BU
        + "?"
        + urlencode(
            {
                "service": "WFS",
                "version": "2.0.0",
                "request": "GetFeature",
                "typeNames": "bu:Building",
                "srsName": "urn:ogc:def:crs:EPSG::32633",
                "bbox": csv(area.bounds) + ",urn:ogc:def:crs:EPSG::32633",
            }
        ),
    }


def validate(key, path):
    if key == "dem":
        with rasterio.open(path) as src:
            if src.count != 1 or not src.crs:
                raise ValueError("Chybí CRS nebo jednopásmové výšky")
            src.read(1)
    else:
        root = ET.parse(path).getroot()
        if key == "osm" and root.tag != "osm":
            raise ValueError("Očekáváno OSM XML")
        if key == "buildings" and (
            not root.tag.endswith("FeatureCollection")
            or root.get("numberReturned") != root.get("numberMatched")
        ):
            raise ValueError("Neúplná kolekce WFS. Rozdělte požadavek na menší území.")


def fetch(cfg, area, force):
    for key, url in urls(area, cfg["spacing_m"]).items():
        if not cfg["sources"].get(key):
            continue
        path = ROOT / cfg["sources"][key]
        path.parent.mkdir(parents=True, exist_ok=True)
        meta = path.with_suffix(path.suffix + ".source.json")
        if path.exists() and not force:
            old = json.loads(meta.read_text(encoding="utf8")) if meta.exists() else {}
            sufficient = not old or box(*old["bounds"]).covers(area)
            if sufficient and (
                key != "dem" or old.get("step", cfg["spacing_m"]) <= cfg["spacing_m"]
            ):
                validate(key, path)
                continue
        temp = path.with_suffix(".part")
        with (
            urlopen(
                Request(url, headers={"User-Agent": "ZernovGIS/1.0"}), timeout=180
            ) as src,
            temp.open("wb") as out,
        ):
            shutil.copyfileobj(src, out)
        validate(key, temp)
        temp.replace(path)
        dump(
            meta,
            {
                "url": url,
                "bounds": area.bounds,
                "step": cfg["spacing_m"],
                "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
            },
        )
