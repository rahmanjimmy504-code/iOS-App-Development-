#!/usr/bin/env python3
"""Generate the full iOS App Store icon set for Convertly into Assets.xcassets/AppIcon.appiconset."""
import os
from PIL import Image, ImageDraw

S = 1024
ASSETS = os.path.join(os.path.dirname(__file__), "iOSAppDev", "Assets.xcassets", "AppIcon.appiconset")
os.makedirs(ASSETS, exist_ok=True)

# --- master 1024 (opaque, full square; iOS rounds corners at render) ---
img = Image.new("RGBA", (S, S), (0, 0, 0, 255))
px = img.load()
c1 = (79, 70, 229)    # indigo
c2 = (37, 99, 235)    # blue
for y in range(S):
    for x in range(S):
        t = (x / S + y / S) / 2.0
        r = int(c1[0] + (c2[0] - c1[0]) * t)
        g = int(c1[1] + (c2[1] - c1[1]) * t)
        b = int(c1[2] + (c2[2] - c1[2]) * t)
        px[x, y] = (r, g, b, 255)

d = ImageDraw.Draw(img)
white = (255, 255, 255, 255)
w = 34
y_top, y_bot = 392, 632
x_l, x_r = 300, 724
# lines
d.line([(x_l, y_top), (x_r, y_top)], fill=white, width=w, joint="curve")
d.line([(x_r, y_bot), (x_l, y_bot)], fill=white, width=w, joint="curve")
# right arrowhead (top)
d.polygon([(x_r, y_top), (x_r - 50, y_top - 34), (x_r - 50, y_top + 34)], fill=white)
# left arrowhead (bottom)
d.polygon([(x_l, y_bot), (x_l + 50, y_bot - 34), (x_l + 50, y_bot + 34)], fill=white)
# round the line caps
for cx, cy in [(x_l, y_top), (x_r, y_top), (x_r, y_bot), (x_l, y_bot)]:
    d.ellipse([cx - w // 2, cy - w // 2, cx + w // 2, cy + w // 2], fill=white)

master = os.path.join(ASSETS, "icon_1024.png")
img.save(master)

# --- resize spec: (pixel, idiom, scale, pointsize, platform?) ---
specs = [
    (40,  "iphone", "2x", "20x20"),
    (60,  "iphone", "3x", "20x20"),
    (58,  "iphone", "2x", "29x29"),
    (87,  "iphone", "3x", "29x29"),
    (80,  "iphone", "2x", "40x40"),
    (120, "iphone", "3x", "40x40"),
    (120, "iphone", "2x", "60x60"),
    (180, "iphone", "3x", "60x60"),
    (20,  "ipad",   "1x", "20x20"),
    (40,  "ipad",   "2x", "20x20"),
    (29,  "ipad",   "1x", "29x29"),
    (58,  "ipad",   "2x", "29x29"),
    (40,  "ipad",   "1x", "40x40"),
    (80,  "ipad",   "2x", "40x40"),
    (76,  "ipad",   "1x", "76x76"),
    (152, "ipad",   "2x", "76x76"),
    (167, "ipad",   "2x", "83.5x83.5"),
]

images = [{"idiom": "ios", "scale": "1x", "size": "1024x1024", "platform": "ios",
           "filename": "icon_1024.png"}]

for pixel, idiom, scale, ptsize in specs:
    out = os.path.join(ASSETS, f"icon_{pixel}_{idiom}_{scale}.png")
    img.resize((pixel, pixel), Image.LANCZOS).save(out)
    images.append({"idiom": idiom, "scale": scale, "size": ptsize, "filename": os.path.basename(out)})

contents = {
    "images": images,
    "info": {"author": "xcode", "version": 1},
}
import json
with open(os.path.join(ASSETS, "Contents.json"), "w") as f:
    json.dump(contents, f, indent=2)
print("wrote", len(images), "icons to", ASSETS)
