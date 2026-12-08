#!/usr/bin/env python3
"""Generates IRON CHOIR's tiling material textures.

Everything here is procedural and deterministic (fixed seeds), so the textures
can be rebuilt at any time:

    python3 tools/gen_textures.py

Every map tiles seamlessly: the noise is built in frequency space (FFT), which
is periodic by construction, and the cell patterns wrap their distances.
Normal maps use the OpenGL convention (green = up), which is what Godot expects.
Nothing has baked lighting in it; the albedo maps are flat colour only.
"""
import os
import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "textures")
os.makedirs(OUT, exist_ok=True)


def fbm(n, beta=2.0, seed=0, lo=2.0):
    """Tileable fractal noise in [0, 1]: white noise shaped to a 1/f^beta spectrum."""
    rng = np.random.default_rng(seed)
    white = rng.standard_normal((n, n))
    f = np.fft.fftfreq(n) * n
    fx, fy = np.meshgrid(f, f)
    r = np.sqrt(fx * fx + fy * fy)
    r[0, 0] = 1.0
    amp = 1.0 / np.power(r, beta / 2.0)
    amp[r < lo] = 0.0
    out = np.real(np.fft.ifft2(np.fft.fft2(white) * amp))
    out -= out.min()
    return out / max(out.max(), 1e-9)


def band(n, lo, hi, seed):
    """Tileable noise containing only features between frequencies lo and hi."""
    rng = np.random.default_rng(seed)
    white = rng.standard_normal((n, n))
    f = np.fft.fftfreq(n) * n
    fx, fy = np.meshgrid(f, f)
    r = np.sqrt(fx * fx + fy * fy)
    mask = ((r >= lo) & (r <= hi)).astype(float)
    out = np.real(np.fft.ifft2(np.fft.fft2(white) * mask))
    out -= out.min()
    return out / max(out.max(), 1e-9)


def normal_from_height(h, strength):
    dx = (np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)) * 0.5
    dy = (np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)) * 0.5
    nx = -dx * strength
    ny = dy * strength  # OpenGL: +Y up, image rows go down
    nz = np.ones_like(h)
    length = np.sqrt(nx * nx + ny * ny + nz * nz)
    rgb = np.stack([nx / length, ny / length, nz / length], axis=-1)
    return ((rgb * 0.5 + 0.5) * 255).clip(0, 255).astype(np.uint8)


def save_rgb(name, rgb):
    Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8), "RGB").save(os.path.join(OUT, name), optimize=True)


def save_rgba(name, rgba):
    Image.fromarray((np.clip(rgba, 0, 1) * 255).astype(np.uint8), "RGBA").save(os.path.join(OUT, name), optimize=True)


def save_gray(name, g):
    Image.fromarray((np.clip(g, 0, 1) * 255).astype(np.uint8), "L").save(os.path.join(OUT, name), optimize=True)


def save_normal(name, n):
    Image.fromarray(n, "RGB").save(os.path.join(OUT, name), optimize=True)


def lerp(a, b, t):
    return a + (b - a) * t


