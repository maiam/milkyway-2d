#!/usr/bin/env python3
"""Cleans the approved AI art originals into game-ready files.

Reads assets/originais/lote-1/ (never changed) and writes assets/jogo/lote-1/.
Usage: python3 tools/clean_art.py   (needs Pillow, numpy and scipy)

Sprites: background removed, tool watermark removed, crop, resize to the
2x game size (tile diamond 256 x 128 px), dark outline recolored to
#2a1b2e and a uniform outer outline added. Prints the foot point of each
sprite, which scripts/sprites.gd uses as anchor.

Ground: watermark patched, low-frequency lighting flattened (the C-05 top
edge was darker), made seamless by an offset cross-fade and resized.

See assets/prompts/README.md ("Limpeza de cada peça") and assets/ORIGEM.md.
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "originais" / "lote-1"
DST = ROOT / "assets" / "jogo" / "lote-1"
OUTLINE = np.array([0x2A, 0x1B, 0x2E], dtype=np.float32)

# id: (original, output, width at 2x in px, foot rule, outer outline px at 2x)
# Widths follow docs/plans/visual-2d-isometrico.md: 1 tile = 256 px at 2x.
SPRITES = {
    "N-01": ("N-01_pinheiro_1.jpg", "pinheiro_1.png", 230, "trunk", 5),
    "N-04": ("N-04_copa_redonda_1.png", "copa_redonda_1.png", 280, "trunk", 5),
    "N-07": ("N-07_toco.png", "toco.png", 190, "stump", 5),
    "N-08": ("N-08_rocha_1.png", "rocha_1.png", 230, "rock", 5),
    "N-09": ("N-09_rocha_2.png", "rocha_2.png", 270, "rock", 5),
    "N-12": ("N-12_ouro_cheio.png", "ouro_cheio.png", 470, "pile", 6),
    "E-01": ("E-01_posto_do_alvorecer.png", "posto_do_alvorecer.png", 768, "diamond", 8),
}

# Pieces whose outline closes off pockets of backdrop (between branches).
# Only these get the pocket removal, which would also bite light stone.
HOLES = {"N-01", "N-04"}

# id: (original, output, size in px)
GROUND = {
    "C-01": ("C-01_grama_1.png", "grama_1.jpg", 1024),
    "C-02": ("C-02_grama_2.jpg", "grama_2.jpg", 512),
    "C-05": ("C-05_caminho.png", "caminho.jpg", 1024),
}


def load(name: str) -> Image.Image:
    return Image.open(SRC / name).convert("RGBA")


def background_mask(im: Image.Image, holes: bool) -> np.ndarray:
    """True where the pixel is background. Uses the alpha channel when the
    original already has one, otherwise flood fills the light backdrop from
    every border pixel (the dark outline stops the fill)."""
    alpha = np.asarray(im)[:, :, 3]
    if alpha.min() < 10:
        return alpha < 128
    marker = (255, 0, 255, 255)
    work = im.copy()
    w, h = work.size
    seeds = [(x, 0) for x in range(0, w, 64)] + [(x, h - 1) for x in range(0, w, 64)]
    seeds += [(0, y) for y in range(0, h, 64)] + [(w - 1, y) for y in range(0, h, 64)]
    for s in seeds:
        if work.getpixel(s) != marker:
            ImageDraw.floodfill(work, s, marker, thresh=34)
    arr = np.asarray(work)
    bg = np.all(arr == np.array(marker, dtype=np.uint8), axis=2)
    return bg | enclosed_holes(im, bg) if holes else bg


def enclosed_holes(im: Image.Image, bg: np.ndarray) -> np.ndarray:
    """Small pockets of backdrop the outline closed off (between branches,
    for example): connected areas close to the backdrop color that are
    small compared to the image."""
    rgb = np.asarray(im)[:, :, :3].astype(np.int32)
    ref = np.median(rgb[bg], axis=0)
    close = (np.abs(rgb - ref).max(axis=2) < 24) & ~bg
    labels, count = ndimage.label(close)
    if count == 0:
        return np.zeros_like(bg)
    sizes = ndimage.sum(close, labels, index=np.arange(1, count + 1))
    keep = np.zeros(count + 1, dtype=bool)
    keep[1:] = (sizes > 40) & (sizes < bg.size * 0.004)
    return keep[labels]


def drop_watermark(fg: np.ndarray) -> np.ndarray:
    """Removes small blobs that sit wholly in the bottom-right corner, where
    the AI tool stamps its four-point star."""
    h, w = fg.shape
    out = fg.copy()
    corner = np.zeros_like(fg)
    corner[int(h * 0.8):, int(w * 0.8):] = True
    # The object must not cross into that corner, or the cut would bite it.
    y0, x0 = int(h * 0.8), int(w * 0.8)
    if fg[y0, x0:].any() or fg[y0:, x0].any():
        print("  aviso: objeto encosta no canto da marca; conferir à mão", file=sys.stderr)
    out[corner] = False
    return out


def recolor_outline(rgb: np.ndarray) -> np.ndarray:
    """Pulls the dark line art toward #2a1b2e, keeping its darkness."""
    lum = rgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    t = np.clip((95.0 - lum) / 45.0, 0.0, 1.0)[..., None]  # full below 50, none above 95
    return rgb * (1.0 - t) + OUTLINE * t


