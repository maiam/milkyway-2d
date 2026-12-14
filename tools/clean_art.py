#!/usr/bin/env python3
"""Cleans the approved AI art originals into game-ready files.

Reads the originals (never changed) and writes assets/jogo/lote-N/.
Usage: python3 tools/clean_art.py [--originais DIR]... [--lote lote-N]...
(needs Pillow, numpy and scipy)

Originals of lotes 1 and 2 live in assets/originais/lote-N/. From lote 3 on
they live in Pedro's Google Drive (ADR 0006): download them to
assets/originais/lote-N/ (ignored by Git) or pass the folder that holds them
with --originais (the file may sit in DIR or in DIR/lote-N/). A piece whose
original is not on this machine is skipped with a warning, and its file in
assets/jogo/ is left as it is. --lote limits the run to some lots.

Sprites: background removed, tool watermark removed, crop, resize to the
2x game size (tile diamond 256 x 128 px), dark outline recolored to
#2a1b2e and a uniform outer outline added. Line art next to the edge that
came out brown or green (trunks, crowns) is turned to #2a1b2e as well.
A sprite's width can follow another piece's scale, so variations of one
object keep the same size per original pixel. Prints the foot point of each
sprite, which scripts/sprites.gd uses as anchor.

Sheet: N-15 holds ten small decorations; each one is cut out by the area it
sits in and cleaned like a sprite, all at one common scale.

Character sheets (P-01 to P-07): two views side by side, three-quarter
front (facing down and right) and three-quarter back (facing up and left).
Each view is cut out and cleaned like a sprite, all at one scale per
original pixel (the chief at 1.3 times), and the back view is mirrored so
it faces up and right: the game flips both views together (Entity.face).

Ground: watermark patched, low-frequency lighting flattened (the C-05 top
edge was darker), made seamless by an offset cross-fade and resized.

See assets/prompts/README.md ("Limpeza de cada peça") and assets/ORIGEM.md.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageOps
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "originais"
DST = ROOT / "assets" / "jogo"
OUTLINE = np.array([0x2A, 0x1B, 0x2E], dtype=np.float32)

# id: (lot, original, output, width, foot rule, outer outline px at 2x)
# Width is in px at 2x (docs/plans/visual-2d-isometrico.md: 1 tile = 256 px
# at 2x), or the id of an earlier piece whose scale per original pixel this
# one keeps (variations drawn with the same framing).
SPRITES = {
    "N-01": ("lote-1", "N-01_pinheiro_1.jpg", "pinheiro_1.png", 230, "trunk", 5),
    "N-04": ("lote-1", "N-04_copa_redonda_1.png", "copa_redonda_1.png", 280, "trunk", 5),
    "N-07": ("lote-1", "N-07_toco.png", "toco.png", 190, "stump", 5),
    "N-08": ("lote-1", "N-08_rocha_1.png", "rocha_1.png", 230, "rock", 5),
    "N-09": ("lote-1", "N-09_rocha_2.png", "rocha_2.png", 270, "rock", 5),
    "N-12": ("lote-1", "N-12_ouro_cheio.png", "ouro_cheio.png", 470, "pile", 6),
    "E-01": ("lote-1", "E-01_posto_do_alvorecer.png", "posto_do_alvorecer.png", 768, "diamond", 8),
    "N-02": ("lote-2", "N-02_pinheiro_2.png", "pinheiro_2.png", "N-01", "trunk", 5),
    "N-03": ("lote-2", "N-03_pinheiro_3.jpg", "pinheiro_3.png", "N-01", "trunk", 5),
    "N-05": ("lote-2", "N-05_copa_redonda_2.png", "copa_redonda_2.png", "N-04", "trunk", 5),
    "N-06": ("lote-2", "N-06_copa_redonda_3.jpg", "copa_redonda_3.png", "N-04", "trunk", 5),
    "N-10": ("lote-2", "N-10_rocha_3.png", "rocha_3.png", "N-09", "rock", 5),
    "N-11": ("lote-2", "N-11_rocha_baixa.png", "rocha_baixa.png", "N-09", "rock", 5),
    "N-13": ("lote-2", "N-13_ouro_com_pouco.png", "ouro_com_pouco.png", "N-12", "pile", 6),
    "N-14": ("lote-2", "N-14_ouro_vazio.png", "ouro_vazio.png", "N-12", "pile", 6),
}

# Character sheets: id: (lot, original, output stem, scale, outer outline px).
# Scale is output px at 2x per original px, the same for every character so
# their sizes follow the sheets; the chief is 1.3 times a regular lizardman
# (his sheet came at the warrior's size). Outputs: <stem>_frente.png and
# <stem>_costas.png (mirrored).
CHAR_SCALE = 0.15
CHARACTERS = {
    "P-01": ("lote-1", "P-01_operario.png", "operario", CHAR_SCALE, 4),
    "P-03": ("lote-3", "P-03_arqueiro.png", "arqueiro", CHAR_SCALE, 4),
    "P-02": ("lote-3", "P-02_cavaleiro.png", "cavaleiro", CHAR_SCALE, 4),
    "P-05": ("lote-3", "P-05_guerreiro_lagarto.png", "guerreiro_lagarto", CHAR_SCALE, 4),
    "P-04": ("lote-3", "P-04_pescador_lagarto.png", "pescador_lagarto", CHAR_SCALE, 4),
    "P-06": ("lote-3", "P-06_xama_lagarto.png", "xama_lagarto", CHAR_SCALE, 4),
    "P-07": ("lote-3", "P-07_chefe_lagarto.png", "chefe_lagarto", CHAR_SCALE * 1.3, 5),
}

# Pieces whose outline closes off pockets of backdrop (between branches).
# Only these get the pocket removal, which would also bite light stone.
HOLES = {"N-01", "N-04", "N-02", "N-03", "N-05", "N-06"}

# Pieces whose line art along the edge came out brown (trunk, roots) or
# green (crown) instead of #2a1b2e. Outer band width in original px at a
# 1664 px wide canvas; scaled for other canvas sizes.
EDGE = {"N-02": 16, "N-03": 16, "N-04": 16, "N-05": 16, "N-06": 16}

# N-15 sheet: (name, output, box in fractions of the sheet: x0, y0, x1, y1).
# Every blob whose center falls in a box belongs to that piece.
SHEET = ("lote-2", "N-15_enfeites.png")
SHEET_PIECES = [
    ("flores brancas", "flores_brancas.png", (0.10, 0.08, 0.33, 0.36)),
    ("flores amarelas", "flores_amarelas.png", (0.38, 0.08, 0.62, 0.36)),
    ("flores rosa", "flores_rosa.png", (0.66, 0.08, 0.90, 0.36)),
    ("tufo alto", "tufo_alto.png", (0.07, 0.40, 0.28, 0.68)),
    ("tufo baixo", "tufo_baixo.png", (0.30, 0.40, 0.51, 0.68)),
    ("cogumelos grandes", "cogumelos_grandes.png", (0.53, 0.40, 0.73, 0.70)),
    ("cogumelos pequenos", "cogumelos_pequenos.png", (0.75, 0.40, 0.93, 0.70)),
    ("pedrinhas 1", "pedrinhas_1.png", (0.14, 0.72, 0.36, 0.95)),
    ("pedrinhas 2", "pedrinhas_2.png", (0.40, 0.72, 0.62, 0.95)),
    ("lascas", "lascas.png", (0.64, 0.72, 0.89, 0.95)),
]
# Output px at 2x per sheet px (a flower cluster ends near 1/3 of a tile).
SHEET_SCALE = 0.17
SHEET_RING = 3

# id: (lot, original, output, size in px, method)
# "crossfade" (lote 1): the originals did not wrap, so the edges are
# rebuilt from a half-offset copy. "wrap" (lote 2): the originals already
# wrap almost cleanly, and a crossfade would ghost the flagstone grout, so
# only the star is filled in and the last few px of each edge are eased
# into the opposite edge.
GROUND = {
    "C-01": ("lote-1", "C-01_grama_1.png", "grama_1.jpg", 1024, "crossfade"),
    "C-02": ("lote-1", "C-02_grama_2.jpg", "grama_2.jpg", 512, "crossfade"),
    "C-05": ("lote-1", "C-05_caminho.png", "caminho.jpg", 1024, "crossfade"),
    "C-03": ("lote-2", "C-03_grama_3.png", "grama_3.jpg", 1024, "wrap"),
    "C-04": ("lote-2", "C-04_grama_4.png", "grama_4.jpg", 1024, "wrap"),
    "C-06": ("lote-2", "C-06_grama_escura.png", "grama_escura.jpg", 1024, "wrap"),
    "C-07": ("lote-2", "C-07_praca_humana.png", "praca_humana.jpg", 1024, "wrap"),
    "C-08": ("lote-2", "C-08_praca_lagarta.png", "praca_lagarta.jpg", 1024, "wrap"),
    "C-09": ("lote-2", "C-09_chao_de_floresta.png", "chao_de_floresta.jpg", 1024, "wrap"),
}


# Extra folders that hold originals kept outside the repo (--originais).
EXTRA: list[Path] = []


class Missing(Exception):
    """The original is not on this machine (lote 3 on lives in the Drive)."""


def original(lot: str, name: str) -> Path:
    for path in [SRC / lot / name] + [d / lot / name for d in EXTRA] + [d / name for d in EXTRA]:
        if path.is_file():
            return path
    raise Missing(f"{lot}/{name}")


def load(lot: str, name: str) -> Image.Image:
    return Image.open(original(lot, name)).convert("RGBA")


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


def drop_watermark(fg: np.ndarray, start: float = 0.8) -> np.ndarray:
    """Removes small blobs that sit wholly in the bottom-right corner, where
    the AI tool stamps its four-point star."""
    h, w = fg.shape
    out = fg.copy()
    corner = np.zeros_like(fg)
    corner[int(h * start):, int(w * start):] = True
    # The object must not cross into that corner, or the cut would bite it.
    y0, x0 = int(h * start), int(w * start)
    if fg[y0, x0:].any() or fg[y0:, x0].any():
        print("  aviso: objeto encosta no canto da marca; conferir à mão", file=sys.stderr)
    out[corner] = False
    return out


def recolor_outline(rgb: np.ndarray) -> np.ndarray:
    """Pulls the dark line art toward #2a1b2e, keeping its darkness."""
    lum = rgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    t = np.clip((95.0 - lum) / 45.0, 0.0, 1.0)[..., None]  # full below 50, none above 95
    return rgb * (1.0 - t) + OUTLINE * t


