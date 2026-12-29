"""Draws the app icon: Dad's pram in a raincoat-yellow square. Original artwork, made here."""
from PIL import Image, ImageDraw
S = 2048; Y=(255,201,49); I=(27,36,48); R=(214,61,47); P=(255,253,247); G=(31,95,88)
im = Image.new("RGB", (S, S), Y); d = ImageDraw.Draw(im); W = 46
for k in range(12): pass
d.ellipse((-300, 1500, 2348, 3300), fill=(134, 184, 90))
def ln(a, b, w=W, c=I): d.line((a, b), fill=c, width=w); [d.ellipse((p[0]-w/2, p[1]-w/2, p[0]+w/2, p[1]+w/2), fill=c) for p in (a, b)]
ln((640,1230),(1290,1610)); ln((1330,1230),(700,1610)); ln((560,1010),(250,760),62); ln((170,740),(330,780),74,(178,122,74))
d.chord((470,560,1510,1500), 0, 180, fill=I); d.chord((470+W,560+W,1510-W,1500-W), 0, 180, fill=R); d.rounded_rectangle((450,985,1530,1085), 50, fill=I); d.rounded_rectangle((490,1012,1490,1058), 23, fill=P)
d.pieslice((900,440,1600,1560), 270, 360, fill=I); d.pieslice((945,490,1555,1510), 271, 359, fill=G); d.rectangle((900,985,1600,1000), fill=I)
skin=(243,196,160)
hat=(255,253,247)
def el(cx,cy,rx,ry,f,o=0):
    if o: d.ellipse((cx-rx-o,cy-ry-o,cx+rx+o,cy+ry+o), fill=I)
    d.ellipse((cx-rx,cy-ry,cx+rx,cy+ry), fill=f)
el(560,480,95,95,hat,36); el(560,480,48,48,(243,167,160)); el(985,520,100,80,hat,36); el(770,720,290,265,hat,40); el(770,810,285,235,skin,36)
d.chord((470,470,1070,960),180,360,fill=hat); d.arc((455,560,1085,960),188,352,fill=I,width=26)
for x in (665,875): el(x,820,42,52,I); el(x+14,800,16,18,P)
el(585,905,48,30,(240,150,135)); el(955,905,48,30,(240,150,135)); d.chord((700,850,840,990),0,180,fill=(155,58,61))
d.rounded_rectangle((450,985,1530,1085), 50, fill=I); d.rounded_rectangle((490,1012,1490,1058), 23, fill=P)
d.pieslice((1010,440,1600,1560), 285, 360, fill=I); d.pieslice((1040,490,1555,1510), 286, 359, fill=G)
for x in (700,1290): el(x,1640,150,150,P,54); el(x,1640,38,38,I)
im.resize((1024,1024), Image.LANCZOS).save("PramDad/Assets.xcassets/AppIcon.appiconset/icon.png")
