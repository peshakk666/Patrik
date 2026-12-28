import argparse
import json

from shapely.geometry import box

from .geo import ROOT, bounds, forward
from .publish import publish
from .sources import fetch, urls


def main():
    p = argparse.ArgumentParser()
    p.add_argument("command", choices=["fetch", "generate", "urls"])
    p.add_argument("--config", default=str(ROOT / "config/world.json"))
    p.add_argument("--sample", action="store_true")
    p.add_argument("--refresh", action="store_true")
    p.add_argument(
        "--only",
        default="all",
        choices=[
            "all",
            "terrain",
            "buildings",
            "roads",
            "water",
            "vegetation",
            "land",
            "fences",
        ],
    )
    args = p.parse_args()
    with open(args.config, encoding="utf8") as f:
        cfg = json.load(f)
    if cfg["epsg"] != 32633:
        p.error("Podporované CRS je EPSG:32633")
    area = bounds(cfg)
    if args.command == "urls":
        print(json.dumps(urls(area, cfg["spacing_m"]), indent=2))
        return
    if args.command == "fetch":
        fetch(cfg, area, args.refresh)
        return
    out = ROOT / "game/generated"
    if args.sample:
        x, y = map(round, forward.transform(*cfg["anchors_lon_lat"][0]))
        area = box(x - 128, y - 128, x + 128, y + 128)
        out = ROOT / "data/processed/sample"
    report = publish(cfg, area, out, args.only)
    if not args.sample:
        from .v4_art import bake_world
        bake_world()
        from . import v5_art
        v5_art.textures()
        v5_art.bake_world()
        from . import v6_art
        v6_art.textures()
        v6_art.bake_world()
        from . import v7_art
        v7_art.bake()
    print(
        {
            k: report[k]
            for k in (
                "area_km2",
                "buildings",
                "road_km",
                "sectors",
                "min_m_Bpv",
                "max_m_Bpv",
            )
        }
    )


if __name__ == "__main__":
    main()
