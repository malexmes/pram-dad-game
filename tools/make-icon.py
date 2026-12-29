"""Turns a picture of our own baby and pram, rendered from the game's own models, into the app icon.
python3 tools/make-icon.py <picture> ; the picture is square and at least 1024 across."""
import sys
from PIL import Image, ImageEnhance, ImageDraw, ImageFilter
im = Image.open(sys.argv[1]).convert("RGB").resize((1024, 1024), Image.LANCZOS)
im = ImageEnhance.Color(im).enhance(1.18); im = ImageEnhance.Contrast(im).enhance(1.06); im = ImageEnhance.Brightness(im).enhance(1.05)
shade = Image.new("L", (1024, 1024), 0); ImageDraw.Draw(shade).ellipse((-120, -160, 1144, 1130), fill=255); shade = shade.filter(ImageFilter.GaussianBlur(150))
warm = Image.blend(im, Image.new("RGB", im.size, (120, 72, 24)), 0.30)
Image.composite(im, warm, shade).filter(ImageFilter.UnsharpMask(2, 60, 2)).save("PramDad/Assets.xcassets/AppIcon.appiconset/icon.png")
