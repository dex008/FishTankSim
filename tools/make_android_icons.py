"""Generate simple TankSim launcher icons for the Android project."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / 'android' / 'app' / 'src' / 'main' / 'res'
SIZES = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
S = 768  # supersampled canvas


def rounded_mask(size, radius):
    m = Image.new('L', (size, size), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size - 1, size - 1), radius=radius, fill=255)
    return m


def draw_icon():
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # rounded deep-water background
    for y in range(S):
        t = y / (S - 1)
        col = (int(8 + 10 * (1 - t)), int(56 + 56 * (1 - t)), int(70 + 45 * (1 - t)), 255)
        d.line((0, y, S, y), fill=col)
    # light rays
    for x0, w in ((170, 70), (370, 100), (590, 80)):
        d.polygon([(x0, 0), (x0 + w, 0), (x0 + w + 170, S), (x0 + 170, S)], fill=(120, 230, 255, 26))
    # caustic-ish bands
    d.ellipse((-200, 520, 1000, 920), fill=(140, 235, 255, 24))
    # plants
    for pts, col in (
        ([(130, S), (150, 420), (185, 360), (200, 500), (240, S)], (38, 110, 60, 255)),
        ([(570, S), (590, 500), (650, 430), (665, 560), (700, S)], (52, 130, 68, 255)),
    ):
        d.polygon(pts, fill=col)
    # fish body
    d.ellipse((180, 300, 590, 560), fill=(245, 160, 48, 255))
    d.ellipse((180, 330, 590, 585), fill=(250, 196, 80, 255))
    # tail
    d.polygon([(560, 400), (710, 290), (672, 430), (720, 560), (560, 470)], fill=(244, 136, 42, 255))
    # dorsal fin
    d.polygon([(330, 330), (440, 215), (500, 330)], fill=(236, 118, 38, 255))
    # eye
    d.ellipse((505, 378, 553, 426), fill=(250, 250, 240, 255))
    d.ellipse((519, 392, 551, 424), fill=(18, 24, 28, 255))
    d.ellipse((515, 387, 527, 399), fill=(255, 255, 255, 240))
    # bubbles
    for bx, by, br in ((360, 250, 22), (420, 180, 14), (320, 180, 11), (600, 220, 16), (650, 160, 9)):
        d.ellipse((bx - br, by - br, bx + br, by + br), outline=(190, 245, 255, 230), width=7)
        d.ellipse((bx - br * 0.45, by - br * 0.45, bx - br * 0.05, by - br * 0.05), fill=(235, 252, 255, 220))
    # soft vignette
    vig = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    vd = ImageDraw.Draw(vig)
    for i in range(6):
        vd.rounded_rectangle((0, 0, S - 1, S - 1), radius=130, outline=(0, 0, 0, 24), width=40)
    img = Image.alpha_composite(img, vig.filter(ImageFilter.GaussianBlur(28)))
    img.putalpha(rounded_mask(S, 128))
    return img


def main():
    icon = draw_icon()
    for name, px in SIZES.items():
        out = RES / f'mipmap-{name}' / 'ic_launcher.png'
        out.parent.mkdir(parents=True, exist_ok=True)
        icon.resize((px, px), Image.LANCZOS).save(out)
        print('wrote', out, px)


if __name__ == '__main__':
    main()
