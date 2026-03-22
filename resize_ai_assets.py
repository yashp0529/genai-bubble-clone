"""
resize_ai_assets.py
Reads the raw AI-generated PNGs (1024x1024) and downscales them to
game-appropriate sizes using nearest-neighbour resampling.
Pure Python stdlib only — no Pillow needed.
"""
import struct, zlib, os

BASE = os.path.dirname(os.path.abspath(__file__))
RAW  = os.path.join(BASE, "assets_ai", "raw")
OUT  = os.path.join(BASE, "assets_ai", "processed")

# ── PNG reader ──────────────────────────────────────────────────────────────

def read_png(path):
    with open(path, "rb") as f:
        data = f.read()
    assert data[:8] == b"\x89PNG\r\n\x1a\n", "Not a PNG"
    pos = 8
    idat = b""
    w = h = color_type = 0
    while pos < len(data):
        length = struct.unpack(">I", data[pos:pos+4])[0]
        ctype  = data[pos+4:pos+8]
        cdata  = data[pos+8:pos+8+length]
        pos   += 12 + length
        if ctype == b"IHDR":
            w, h = struct.unpack(">II", cdata[:8])
            color_type = cdata[9]
        elif ctype == b"IDAT":
            idat += cdata
        elif ctype == b"IEND":
            break
    raw = zlib.decompress(idat)
    ch  = {0:1, 2:3, 3:1, 4:2, 6:4}.get(color_type, 3)
    stride = w * ch
    pixels = []
    prev   = [0] * stride
    i = 0
    for _ in range(h):
        ft   = raw[i]; i += 1
        row  = list(raw[i:i+stride]); i += stride
        for x in range(stride):
            a = row[x - ch] if x >= ch else 0
            b = prev[x]
            c = prev[x - ch] if x >= ch else 0
            if   ft == 0: pass
            elif ft == 1: row[x] = (row[x] + a) & 0xFF
            elif ft == 2: row[x] = (row[x] + b) & 0xFF
            elif ft == 3: row[x] = (row[x] + (a + b) // 2) & 0xFF
            elif ft == 4:
                p  = a + b - c
                pr = a if abs(p-a) <= abs(p-b) and abs(p-a) <= abs(p-c) else (b if abs(p-b) <= abs(p-c) else c)
                row[x] = (row[x] + pr) & 0xFF
        prev = row[:]
        for x in range(w):
            if   color_type == 6: pixels.append(tuple(row[x*4:x*4+4]))
            elif color_type == 2: pixels.append((*row[x*3:x*3+3], 255))
            elif color_type == 0: v=row[x]; pixels.append((v,v,v,255))
            else:                 pixels.append((row[x*ch], row[x*ch], row[x*ch], 255))
    return w, h, pixels

# ── PNG writer ──────────────────────────────────────────────────────────────

def write_png(path, w, h, pixels):
    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(c[4:]) & 0xFFFFFFFF)
    raw = b""
    for y in range(h):
        raw += b"\x00"
        for x in range(w):
            r,g,b,a = pixels[y*w+x]
            raw += bytes([r,g,b,a])
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n"
                + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 6))
                + chunk(b"IEND", b""))
    print(f"  -> {os.path.relpath(path, BASE)}  ({w}x{h})")

# ── Nearest-neighbour resize ────────────────────────────────────────────────

def resize(pixels, sw, sh, tw, th):
    out = []
    for y in range(th):
        sy = int(y * sh / th)
        for x in range(tw):
            sx = int(x * sw / tw)
            out.append(pixels[sy * sw + sx])
    return out

# ── Centre-crop then resize (keeps subject centred) ────────────────────────

def crop_centre(pixels, sw, sh, cw, ch):
    x0 = (sw - cw) // 2
    y0 = (sh - ch) // 2
    out = []
    for y in range(y0, y0 + ch):
        for x in range(x0, x0 + cw):
            out.append(pixels[y * sw + x])
    return out, cw, ch

# ── Remove white / near-white background ───────────────────────────────────

def remove_white_bg(pixels, thresh=210):
    """Replace near-white pixels with fully transparent."""
    result = []
    for r, g, b, a in pixels:
        if r >= thresh and g >= thresh and b >= thresh:
            result.append((r, g, b, 0))
        else:
            result.append((r, g, b, a))
    return result

# ── Make a clean uniform-colour background fill ────────────────────────────

def make_bg_from_sample(pixels, sw, sh, tw, th):
    """Down-sample the AI background to viewport size."""
    return resize(pixels, sw, sh, tw, th)

# ── Run ────────────────────────────────────────────────────────────────────

def process(name, target_w, target_h, centre_crop=None, remove_white=False):
    src = os.path.join(RAW, name)
    dst = os.path.join(OUT, name)
    print(f"Processing {name} ...")
    w, h, px = read_png(src)
    print(f"  Source: {w}x{h}")
    if centre_crop:
        cw, ch = centre_crop
        px, w, h = crop_centre(px, w, h, cw, ch)
    px = resize(px, w, h, target_w, target_h)
    if remove_white:
        px = remove_white_bg(px)
        print(f"  White background removed")
    write_png(dst, target_w, target_h, px)

if __name__ == "__main__":
    print("Resizing AI assets ...\n")
    # Sprites: remove white bg after resize
    process("player_sprite.png", 32, 32, centre_crop=(500, 500), remove_white=True)
    process("enemy_sprite.png",  32, 32, centre_crop=(500, 500), remove_white=True)
    process("bubble_sprite.png", 32, 32, centre_crop=(500, 500), remove_white=True)
    # Tileset: keep background (it's a tile texture)
    process("tileset.png",       16, 16, centre_crop=(300, 300))
    # Background: direct resize to viewport
    process("background.png",   480, 270)
    # UI heart: remove white bg
    process("ui_heart.png",      16, 16, centre_crop=(400, 400), remove_white=True)
    print("\nDone! All processed assets updated.")
