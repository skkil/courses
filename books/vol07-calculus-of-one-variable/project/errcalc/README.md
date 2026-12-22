# errcalc

Derivatives, integrals and roots of functions of one variable. Every
answer comes with its error.

```python
from math import exp, sin
from errcalc import derivative, integral, root

derivative(sin, 1)                               # (0.54030230584..., 4e-11)
integral(lambda x: exp(-x * x), 0, 1)            # (0.74682413284..., 5e-11)
root(lambda x: x**3 + x - 3, 1, 2)               # (1.21341166276..., 9e-13)
root(lambda x: x**3 + x - 3, 1, 2, lambda x: 3 * x**2 + 1)   # with Newton steps
```

## What the error means

| Function | Method | The error is |
| --- | --- | --- |
| `derivative` | central difference quotient, `h` halved | an estimate |
| `integral` | Simpson's rule, strips halved | an estimate, or `inf` if the factor 16 doesn't show |
| `root` | bisection, with Newton steps if you give the derivative | a guarantee if `f` is continuous and the computer finds its signs correctly |

An estimate can be fooled. The tests keep a list of functions that do it:
`abs` at 0 and fast waves whose period fits the sample points.

## Tests

    python -m pip install pytest
    python -m pytest

`tests.yml` runs them on GitHub after every push. It belongs in the folder
`.github/workflows`.

`report.tex` is the one-page report. Build it with `pdflatex report.tex`.
