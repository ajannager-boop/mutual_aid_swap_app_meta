#!/usr/bin/env python3
"""Generate Elver launcher/PWA/favicon icons.

Design (Ercan, 2026-12-26): two hands forming a negative-space
heart, both hands amber #F2A93B (fingertips) -> deep orange
#E76F2E (wrists), deep pine #07231F background.

Geometry: hand outlines contour-traced from the approved
reference render and simplified (Douglas-Peucker), because the
previous hand-coded beziers had stubby fingers and an unclear
heart that no scaling could fix. Points are normalized: origin
at artwork center, unit = artwork width. Rendered with
midpoint-quadratic smoothing; same points in
lib/ui/widgets/app_logo.dart (BrandMark) and tool/elver-icon.svg.
Uniform scale only; wrists crop at the frame edges so the heart
fills the icon (artwork is ~2.2:1, so fitting the whole width
would leave it small in a square).

Usage: python3 tool/gen_elver_icons.py   (requires Pillow)
"""
from PIL import Image, ImageDraw
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BG = (0x07, 0x23, 0x1F)
AMBER = (0xF2, 0xA9, 0x3B)
DEEP = (0xE7, 0x6F, 0x2E)
SS = 4  # supersampling

LEFT = [
    (-0.1229, -0.1993), (-0.1025, -0.1959), (-0.0411, -0.1644), (-0.0240, -0.1465),
    (-0.0180, -0.1294), (-0.0829, -0.1644), (-0.0931, -0.1678), (-0.1127, -0.1678),
    (-0.1682, -0.1337), (-0.1938, -0.1149), (-0.1955, -0.1081), (-0.1895, -0.1072),
    (-0.1187, -0.1516), (-0.0939, -0.1550), (-0.0257, -0.1217), (-0.0018, -0.0850),
    (0.0110, -0.0569), (-0.0001, -0.0484), (-0.0163, -0.0484), (-0.0359, -0.0603),
    (-0.0538, -0.0842), (-0.0982, -0.0953), (-0.1485, -0.0509), (-0.1622, -0.0279),
    (-0.1690, -0.0083), (-0.1690, 0.0173), (-0.1639, 0.0378), (-0.1502, 0.0642),
    (-0.1349, 0.0805), (-0.1076, 0.0958), (-0.0556, 0.1129), (-0.0308, 0.1282),
    (-0.0138, 0.1470), (-0.0069, 0.1606), (-0.0052, 0.1837), (-0.0078, 0.1896),
    (-0.0120, 0.1939), (-0.0223, 0.1948), (-0.0615, 0.1751), (-0.1409, 0.1547),
    (-0.2006, 0.1530), (-0.2509, 0.1555), (-0.3157, 0.1427), (-0.3337, 0.1427),
    (-0.3823, 0.1581), (-0.5000, 0.2110), (-0.5000, 0.0310), (-0.4266, 0.0088),
    (-0.3891, -0.0100), (-0.2842, -0.1192), (-0.1963, -0.1840), (-0.1784, -0.1908),
    (-0.1665, -0.1891), (-0.2219, -0.1490), (-0.2245, -0.1413), (-0.2185, -0.1405),
    (-0.1468, -0.1891), (-0.1238, -0.1985),
]

