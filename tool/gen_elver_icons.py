#!/usr/bin/env python3
"""Generate Elver launcher/PWA/favicon icons.

Final design (Ercan, 2026-12-26): symmetric two hands forming a
negative-space heart, both hands the same subtle gradient
amber #F2A93B (fingertips) -> deep orange #E76F2E (wrists),
deep pine #07231F background, flat clean vector, no frame/shadow.
Original artwork; geometry mirrors lib/ui/widgets/app_logo.dart
(BrandMark) and tool/elver-icon.svg.

Usage: python3 tool/gen_elver_icons.py   (requires Pillow)
"""
from PIL import Image, ImageDraw
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BG = (0x07, 0x23, 0x1F)
AMBER = (0xF2, 0xA9, 0x3B)
DEEP = (0xE7, 0x6F, 0x2E)
SS = 4  # supersampling

# Left-hand outline as cubic Bezier segments (start, c1, c2, end),
# normalized 0..1. Wrist at left, index fingertip meets the other
# hand at top-center, thumb tip at bottom-center; the gap between
# the hands is the heart. Right hand = 180-degree rotation.
LEFT = [
    ((0.045, 0.405), (0.045, 0.405), (0.045, 0.405), (0.045, 0.405)),
    ((0.045, 0.405), (0.130, 0.395), (0.190, 0.365), (0.245, 0.325)),
    # middle finger up
    ((0.245, 0.325), (0.285, 0.285), (0.325, 0.255), (0.360, 0.250)),
    ((0.360, 0.250), (0.378, 0.248), (0.382, 0.268), (0.372, 0.292)),
    ((0.372, 0.292), (0.360, 0.320), (0.348, 0.340), (0.338, 0.355)),
    # ring/index finger up
    ((0.338, 0.355), (0.375, 0.310), (0.410, 0.278), (0.438, 0.272)),
    ((0.438, 0.272), (0.456, 0.270), (0.460, 0.292), (0.448, 0.318)),
    ((0.448, 0.318), (0.436, 0.342), (0.425, 0.358), (0.416, 0.370)),
    # index finger curving to top-center fingertip
    ((0.416, 0.370), (0.445, 0.332), (0.485, 0.352), (0.496, 0.395)),
    ((0.496, 0.395), (0.501, 0.418), (0.486, 0.436), (0.465, 0.433)),
    # inner edge: left lobe of the heart, dipping from top-center
    ((0.465, 0.433), (0.420, 0.426), (0.392, 0.460), (0.388, 0.515)),
    ((0.388, 0.515), (0.385, 0.565), (0.400, 0.600), (0.428, 0.620)),
    # thumb to bottom-center tip
    ((0.428, 0.620), (0.458, 0.636), (0.480, 0.650), (0.492, 0.662)),
    ((0.492, 0.662), (0.498, 0.674), (0.488, 0.684), (0.474, 0.680)),
    # thumb underside back to wrist
    ((0.474, 0.680), (0.420, 0.662), (0.355, 0.645), (0.285, 0.638)),
    ((0.285, 0.638), (0.200, 0.630), (0.115, 0.628), (0.045, 0.630)),
    ((0.045, 0.630), (0.045, 0.630), (0.045, 0.405), (0.045, 0.405)),
]

# Simplified finger separation lines (bg-colored strokes).
LINES = [
    ((0.345, 0.360), (0.330, 0.395), (0.318, 0.425), (0.310, 0.450)),
    ((0.422, 0.378), (0.405, 0.410), (0.395, 0.438), (0.390, 0.462)),
]


def cubic(p0, p1, p2, p3, n=24):
    pts = []
    for i in range(n + 1):
        t = i / n
        mt = 1 - t
        x = mt**3 * p0[0] + 3 * mt**2 * t * p1[0] + 3 * mt * t**2 * p2[0] + t**3 * p3[0]
        y = mt**3 * p0[1] + 3 * mt**2 * t * p1[1] + 3 * mt * t**2 * p2[1] + t**3 * p3[1]
        pts.append((x, y))
    return pts


def hand_points(rotated):
    pts = []
    for seg in LEFT[1:]:
        pts.extend(cubic(*seg))
    if rotated:
        pts = [(1 - x, 1 - y) for x, y in pts]
    return pts


def line_points(rotated):
    out = []
    for seg in LINES:
        pts = cubic(*seg)
        if rotated:
            pts = [(1 - x, 1 - y) for x, y in pts]
        out.append(pts)
    return out


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def render(size, sx=0.86, sy=1.36, transparent=False):
    """Artwork transform around center. Base geometry spans 91% x
    50% of canvas (wide, short band -> looked small on launchers,
    Ercan 2026-12-26). sx/sy stretch it to fill the icon:
    legacy/PWA bbox ~78% x 68%; adaptive foreground bbox ~58% x
    50% of the 108dp canvas = ~87% x 75% of the visible 72dp
    viewport, wrists/fingertips inside the safe-zone circle."""
    s = size * SS
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0) if transparent else BG + (255,))
    # Horizontal gradient: deep at wrists (edges) -> amber at center.
    grad = Image.new("RGB", (s, 1))
    for x in range(s):
        t = 1 - abs(2 * x / s - 1)  # 0 at edges, 1 at center
        grad.putpixel((x, 0), lerp(DEEP, AMBER, t))
    grad = grad.resize((s, s))
    mask = Image.new("L", (s, s), 0)
    md = ImageDraw.Draw(mask)
    def tf(pts):
        return [((0.5 + (x - 0.5) * sx) * s,
                 (0.5 + (y - 0.5) * sy) * s) for x, y in pts]
    for rotated in (False, True):
        md.polygon(tf(hand_points(rotated)), fill=255)
    img.paste(grad, (0, 0), mask)
    # Finger lines in background color (or erase when transparent).
    d = ImageDraw.Draw(img)
    width = max(2, round(s * 0.008 * sx))
    for rotated in (False, True):
        for pts in line_points(rotated):
            d.line(tf(pts), fill=(0, 0, 0, 0) if transparent else BG + (255,),
                   width=width, joint="curve")
    return img.resize((size, size), Image.LANCZOS)


def save(img, *parts):
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    print("wrote", os.path.relpath(path, ROOT), img.size)


def main():
    # PWA + favicon (hands fill the frame).
    save(render(192).convert("RGB"), "web/icons/Icon-192.png")
    save(render(512).convert("RGB"), "web/icons/Icon-512.png")
    save(render(192, sx=0.74, sy=1.16).convert("RGB"), "web/icons/Icon-maskable-192.png")
    save(render(512, sx=0.74, sy=1.16).convert("RGB"), "web/icons/Icon-maskable-512.png")
    save(render(64).convert("RGB"), "web/favicon.png")
    # Android launcher (legacy square) + adaptive foreground.
    densities = {"mdpi": (48, 108), "hdpi": (72, 162), "xhdpi": (96, 216),
                 "xxhdpi": (144, 324), "xxxhdpi": (192, 432)}
    for name, (launcher, fg) in densities.items():
        save(render(launcher).convert("RGB"),
             f"android/app/src/main/res/mipmap-{name}/ic_launcher.png")
        # Foreground: transparent, artwork inside adaptive safe zone.
        save(render(fg, sx=0.64, sy=1.0, transparent=True),
             f"android/app/src/main/res/mipmap-{name}/ic_launcher_foreground.png")
    # Preview for review.
    save(render(512).convert("RGB"), "tool/elver-icon-preview.png")


if __name__ == "__main__":
    main()
