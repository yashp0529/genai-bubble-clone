"""
generate_sprites.py  —  Bubble Bobble Clone sprite generator
All sprites drawn with math/geometry (stdlib only — zero AI, zero Pillow).
Run: python generate_sprites.py
"""
import struct, zlib, os, math

BASE = os.path.dirname(os.path.abspath(__file__))

# ── PNG writer ──────────────────────────────────────────────────────────────

def _chunk(tag, data):
    c = struct.pack('>I', len(data)) + tag + data
    return c + struct.pack('>I', zlib.crc32(c[4:]) & 0xFFFFFFFF)

def write_png(w, h, pixels):
    """pixels = list of (r,g,b,a)  row-major"""
    sig = b'\x89PNG\r\n\x1a\n'
    ihdr = _chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
    raw  = b''
    for y in range(h):
        raw += b'\x00'
        for x in range(w):
            r, g, b, a = pixels[y * w + x]
            raw += bytes([r, g, b, a])
    idat = _chunk(b'IDAT', zlib.compress(raw, 9))
    iend = _chunk(b'IEND', b'')
    return sig + ihdr + idat + iend

def save(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(data)
    print(f"  Saved: {os.path.relpath(path, BASE)}")

# ── Helper drawing primitives ───────────────────────────────────────────────

def blank(w, h):
    return [(0, 0, 0, 0)] * (w * h)

def set_px(pix, w, h, x, y, col):
    if 0 <= x < w and 0 <= y < h:
        pix[y * w + x] = col

def blend(bg, fg):
    """Alpha-composite fg over bg."""
    r0,g0,b0,a0 = bg
    r1,g1,b1,a1 = fg
    if a1 == 0:   return bg
    if a1 == 255: return fg
    t = a1 / 255.0
    return (int(r0*(1-t)+r1*t), int(g0*(1-t)+g1*t), int(b0*(1-t)+b1*t), min(255, a0+a1))

def filled_circle(pix, w, h, cx, cy, r, col, outline=None, outline_r=None):
    or_ = outline_r if outline_r else r + 1.2
    for y in range(h):
        for x in range(w):
            d = math.sqrt((x+0.5-cx)**2 + (y+0.5-cy)**2)
            if outline and d < or_ and d >= r:
                set_px(pix, w, h, x, y, outline)
            elif d < r:
                pix[y*w+x] = blend(pix[y*w+x], col)

def filled_rect(pix, w, h, rx, ry, rw, rh, col):
    for y in range(ry, ry+rh):
        for x in range(rx, rx+rw):
            set_px(pix, w, h, x, y, col)

def ellipse(pix, w, h, cx, cy, rx, ry, col):
    for y in range(h):
        for x in range(w):
            dx = (x+0.5-cx)/rx
            dy = (y+0.5-cy)/ry
            if dx*dx + dy*dy < 1.0:
                pix[y*w+x] = blend(pix[y*w+x], col)

# ── Sprites ─────────────────────────────────────────────────────────────────

def make_player():
    """Cute teal dragon / Bub-style character, 16×16."""
    W, H = 16, 16
    p = blank(W, H)

    OUTLINE = (15,  70,  55, 255)
    BODY    = (50, 195, 140, 255)
    BELLY   = (170,240, 200, 255)
    WHITE   = (255, 255, 255, 255)
    PUPIL   = (20,  30,  80, 255)
    FOOT    = (30, 120,  75, 255)
    SHINE   = (180,255, 220, 200)

    # Body
    filled_circle(p, W, H, 8, 7.5, 5.8, BODY, OUTLINE, 7.2)
    # Belly highlight (lighter ellipse)
    ellipse(p, W, H, 8.3, 9.0, 2.8, 2.2, BELLY)
    # Body shine
    filled_circle(p, W, H, 6.2, 5.2, 1.0, SHINE)

    # Eyes (white + pupil)
    for ex in (5.8, 10.2):
        filled_circle(p, W, H, ex, 6.2, 1.6, WHITE)
    for ex in (6.2, 10.5):
        filled_circle(p, W, H, ex, 6.5, 0.75, PUPIL)

    # Feet
    filled_rect(p, W, H, 4, 12, 3, 2, FOOT)
    filled_rect(p, W, H, 9, 12, 3, 2, FOOT)

    # Tiny tail (right side)
    filled_rect(p, W, H, 13, 8, 2, 1, BODY)
    filled_rect(p, W, H, 14, 9, 1, 1, OUTLINE)

    return write_png(W, H, p)


def make_enemy():
    """Orange crab with claws — matches the ocean/underwater theme, 16x16."""
    W, H = 16, 16
    p = blank(W, H)

    OUTLINE = ( 80,  20,   0, 255)
    SHELL   = (210,  70,  20, 255)   # deep orange
    BELLY   = (240, 140,  60, 255)   # lighter orange belly
    EYE_W   = (255, 255, 255, 255)
    PUPIL   = ( 10,  10,  10, 255)
    CLAW    = (190,  55,  10, 255)
    CLAW_TIP= (230, 100,  30, 255)

    # Body — squat oval
    ellipse(p, W, H, 8.0, 9.5, 5.5, 3.8, SHELL)
    # Belly highlight
    ellipse(p, W, H, 8.0, 10.5, 3.0, 2.0, BELLY)
    # Outline ring
    for y in range(H):
        for x in range(W):
            dx = (x+0.5-8.0)/5.5
            dy = (y+0.5-9.5)/3.8
            if 0.85 < dx*dx+dy*dy < 1.2:
                p[y*W+x] = blend(p[y*W+x], OUTLINE)

    # Eyes on stalks (top of body)
    for ex, ey in ((5, 5), (11, 5)):
        # stalk
        set_px(p, W, H, ex, 6, OUTLINE)
        set_px(p, W, H, ex, 7, SHELL)
        # eye white
        filled_circle(p, W, H, ex, 4.5, 1.4, EYE_W)
        # pupil
        filled_circle(p, W, H, ex+0.3, 4.8, 0.6, PUPIL)

    # Left claw
    filled_rect(p, W, H, 0, 7, 3, 2, CLAW)
    filled_rect(p, W, H, 0, 6, 2, 1, CLAW_TIP)
    set_px(p, W, H, 0, 6, OUTLINE)
    set_px(p, W, H, 1, 5, CLAW_TIP)

    # Right claw
    filled_rect(p, W, H, 13, 7, 3, 2, CLAW)
    filled_rect(p, W, H, 14, 6, 2, 1, CLAW_TIP)
    set_px(p, W, H, 15, 6, OUTLINE)
    set_px(p, W, H, 14, 5, CLAW_TIP)

    # Legs (3 per side, bottom)
    for lx in (3, 5, 7):
        set_px(p, W, H, lx, 13, OUTLINE)
        set_px(p, W, H, lx, 14, SHELL)
    for lx in (9, 11, 13):
        set_px(p, W, H, lx, 13, OUTLINE)
        set_px(p, W, H, lx, 14, SHELL)

    return write_png(W, H, p)


def make_bubble():
    """Glowing water bubble with thick ring and bright specular, 16x16."""
    W, H = 16, 16
    p = blank(W, H)

    # Colour palette that reads well on dark backgrounds
    RING_BRIGHT = (120, 200, 255, 240)
    RING_MID    = ( 60, 140, 220, 180)
    FILL        = (160, 215, 255,  30)
    SHINE1      = (255, 255, 255, 230)
    SHINE2      = (200, 235, 255, 140)
    GLOW        = ( 80, 160, 255,  50)

    cx, cy, r = 8.0, 8.0, 6.8

    # Outer soft glow halo
    for y in range(H):
        for x in range(W):
            d = math.sqrt((x+0.5-cx)**2 + (y+0.5-cy)**2)
            if r <= d < r + 1.5:
                p[y*W+x] = blend(p[y*W+x], GLOW)

    # Faint interior fill
    filled_circle(p, W, H, cx, cy, r - 1.2, FILL)

    # Thick glowing ring (two-layer for anti-alias feel)
    for y in range(H):
        for x in range(W):
            d = math.sqrt((x+0.5-cx)**2 + (y+0.5-cy)**2)
            if r - 2.2 <= d < r - 0.6:
                p[y*W+x] = blend(p[y*W+x], RING_MID)
            if r - 1.2 <= d < r:
                p[y*W+x] = blend(p[y*W+x], RING_BRIGHT)

    # Primary gloss (top-left)
    filled_circle(p, W, H, 5.2, 4.8, 1.7, SHINE1)
    # Tiny secondary gloss
    filled_circle(p, W, H, 6.5, 6.2, 0.7, SHINE2)

    return write_png(W, H, p)


def make_tileset():
    """Dark teal ocean-stone brick tile that matches the underwater background, 16x16."""
    W, H = 16, 16
    p = blank(W, H)

    MORTAR  = ( 15,  35,  45, 255)   # near-black teal grout
    STONE1  = ( 35,  90, 100, 255)   # dark teal stone
    STONE2  = ( 45, 110, 120, 255)   # slightly lighter
    STONE3  = ( 25,  70,  80, 255)   # darker variant
    HILIGHT = ( 70, 145, 155, 255)   # top-edge highlight
    MOSS    = ( 30,  90,  55, 200)   # optional moss tinge on some pixels

    for y in range(H):
        for x in range(W):
            # borders = mortar
            if y == 0 or y == H-1 or x == 0 or x == W-1:
                p[y*W+x] = MORTAR
            elif y == 7 or y == 8:
                p[y*W+x] = MORTAR
            elif y < 7:
                # top brick row — vertical seam at x=8
                if x == 8:
                    p[y*W+x] = MORTAR
                else:
                    vary = (x * 5 + y * 11) % 3
                    p[y*W+x] = [STONE1, STONE2, STONE3][vary]
            else:
                # bottom brick row — vertical seam at x=4 and x=12
                if x == 4 or x == 12:
                    p[y*W+x] = MORTAR
                else:
                    vary = (x * 7 + y * 3) % 3
                    p[y*W+x] = [STONE2, STONE1, STONE3][vary]

    # Top-edge highlight on each brick
    for x in range(1, W-1):
        if p[1*W+x] != MORTAR:
            p[1*W+x] = HILIGHT
        if p[9*W+x] != MORTAR:
            p[9*W+x] = HILIGHT

    # Scatter a few moss pixels on lower brick
    for coords in ((2,11),(6,10),(10,12),(14,11),(3,13),(11,10)):
        set_px(p, W, H, coords[0], coords[1], MOSS)

    return write_png(W, H, p)


def make_heart():
    """Classic pixel-art heart, 8×8."""
    W, H = 8, 8
    p = blank(W, H)

    # Heart shape defined by two bumps + V point
    shape = [
        "........",
        ".RR.RR..",
        "RRRRRRR.",
        "RRRRRRR.",
        ".RRRRR..",
        "..RRR...",
        "...R....",
        "........",
    ]
    RED  = (220, 40,  60, 255)
    HILIT= (255,110, 120, 255)

    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch == 'R':
                p[y*W+x] = RED

    # Small highlight on top-left bump
    set_px(p, W, H, 1, 2, HILIT)
    set_px(p, W, H, 4, 2, HILIT)

    return write_png(W, H, p)


def make_background():
    """Deep dark-blue gradient background, 480×270."""
    W, H = 480, 270
    p = blank(W, H)
    for y in range(H):
        t = y / (H - 1)
        r = int(8  + 12 * t)
        g = int(5  + 10 * t)
        b = int(28 + 30 * t)
        for x in range(W):
            p[y*W+x] = (r, g, b, 255)
    return write_png(W, H, p)


# ── Main ────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    print("Generating sprites...")
    SP = os.path.join(BASE, "assets", "sprites")
    save(os.path.join(SP, "tileset.png"),       make_tileset())
    save(os.path.join(SP, "player.png"),         make_player())
    save(os.path.join(SP, "enemy.png"),          make_enemy())
    save(os.path.join(SP, "bubble.png"),         make_bubble())
    save(os.path.join(SP, "ui", "heart.png"),    make_heart())
    save(os.path.join(SP, "background.png"),     make_background())
    print("All done!")
