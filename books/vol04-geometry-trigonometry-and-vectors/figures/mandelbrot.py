# Draws the two pictures of Section 11.6 with nothing but z -> z*z + c.
import numpy as np
import matplotlib.image as mpimg

def escape_time(z, c, steps=300):
    count = np.full(z.shape, steps, float)
    inside = np.ones(z.shape, bool)
    for n in range(steps):
        z[inside] = z[inside] ** 2 + c[inside]
        gone = inside & (abs(z) > 4)
        count[gone] = n - np.log2(np.log(abs(z[gone])))
        inside &= ~gone
    return count

def picture(count, name, steps=300):
    shade = np.where(count >= steps, 0, np.clip(np.exp(-np.maximum(count, 0) / 14) * 1.05, 0, 1))
    blue = np.array([0.12, 0.23, 0.45])
    rgb = 1 - (1 - blue) * (1 - shade[..., None])
    rgb[count >= steps] = blue * 0.55
    mpimg.imsave(name, np.flipud(rgb))

x, y = np.meshgrid(np.linspace(-2.1, 0.7, 1120), np.linspace(-1.2, 1.2, 960))
plane = x + 1j * y
picture(escape_time(np.zeros_like(plane), plane), "mandelbrot.png")

x, y = np.meshgrid(np.linspace(-1.6, 1.6, 1280), np.linspace(-1.2, 1.2, 960))
plane = x + 1j * y
picture(escape_time(plane.copy(), np.full_like(plane, -0.8 + 0.156j)), "julia.png")