def colour(hexstr):
    hexstr = hexstr.lstrip("#")
    return np.array([int(hexstr[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


def tint(t, c0, c1):
    return lerp(colour(c0)[None, None, :], colour(c1)[None, None, :], t[..., None])


# ---------------------------------------------------------------------------
# Plaza flagstones: big slabs in a running bond, granite speckle, worn edges,
# rainwater pooled in the joints and in shallow dips (low roughness there).
# ---------------------------------------------------------------------------
def stone_floor(n=1024, seed=11):
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:n, 0:n].astype(float)
    rows = 4
    row_h = n / rows
    row = (y // row_h).astype(int)
    # Each row is split into slabs of varied length; slab boundaries wrap.
    slab_id = np.zeros((n, n), int)
    edge_dist = np.full((n, n), 1e9)
    for r in range(rows):
        cuts = [0.0]
        while cuts[-1] < n:
            cuts.append(cuts[-1] + rng.choice([n / 4, n / 4, n / 2, 3 * n / 8]))
        cuts = np.array(cuts[:-1])
        offset = rng.uniform(0, n)
        sel = row == r
        xs = (x[sel] - offset) % n
        idx = np.searchsorted(cuts, xs, side="right") - 1
        left = cuts[idx]
        right = np.where(idx + 1 < len(cuts), cuts[np.minimum(idx + 1, len(cuts) - 1)], n)
        d = np.minimum(xs - left, right - xs)
        slab_id[sel] = r * 100 + idx
        yy = y[sel] - r * row_h
        edge_dist[sel] = np.minimum(d, np.minimum(yy, row_h - yy))
    grout = np.clip(1.0 - edge_dist / 5.0, 0, 1)
    bevel = np.clip(1.0 - edge_dist / 14.0, 0, 1) ** 2

    big = fbm(n, 2.2, seed + 1)
    fine = band(n, 120, 400, seed + 2)
    speck = (band(n, 250, 512, seed + 3) > 0.72).astype(float)
    per_slab = np.vectorize(lambda s: (hash((s, seed)) % 1000) / 1000.0)(slab_id)

    base = tint(per_slab * 0.6 + big * 0.4, "#2a2a30", "#4a4850")
    base = base * (0.86 + 0.14 * fine[..., None])
    base = lerp(base, colour("#7a7680")[None, None, :], (speck * 0.35)[..., None])
    base = lerp(base, colour("#141418")[None, None, :], (grout * 0.85)[..., None])
    stain = fbm(n, 2.6, seed + 4)
    base = base * (0.8 + 0.2 * stain[..., None])

    height = (1.0 - bevel) * 0.6 + fine * 0.08 + big * 0.12 - grout * 0.4
    wet = np.clip((fbm(n, 2.8, seed + 5) - 0.52) * 4.0, 0, 1)
    rough = 0.72 - 0.18 * fine
    rough = lerp(rough, 0.18, np.clip(grout + wet, 0, 1))
    save_rgb("stone_floor_albedo.png", base)
    save_normal("stone_floor_normal.png", normal_from_height(height, 7.0))
    save_gray("stone_floor_rough.png", rough)


# ---------------------------------------------------------------------------
# Monumental concrete: formwork panels, tie holes, rain streaks running down.
# ---------------------------------------------------------------------------
def concrete(n=1024, seed=21):
    y, x = np.mgrid[0:n, 0:n].astype(float)
    big = fbm(n, 2.4, seed)
    mid = band(n, 16, 64, seed + 1)
    fine = band(n, 150, 500, seed + 2)
    panel_w, panel_h = n / 2, n / 4
    px = np.minimum(x % panel_w, panel_w - x % panel_w)
    py = np.minimum(y % panel_h, panel_h - y % panel_h)
    seam = np.clip(1.0 - np.minimum(px, py) / 3.0, 0, 1)
    # Tie holes on a regular grid inside each panel.
    hx = (x % (panel_w / 3)) - panel_w / 6
    hy = (y % (panel_h / 2)) - panel_h / 4
    hole = np.clip(1.0 - np.sqrt(hx * hx + hy * hy) / 7.0, 0, 1)
    # Vertical streaks: noise stretched along Y (low vertical frequency).
    rng = np.random.default_rng(seed + 3)
    white = rng.standard_normal((n, n))
    f = np.fft.fftfreq(n) * n
    fx, fy = np.meshgrid(f, f)
    shape = np.exp(-(fy / 3.0) ** 2) * (np.abs(fx) > 3) * (np.abs(fx) < 160)
    streak = np.real(np.fft.ifft2(np.fft.fft2(white) * shape))
    streak = (streak - streak.min()) / (streak.max() - streak.min())
    streak = np.clip((streak - 0.55) * 2.2, 0, 1)

    base = tint(big * 0.7 + mid * 0.3, "#3b3a40", "#5d5a60")
    base = base * (0.9 + 0.1 * fine[..., None])
    base = lerp(base, colour("#24222a")[None, None, :], (streak * 0.55)[..., None])
    base = lerp(base, colour("#1d1c22")[None, None, :], (np.maximum(seam, hole) * 0.7)[..., None])
    height = big * 0.2 + fine * 0.15 + mid * 0.1 - seam * 0.5 - hole * 0.8
    rough = 0.85 - 0.25 * streak - 0.05 * fine
    save_rgb("concrete_albedo.png", base)
    save_normal("concrete_normal.png", normal_from_height(height, 5.0))
    save_gray("concrete_rough.png", rough)


# ---------------------------------------------------------------------------
# Painted industrial metal: plate seams, rivets, scuffed paint, rust at seams.
# ---------------------------------------------------------------------------
def metal(n=512, seed=31):
    y, x = np.mgrid[0:n, 0:n].astype(float)
    cell = n / 4
    px = np.minimum(x % cell, cell - x % cell)
    py = np.minimum(y % (cell * 2), cell * 2 - y % (cell * 2))
    seam = np.clip(1.0 - np.minimum(px, py) / 2.0, 0, 1)
    rx = (x % (cell / 4)) - cell / 8
    ry = np.minimum(py, 99) - 9
    rivet = np.clip(1.0 - np.sqrt(rx * rx + ry * ry) / 4.0, 0, 1) * (py < 18)
    scuff = np.clip((band(n, 40, 200, seed) - 0.6) * 3, 0, 1)
    rust = np.clip((fbm(n, 2.2, seed + 1) - 0.55) * 3, 0, 1) * np.clip(1 - np.minimum(px, py) / 30.0, 0, 1)
    base = tint(fbm(n, 2.0, seed + 2), "#26262c", "#34343c")
    base = lerp(base, colour("#5a5a62")[None, None, :], (scuff * 0.5)[..., None])
    base = lerp(base, colour("#4a2418")[None, None, :], (rust * 0.8)[..., None])
    base = lerp(base, colour("#111114")[None, None, :], (seam * 0.8)[..., None])
    height = -seam * 0.6 + rivet * 0.8 + scuff * 0.05
    rough = 0.55 + 0.25 * rust - 0.2 * scuff
    save_rgb("metal_albedo.png", base)
    save_normal("metal_normal.png", normal_from_height(height, 6.0))
    save_gray("metal_rough.png", rough)


# ---------------------------------------------------------------------------
# Tower facade atlas: window grid, a few lit in sodium amber or pale cyan.
# Albedo plus an emission map (lit panes only).
# ---------------------------------------------------------------------------
def windows(n=512, seed=41):
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:n, 0:n].astype(float)
    cols, rows = 16, 32
    cw, rh = n / cols, n / rows
    cx = (x // cw).astype(int)
    cy = (y // rh).astype(int)
    fx = (x % cw) / cw
    fy = (y % rh) / rh
    pane = (fx > 0.18) & (fx < 0.82) & (fy > 0.22) & (fy < 0.8)
    mullion = pane & (np.abs(fx - 0.5) < 0.04)
    pane = pane & ~mullion
    lit_roll = rng.random((rows, cols))
    tone = rng.random((rows, cols))
    lit = lit_roll[cy, cx] > 0.84
    warm = tone[cy, cx] > 0.25
    frame = fbm(n, 2.2, seed + 1)
    base = tint(frame, "#1c1b22", "#2c2a32")
    dark_glass = colour("#0b0c12")
    base = np.where(pane[..., None], dark_glass[None, None, :], base)
    emit = np.zeros((n, n, 3))
    amber = colour("#ffb25a")
    cyan = colour("#9fd8ff")
    glow = (0.55 + 0.45 * rng.random((rows, cols)))[cy, cx]
    col = np.where(warm[..., None], amber[None, None, :], cyan[None, None, :])
    emit = np.where((pane & lit)[..., None], col * glow[..., None], emit)
    save_rgb("windows_albedo.png", base)
    save_rgb("windows_emission.png", emit)


# ---------------------------------------------------------------------------
# Order banner: burgundy wool, a pale sigil (ring, cross-hair, eight rays)
# painted on, frayed torn hem cut into the alpha.
# ---------------------------------------------------------------------------
def banner(w=256, h=512, seed=51):
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:h, 0:w].astype(float)
    weave = (np.sin(x * 1.9) * np.sin(y * 1.9) * 0.5 + 0.5)
    cloth = fbm(512, 2.0, seed)[:h, :w] if h <= 512 else fbm(h, 2.0, seed)[:h, :w]
    base = tint(cloth * 0.7 + weave * 0.3, "#4a0d14", "#7a1822")
    # Gold-trimmed border bands.
    border = ((x < 10) | (x > w - 11)) & (y < h * 0.86)
    stripe = (np.abs(y - 40) < 4) | (np.abs(y - 56) < 2)
    gold = colour("#b08a4a")
    base = np.where((border | stripe)[..., None], gold[None, None, :] * (0.7 + 0.3 * cloth[..., None]), base)
    # Sigil.
    cx, cy = w / 2, h * 0.42
    dx, dy = x - cx, y - cy
    r = np.sqrt(dx * dx + dy * dy)
    a = np.arctan2(dy, dx)
    ring = (np.abs(r - 70) < 5) | (np.abs(r - 34) < 3)
    cross = ((np.abs(dx) < 3) | (np.abs(dy) < 3)) & (r < 96)
    rays = (np.abs(np.sin(a * 4)) < 0.06) & (r > 74) & (r < 104)
    sig = ring | cross | rays
    pale = colour("#d9cdb6")
    worn = (fbm(512, 2.4, seed + 3)[:h, :w] > 0.35)
    base = np.where((sig & worn)[..., None], pale[None, None, :] * (0.75 + 0.25 * cloth[..., None]), base)
    # Torn hem.
    hem = h * 0.82 + (band(512, 8, 40, seed + 4)[0, :w] - 0.5) * h * 0.22
    hem = hem + (rng.random(w) - 0.5) * 6
    alpha = (y < hem[None, :]).astype(float)
    holes = (fbm(512, 2.6, seed + 5)[:h, :w] > 0.86) & (y > h * 0.6)
    alpha = np.where(holes, 0.0, alpha)
    rgba = np.concatenate([base, alpha[..., None]], axis=-1)
    save_rgba("banner.png", rgba)
    height = weave * 0.4 + cloth * 0.6
    save_normal("banner_normal.png", normal_from_height(height, 2.0))


# ---------------------------------------------------------------------------
# Fog card: soft, billowing alpha. White; tinted in the material.
# ---------------------------------------------------------------------------
def fog_card(w=512, h=256, seed=61):
    n = 512
    cloud = fbm(n, 2.6, seed)[:h, :w]
    cloud2 = fbm(n, 3.2, seed + 1)[:h, :w]
    y, x = np.mgrid[0:h, 0:w].astype(float)
    # Fade toward every edge so the card never shows its rectangle.
    ex = np.sin(np.pi * x / (w - 1)) ** 1.5
    ey = np.sin(np.pi * y / (h - 1)) ** 1.2
    a = np.clip((cloud * 0.65 + cloud2 * 0.35 - 0.25) * 1.6, 0, 1) * ex * ey
    rgba = np.stack([np.ones_like(a), np.ones_like(a), np.ones_like(a), a], axis=-1)
    save_rgba("fog_card.png", rgba)


# ---------------------------------------------------------------------------
# Fabrics and skin details.
# ---------------------------------------------------------------------------
def fabric(n=512, seed=71):
    y, x = np.mgrid[0:n, 0:n].astype(float)
    twill = np.sin((x + y) * 0.9) * 0.5 + 0.5
    fibre = band(n, 100, 256, seed)
    mottle = fbm(n, 2.4, seed + 1)
    h = twill * 0.5 + fibre * 0.3 + mottle * 0.2
    save_gray("fabric_detail.png", 0.75 + 0.25 * h)
    save_normal("fabric_normal.png", normal_from_height(h, 2.5))


def hair(n=512, seed=81):
    """Tight coils: many small rings of varied size, read as a dense texture."""
    rng = np.random.default_rng(seed)
    h = np.zeros((n, n))
    y, x = np.mgrid[0:n, 0:n].astype(float)
    for _ in range(1400):
        cx, cy = rng.uniform(0, n, 2)
        rad = rng.uniform(3, 7)
        dx = (x[:24, :24] - 12)
        dy = (y[:24, :24] - 12)
        ring = np.clip(1.0 - np.abs(np.sqrt(dx * dx + dy * dy) - rad) / 1.6, 0, 1)
        ix = (np.arange(24) + int(cx) - 12) % n
        iy = (np.arange(24) + int(cy) - 12) % n
        h[np.ix_(iy, ix)] = np.maximum(h[np.ix_(iy, ix)], ring * rng.uniform(0.6, 1.0))
    h = h * 0.8 + band(n, 60, 200, seed + 1) * 0.2
    save_normal("hair_normal.png", normal_from_height(h, 4.0))
    save_gray("hair_detail.png", 0.55 + 0.45 * h)


def armor(n=512, seed=91):
    """CED shell: faint machined panel lines in near-black composite."""
    y, x = np.mgrid[0:n, 0:n].astype(float)
    cell = n / 8
    px = np.minimum(x % cell, cell - x % cell)
    py = np.minimum(y % (cell * 1.5), cell * 1.5 - y % (cell * 1.5))
    seam = np.clip(1.0 - np.minimum(px, py) / 1.5, 0, 1) * (fbm(n, 2.0, seed) > 0.4)
    micro = band(n, 150, 400, seed + 1)
    h = -seam * 0.5 + micro * 0.05
    save_normal("armor_normal.png", normal_from_height(h, 4.0))
    save_gray("armor_rough.png", 0.32 + 0.1 * micro + 0.3 * seam)


if __name__ == "__main__":
    stone_floor()
    concrete()
    metal()
    windows()
    banner()
    fog_card()
    fabric()
    hair()
    armor()
    for f in sorted(os.listdir(OUT)):
        print(f, os.path.getsize(os.path.join(OUT, f)))
