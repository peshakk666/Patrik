import json
import math
from pathlib import Path

from pyproj import Transformer
from shapely.geometry import box

ROOT = Path(__file__).resolve().parents[1]
forward = Transformer.from_crs(4326, 32633, always_xy=True)
inverse = Transformer.from_crs(32633, 4326, always_xy=True)


def bounds(cfg):
    if cfg["bounds_utm"]:
        return box(*cfg["bounds_utm"])
    x, y = zip(*(forward.transform(*p) for p in cfg["anchors_lon_lat"]))
    radius = cfg["landscape_radius_m"] + cfg["margin_m"]
    return box(
        math.floor((min(x) - radius) / 100) * 100,
        math.floor((min(y) - radius) / 100) * 100,
        math.ceil((max(x) + radius) / 100) * 100,
        math.ceil((max(y) + radius) / 100) * 100,
    )


def dump(path, value):
    temp = path.with_suffix(path.suffix + ".part")
    temp.write_text(
        json.dumps(value, ensure_ascii=False, separators=(",", ":"), allow_nan=False),
        encoding="utf8",
    )
    temp.replace(path)
