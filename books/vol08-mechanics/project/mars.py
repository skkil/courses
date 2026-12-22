"""Fly to Mars. Tools for the project of Volume 8.
Units: AU, years, AU per year. In them the Sun has GM = 4 pi^2."""
import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import fsolve

GM = 4 * np.pi ** 2
KMS = 4.740            # 1 AU per year in km/s
DAY = 1 / 365.256      # 1 day in years
MKM = 149.6            # 1 AU in millions of km
R_MARS = 1.524         # mean distance of Mars from the Sun in AU


def pull(r):
    """Acceleration by the Sun at the place r."""
    return -GM * r / np.linalg.norm(r) ** 3


def euler(r, v, h):
    """The simplest step: everything from the old state."""
    return r + h * v, v + h * pull(r)


def leapfrog(r, v, h):
    """Half a kick, a glide, half a kick."""
    v = v + h / 2 * pull(r)
    r = r + h * v
    v = v + h / 2 * pull(r)
    return r, v


def run(step, r, v, t, n):
    """n equal steps in the time t. Returns all places and all velocities."""
    rs, vs = [r], [v]
    for _ in range(n):
        r, v = step(r, v, t / n)
        rs.append(r)
        vs.append(v)
    return np.array(rs), np.array(vs)


def energy(r, v):
    """Energy per kilogram, for one state or for a whole flight."""
    return np.sum(v ** 2, axis=-1) / 2 - GM / np.linalg.norm(r, axis=-1)


def angular(r, v):
    """Angular momentum per kilogram, in a plane."""
    return r[..., 0] * v[..., 1] - r[..., 1] * v[..., 0]


def fly(r, v, t, points=2):
    """The same flight with SciPy. Works in the plane and in space."""
    n = len(r)

    def rate(time, s):
        return np.concatenate([s[n:], pull(s[:n])])

    s = solve_ivp(rate, (0, t), np.concatenate([r, v]), method="DOP853",
                  rtol=1e-11, atol=1e-11, t_eval=np.linspace(0, t, points))
    return s.y[:n].T, s.y[n:].T


def aim(r, target, t, guess):
    """The velocity at r with which a ship is at target after the time t."""
    return fsolve(lambda v: fly(r, v, t)[0][-1] - target, guess, xtol=1e-12)


def on_circle(radius, angle):
    """Place and velocity on a circular orbit. The angle is in radians."""
    out = np.array([np.cos(angle), np.sin(angle)])
    across = np.array([-np.sin(angle), np.cos(angle)])
    return radius * out, np.sqrt(GM / radius) * across


def hohmann(r1, r2):
    """Speeds at both ends of the transfer ellipse, and the flight time."""
    a = (r1 + r2) / 2
    return (np.sqrt(GM * (2 / r1 - 1 / a)), np.sqrt(GM * (2 / r2 - 1 / a)),
            a ** 1.5 / 2)
