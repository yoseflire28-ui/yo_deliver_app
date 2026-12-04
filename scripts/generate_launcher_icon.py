"""
YO Deliver — Android Launcher Icon Generator
Generates all required Android icon sizes from scratch using the YO Deliver brand colors.
No external image dependency needed.
"""
import math
import os
from PIL import Image, ImageDraw, ImageFilter

# ── Brand colors ──────────────────────────────────────────────────────────────
EMBER          = (249, 115,  22)   # #F97316
DEEP_ORANGE    = (232,  72,  12)   # #E8480C
LIGHT_ORANGE   = (255, 138,   0)   # #FF8A00
CREAM          = (255, 255, 255)   # #FFFFFF
WHITE          = (255, 255, 255)
DARK           = ( 18,  18,  18)

def lerp_color(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

def draw_yo_deliver_icon(size=1024, transparent_bg=False):
    """
    Draw the YO Deliver icon:
    - Ember orange circular background
    - Cream delivery scooter silhouette
    - Flame delivery box on the back
    - Dotted road line
    - Thin inner ring
    """
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = size

    if not transparent_bg:
        # Background: radial-ish gradient via layered ellipses
        for i in range(60):
            t = i / 60
            r = int(s * 0.5 * (1 - t * 0.25))
            c = lerp_color(LIGHT_ORANGE, DEEP_ORANGE, t)
            d.ellipse([s//2 - r, s//2 - r, s//2 + r, s//2 + r], fill=c + (255,))

    # ── Inner ring ────────────────────────────────────────────────────────────
    ring_width = max(2, s // 60)
    ring_inset = s // 14
    d.ellipse(
        [ring_inset, ring_inset, s - ring_inset, s - ring_inset],
        outline=(255, 255, 255, 50), width=ring_width
    )

    # ── Scooter body params ───────────────────────────────────────────────────
    cx = s * 0.46   # center x of scooter
    cy = s * 0.52   # center y of scooter
    sc = s / 1024   # scale factor

    def p(x, y):
        """Scale a point from 1024-based coords."""
        return (cx + x * sc * 0.75, cy + y * sc * 0.75)

    cream_fill = CREAM + (255,)
    deep_fill  = DEEP_ORANGE + (255,)

    # ── Rear wheel ────────────────────────────────────────────────────────────
    rw_cx, rw_cy = cx - 180 * sc, cy + 110 * sc
    rw_r = 90 * sc
    hub_r = 28 * sc
    d.ellipse([rw_cx - rw_r, rw_cy - rw_r, rw_cx + rw_r, rw_cy + rw_r], fill=cream_fill)
    d.ellipse([rw_cx - hub_r, rw_cy - hub_r, rw_cx + hub_r, rw_cy + hub_r], fill=deep_fill)

    # ── Front wheel ────────────────────────────────────────────────────────────
    fw_cx, fw_cy = cx + 180 * sc, cy + 110 * sc
    fw_r = 80 * sc
    fhub_r = 24 * sc
    d.ellipse([fw_cx - fw_r, fw_cy - fw_r, fw_cx + fw_r, fw_cy + fw_r], fill=cream_fill)
    d.ellipse([fw_cx - fhub_r, fw_cy - fhub_r, fw_cx + fhub_r, fw_cy + fhub_r], fill=deep_fill)

    # ── Main scooter body ─────────────────────────────────────────────────────
    # Body frame polygon (simplified scooter silhouette)
    body = [
        (cx - 150*sc, cy + 60*sc),   # rear lower
        (cx - 120*sc, cy - 20*sc),   # rear upper
        (cx -  60*sc, cy - 60*sc),   # seat start
        (cx +  10*sc, cy - 55*sc),   # seat top
        (cx +  80*sc, cy - 100*sc),  # handlebar base
        (cx + 160*sc, cy -  80*sc),  # handlebar top
        (cx + 180*sc, cy -  40*sc),  # front upper
        (cx + 170*sc, cy +  30*sc),  # front lower
        (cx + 100*sc, cy +  60*sc),  # under front
        (cx -  50*sc, cy +  70*sc),  # under seat
        (cx - 100*sc, cy +  60*sc),  # connect rear
    ]
    d.polygon(body, fill=cream_fill)

    # Seat pad
    seat = [
        (cx - 60*sc, cy - 60*sc),
        (cx + 10*sc, cy - 55*sc),
        (cx + 20*sc, cy - 40*sc),
        (cx - 50*sc, cy - 42*sc),
    ]
    d.polygon(seat, fill=deep_fill)

    # ── Delivery box (flame box on rear rack) ─────────────────────────────────
    box_x  = cx - 230*sc
    box_y  = cy - 140*sc
    box_w  = 160*sc
    box_h  = 130*sc
    # Box body
    d.rectangle([box_x, box_y, box_x + box_w, box_y + box_h], fill=cream_fill)
    # Box lid
    lid_h = 22*sc
    d.rectangle([box_x - 5*sc, box_y - lid_h, box_x + box_w + 5*sc, box_y], fill=deep_fill)
    # Box stripes (YO Deliver label area)
    stripe_h = 14*sc
    d.rectangle([box_x + 10*sc, box_y + 20*sc, box_x + box_w - 10*sc, box_y + 20*sc + stripe_h],
                fill=EMBER + (220,))

    # ── Flame on the box ──────────────────────────────────────────────────────
    flame_cx = box_x + box_w / 2
    flame_cy = box_y - lid_h - 10*sc
    flame_w  = 30*sc
    flame_h  = 50*sc
    flame = [
        (flame_cx,          flame_cy - flame_h),     # top
        (flame_cx - flame_w, flame_cy),              # bottom left
        (flame_cx - flame_w * 0.3, flame_cy - flame_h * 0.3),  # inner
        (flame_cx + flame_w * 0.3, flame_cy - flame_h * 0.4),  # inner
        (flame_cx + flame_w, flame_cy),              # bottom right
    ]
    d.polygon(flame, fill=deep_fill)

    # ── Dotted road line ──────────────────────────────────────────────────────
    road_y = cy + 215*sc
    dot_w  = max(2, int(28*sc))
    dot_h  = max(2, int(10*sc))
    gap    = int(20*sc)
    x = int(cx - 300*sc)
    end_x  = int(cx + 300*sc)
    while x < end_x:
        d.rectangle([x, road_y - dot_h//2, x + dot_w, road_y + dot_h//2], fill=cream_fill)
        x += dot_w + gap

    return img


def make_round_icon(size):
    """Generate a square icon (round shape done by Android at runtime)."""
    img = draw_yo_deliver_icon(size=size)
    return img


def make_foreground(size):
    """Foreground layer (transparent bg) for adaptive icon."""
    img = draw_yo_deliver_icon(size=size, transparent_bg=True)
    # Center safe zone is inner 66% of 108dp → scale content accordingly
    # Content should sit inside central 72% of canvas
    return img


def make_monochrome(size):
    """Single-color monochrome silhouette for Android 13 themed icons."""
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = size
    cx = s * 0.46
    cy = s * 0.52
    sc = s / 1024

    white = (255, 255, 255, 255)
    
    # Rear wheel
    rw_cx, rw_cy = cx - 180*sc, cy + 110*sc
    rw_r = 90*sc
    d.ellipse([rw_cx-rw_r, rw_cy-rw_r, rw_cx+rw_r, rw_cy+rw_r], fill=white)
    
    # Front wheel
    fw_cx, fw_cy = cx + 180*sc, cy + 110*sc
    fw_r = 80*sc
    d.ellipse([fw_cx-fw_r, fw_cy-fw_r, fw_cx+fw_r, fw_cy+fw_r], fill=white)
    
    # Body
    body = [
        (cx-150*sc, cy+60*sc), (cx-120*sc, cy-20*sc), (cx-60*sc, cy-60*sc),
        (cx+10*sc, cy-55*sc), (cx+80*sc, cy-100*sc), (cx+160*sc, cy-80*sc),
        (cx+180*sc, cy-40*sc), (cx+170*sc, cy+30*sc), (cx+100*sc, cy+60*sc),
        (cx-50*sc, cy+70*sc), (cx-100*sc, cy+60*sc),
    ]
    d.polygon(body, fill=white)
    
    # Box
    bx = cx-230*sc; by = cy-140*sc; bw = 160*sc; bh = 130*sc
    d.rectangle([bx, by, bx+bw, by+bh], fill=white)
    d.rectangle([bx-5*sc, by-22*sc, bx+bw+5*sc, by], fill=white)
    
    # Dots
    road_y = cy+215*sc
    dot_w = max(2, int(28*sc)); dot_h = max(2, int(10*sc)); gap = int(20*sc)
    x = int(cx-300*sc)
    while x < int(cx+300*sc):
        d.rectangle([x, road_y-dot_h//2, x+dot_w, road_y+dot_h//2], fill=white)
        x += dot_w + gap
    
    return img


def save_all_icons(base_dir):
    """Generate and save all required Android icon sizes."""
    res_dir = os.path.join(base_dir, 'android', 'app', 'src', 'main', 'res')
    
    # ── Standard mipmap icons ─────────────────────────────────────────────────
    sizes = {
        'mipmap-mdpi':    48,
        'mipmap-hdpi':    72,
        'mipmap-xhdpi':   96,
        'mipmap-xxhdpi':  144,
        'mipmap-xxxhdpi': 192,
    }
    
    print("Generating standard launcher icons...")
    for folder, px in sizes.items():
        icon = make_round_icon(px)
        # Square
        path = os.path.join(res_dir, folder, 'ic_launcher.png')
        icon.convert('RGB').save(path, 'PNG', optimize=True)
        # Round
        round_path = os.path.join(res_dir, folder, 'ic_launcher_round.png')
        icon.convert('RGB').save(round_path, 'PNG', optimize=True)
        print(f"  ✓ {folder}/ic_launcher.png ({px}×{px})")
        print(f"  ✓ {folder}/ic_launcher_round.png ({px}×{px})")

    # ── Adaptive icon foreground ───────────────────────────────────────────────
    # Size is 108dp equivalent; we render at high-res per density
    fg_sizes = {
        'mipmap-mdpi':    108,
        'mipmap-hdpi':    162,
        'mipmap-xhdpi':   216,
        'mipmap-xxhdpi':  324,
        'mipmap-xxxhdpi': 432,
    }
    
    print("\nGenerating adaptive icon foreground layers...")
    for folder, px in fg_sizes.items():
        fg = make_foreground(px)
        path = os.path.join(res_dir, folder, 'ic_launcher_foreground.png')
        fg.save(path, 'PNG', optimize=True)
        print(f"  ✓ {folder}/ic_launcher_foreground.png ({px}×{px})")

    # ── Adaptive icon background (solid color via XML already set) ─────────────
    # Write a solid color foreground PNG at 108px for the anydpi folder
    # (the actual bg color XML file is already ic_launcher_background.xml)
    
    # ── Monochrome layer ───────────────────────────────────────────────────────
    # Only needed in anydpi-v31 (Android 12+ themed icons)
    mono_dir = os.path.join(res_dir, 'mipmap-anydpi-v26')
    os.makedirs(mono_dir, exist_ok=True)
    
    # Also add monochrome in drawable/ folder for themed icon support
    mono_drawable = os.path.join(res_dir, 'drawable')
    mono = make_monochrome(108)
    mono_path = os.path.join(mono_drawable, 'ic_launcher_monochrome.png')
    mono.save(mono_path, 'PNG')
    print(f"\n  ✓ drawable/ic_launcher_monochrome.png (108×108)")

    print("\n✅ All launcher icons generated successfully!")


if __name__ == '__main__':
    base = r'c:\Users\hp\Documents\yo_deliver_app'
    save_all_icons(base)