def clean_sprite(key: str) -> None:
    src, dst, width, foot_rule, ring = SPRITES[key]
    im = load(src)
    fg = ~background_mask(im, key in HOLES)
    fg = drop_watermark(fg)
    # Shave the 2 px halo of backdrop color mixed into the outline edge.
    mask = Image.fromarray((fg * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(5))
    ys, xs = np.where(np.asarray(mask) > 0)
    box = (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)
    rgba = np.asarray(im).copy()
    rgba[:, :, 3] = np.asarray(mask)
    crop = Image.fromarray(rgba).crop(box)
    scale = width / crop.width
    size = (width, max(1, round(crop.height * scale)))
    small = crop.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")
    arr = np.asarray(small).astype(np.float32)
    arr[:, :, :3] = recolor_outline(arr[:, :, :3])
    # Outer outline: the shape grown by `ring` px, filled with #2a1b2e.
    pad = ring + 2
    canvas = np.zeros((size[1] + pad * 2, size[0] + pad * 2, 4), dtype=np.float32)
    canvas[pad:pad + size[1], pad:pad + size[0]] = arr
    alpha = Image.fromarray(canvas[:, :, 3].astype(np.uint8))
    grown = alpha.filter(ImageFilter.MaxFilter(ring * 2 + 1)).filter(ImageFilter.GaussianBlur(0.8))
    ga = np.asarray(grown).astype(np.float32) / 255.0
    fa = canvas[:, :, 3] / 255.0
    out = np.zeros_like(canvas)
    out_a = fa + ga * (1.0 - fa)
    safe = np.maximum(out_a, 1e-6)[..., None]
    out[:, :, :3] = (canvas[:, :, :3] * fa[..., None] + OUTLINE * (ga * (1.0 - fa))[..., None]) / safe
    out[:, :, 3] = out_a * 255.0
    result = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")
    foot = foot_point(np.asarray(result)[:, :, 3] > 128, foot_rule)
    DST.mkdir(parents=True, exist_ok=True)
    result.save(DST / dst, optimize=True)
    print(f"{key} {dst}: {result.width}x{result.height} foot=({foot[0]}, {foot[1]})")


def foot_point(solid: np.ndarray, rule: str) -> tuple[int, int]:
    """Pixel where the piece touches the ground at the center of its tile."""
    h, w = solid.shape
    ys, xs = np.where(solid)
    bottom = int(ys.max())
    width = int(xs.max() - xs.min())
    if rule == "diamond":
        # Base slab: its left and right tips are the top-face corners, so
        # the footprint center sits halfway between them.
        left = int(xs.min())
        right = int(xs.max())
        ly = int(np.where(solid[:, left])[0].mean())
        ry = int(np.where(solid[:, right])[0].mean())
        return (left + right) // 2, (ly + ry) // 2
    lift = {"trunk": 0.05, "stump": 0.12, "rock": 0.16, "pile": 0.22}[rule]
    band = solid[max(0, bottom - h // 10):bottom + 1]
    bx = np.where(band.any(axis=0))[0]
    cx = int((bx.min() + bx.max()) // 2)
    return cx, int(bottom - width * lift)


def patch_watermark(im: Image.Image) -> Image.Image:
    """Covers the bottom-right star with a feathered copy of nearby texture."""
    w, h = im.size
    box = (int(w * 0.86), int(h * 0.86), int(w * 0.99), int(h * 0.99))
    src = im.crop((box[0] - int(w * 0.3), box[1], box[2] - int(w * 0.3), box[3]))
    feather = Image.new("L", src.size, 0)
    ImageDraw.Draw(feather).ellipse((0, 0, src.width - 1, src.height - 1), fill=255)
    feather = feather.filter(ImageFilter.GaussianBlur(src.width * 0.08))
    out = im.copy()
    out.paste(src, box[:2], feather)
    return out


def flatten_light(arr: np.ndarray) -> np.ndarray:
    """Divides out the low-frequency brightness so one edge is not darker."""
    im = Image.fromarray(arr.astype(np.uint8))
    blur = np.asarray(im.filter(ImageFilter.GaussianBlur(im.width / 6))).astype(np.float32)
    mean = arr.reshape(-1, 3).mean(axis=0)
    return np.clip(arr * (mean / np.maximum(blur, 1.0)), 0, 255)


def make_seamless(arr: np.ndarray) -> np.ndarray:
    """Cross-fades with a half-offset copy: the edges come from the copy,
    which wraps cleanly, and the middle stays the original."""
    h, w, _ = arr.shape
    shifted = np.roll(arr, (h // 2, w // 2), axis=(0, 1))
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    d = np.maximum(np.abs(xx / (w - 1) - 0.5), np.abs(yy / (h - 1) - 0.5)) * 2.0
    wgt = np.clip((d - 0.45) / 0.5, 0.0, 1.0)[..., None]
    wgt = wgt * wgt * (3 - 2 * wgt)
    return arr * (1 - wgt) + shifted * wgt


def clean_ground(key: str) -> None:
    src, dst, size = GROUND[key]
    im = Image.open(SRC / src).convert("RGB")
    im = patch_watermark(im)
    arr = np.asarray(im).astype(np.float32)
    arr = flatten_light(arr)
    arr = make_seamless(arr)
    out = Image.fromarray(arr.astype(np.uint8)).resize((size, size), Image.LANCZOS)
    DST.mkdir(parents=True, exist_ok=True)
    out.save(DST / dst, quality=90, optimize=True)
    print(f"{key} {dst}: {size}x{size}")


def main() -> None:
    for key in GROUND:
        clean_ground(key)
    for key in SPRITES:
        clean_sprite(key)


if __name__ == "__main__":
    main()
