"""
Project side-view reference photos onto the TankSim body UV layout.

UV layout used by src/fishfactory.js:
  u = x/W  -> t along the body, 0 = snout, 1 = tail peduncle
  v = y/H  -> angle around the body, v=0/0.5 = flank centre, 0.25 = back, 0.75 = belly
  h = sin(2*pi*v) in [-1, 1], +1 = dorsal, -1 = ventral

For each (t, h) texel we sample the photo at the corresponding point between
the traced dorsal and ventral outlines. Output PNGs go to assets/skins/.
Run:  python tools/make_skins.py [--debug]
"""
from pathlib import Path
import sys
import math
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
REFS = ROOT / 'tools' / 'refs'
OUT = ROOT / 'assets' / 'skins'
OUT.mkdir(parents=True, exist_ok=True)

# Everything below is in coordinates of the levelled (rotated) reference photo.
# Outline points are listed in ascending image-x order.
SPECS = {
    'tetra': {
        'photo': 'neon-tetra.jpg', 'angle': -9.3,
        'nose_x': 164, 'tail_x': 838,
        'top': [(164, 360), (200, 336), (250, 315), (310, 296), (380, 280), (460, 269),
                (540, 265), (620, 271), (700, 287), (770, 309), (820, 329), (838, 340)],
        'bot': [(164, 362), (200, 391), (250, 419), (310, 440), (380, 455), (460, 464),
                (540, 466), (620, 458), (700, 441), (770, 414), (820, 387), (838, 371)],
        'eye': (241, 371), 'eye_r': 30,
        'inset': 6, 'out': 'tetra_skin.png',
    },
    'platy': {
        'photo': 'platy2.jpg', 'angle': 0.0,
        'nose_x': 842, 'tail_x': 285,
        'top': [(285, 262), (320, 232), (380, 202), (440, 190), (500, 193), (560, 196),
                (620, 204), (680, 216), (740, 234), (790, 250), (820, 260), (842, 268)],
        'bot': [(285, 338), (320, 360), (380, 385), (440, 389), (500, 393), (560, 412),
                (620, 430), (680, 432), (740, 412), (790, 375), (820, 335), (842, 305)],
        'eye': (766, 276), 'eye_r': 22,
        'inset': 6, 'out': 'platy_skin.png',
    },
    'angel': {
        'photo': 'angelfish-a.jpg', 'angle': -5.8,
        'nose_x': 805, 'tail_x': 375,
        'top': [(375, 465), (420, 430), (470, 400), (520, 380), (570, 365), (620, 355),
                (670, 365), (720, 385), (760, 410), (785, 435), (805, 460)],
        'bot': [(375, 500), (420, 560), (470, 620), (520, 645), (570, 655), (620, 645),
                (670, 610), (720, 565), (760, 520), (785, 495), (805, 475)],
        'eye': (695, 442), 'eye_r': 21,
        'inset': 8, 'out': 'angel_skin.png',
    },
}

SKIN_W, SKIN_H = 1024, 512


def levelled(spec):
    im = Image.open(REFS / spec['photo']).convert('RGB')
    return im.rotate(spec['angle'], resample=Image.BICUBIC, expand=True)


def profile(points, xs):
    px = np.array([p[0] for p in points], dtype=np.float32)
    py = np.array([p[1] for p in points], dtype=np.float32)
    return np.interp(xs, px, py)


def bilinear(arr, x, y):
    """Sample an HxWx3 float array at float pixel coords (x right, y down)."""
    h, w, _ = arr.shape
    x0 = np.floor(x).astype(np.int32)
    y0 = np.floor(y).astype(np.int32)
    x1 = np.clip(x0 + 1, 0, w - 1)
    y1 = np.clip(y0 + 1, 0, h - 1)
    x0 = np.clip(x0, 0, w - 1)
    y0 = np.clip(y0, 0, h - 1)
    fx = (x - np.floor(x))[..., None]
    fy = (y - np.floor(y))[..., None]
    a = arr[y0, x0] * (1 - fx) + arr[y0, x1] * fx
    b = arr[y1, x0] * (1 - fx) + arr[y1, x1] * fx
    return a * (1 - fy) + b * fy


