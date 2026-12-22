"""errcalc: derivatives, integrals and roots, each with its error.

Every function returns two numbers: the value and its error.
The error inf means: here is a value, but don't trust it.
"""
from math import copysign, fsum, inf

EPS = 2.0 ** -52   # relative rounding error of a Python number


def central(f, x, h):
    return (f(x + h) - f(x - h)) / (2 * h)


def derivative(f, x, h=0.125):
    """f'(x). f must be defined from x - h to x + h."""
    best = (0.0, inf)
    old = central(f, x, h)
    for _ in range(30):
        h = h / 2
        new = central(f, x, h)
        rounding = EPS * (abs(f(x)) + abs(x * new)) / h
        error = abs(new - old) / 3 + rounding
        if error < best[1]:
            best = (new, error)
        old = new
    return best


def simpson(f, a, b, n):
    """Simpson's rule with n strips. n must be even."""
    h = (b - a) / n
    terms = [f(a), f(b)]
    for i in range(1, n):
        weight = 4 if i % 2 == 1 else 2
        terms.append(weight * f(a + i * h))
    return h / 3 * fsum(terms)   # fsum adds without rounding on the way


def integral(f, a, b, tol=1e-10):
    """The integral of f from a to b, for a finite interval."""
    n = 8
    s1, s2 = simpson(f, a, b, 4), simpson(f, a, b, 8)
    while True:
        n = 2 * n
        s3 = simpson(f, a, b, n)
        rounding = 4 * EPS * abs(simpson(lambda x: abs(f(x)), a, b, n))
        change, last = abs(s3 - s2), abs(s2 - s1)
        error = change / 10 + rounding   # 15 fits a factor of exactly 16
        trusted = change <= last / 12 or change <= rounding
        if trusted and error <= tol:
            return s3, error
        if n >= 2 ** 16:
            return s3, error if trusted else inf
        s1, s2 = s2, s3


def root(f, a, b, df=None, tol=1e-12):
    """A root of a continuous f between a and b, where f changes its sign.

    With the derivative df, each halving is followed by a Newton step.
    """
    if f(a) == 0:
        return a, 0.0
    if f(b) == 0:
        return b, 0.0
    left = f(a) > 0
    if left == (f(b) > 0):
        raise ValueError("f has the same sign at a and b")
    x = a
    while b - a > 2 * tol:
        middle = (a + b) / 2
        if not a < middle < b:   # a and b are neighboring numbers
            break
        if (f(middle) > 0) == left:
            a = middle
        else:
            b = middle
        if df is None:
            continue
        if x not in (a, b):      # x was cut off
            x = middle
        if df(x) == 0:
            continue
        step = f(x) / df(x)
        new = x - step - copysign(tol / 2, step)
        if a < new < b:          # the safeguard
            x = new
            if (f(x) > 0) == left:
                a = x
            else:
                b = x
    return (a + b) / 2, (b - a) / 2
