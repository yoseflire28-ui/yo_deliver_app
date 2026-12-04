"""
YO Deliver — Launcher Icon Generator
Produces:
  assets/icon/app_icon.png           (1024x1024, full icon)
  assets/icon/app_icon_foreground.png (1024x1024, transparent bg, scooter in 66% safe zone)
  assets/icon/app_icon_monochrome.png (1024x1024, single-color cream silhouette on transparent)
  assets/icon/app_icon_playstore.png  (512x512, full icon for Play Store)
"""

import os
import math
from PIL import Image, ImageDraw

# ── Brand Colors ───────────────────────────────────────────────────────────────
EMBER       = (249, 115, 22)         # #F97316
DEEP_ORANGE = (232, 72, 12)          # #E8480C
LIGHT_ORANGE= (255, 138, 0, 180)     # #FF8A00 semi-transparent
CREAM       = (255, 255, 255)        # #FFFFFF
LIGHT_TEXT  = (163, 163, 163, 80)    # #A3A3A3 semi-transparent (ring)

def draw_scooter(draw: ImageDraw.ImageDraw, size: int, offset_x=0, offset_y=0, color=CREAM):
    """
    Draw the YO Deliver scooter logo on the given ImageDraw canvas.
    All coordinates are proportional, scaled to `size` with optional offset.
    `color` is the fill color for all scooter elements (cream for normal, white for monochrome).
    """
    s = size  # shorthand

    def x(p): return offset_x + p * s
    def y(p): return offset_y + p * s

    # Inner light ring
    ring_r = s * 0.82 / 2
    cx, cy = offset_x + s / 2, offset_y + s / 2
    ring_color = LIGHT_TEXT if color == CREAM else (*color, 60)
    draw.ellipse(
        [cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r],
        outline=ring_color,
        width=max(1, int(s * 0.012)),
    )

    # Rear wheel
    wr = int(s * 0.09)
    wx1, wy1 = x(0.34), y(0.70)
    draw.ellipse([wx1 - wr, wy1 - wr, wx1 + wr, wy1 + wr], fill=color)

    # Front wheel
    wx2, wy2 = x(0.67), y(0.70)
    draw.ellipse([wx2 - wr, wy2 - wr, wx2 + wr, wy2 + wr], fill=color)

    # Main body (horizontal bar)
    bx1 = x(0.25); by1 = y(0.54)
    bx2 = x(0.68); by2 = y(0.67)
    r_body = max(1, int(s * 0.035))
    draw.rounded_rectangle([bx1, by1, bx2, by2], radius=r_body, fill=color)

    # Seat/rider bump (circle on top of body left)
    seat_cx, seat_cy = x(0.38), y(0.49)
    seat_r = int(s * 0.10)
    draw.ellipse(
        [seat_cx - seat_r, seat_cy - seat_r, seat_cx + seat_r, seat_cy + seat_r],
        fill=color,
    )

    # Delivery box on back
    box_x1 = x(0.57); box_y1 = y(0.33)
    box_x2 = x(0.82); box_y2 = y(0.57)
    r_box = max(1, int(s * 0.035))
    draw.rounded_rectangle([box_x1, box_y1, box_x2, box_y2], radius=r_box, fill=color)

    # Flame on the box (drawn in EMBER / accent color over the box)
    flame_color = EMBER if color == CREAM else DEEP_ORANGE if color == CREAM else color
    # For monochrome just skip flame (it blends with background)
    if color == CREAM:
        flame_color = EMBER
        flame = [
            (x(0.695), y(0.50)),
            (x(0.63),  y(0.45)),
            (x(0.67),  y(0.36)),
            (x(0.71),  y(0.34)),
            (x(0.73),  y(0.40)),
            (x(0.76),  y(0.44)),
        ]
        draw.polygon(flame, fill=flame_color)

    # Road dots under scooter
    road_w = max(1, int(s * 0.018))
    for i in range(3):
        rx1 = x(0.26 + i * 0.19)
        ry  = y(0.78)
        rx2 = rx1 + s * 0.06
        draw.line([(rx1, ry), (rx2, ry)], fill=color, width=road_w)


