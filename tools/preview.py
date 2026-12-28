from PIL import Image, ImageDraw, ImageFont

from .geo import forward


def annotate(image, terrain, cfg, filename):
    w, h = image.size
    margin = 18
    canvas = Image.new("RGB", (max(w, 500), h + 90), "#f3f1e7")
    canvas.paste(image)
    draw = ImageDraw.Draw(canvas)
    for family in ("DejaVuSans.ttf", "segoeui.ttf", "LiberationSans-Regular.ttf"):
        try:
            font = ImageFont.truetype(family, 16)
            small = ImageFont.truetype(family, 13)
            break
        except OSError:
            continue
    else:
        font = ImageFont.load_default(size=16)
        small = ImageFont.load_default(size=13)
    for name, p in zip(["Žernov", "Sýkořice"], cfg["anchors_lon_lat"][:2]):
        x, y = forward.transform(*p)
        u = (x - terrain.w) / (terrain.e - terrain.w) * w
        v = (terrain.n - y) / (terrain.n - terrain.s) * h
        if 0 <= u < w - 80 and 0 <= v < h - 24:
            draw.ellipse(
                (u - 3, v - 3, u + 3, v + 3), fill="#fff9e6", outline="#26342b"
            )
            draw.text(
                (u + 6, v - 10),
                name,
                font=font,
                fill="#fff9e6",
                stroke_width=2,
                stroke_fill="#334236",
            )
    draw.text(
        (margin, 12),
        "N ↑",
        font=font,
        fill="#faf6e9",
        stroke_width=2,
        stroke_fill="#324534",
    )
    scale = 100 if terrain.e - terrain.w > 500 else 25
    bar = scale * w / (terrain.e - terrain.w)
    draw.line((margin, h - 14, margin + bar, h - 14), fill="#fff9e6", width=4)
    draw.text(
        (margin, h - 38),
        f"{scale} m",
        font=small,
        fill="white",
        stroke_width=1,
        stroke_fill="#28392b",
    )
    draw.text((margin, h + 7), cfg["name"], font=font, fill="#28392b")
    x = margin
    for label, color in [
        ("budovy", "#944f3e"),
        ("silnice", "#636766"),
        ("les", "#52734b"),
        ("voda", "#5f98a2"),
    ]:
        draw.rectangle((x, h + 35, x + 14, h + 46), fill=color)
        draw.text((x + 19, h + 31), label, font=small, fill="#26342b")
        x += 80
    draw.text(
        (margin, h + 62),
        "© OpenStreetMap contributors · ODbL  |  ČÚZK, 2026 · CC BY 4.0",
        font=small,
        fill="#445446",
    )
    canvas.save(filename)
