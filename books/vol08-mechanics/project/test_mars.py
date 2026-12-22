import numpy as np
import pytest
from mars import (GM, DAY, R_MARS, aim, angular, energy, euler, fly, hohmann,
                  leapfrog, on_circle, run)

V1, V2, T = hohmann(1, R_MARS)
R = np.array([1.0, 0.0])
V = np.array([0.0, V1])


def test_circle_closes_after_a_year():
    r, v = on_circle(1, 0.3)
    assert fly(r, v, 1)[0][-1] == pytest.approx(r, abs=1e-8)


def test_flight_ends_at_mars():
    r, v = fly(R, V, T)
    assert r[-1] == pytest.approx([-R_MARS, 0], abs=1e-8)
    assert v[-1] == pytest.approx([0, -V2], abs=1e-8)


def test_energy_and_angular_momentum_stay():
    r, v = fly(R, V, T, 100)
    assert energy(r, v) == pytest.approx(energy(R, V), rel=1e-8)
    assert angular(r, v) == pytest.approx(angular(R, V), rel=1e-8)


def test_leapfrog_keeps_angular_momentum_with_big_steps():
    r, v = run(leapfrog, R, V, T, 20)
    assert angular(r, v) == pytest.approx(angular(R, V), rel=1e-12)


@pytest.mark.parametrize("step, factor", [(euler, 2), (leapfrog, 4)])
def test_error_when_the_step_is_halved(step, factor):
    def miss(n):
        return np.linalg.norm(run(step, R, V, T, n)[0][-1] - [-R_MARS, 0])
    assert miss(2000) / miss(4000) == pytest.approx(factor, rel=0.05)


def test_aim_finds_the_transfer():
    r, v = fly(R, V, 0.3 * T)
    w = aim(r[-1], np.array([-R_MARS, 0]), 0.7 * T, v[-1] + 0.05)
    assert w == pytest.approx(v[-1], abs=1e-6)