def build_skin(kind, spec, photo_arr):
    W, H = SKIN_W, SKIN_H
    t = (np.arange(W, dtype=np.float32) + 0.5) / W
    v = (np.arange(H, dtype=np.float32) + 0.5) / H
    h = np.sin(v * 2 * math.pi)                     # +1 dorsal, -1 ventral
    T = t[None, :]
    # sample only the inner body (no fin edges / background at the silhouette)
    HH = np.clip(h[:, None], -0.62, 0.62)

    # sample a little inside the snout and the tail peduncle
    direction = 1 if spec['tail_x'] > spec['nose_x'] else -1
    x0 = spec['nose_x'] + direction * 8
    x1 = spec['tail_x'] - direction * 14
    xs = x0 + T * (x1 - x0)                        # (1,W)
    # profile() needs 1-D xs; compute per column
    top = np.array([profile(spec['top'], np.array([x0 + ti * (x1 - x0)]))[0]
                    for ti in t], dtype=np.float32)
    bot = np.array([profile(spec['bot'], np.array([x0 + ti * (x1 - x0)]))[0]
                    for ti in t], dtype=np.float32)
    top = top + spec['inset']
    bot = bot - spec['inset']
    cy = (top + bot) * 0.5
    half = (bot - top) * 0.5
    # y grows down, h=+1 is dorsal -> subtract
    ys = cy[None, :] - HH * half[None, :]
    xs2 = np.broadcast_to(xs, (H, W))
    # Any texel that still lands on green background is pulled toward the body
    # centreline (smaller |h|) until it hits fish skin. This removes leftovers
    # from translucent fins / slightly-off outlines.
    hs = np.clip(h, -0.62, 0.62)[:, None] * np.ones((1, W), dtype=np.float32)
    for _ in range(10):
        ys = cy[None, :] - hs * half[None, :]
        rgb = bilinear(photo_arr, xs2, ys)
        R, G, B = rgb[..., 0], rgb[..., 1], rgb[..., 2]
        bad = (G > np.maximum(R, B) * 1.16) & (G > 60) & (np.abs(hs) > 0.12)
        if not bad.any():
            break
        hs = np.where(bad, hs * 0.82, hs)
    rgb = bilinear(photo_arr, xs2, ys)
    # shade the back darker and the belly a little lighter in the clamped rows
    over = np.clip((np.abs(h) - 0.62) / 0.38, 0, 1)
    shade = np.where(h > 0, 1 - 0.30 * over ** 1.3, 1 + 0.05 * over)
    rgb = rgb * shade[:, None, None]
    green_left = 100 * (((rgb[..., 1] > np.maximum(rgb[..., 0], rgb[..., 2]) * 1.16) & (rgb[..., 1] > 60)).mean())
    print(f'{kind}: green background left: {green_left:.2f}%')
    img = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8), 'RGB')
    # gentle sharpen + slight contrast lift, because photos are soft at this scale
    from PIL import ImageEnhance, ImageFilter
    img = img.filter(ImageFilter.UnsharpMask(radius=1.4, percent=55, threshold=2))
    img = ImageEnhance.Contrast(img).enhance(1.06)
    img = ImageEnhance.Color(img).enhance(1.05)
    # Rows beyond |h|=0.62 repeat one photo line; soften those stretched
    # dorsal / ventral bands with a blurred version so they read as smooth
    # shading instead of barcode stripes.
    blur = img.filter(ImageFilter.GaussianBlur(12))
    wt = np.clip((np.abs(h) - 0.62) / 0.24, 0, 1)
    wt = wt * wt * (3 - 2 * wt)
    a = np.asarray(img).astype(np.float32)
    b = np.asarray(blur).astype(np.float32)
    mixed = a * (1 - wt[:, None, None]) + b * wt[:, None, None]
    img = Image.fromarray(np.clip(mixed, 0, 255).astype(np.uint8), 'RGB')
    return img


def debug_overlay(kind, spec, im):
    out = im.copy()
    d = ImageDraw.Draw(out)
    for pts, col in [(spec['top'], (255, 40, 40)), (spec['bot'], (40, 255, 60))]:
        d.line(pts, fill=col, width=3)
        for p in pts:
            d.ellipse((p[0] - 3, p[1] - 3, p[0] + 3, p[1] + 3), fill=col)
    ex, ey = spec['eye']
    r = spec['eye_r']
    d.ellipse((ex - r, ey - r, ex + r, ey + r), outline=(255, 220, 0), width=3)
    for nx in (spec['nose_x'], spec['tail_x']):
        d.line([(nx, 0), (nx, out.height)], fill=(255, 220, 0), width=2)
    out.save(REFS / f'outline_{kind}.png')


def main():
    debug = '--debug' in sys.argv
    for kind, spec in SPECS.items():
        im = levelled(spec)
        if debug:
            debug_overlay(kind, spec, im)
        arr = np.asarray(im).astype(np.float32)
        skin = build_skin(kind, spec, arr)
        skin.save(OUT / spec['out'])
        # report where the eye lands in UV terms (for eye-disc alignment)
        ex, ey = spec['eye']
        nose_x, tail_x = spec['nose_x'], spec['tail_x']
        t_eye = (ex - nose_x) / (tail_x - nose_x)
        x_at = nose_x + t_eye * (tail_x - nose_x)
        topy = profile(spec['top'], np.array([x_at]))[0] + spec['inset']
        boty = profile(spec['bot'], np.array([x_at]))[0] - spec['inset']
        cy = (topy + boty) * 0.5
        half = (boty - topy) * 0.5
        yfrac = (cy - ey) / half
        rfrac = spec['eye_r'] / half
        print(f'{kind}: skin {skin.size}, tEye={t_eye:.3f}, yFrac={yfrac:.3f}, r/half={rfrac:.3f}')
    print('Wrote profiles to', OUT)


if __name__ == '__main__':
    main()
