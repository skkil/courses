"""Draws figures/walk_map.pdf for the project (no text in it, the labels are set by LaTeX)
and prints the points of the height profiles. Run it in the folder figures."""
import sys
sys.path.insert(0, "../project")
import matplotlib.pyplot as plt
import numpy as np
import rasterio
from walk import *

with rasterio.open("../project/heights.tif") as src:
    z = src.read(1).astype(float).round(1)
a = angles(z)
top, goal = (219, 255), (378, 654)
ways = {"safe": cheapest(2 ** (a / 5), top, goal)[0], "line": straight(top, goal),
        "down": descend(z, (219, 258)), "lake": descend(z, top)}

rows, cols = z.shape
x, y = (np.arange(cols) + 0.5) / 100, (rows - np.arange(rows) - 0.5) / 100      # in km
fig = plt.figure(figsize=(100 / 25.4, 100 / 25.4 * rows / cols))
ax = fig.add_axes([0, 0, 1, 1])
ax.axis("off")
shade = np.where(a > 40, 0.62, np.where(a > 30, 0.82, 1.0))
ax.imshow(shade, cmap="gray", vmin=0, vmax=1, extent=(0, cols / 100, 0, rows / 100), interpolation="none")
blue, mid, dark = (31 / 255, 58 / 255, 110 / 255), (0.52, 0.62, 0.78), "0.0"
ax.contour(x, y, z, np.arange(700, 1900, 100) + 0.05, colors=[mid], linewidths=0.45)
def draw(name, **how):
    p = ways[name]
    ax.plot((p[:, 1] + 0.5) / 100, (rows - p[:, 0] - 0.5) / 100, solid_capstyle="round", **how)
draw("lake", color=dark, lw=0.9)
draw("down", color=dark, lw=0.9)
draw("line", color=dark, lw=0.9, ls=(0, (5, 2.5)))
draw("safe", color=blue, lw=2.2)
ax.set_xlim(0, cols / 100)
ax.set_ylim(0, rows / 100)
fig.savefig("walk_map.pdf", dpi=600)

for name, p in ways.items():
    s = np.concatenate([[0], np.cumsum(lengths(p))]) / 1000
    h = height(z, p)
    t = np.linspace(0, s[-1], 60)
    print(name, "".join(f"({u:.2f},{v:.0f})" for u, v in zip(t, np.interp(t, s, h))))
    print("   end", (p[-1][1] + 0.5) / 100, (rows - p[-1][0] - 0.5) / 100)
