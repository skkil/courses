"""How heights.tif was made. You don't need to run this, unless you want another mountain.
Source: U.S. Geological Survey, 3D Elevation Program, 1/3 arc-second tile n45w072 of July 29, 2026.
All 3DEP products are in the public domain. The file is read over the internet, only the part we need.
Changes to the data: cut out, resampled to a square 10 m grid in UTM zone 19 (cubic), rounded to 0.1 m."""
import numpy as np
import rasterio
from rasterio.transform import from_origin
from rasterio.vrt import WarpedVRT
from rasterio.windows import from_bounds
from rasterio.enums import Resampling

URL = ("/vsicurl/https://prd-tnm.s3.amazonaws.com/StagedProducts/Elevation/13/TIFF/"
       "historical/n45w072/USGS_13_n45w072_20260729.tif")
WEST, NORTH = 313600, 4906700          # upper left corner, in meters (EPSG:26919)
ROWS, COLS, CELL = 440, 700, 10

grid = from_origin(WEST, NORTH, CELL, CELL)
with rasterio.open(URL) as tile:
    with WarpedVRT(tile, crs="EPSG:26919", transform=grid, width=COLS, height=ROWS,
                   resampling=Resampling.cubic) as view:
        z = np.round(view.read(1), 1)

with rasterio.open("heights.tif", "w", driver="GTiff", width=COLS, height=ROWS, count=1,
                   dtype="float32", crs="EPSG:26919", transform=grid,
                   compress="deflate", predictor=2) as out:
    out.write(z, 1)
    out.update_tags(SOURCE="U.S. Geological Survey, 3DEP 1/3 arc-second, tile n45w072, 2026-07-29",
                    LICENSE="public domain", UNIT="heights in meters above NAVD 88",
                    CHANGES="cut, resampled to 10 m in EPSG:26919 (cubic), rounded to 0.1 m")
print(z.shape, z.min(), z.max())