RIGHT = [
    (0.4989, -0.2284), (0.5006, -0.0467), (0.4068, -0.0211), (0.3787, -0.0091),
    (0.3556, 0.0105), (0.2865, 0.1043), (0.2268, 0.1598), (0.2063, 0.1709),
    (0.2336, 0.1410), (0.2336, 0.1359), (0.2277, 0.1351), (0.1765, 0.1854),
    (0.0792, 0.2195), (0.0707, 0.2178), (0.0716, 0.2152), (0.1483, 0.1794),
    (0.1688, 0.1658), (0.2251, 0.1078), (0.2251, 0.1026), (0.2191, 0.1018),
    (0.1688, 0.1513), (0.1458, 0.1683), (0.0733, 0.2024), (0.0280, 0.2280),
    (0.0135, 0.2280), (0.0059, 0.2135), (0.0093, 0.2016), (0.0246, 0.1999),
    (0.0741, 0.1675), (0.1330, 0.1351), (0.1935, 0.0728), (0.1935, 0.0677),
    (0.1876, 0.0668), (0.1313, 0.1223), (0.0656, 0.1598), (0.0204, 0.1905),
    (0.0110, 0.1922), (0.0033, 0.1794), (0.0042, 0.1649), (0.0093, 0.1538),
    (0.0255, 0.1351), (0.0895, 0.0873), (0.1424, 0.0250), (0.1662, -0.0176),
    (0.1722, -0.0518), (0.1697, -0.0697), (0.1628, -0.0825), (0.1483, -0.0944),
    (0.1389, -0.0978), (0.1006, -0.0978), (0.0750, -0.0774), (0.0468, -0.0671),
    (0.0298, -0.0671), (0.0204, -0.0705), (0.0093, -0.0816), (0.0093, -0.0910),
    (0.0374, -0.1140), (0.0673, -0.1465), (0.0878, -0.1567), (0.1790, -0.1772),
    (0.2080, -0.1772), (0.2899, -0.1635), (0.3266, -0.1652), (0.4981, -0.2275),
]


def smooth(pts, steps=10):
    """Midpoint-quadratic smoothing through polygon points."""
    out = []
    n = len(pts)
    for i in range(n):
        p0, p1, p2 = pts[i], pts[(i + 1) % n], pts[(i + 2) % n]
        m0 = ((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2)
        m1 = ((p1[0] + p2[0]) / 2, (p1[1] + p2[1]) / 2)
        for j in range(steps):
            t = j / steps
            out.append(((1 - t) ** 2 * m0[0] + 2 * (1 - t) * t * p1[0] + t * t * m1[0],
                        (1 - t) ** 2 * m0[1] + 2 * (1 - t) * t * p1[1] + t * t * m1[1]))
    return out


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def render(size, frac=1.18, transparent=False):
    """frac = artwork width as a fraction of canvas width.
    1.18 crops the wrists at the edges; heart and fingertips
    stay well inside. Uniform scale only."""
    s = size * SS
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0) if transparent else BG + (255,))
    grad = Image.new("RGB", (s, 1))
    for x in range(s):
        t = 1 - abs(2 * x / s - 1)  # deep at wrists, amber at center
        grad.putpixel((x, 0), lerp(DEEP, AMBER, t))
    grad = grad.resize((s, s))
    mask = Image.new("L", (s, s), 0)
    md = ImageDraw.Draw(mask)
    for poly in (LEFT, RIGHT):
        md.polygon([(s / 2 + x * frac * s, s / 2 + y * frac * s)
                    for x, y in smooth(poly)], fill=255)
    img.paste(grad, (0, 0), mask)
    return img.resize((size, size), Image.LANCZOS)


def save(img, *parts):
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    print("wrote", os.path.relpath(path, ROOT), img.size)


def main():
    save(render(192).convert("RGB"), "web/icons/Icon-192.png")
    save(render(512).convert("RGB"), "web/icons/Icon-512.png")
    # Maskable: heart/fingertips inside the center safe circle.
    save(render(192, frac=0.98).convert("RGB"), "web/icons/Icon-maskable-192.png")
    save(render(512, frac=0.98).convert("RGB"), "web/icons/Icon-maskable-512.png")
    save(render(64).convert("RGB"), "web/favicon.png")
    densities = {"mdpi": (48, 108), "hdpi": (72, 162), "xhdpi": (96, 216),
                 "xxhdpi": (144, 324), "xxxhdpi": (192, 432)}
    for name, (launcher, fg) in densities.items():
        save(render(launcher).convert("RGB"),
             f"android/app/src/main/res/mipmap-{name}/ic_launcher.png")
        # Adaptive foreground: 108dp canvas, 72dp visible viewport;
        # frac 0.79 of canvas = 1.18 of the visible viewport.
        save(render(fg, frac=0.79, transparent=True),
             f"android/app/src/main/res/mipmap-{name}/ic_launcher_foreground.png")
    save(render(512).convert("RGB"), "tool/elver-icon-preview.png")


if __name__ == "__main__":
    main()
