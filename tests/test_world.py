import json
import math
import unittest
from pathlib import Path

import numpy as np
from shapely.geometry import box

from tools.buildings import model
from tools.geo import ROOT, bounds, forward
from tools.terrain import Terrain

CFG = json.loads((ROOT / "config/world.json").read_text(encoding="utf8"))


class SyntheticGeometry(unittest.TestCase):
    """Syntetické vstupy výhradně pro automatické testy."""

    def setUp(self):
        t = self.t = Terrain.__new__(Terrain)
        t.grid = np.array([[10, 16], [12, 24]], np.float32)
        t.step = 2
        t.w = t.s = 0
        t.n = t.e = 2
        t.cx = t.cy = 1

    def test_triangle_height(self):
        self.assertAlmostEqual(self.t.height(0.5, 1.5), 12)
        self.assertAlmostEqual(self.t.height(1.5, 0.5), 19)
        self.assertEqual(self.t.local(2, 2), [1, 16, -1])

    def test_estimates_repeat(self):
        args = ("synthetic", {"building": "garage"}, box(0, 0, 2, 2), self.t, 7)
        a = model(*args)
        self.assertEqual(a, model(*args))
        self.assertIn("height", a["estimated"])
        self.assertTrue(a["mesh"]["roof"])


class RealMap(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.out = ROOT / "game/generated"
        if not (cls.out / "world.json").exists():
            raise unittest.SkipTest("Nejprve vygenerujte mapu")
        cls.world = json.loads((cls.out / "world.json").read_text(encoding="utf8"))
        cls.report = json.loads((cls.out / "report.json").read_text(encoding="utf8"))

    def test_places_scale_orientation(self):
        z, s = (forward.transform(*p) for p in CFG["anchors_lon_lat"][:2])
        self.assertGreater(z[1], s[1])
        self.assertTrue(1190 < math.dist(z, s) < 1250)
        self.assertTrue(
            all(bounds(CFG).covers(__import__("shapely").Point(*pt)) for pt in (s, z))
        )
        for x, y in [z, s]:
            from tools.geo import inverse

            lon, lat = inverse.transform(x, y)
            d = np.array([lon, lat]) - self.world["lonlat"]
            estimate = (
                np.array(self.world["origin"])
                + d[0] * np.array(self.world["dx"])
                + d[1] * np.array(self.world["dy"])
            )
            self.assertLess(math.dist(estimate, [x, y]), 0.5)

    def test_sector_edges(self):
        raw = np.fromfile(self.out / "height.f32", dtype="<f4").reshape(
            self.world["nz"], self.world["nx"]
        )
        c = self.world["cells"]
        for col in range(c, raw.shape[1] - 1, c):
            left = raw[:, col - c : col + 1]
            right = raw[:, col : col + c + 1]
            np.testing.assert_array_equal(left[:, -1], right[:, 0])
        self.assertAlmostEqual(float(raw.min()), self.report["min_m_Bpv"])

    def test_vector_alignment(self):
        checks = self.report["validation"]
        self.assertLess(checks["max_footprint_residual_m"], 0.002)
        self.assertGreater(checks["shared_road_nodes"], 0)
        self.assertEqual(checks["unique_building_ids"], self.report["buildings"])


class Publication(unittest.TestCase):
    def test_failed_build_preserves_previous_map(self):
        import tempfile
        from unittest.mock import patch

        from tools.publish import publish

        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "generated"
            out.mkdir()
            (out / "world.json").write_text("prior", encoding="utf8")
            with (
                patch(
                    "tools.publish.build", side_effect=ValueError("synthetic failure")
                ),
                self.assertRaises(ValueError),
            ):
                publish({}, None, out, "all")
            self.assertEqual((out / "world.json").read_text(), "prior")
            self.assertFalse((out.parent / ".generated.lock").exists())


class RealVegetation(unittest.TestCase):
    def test_crowns_clear_roads_and_houses(self):
        from shapely import STRtree, points

        from tools.buildings import buildings
        from tools.roads import roads
        from tools.vectors import osm

        out = ROOT / "game/generated"
        if not (out / "vegetation.json").exists():
            raise unittest.SkipTest("Nejprve vygenerujte mapu")
        area = bounds(CFG)
        features = list(osm(ROOT / CFG["sources"]["osm"], area, []))
        overrides = json.loads(
            (ROOT / "game/custom/overrides.json").read_text(encoding="utf8")
        )
        homes = buildings(ROOT / CFG["sources"]["buildings"], features, area, overrides)
        obstacles = [g for _, _, g in homes] + [
            r["polygon"] for r in roads(features, area)
        ]
        index = STRtree(obstacles)
        origin = json.loads((out / "world.json").read_text())["origin"]
        rows = json.loads((out / "vegetation.json").read_text())
        centers = points([(origin[0] + x, origin[1] - z) for _, (x, _, z), _ in rows])
        self.assertGreater(len(centers), 0)
        self.assertEqual(
            index.query(centers, predicate="dwithin", distance=2.44).size, 0
        )
