"""One test for every claim. Run them with: python -m pytest"""
from math import atan, cos, e, exp, inf, log, pi, sin, sqrt

import pytest

from errcalc import central, derivative, integral, root, simpson


def close(result, exact):
    """Is the true error at most as large as the stated one?"""
    value, error = result
    return error < inf and abs(value - exact) <= error


# ---- derivatives

def test_known_derivatives():
    assert close(derivative(sin, 1), cos(1))
    assert close(derivative(exp, 0), 1)
    assert close(derivative(log, 2), 0.5)
    assert close(derivative(sqrt, 4), 0.25)
    assert close(derivative(lambda x: x ** 5, 3), 405)


def test_derivative_is_accurate():
    value, error = derivative(sin, 1)
    assert error < 1e-10


def test_order_of_the_central_quotient():
    big = central(sin, 1, 0.1) - cos(1)
    small = central(sin, 1, 0.05) - cos(1)
    assert big / small == pytest.approx(4, rel=0.01)


def test_corner_fools_derivative():
    # |x| has no derivative at 0, but the central quotient is always 0
    assert derivative(abs, 0) == (0, 0)


def test_fast_wave_fools_derivative():
    def wave(x):
        return sin(8 * pi * x) ** 2
    value, error = derivative(wave, 0.01)
    true = 8 * pi * sin(16 * pi * 0.01)      # about 12.1
    assert abs(value - true) > 12 and error < 1e-10


# ---- integrals

def test_known_integrals():
    assert close(integral(sin, 0, pi), 2)
    assert close(integral(exp, 0, 1), e - 1)
    assert close(integral(lambda x: 1 / x, 1, 2), log(2))
    assert close(integral(lambda x: x ** 3, 0, 2), 4)


def test_order_of_simpson():
    big = simpson(exp, 0, 1, 8) - (e - 1)
    small = simpson(exp, 0, 1, 16) - (e - 1)
    assert big / small == pytest.approx(16, rel=0.01)


def test_two_sums_miss_a_wave_and_the_third_finds_it():
    def wave(x):
        return sin(8 * pi * x) ** 2
    assert simpson(wave, 0, 1, 4) == pytest.approx(0)
    assert simpson(wave, 0, 1, 8) == pytest.approx(0)
    assert close(integral(wave, 0, 1), 0.5)


def test_faster_wave_fools_integral():
    def wave(x):
        return 1 + sin(16 * pi * x) ** 2     # the integral is 1.5
    value, error = integral(wave, 0, 1)
    assert value == pytest.approx(1) and error < 1e-10


def test_vertical_tangent_is_noticed():
    value, error = integral(sqrt, 0, 1)
    assert error == inf
    assert close(integral(lambda u: 2 * u * u, 0, 1), 2 / 3)   # x = u^2


# ---- roots

def cubic(x):
    return x ** 3 - 2 * x + 2


def cubic_slope(x):
    return 3 * x ** 2 - 2


def test_bracket_is_kept():
    value, error = root(lambda x: x * x - 2, 1, 2)
    assert error <= 1e-12
    assert (value - error) ** 2 < 2 < (value + error) ** 2


def test_plain_newton_misses_the_root():
    x = 0
    for _ in range(100):
        x = x - cubic(x) / cubic_slope(x)
    assert x == 0                            # 0, 1, 0, 1, ...


def test_safeguarded_newton_finds_it():
    value, error = root(cubic, -3, 3, cubic_slope)
    assert error <= 1e-12
    assert cubic(value - error) < 0 < cubic(value + error)


def test_newton_saves_work():
    calls = []

    def f(x):
        calls.append(x)
        return x ** 3 + x - 3
    root(f, 1, 2)
    slow = len(calls)
    calls.clear()
    root(f, 1, 2, lambda x: 3 * x ** 2 + 1)
    assert len(calls) < slow / 2


def test_runaway_is_stopped():
    assert close(root(atan, -1.5, 20, lambda x: 1 / (1 + x * x)), 0)


def test_no_change_of_sign():
    with pytest.raises(ValueError):
        root(lambda x: (x - 1) ** 2, 0, 3)


def test_jump_looks_like_a_root():
    value, error = root(lambda x: 1 / x, -1, 2)
    assert abs(value) <= error               # but 1/x is never 0
