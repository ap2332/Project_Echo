"""Make the local, fictitious equipment markings from bundled OFL typefaces.

Run with a normal Python interpreter and Pillow before the Blender build.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/models/viewmodels/markings.png"
BODY = ROOT / "assets/fonts/barlow_condensed_semibold.ttf"
MONO = ROOT / "assets/fonts/plex_mono_medium.ttf"

# The backing colours are opaque. All four labels share a 1024 square atlas.
sheet = Image.new("RGB", (1024, 1024), "#242826")
draw = ImageDraw.Draw(sheet)
ivory = "#d3d1bd"
warning = "#df722a"

def text(x, y, value, size, color=ivory, face=MONO):
    draw.text((x, y), value, fill=color, font=ImageFont.truetype(str(face), size), anchor="lt")

def stripes(x, y, count, width, height, color):
    for i in range(count):
        a = x + i * width * 2
        draw.polygon([(a, y+height), (a+width, y), (a+2*width, y), (a+width, y+height)], fill=color)

def badge():
    draw.rectangle((0, 0, 1023, 207), fill="#232827")
    stripes(14, 27, 3, 21, 57, warning)
    text(171, 24, "EC–7   /   OPTICAL TRAINER", 71, face=BODY)
    draw.rectangle((15, 108, 1003, 111), fill="#8b938e")
    text(18, 133, "CALDER   03    |    TRAINING USE ONLY", 41)
    draw.rectangle((0, 208, 1023, 351), fill="#c96625")
    text(20, 239, "INERT", 96, "#272927", BODY)
    text(252, 251, "NON-FIRING  /  07", 64, "#30281e")
    draw.rectangle((0, 352, 1023, 511), fill="#1b1e1c")
    text(24, 386, "E C H O", 90, "#aeaf9e", BODY)
    text(369, 385, "T-1    FIELD OPTIC", 47, "#bebead")
    text(374, 454, "03 7968  /  1x", 30, "#858987")
    draw.rectangle((512, 512, 1023, 775), fill="#29302e")
    draw.rectangle((524, 525, 1010, 760), outline="#969380", width=4)
    text(546, 550, "03", 115, ivory, BODY)
    stripes(690, 554, 3, 26, 81, warning)
    text(546, 678, "OPTICAL UNIT", 51, ivory, BODY)
    draw.rectangle((512, 776, 1023, 1023), fill="#1e2422")
    text(548, 806, "CALDER", 79, ivory, BODY)
    text(553, 940, "INSPECTION     03", 40)
    # Serial stripes are a decorative, non-scannable inventory stripe.
    for x in range(805, 991, 9):
        draw.rectangle((x, 814, x+((x*17)%5+1), 890), fill=ivory)

def instrument():
    dark = "#1a2723"
    light = "#9ad0a5"
    cyan = "#689e88"
    draw.rectangle((0, 512, 511, 1023), fill=dark)
    text(21, 538, "CX-3    SCOPE", 30, light)
    for i in range(4):
        draw.rectangle((410+i*15, 540, 420+i*15, 561), fill=light)
    draw.rectangle((403, 532, 472, 568), outline=light, width=3)
    draw.rectangle((473, 543, 479, 557), fill=light)
    draw.line((18, 591, 491, 591), fill=light, width=3)
    text(23, 617, "INSPECTION", 82, light, BODY)
    text(27, 725, "OPTICS READY", 30, cyan)
    for x in range(30,482,36):
        draw.line((x, 796, x, 912), fill="#364d44")
    for y in range(798,913,24):
        draw.line((28,y,480,y), fill="#364d44")
    draw.line([(28,879),(124,879),(146,860),(191,860),(208,885),(271,885),
               (298,829),(314,876),(330,845),(379,845),(401,880),(479,880)], fill=light,width=5)
    text(29, 949, "CH 03", 29, light)
    text(345, 949, "HOLD", 29, warning)

if __name__ == "__main__":
    badge()
    instrument()
    OUT.parent.mkdir(parents=True,exist_ok=True)
    sheet.save(OUT)
