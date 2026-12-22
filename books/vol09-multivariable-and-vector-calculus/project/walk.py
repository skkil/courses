"""The safest walk down a mountain. Tools for the project of Volume 9.
A place is (row, column) in the grid. Heights and distances are in meters."""
from heapq import heappop, heappush
from math import hypot, inf

import numpy as np
from scipy.ndimage import map_coordinates

CELL = 10      # distance between neighboring grid points in m


def crossings(z, c):
    """Method 2.6: where the contour line c crosses the edges of the grid."""
    def along_rows(z):
        i, j = np.nonzero((z[:, :-1] < c) != (z[:, 1:] < c))
        p, q = z[i, j], z[i, j + 1]
        return i, j + (c - p) / (q - p)
    i, j = along_rows(z)
    l, k = along_rows(z.T)
    return np.concatenate([i, k]), np.concatenate([j, l])


def gradient(z):
    """Slopes toward the east and toward the north, by central differences."""
    south, east = np.gradient(z, CELL)
    return east, -south


def angles(z):
    """Steepness of the ground in degrees."""
    fx, fy = gradient(z)
    return np.degrees(np.arctan(np.hypot(fx, fy)))


def descend(z, start, step=0.5):
    """Follow minus the gradient, half a cell at a time, until it goes down no more."""
    fx, fy = gradient(z)
    way = [start]
    while len(way) < 100 or height(z, way[-1:]) < height(z, way[-100:-99]) - 0.5:
        i, j = way[-1]
        gx, gy = height(fx, way[-1:])[0], height(fy, way[-1:])[0]
        size = hypot(gx, gy)
        if size == 0:
            break
        i, j = i + step * gy / size, j - step * gx / size
        if not (0 <= i <= z.shape[0] - 1 and 0 <= j <= z.shape[1] - 1):
            break                        # the edge of the map
        way.append((i, j))
    return np.array(way)


def neighbors(here, shape):
    """The places next to here on the map, up to eight, each with its distance."""
    i, j = here
    for a in (-1, 0, 1):
        for b in (-1, 0, 1):
            if (a or b) and 0 <= i + a < shape[0] and 0 <= j + b < shape[1]:
                yield (i + a, j + b), CELL * hypot(a, b)


def cheapest(w, start, goal):
    """Dijkstra's method. w[i, j] is the cost of one meter at the place (i, j)."""
    best, came, todo = {start: 0}, {}, [(0, start)]
    while todo:
        cost, here = heappop(todo)       # the cheapest place on the list
        if here == goal:
            return way_back(came, goal), cost
        if cost > best[here]:
            continue                     # an old entry, a better one came later
        for there, length in neighbors(here, w.shape):
            new = cost + length * (w[here] + w[there]) / 2
            if new < best.get(there, inf):
                best[there], came[there] = new, here
                heappush(todo, (new, there))
    return None, inf                     # no way at all


def way_back(came, place):
    """Follow the notes back to the start."""
    way = [place]
    while place in came:
        place = came[place]
        way.append(place)
    return np.array(way[::-1])


def straight(start, goal):
    """Points on the straight line, about one per cell."""
    n = round(hypot(goal[0] - start[0], goal[1] - start[1])) + 1
    return np.linspace(start, goal, n)


def height(z, way):
    """Read an array at the points of a way, also between grid points."""
    return map_coordinates(z, np.transpose(way), order=1)


def lengths(way):
    """Length of each step on the map."""
    return CELL * np.hypot(*np.diff(way, axis=0).T)


def report(z, way, limit=30):
    """Length, climb, drop, steepest ground, and meters on ground above the limit."""
    ds, dh = lengths(way), np.diff(height(z, way))
    a = height(angles(z), way)
    steep = ds[(a[1:] + a[:-1]) / 2 > limit].sum()
    return ds.sum(), dh[dh > 0].sum(), -dh[dh < 0].sum(), a.max(), steep


def along(z, way):
    """Line integral of the gradient: gradient times step, added up."""
    east, north = (height(g, way) for g in gradient(z))
    dx, dy = CELL * np.diff(way[:, 1]), -CELL * np.diff(way[:, 0])
    mean = lambda g: (g[1:] + g[:-1]) / 2
    return (mean(east) * dx + mean(north) * dy).sum()
