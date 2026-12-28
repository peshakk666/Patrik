import numpy as np
import rasterio
from rasterio.transform import from_origin
from rasterio.warp import Resampling, reproject


class Terrain:
    def __init__(self, path, area, step):
        self.w, self.s, self.e, self.n = area.bounds
        self.step = step
        nx = (self.e - self.w) / step
        nz = (self.n - self.s) / step
        if step <= 0 or not nx.is_integer() or not nz.is_integer():
            raise ValueError("Rozměry hranice musí být násobkem vzorkování")
        self.grid = np.full((int(nz) + 1, int(nx) + 1), np.nan, dtype="float32")
        with rasterio.open(path) as src:
            reproject(
                rasterio.band(src, 1),
                self.grid,
                src_transform=src.transform,
                src_crs=src.crs,
                dst_crs="EPSG:32633",
                dst_transform=from_origin(
                    self.w - step / 2, self.n + step / 2, step, step
                ),
                src_nodata=src.nodata,
                dst_nodata=np.nan,
                resampling=Resampling.bilinear,
            )
        if not np.isfinite(self.grid).all():
            raise ValueError("DMR nepokrývá celé území")
        self.cx = (self.w + self.e) / 2
        self.cy = (self.n + self.s) / 2

    def height(self, x, y):
        col = np.clip((x - self.w) / self.step, 0, self.grid.shape[1] - 1)
        row = np.clip((self.n - y) / self.step, 0, self.grid.shape[0] - 1)
        i = min(int(col), self.grid.shape[1] - 2)
        j = min(int(row), self.grid.shape[0] - 2)
        a, b = col - i, row - j
        h = self.grid[j : j + 2, i : i + 2]
        if a + b <= 1:
            return float(h[0, 0] * (1 - a - b) + h[0, 1] * a + h[1, 0] * b)
        return float(h[1, 1] * (a + b - 1) + h[0, 1] * (1 - b) + h[1, 0] * (1 - a))

    def local(self, x, y, h=None):
        return [
            round(x - self.cx, 3),
            round(self.height(x, y) if h is None else h, 3),
            round(self.cy - y, 3),
        ]
