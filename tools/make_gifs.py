"""Gera assets/demo.gif, assets/print.png e assets/mandelbrot.svg.

O GIF anima um zoom no conjunto de Mandelbrot até o "seahorse
valley" (-0.743643887037 + 0.131825904205im), com 6 quadros.
O PNG é o atrator de Lorenz estático (projeção x-z, RK4 em
Python puro). O SVG é a prévia ilustrativa do Mandelbrot
(grade 32x20, com retângulos horizontais mesclados por cor). Usa numpy quando disponível (rápido); sem
numpy, usa Python puro numa resolução menor.
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parents[1] / "assets"

try:
    import numpy as np

    HAVE_NUMPY = True
except ImportError:  # pragma: no cover - fallback lento
    HAVE_NUMPY = False

try:
    FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"

    def font(n):
        return ImageFont.truetype(FONT, n)

    def font_bold(n):
        return ImageFont.truetype(
            FONT.replace("DejaVuSans.ttf", "DejaVuSans-Bold.ttf"), n)
except OSError:
    def font(n):
        return ImageFont.load_default()

    font_bold = font

BG = "#1b1829"
GRID = "#2b2542"
AXIS = "#6b5f80"
PURPLE = "#7c4dff"
GREEN = "#00c853"
CYAN = "#00e5ff"
TEXT = "#c9a9e9"

PALETTE = [
    "#1b1829", "#241b3f", "#2f2156", "#3b276e", "#472d86",
    "#532f9e", "#5f31b6", "#6b33ce", "#7c4dff", "#6f6ff0",
    "#5f8ff0", "#4fb0f0", "#3fd0f0", "#00e5ff", "#00e5a0",
    "#00c853",
]
INTERIOR = "#0d0a18"


def hex2rgb(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


PALETTE_RGB = [hex2rgb(c) for c in PALETTE]
INTERIOR_RGB = hex2rgb(INTERIOR)


def mandelbrot_numpy(cx, cy, width, w, h, maxiter):
    """Grade de iterações (numpy, vetorizado)."""
    xs = np.linspace(cx - width / 2, cx + width / 2, w)
    ys = np.linspace(cy + width * h / w / 2, cy - width * h / w / 2, h)
    c = xs[None, :] + 1j * ys[:, None]
    z = np.zeros(c.shape, dtype=np.complex128)
    it = np.full(c.shape, maxiter, dtype=np.int32)
    alive = np.ones(c.shape, dtype=bool)
    for i in range(1, maxiter + 1):
        z[alive] = z[alive] ** 2 + c[alive]
        esc = alive & (np.abs(z) > 2.0)
        it[esc] = i
        alive = alive & ~esc
        if not alive.any():
            break
    return it


def mandelbrot_pure(cx, cy, width, w, h, maxiter):
    """Grade de iterações (Python puro, sem numpy)."""
    rows = []
    for row in range(h):
        y = cy + width * h / w / 2 - width * h / w * row / max(h - 1, 1)
        line = []
        for col in range(w):
            x = cx - width / 2 + width * col / max(w - 1, 1)
            c = complex(x, y)
            z = 0j
            n = maxiter
            for i in range(1, maxiter + 1):
                z = z * z + c
                if abs(z) > 2.0:
                    n = i
                    break
            line.append(n)
        rows.append(line)
    return rows


def colorize(grid, maxiter, w, h):
    """Matriz de iterações -> imagem RGB."""
    img = Image.new("RGB", (w, h), BG)
    px = img.load()
    for row in range(h):
        for col in range(w):
            it = int(grid[row][col]) if not HAVE_NUMPY else int(grid[row, col])
            if it >= maxiter:
                px[col, row] = INTERIOR_RGB
            else:
                idx = min(int(it / maxiter * len(PALETTE)), len(PALETTE) - 1)
                px[col, row] = PALETTE_RGB[idx]
    return img


def demo_gif():
    if HAVE_NUMPY:
        w, h = 480, 320
    else:
        w, h = 240, 160
    cx0, cy0 = -0.743643887037, 0.131825904205
    frames_spec = [
        (-0.5, 0.0, 3.0, 100),
        (cx0, cy0, 1.0, 150),
        (cx0, cy0, 0.4, 200),
        (cx0, cy0, 0.15, 300),
        (cx0, cy0, 0.06, 400),
        (cx0, cy0, 0.025, 500),
    ]
    frames = []
    for cx, cy, width, maxiter in frames_spec:
        if HAVE_NUMPY:
            grid = mandelbrot_numpy(cx, cy, width, w, h, maxiter)
        else:
            grid = mandelbrot_pure(cx, cy, width, w, h, maxiter)
        img = colorize(grid, maxiter, w, h)
        draw = ImageDraw.Draw(img)
        draw.text((12, 8), "Mandelbrot — zoom no seahorse valley",
                  fill=TEXT, font=font_bold(14))
        draw.text((12, h - 22),
                  "centro %.6f + %.6fi · largura %.3f" % (cx, cy, width),
                  fill=TEXT, font=font(12))
        frames.append(img)
    frames[0].save(
        OUT / "demo.gif", save_all=True, append_images=frames[1:],
        duration=[900] * 5 + [2500], loop=0, optimize=True,
    )
    print(f"demo.gif: {len(frames)} quadros ({w}x{h})")


def lorenz_rk4(t=25.0, dt=0.01):
    sigma, rho, beta = 10.0, 28.0, 8.0 / 3.0

    def rhs(s):
        x, y, z = s
        return (sigma * (y - x), x * (rho - z) - y, x * y - beta * z)

    def add(s, k, a):
        return (s[0] + a * k[0], s[1] + a * k[1], s[2] + a * k[2])

    def comb(s, k1, k2, k3, k4):
        return (s[0] + dt / 6 * (k1[0] + 2 * k2[0] + 2 * k3[0] + k4[0]),
                s[1] + dt / 6 * (k1[1] + 2 * k2[1] + 2 * k3[1] + k4[1]),
                s[2] + dt / 6 * (k1[2] + 2 * k2[2] + 2 * k3[2] + k4[2]))

    s = (1.0, 1.0, 1.0)
    traj = [s]
    for _ in range(int(t / dt)):
        k1 = rhs(s)
        k2 = rhs(add(s, k1, dt / 2))
        k3 = rhs(add(s, k2, dt / 2))
        k4 = rhs(add(s, k3, dt))
        s = comb(s, k1, k2, k3, k4)
        traj.append(s)
    return traj


def print_png():
    W, H = 820, 560
    ml, mr, mt, mb = 70, 30, 50, 50
    traj = lorenz_rk4()
    xs = [s[0] for s in traj]
    zs = [s[2] for s in traj]
    xmin, xmax = min(xs), max(xs)
    zmin, zmax = min(zs), max(zs)
    img = Image.new("RGB", (W, H), BG)
    draw = ImageDraw.Draw(img)
    draw.text((24, 14), "Atrator de Lorenz — projeção x-z (t = 25)",
              fill=TEXT, font=font_bold(20))
    for i in range(5):
        x = ml + (W - ml - mr) * i / 4
        draw.line([(x, mt), (x, H - mb)], fill=GRID, width=1)
        y = mt + (H - mt - mb) * i / 4
        draw.line([(ml, y), (W - mr, y)], fill=GRID, width=1)
    draw.line([(ml, H - mb), (W - mr, H - mb)], fill=AXIS, width=2)
    draw.line([(ml, mt), (ml, H - mb)], fill=AXIS, width=2)
    pts = []
    for x, z in zip(xs, zs):
        px = ml + (W - ml - mr) * (x - xmin) / (xmax - xmin)
        py = (H - mb) - (H - mt - mb) * (z - zmin) / (zmax - zmin)
        pts.append((px, py))
    draw.line(pts, fill=GREEN, width=2)
    draw.text((W // 2 - 20, H - 30), "x", fill=TEXT, font=font(15))
    draw.text((24, H - 30), "z: %.1f a %.1f" % (zmin, zmax),
              fill=TEXT, font=font(15))
    img.save(OUT / "print.png")
    print("print.png gerado")


def f1(x):
    r = round(x * 10) / 10
    return str(int(r)) if r == int(r) else str(r)


def mandelbrot_svg():
    w, h = 640, 420
    gw, gh, maxiter = 32, 20, 100
    if HAVE_NUMPY:
        grid = mandelbrot_numpy(-0.5, 0.0, 3.0, gw, gh, maxiter)
    else:
        grid = mandelbrot_pure(-0.5, 0.0, 3.0, gw, gh, maxiter)
    cw, ch = w / gw, h / gh
    parts = []
    parts.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><rect width="{w}" height="{h}" fill="{BG}"/>')
    for row in range(gh):
        col = 0
        while col < gw:
            # Cor da célula (col, row); mescla a sequência horizontal
            # de células com a mesma cor num único retângulo.
            it = int(grid[row][col]) if HAVE_NUMPY else int(grid[row][col])
            if it >= maxiter:
                color = INTERIOR
            else:
                idx = min(int(it / maxiter * len(PALETTE)), len(PALETTE) - 1)
                color = PALETTE[idx]
            run = 1
            while col + run < gw:
                it2 = int(grid[row][col + run]) if HAVE_NUMPY else int(grid[row][col + run])
                if it2 >= maxiter:
                    color2 = INTERIOR
                else:
                    idx2 = min(int(it2 / maxiter * len(PALETTE)), len(PALETTE) - 1)
                    color2 = PALETTE[idx2]
                if color2 != color:
                    break
                run += 1
            parts.append(f'<rect x="{f1(col * cw)}" y="{f1(row * ch)}" width="{f1(run * cw + 0.5)}" height="{f1(ch + 0.5)}" fill="{color}"/>')
            col += run
    parts.append(f'<text x="{w // 2}" y="{h - 8}" fill="{TEXT}" font-family="Arial" font-size="12" text-anchor="middle">Prévia ilustrativa — conjunto de Mandelbrot (grade 32x20).</text>')
    parts.append("</svg>")
    (OUT / "mandelbrot.svg").write_text("".join(parts), encoding="utf-8")
    print("mandelbrot.svg gerado")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    demo_gif()
    print_png()
    mandelbrot_svg()
    for name in ("demo.gif", "print.png", "mandelbrot.svg"):
        p = OUT / name
        print(f"{name}: {p.stat().st_size} bytes")
