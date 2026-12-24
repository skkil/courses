Functions of Volume M13 (base MATLAB and Octave 8.4, no toolbox)
Chapter 1
  saferoot(f, a, b, tol)      root in a bracket with a change of sign; also returns the number of values
  newtonsys(F, J, x)          several equations, Newton's method with damping; also the lengths of the steps
Chapter 2
  cubspline(x, y, t, d)       cubic spline at the points t, end slopes d (without d: natural)
  chebfit(f, a, b, n)         Chebyshev coefficients and an error estimate
  chebval(c, a, b, t)         value of such a polynomial
  gaussrule(n)                nodes and weights on [-1, 1]
  adapt(f, a, b, tol)         adaptive Simpson: value, estimated error, number of values
Chapter 3
  cgsolve(A, b, tol)          conjugate gradients, A symmetric positive definite; also the residuals
  qrfit(A, b)                 least squares: solution, residual, rank, condition estimate
Chapter 4
  rkpair(f, T, y0, tol, h)    y' = f(t, y) with step control, orders 3 and 2; h = first step
  beuler(f, J, T, y0, n)      backward Euler with Newton's method, n steps
  heatgrid(a, f, u0, T, n, m, th)   u_t = a*u_xx + f on 0 < x < 1, u = 0 at the ends
Scripts of the labs: ch01_machine, ch02_approx, ch03_plate, ch04_steps. Output in the folder out.