def recolor_edge(rgba: np.ndarray, fg: np.ndarray, band: float) -> np.ndarray:
    """Turns the dark line art that runs along the edge to #2a1b2e, whatever
    its hue (brown trunk lines, green crown lines). The line is the dark
    area within `band` px of the edge that touches the edge."""
    rgb = rgba[:, :, :3].astype(np.float32)
    lum = rgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    dist = ndimage.distance_transform_edt(fg)
    dark = fg & (dist <= band) & (lum < 80.0)
    labels, count = ndimage.label(dark)
    if count == 0:
        return rgba
    touching = np.unique(labels[fg & (dist <= 2.5) & dark])
    line = np.isin(labels, touching[touching > 0])
    # Soften toward the fill so the anti-aliased rim does not band.
    line = ndimage.binary_dilation(line, iterations=1) & fg & (lum < 110.0)
    t = np.clip((110.0 - lum) / 45.0, 0.0, 1.0) * line
    out = rgba.copy()
    out[:, :, :3] = np.clip(rgb * (1.0 - t[..., None]) + OUTLINE * t[..., None], 0, 255).astype(np.uint8)
    return out


def cut_sprite(key: str) -> tuple[Image.Image, int]:
    """Background, watermark and edge line fixed; returns the cropped piece
    at original resolution and the original canvas width."""
    lot, src = SPRITES[key][0], SPRITES[key][1]
    im = load(lot, src)
    fg = ~background_mask(im, key in HOLES)
    fg = drop_watermark(fg)
    # Shave the 2 px halo of backdrop color mixed into the outline edge.
    mask = Image.fromarray((fg * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(5))
    solid = np.asarray(mask) > 0
    ys, xs = np.where(solid)
    box = (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)
    rgba = np.asarray(im).copy()
    if key in EDGE:
        rgba = recolor_edge(rgba, solid, EDGE[key] * im.width / 1664.0)
    rgba[:, :, 3] = np.asarray(mask)
    return Image.fromarray(rgba).crop(box), im.width


def target_width(key: str, crop: Image.Image, canvas: int) -> int:
    """Output width at 2x. A piece that names another piece keeps that
    piece's px per original canvas width."""
    width = SPRITES[key][3]
    if isinstance(width, int):
        return width
    ref_crop, ref_canvas = cut_sprite(width)
    ref_width = target_width(width, ref_crop, ref_canvas)
    per_canvas = ref_width / (ref_crop.width / ref_canvas)
    return max(1, round(crop.width / canvas * per_canvas))


def finish_sprite(crop: Image.Image, width: int, ring: int) -> Image.Image:
    """Resize to the 2x game size, pull line art to #2a1b2e and add the
    uniform outer outline."""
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
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")


def save(img: Image.Image, lot: str, name: str, **kw) -> None:
    folder = DST / lot
    folder.mkdir(parents=True, exist_ok=True)
    img.save(folder / name, **kw)


def clean_sprite(key: str) -> None:
    lot, _src, dst, _width, foot_rule, ring = SPRITES[key]
    crop, canvas = cut_sprite(key)
    result = finish_sprite(crop, target_width(key, crop, canvas), ring)
    foot = foot_point(np.asarray(result)[:, :, 3] > 128, foot_rule)
    save(result, lot, dst, optimize=True)
    print(f"{key} {lot}/{dst}: {result.width}x{result.height} foot=({foot[0]}, {foot[1]})")


def clean_sheet() -> None:
    """Cuts the N-15 decorations apart. Blobs are grouped by the box their
    center falls in, so pebbles and wood chips stay together as one piece."""
    lot, src = SHEET
    im = load(lot, src)
    # The wood chips reach into the usual corner; the star sits lower.
    fg = drop_watermark(~background_mask(im, False), 0.92)
    mask = Image.fromarray((fg * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(5))
    solid = np.asarray(mask) > 0
    labels, count = ndimage.label(solid)
    centers = ndimage.center_of_mass(solid, labels, range(1, count + 1))
    sizes = ndimage.sum(solid, labels, range(1, count + 1))
    h, w = solid.shape
    rgba = np.asarray(im).copy()
    for name, dst, (x0, y0, x1, y1) in SHEET_PIECES:
        keep = [i + 1 for i, (cy, cx) in enumerate(centers)
                if sizes[i] > 200 and x0 * w <= cx < x1 * w and y0 * h <= cy < y1 * h]
        if not keep:
            raise SystemExit(f"N-15: nada encontrado para {name}")
        piece = np.isin(labels, keep)
        ys, xs = np.where(piece)
        box = (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)
        part = rgba.copy()
        part[:, :, 3] = np.where(piece, np.asarray(mask), 0)
        crop = Image.fromarray(part).crop(box)
        result = finish_sprite(crop, max(1, round(crop.width * SHEET_SCALE)), SHEET_RING)
        foot = foot_point(np.asarray(result)[:, :, 3] > 128, "flat")
        save(result, lot, dst, optimize=True)
        print(f"N-15 {name} {lot}/{dst}: {result.width}x{result.height} foot=({foot[0]}, {foot[1]}) partes={len(keep)}")


def split_views(solid: np.ndarray) -> int:
    """Column between the two views: the middle of the widest run of empty
    columns near the center of the sheet, or the emptiest column there."""
    cols = solid.sum(axis=0)
    w = cols.size
    lo, hi = int(w * 0.3), int(w * 0.7)
    best, run_start, best_len = None, None, 0
    for x in range(lo, hi + 1):
        if x < hi and cols[x] == 0:
            run_start = x if run_start is None else run_start
            continue
        if run_start is not None and x - run_start > best_len:
            best, best_len = (run_start + x) // 2, x - run_start
        run_start = None
    if best is None:
        print("  aviso: as duas vistas se tocam; cortando na coluna mais vazia", file=sys.stderr)
        best = lo + int(np.argmin(cols[lo:hi]))
    return best


def clean_character(key: str) -> None:
    lot, src, stem, scale, ring = CHARACTERS[key]
    im = load(lot, src)
    # White pockets closed off by the outline (between arm and body, legs,
    # bow and string) are backdrop too; eye whites are not pure white.
    fg = ~background_mask(im, False)
    rgb = np.asarray(im)[:, :, :3].astype(np.int32)
    pocket = (rgb.min(axis=2) >= 246) & fg
    labels, count = ndimage.label(pocket)
    if count:
        sizes = ndimage.sum(pocket, labels, index=np.arange(1, count + 1))
        keep = np.zeros(count + 1, dtype=bool)
        keep[1:] = sizes >= 60
        fg &= ~keep[labels]
    fg = drop_watermark(fg, 0.85)
    mask = Image.fromarray((fg * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(5))
    solid = np.asarray(mask) > 0
    cut = split_views(solid)
    rgba = np.asarray(im).copy()
    rgba[:, :, 3] = np.asarray(mask)
    for view, x0, x1 in (("frente", 0, cut), ("costas", cut, solid.shape[1])):
        part = solid[:, x0:x1]
        ys, xs = np.where(part)
        box = (x0 + int(xs.min()), int(ys.min()), x0 + int(xs.max()) + 1, int(ys.max()) + 1)
        crop = Image.fromarray(rgba).crop(box)
        result = finish_sprite(crop, max(1, round(crop.width * scale)), ring)
        if view == "costas":
            result = ImageOps.mirror(result)
        foot = foot_point(np.asarray(result)[:, :, 3] > 128, "feet")
        dst = f"{stem}_{view}.png"
        save(result, lot, dst, optimize=True)
        print(f"{key} {lot}/{dst}: {result.width}x{result.height} foot=({foot[0]}, {foot[1]})")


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
    if rule == "feet":
        # Between the two feet: the larger blobs in the bottom band (a rod
        # or staff tip reaching the ground is thin and left out).
        band = solid[max(0, bottom - h // 20):bottom + 1]
        labels, count = ndimage.label(band)
        sizes = ndimage.sum(band, labels, index=np.arange(1, count + 1))
        big = [i + 1 for i, size in enumerate(sizes) if size >= sizes.max() * 0.3]
        bx = np.where(np.isin(labels, big).any(axis=0))[0]
        return int((bx.min() + bx.max()) // 2), int(bottom - h * 0.03)
    lift = {"trunk": 0.05, "stump": 0.12, "rock": 0.16, "pile": 0.22, "flat": 0.12}[rule]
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


def fill_star(arr: np.ndarray) -> np.ndarray:
    """Finds the light four-point star in the bottom-right corner and fills
    it from the texture around it (normalized blur), leaving the rest of the
    corner untouched."""
    h, w, _ = arr.shape
    y0, x0 = int(h * 0.88), int(w * 0.88)
    box = arr[y0:, x0:]
    lum = box @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    # The star is about 100 px wide: compare with a median wider than it
    # (taken at quarter size to keep it fast).
    small = ndimage.median_filter(lum[::4, ::4], size=45)
    local = ndimage.zoom(small, (lum.shape[0] / small.shape[0], lum.shape[1] / small.shape[1]), order=1)
    bright = (lum - local) > 10.0
    labels, count = ndimage.label(bright)
    if count == 0:
        return arr
    sizes = ndimage.sum(bright, labels, range(1, count + 1))
    star = labels == (int(np.argmax(sizes)) + 1)
    star = ndimage.binary_fill_holes(ndimage.binary_dilation(star, iterations=6))
    keep = (~star).astype(np.float32)
    filled = np.empty_like(box)
    for ch in range(3):
        num = ndimage.gaussian_filter(box[:, :, ch] * keep, 14)
        den = np.maximum(ndimage.gaussian_filter(keep, 14), 1e-4)
        filled[:, :, ch] = num / den
    soft = ndimage.gaussian_filter(star.astype(np.float32), 2)[..., None]
    out = arr.copy()
    out[y0:, x0:] = box * (1 - soft) + filled * soft
    return out


def ease_edges(arr: np.ndarray, band: int = 48) -> np.ndarray:
    """Spreads the small step between opposite edges over `band` px on each
    side, so the texture wraps without a light or dark line."""
    out = arr.copy()
    for axis in (0, 1):
        first = np.take(out, [0], axis=axis)
        last = np.take(out, [-1], axis=axis)
        step = ndimage.gaussian_filter1d((last - first) * 0.5, 6, axis=1 - axis, mode="wrap")
        n = out.shape[axis]
        ramp = np.clip(1.0 - np.arange(n, dtype=np.float32) / band, 0.0, 1.0)
        shape = [1, 1, 1]
        shape[axis] = n
        out += step * ramp.reshape(shape)
        out -= step * ramp[::-1].reshape(shape)
    return out


def clean_ground(key: str) -> None:
    lot, src, dst, size, method = GROUND[key]
    im = Image.open(original(lot, src)).convert("RGB")
    if method == "crossfade":
        im = patch_watermark(im)
        arr = np.asarray(im).astype(np.float32)
        arr = flatten_light(arr)
        arr = make_seamless(arr)
    else:
        arr = fill_star(np.asarray(im).astype(np.float32))
        arr = ease_edges(arr)
    arr = np.clip(arr, 0, 255)
    out = Image.fromarray(arr.astype(np.uint8)).resize((size, size), Image.LANCZOS)
    save(out, lot, dst, quality=90, optimize=True)
    print(f"{key} {lot}/{dst}: {size}x{size}")


def run(lot: str, what: str, step, lots: list[str]) -> None:
    """Runs one cleaning step; skips it with a warning when the original is
    not on this machine, keeping the file already in assets/jogo/."""
    if lots and lot not in lots:
        return
    try:
        step()
    except Missing as missing:
        print(f"pulado {what}: original {missing} não está nesta máquina "
              "(baixe do Drive para assets/originais/ ou use --originais)", file=sys.stderr)


def main() -> None:
    parser = argparse.ArgumentParser(description="Limpa os originais de arte para assets/jogo/.")
    parser.add_argument("--originais", action="append", type=Path, default=[],
                        help="pasta com originais fora do repositório (pode repetir)")
    parser.add_argument("--lote", action="append", default=[],
                        help="só este lote, como lote-3 (pode repetir)")
    args = parser.parse_args()
    EXTRA.extend(args.originais)
    for key in GROUND:
        run(GROUND[key][0], key, lambda k=key: clean_ground(k), args.lote)
    for key in SPRITES:
        run(SPRITES[key][0], key, lambda k=key: clean_sprite(k), args.lote)
    run(SHEET[0], "N-15", clean_sheet, args.lote)
    for key in CHARACTERS:
        run(CHARACTERS[key][0], key, lambda k=key: clean_character(k), args.lote)


if __name__ == "__main__":
    main()