def make_full_icon(size: int) -> Image.Image:
    """Full icon: orange circle background + scooter drawing."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Orange circle background (full square for Play Store / legacy icons)
    draw.rectangle([0, 0, size, size], fill=EMBER)

    draw_scooter(draw, size)
    return img


def make_foreground_icon(size: int) -> Image.Image:
    """
    Foreground layer for adaptive icon.
    Transparent background, scooter drawn inside the 66% safe zone.
    The safe zone is the central 66% of the canvas (108dp → 72dp safe zone).
    We draw the scooter at 66% scale, centered.
    """
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    safe = int(size * 0.66)
    offset = (size - safe) // 2

    # Draw orange circle within safe zone so the scooter is visible on any background
    cx, cy = size // 2, size // 2
    r = safe // 2
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=EMBER)

    draw_scooter(draw, safe, offset_x=offset, offset_y=offset)
    return img


def make_monochrome_icon(size: int) -> Image.Image:
    """
    Monochrome / themed icon (Android 13+).
    Single-color cream silhouette on transparent background.
    No flame (same color as body), no ring.
    """
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    safe = int(size * 0.66)
    offset = (size - safe) // 2

    s = safe
    ox, oy = offset, offset
    def x(p): return ox + p * s
    def y(p): return oy + p * s

    mono = CREAM  # single silhouette color

    # Rear wheel
    wr = int(s * 0.09)
    wx1, wy1 = x(0.34), y(0.70)
    draw.ellipse([wx1 - wr, wy1 - wr, wx1 + wr, wy1 + wr], fill=mono)

    # Front wheel
    wx2, wy2 = x(0.67), y(0.70)
    draw.ellipse([wx2 - wr, wy2 - wr, wx2 + wr, wy2 + wr], fill=mono)

    # Body
    bx1 = x(0.25); by1 = y(0.54)
    bx2 = x(0.68); by2 = y(0.67)
    draw.rounded_rectangle([bx1, by1, bx2, by2], radius=max(1, int(s * 0.035)), fill=mono)

    # Seat bump
    seat_r = int(s * 0.10)
    draw.ellipse(
        [x(0.38) - seat_r, y(0.49) - seat_r, x(0.38) + seat_r, y(0.49) + seat_r],
        fill=mono,
    )

    # Delivery box
    draw.rounded_rectangle(
        [x(0.57), y(0.33), x(0.82), y(0.57)],
        radius=max(1, int(s * 0.035)),
        fill=mono,
    )

    # Flame (same color — merges with box to form silhouette)
    flame = [
        (x(0.695), y(0.50)),
        (x(0.63),  y(0.45)),
        (x(0.67),  y(0.36)),
        (x(0.71),  y(0.34)),
        (x(0.73),  y(0.40)),
        (x(0.76),  y(0.44)),
    ]
    draw.polygon(flame, fill=mono)

    # Road dots
    road_w = max(1, int(s * 0.018))
    for i in range(3):
        draw.line([(x(0.26 + i * 0.19), y(0.78)), (x(0.26 + i * 0.19) + s * 0.06, y(0.78))],
                  fill=mono, width=road_w)

    return img


def main():
    out_dir = os.path.join(os.path.dirname(__file__), "..", "assets", "icon")
    os.makedirs(out_dir, exist_ok=True)

    print("Generating app_icon.png (1024x1024)...")
    full = make_full_icon(1024)
    full.save(os.path.join(out_dir, "app_icon.png"))

    print("Generating app_icon_foreground.png (1024x1024, transparent)...")
    fg = make_foreground_icon(1024)
    fg.save(os.path.join(out_dir, "app_icon_foreground.png"))

    print("Generating app_icon_monochrome.png (1024x1024, monochrome)...")
    mono = make_monochrome_icon(1024)
    mono.save(os.path.join(out_dir, "app_icon_monochrome.png"))

    print("Generating app_icon_playstore.png (512x512)...")
    ps = make_full_icon(512)
    # Play Store: full square, no transparency
    ps_rgb = Image.new("RGB", (512, 512), EMBER)
    ps_rgb.paste(ps, mask=ps.split()[3])
    ps_rgb.save(os.path.join(out_dir, "app_icon_playstore.png"))

    print(f"\nAll icons saved to: {os.path.abspath(out_dir)}")
    print("Done!")


if __name__ == "__main__":
    main()
