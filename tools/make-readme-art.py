# Builds the framed README art from the branding images in docs/branding:
#   readme-hero.webp     the thumbnail with rounded corners and a gradient frame
#   readme-icon.webp     the icon as a rounded app tile with the same frame
#   readme-divider.png   a thin gradient rule used between README sections
#   readme-vector-icon.webp / readme-vector-banner.webp
#                        the SVG marks, framed the same way (rendered with Chromium
#                        through Node's Playwright; skipped if that isn't installed)
# Run from anywhere with Python 3 and Pillow: python3 tools/make-readme-art.py
import json
import subprocess
import tempfile
from pathlib import Path
from PIL import Image, ImageDraw

BRANDING = Path(__file__).resolve().parents[1] / "docs" / "branding"
SCALE = 4  # draw masks big, then shrink, for smooth edges

# Brand palette (docs/branding/README.md): red -> violet -> electric blue.
STOPS = [(0.0, (239, 68, 68)), (0.5, (167, 139, 250)), (1.0, (56, 189, 248))]


def colour_at(t):
    for (t0, c0), (t1, c1) in zip(STOPS, STOPS[1:]):
        if t <= t1:
            f = (t - t0) / (t1 - t0)
            return tuple(round(a + (b - a) * f) for a, b in zip(c0, c1))
    return STOPS[-1][1]


def gradient(size):
    """A diagonal gradient through the palette, top-left to bottom-right."""
    w, h = size
    small = Image.new("RGB", (256, 1))
    small.putdata([colour_at(i / 255) for i in range(256)])
    # Stretch along the diagonal by rotating a horizontal ramp.
    diag = int((w * w + h * h) ** 0.5) + 2
    ramp = small.resize((diag, diag), Image.BILINEAR).rotate(-35, resample=Image.BILINEAR)
    left, top = (diag - w) // 2, (diag - h) // 2
    return ramp.crop((left, top, left + w, top + h))


def rounded_mask(size, radius, inset=0):
    w, h = size
    big = Image.new("L", (w * SCALE, h * SCALE), 0)
    i = inset * SCALE
    ImageDraw.Draw(big).rounded_rectangle(
        (i, i, w * SCALE - 1 - i, h * SCALE - 1 - i), radius=max(radius - inset, 1) * SCALE, fill=255)
    return big.resize(size, Image.LANCZOS)


def framed(src, radius, border):
    """`src` with rounded corners inside a `border`-pixel gradient frame, transparent outside."""
    img = src.convert("RGBA")
    size = img.size
    out = Image.new("RGBA", size, (0, 0, 0, 0))
    frame = gradient(size).convert("RGBA")
    frame.putalpha(rounded_mask(size, radius))
    out.alpha_composite(frame)
    inner = img.copy()
    inner.putalpha(rounded_mask(size, radius, inset=border))
    out.alpha_composite(inner)
    return out


def divider(width=1280, height=6):
    """A gradient rule with rounded ends that fades out at both sides."""
    bar = gradient((width, height)).convert("RGBA")
    fade = Image.new("L", (width, 1))
    fade.putdata([round(255 * min(1, 4 * min(x, width - 1 - x) / width)) for x in range(width)])
    alpha = Image.new("L", (width, height), 0)
    alpha.paste(fade.resize((width, height)), mask=rounded_mask((width, height), height // 2))
    bar.putalpha(alpha)
    return bar


def render_svg(svg, size, out):
    """Rasterises `svg` at `size` with headless Chromium. Returns False if it can't."""
    script = """
const {chromium} = require('playwright');
const [svg, w, h, out] = JSON.parse(process.argv[1]);
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({viewport: {width: w, height: h}, deviceScaleFactor: 1});
  await page.goto('file://' + svg);
  await page.screenshot({path: out});
  await browser.close();
})().catch(e => { console.error(e.message); process.exit(1); });
"""
    try:
        subprocess.run(["node", "-e", script, json.dumps([str(svg), *size, str(out)])],
                       check=True, capture_output=True, timeout=60)
        return True
    except (OSError, subprocess.SubprocessError) as e:
        print("skipped", svg.name, "-", e)
        return False


def main():
    hero = framed(Image.open(BRANDING / "game-thumbnail.jpg"), radius=28, border=4)
    hero.save(BRANDING / "readme-hero.webp", quality=88, method=6)
    icon = Image.open(BRANDING / "game-icon.jpg").resize((256, 256), Image.LANCZOS)
    framed(icon, radius=56, border=5).save(BRANDING / "readme-icon.webp", quality=90, method=6)
    divider().save(BRANDING / "readme-divider.png", optimize=True)
    made = ["readme-hero.webp", "readme-icon.webp", "readme-divider.png"]
    with tempfile.TemporaryDirectory() as tmp:
        for svg, size, radius, border, name in (
            ("icon.svg", (512, 512), 112, 10, "readme-vector-icon.webp"),
            ("thumbnail.svg", (1280, 720), 28, 4, "readme-vector-banner.webp"),
        ):
            png = Path(tmp) / (name + ".png")
            if render_svg(BRANDING / svg, size, png):
                img = Image.open(png)
                if size[0] == size[1]:
                    img = img.resize((256, 256), Image.LANCZOS)
                    radius, border = radius // 2, border // 2
                framed(img, radius, border).save(BRANDING / name, quality=90, method=6)
                made.append(name)
    for name in made:
        print(name, (BRANDING / name).stat().st_size // 1024, "KB")


if __name__ == "__main__":
    main()
