#!/usr/bin/env python3
"""Nearly Nigel is a pale gentleman with silver hair and a silver beard. Paints his figure that way, once.
Only he uses this figure. It starts from the picture as git first had it, so running it twice does no harm."""
import io
import subprocess
from PIL import Image, ImageFilter

P = "PramDad/Resources/People/chore_man"
raw = subprocess.run(["git", "show", f"0c81e0c:{P}.jpg"], capture_output=True, check=True).stdout
pic = Image.open(io.BytesIO(raw)).convert("RGB")
key = Image.open(P + "-k.png").convert("RGB")
W, H = pic.size
soft = pic.filter(ImageFilter.GaussianBlur(1.2)).convert("L").load()
a, k, out = pic.load(), key.load(), pic.copy()
o = out.load()


def oval(x, y, cx, cy, rx, ry):  # 1 inside, 0 outside, soft between
    return max(0, min(1, (1.25 - (((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2)) / 0.5))


for y in range(H):
    for x in range(W):
        r, g, b = a[x, y]
        head = x > 395 and y < 300
        brown = r > g + 5 and r > b + 9
        dark = head and r < 95 and abs(r - b) < 40 and x < 503
        if min(8, (k[x, y][1] + 10) // 20) != 1 and not (brown and r > b + 25):
            continue
        if not brown and not dark:  # grey things in the same paint, such as his soles
            continue
        light = soft[x, y]
        lift = 1 + max(0, 150 - light) / 260  # the shaded parts of his neck come up the most
        skin = [min(255, r * 1.10 * lift + 14), min(255, g * 1.13 * lift + 20), min(255, b * 1.13 * lift + 22)]
        eyes, lips = oval(x, y, 432, 141, 23, 28), oval(x, y, 458, 141, 7, 10)
        top = 134 if head else 84
        hair = max(0, min(1, (top - light) / 26)) * (1 - max(eyes, lips))
        if (190 < x < 232 and 224 < y < 270) or (110 < x < 173 and 108 < y < 133):  # the beard under his chin
            hair = 1
        grey = 146 + (0.30 * r + 0.59 * g + 0.11 * b) * 0.42
        silver = [grey, grey * 0.985, grey * 0.96]
        if lips > 0:
            skin = [s * (1 - lips) + v * lips for s, v in zip(skin, (min(255, r * 1.12 + 10), g * 1.05 + 22, b * 1.1 + 34))]
        o[x, y] = tuple(round(max(0, min(255, s * (1 - hair) + h * hair))) for s, h in zip(skin, silver))
out.save(P + ".jpg", quality=92)
