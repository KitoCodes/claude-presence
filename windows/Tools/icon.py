"""Draws the icons in App/: docs/icon.png's drawing, bigger at small sizes. In the tray, the dot's shape shows the state.

Needs Pillow. Run it from the windows folder: python3 Tools/icon.py
"""
from PIL import Image, ImageDraw

TOP, BOTTOM, INK, ONLINE = (217, 119, 87), (185, 83, 47), (43, 33, 28, 255), (45, 190, 108, 255)
ZOOM = {16: 1.38, 20: 1.36, 24: 1.32, 32: 1.26, 40: 1.2, 48: 1.15}  # The tray shows 16 to 32.


def draw(size, state="on"):
    side = size * (4 if size >= 256 else 2048 // size)
    unit, zoom = side / 1024, ZOOM.get(size, 1)

    fade = Image.new("RGB", (1, side))
    for y in range(side):
        fade.putpixel((0, y), tuple(round(a + (b - a) * y / side) for a, b in zip(TOP, BOTTOM)))
    corners = Image.new("L", (side, side))
    ImageDraw.Draw(corners).rounded_rectangle((0, 0, side - 1, side - 1), side // 5, fill=255)
    icon = Image.new("RGBA", (side, side))
    icon.paste(fade.resize((side, side)), (0, 0), corners)

    def at(x, y):
        return (512 + (x - 516) * zoom) * unit if zoom > 1 else x * unit, (512 + (y - 530) * zoom) * unit if zoom > 1 else y * unit

    def dot(pen, middle, radius, colour):
        x, y = middle
        pen.ellipse((x - radius, y - radius, x + radius, y + radius), fill=colour)

    window = Image.new("RGBA", (side, side))
    pen = ImageDraw.Draw(window)
    pen.rounded_rectangle((*at(193, 264), *at(771, 720)), 99 * zoom * unit, fill="white")
    thick = 61 * zoom * unit * (1.25 if size <= 24 else 1)
    for line in ([(269, 363), (362, 447), (269, 530)], [(437, 530), (558, 530)]):
        points = [at(*point) for point in line]
        pen.line(points, fill=INK, width=round(thick), joint="curve")
        for point in points:
            dot(pen, point, thick / 2, INK)
    online = at(740, 697)
    if state == "help":  # Room for an exclamation mark.
        x, y = online
        pen.rounded_rectangle((x - 105 * zoom * unit, y - 260 * zoom * unit, x + 200 * zoom * unit, y + 200 * zoom * unit), 90 * zoom * unit, fill=(0, 0, 0, 0))
    else:
        dot(pen, online, 144 * zoom * unit, (0, 0, 0, 0))
    icon.alpha_composite(window)
    pen, round_dot = ImageDraw.Draw(icon), 99 * zoom * unit
    if state == "on":
        dot(pen, online, round_dot, ONLINE)
    elif state == "resting":
        x, y = online
        pen.ellipse((x - round_dot, y - round_dot, x + round_dot, y + round_dot), outline="white", width=round(round_dot * 0.42))
    else:
        x, y = online[0], online[1] - 45 * zoom * unit
        half, tall = 42 * zoom * unit, 150 * zoom * unit
        pen.rounded_rectangle((x - half, y - tall, x + half, y + 48 * zoom * unit), half, fill="white")
        dot(pen, (x, y + 126 * zoom * unit), half * 1.08, "white")
    return icon.resize((size, size), Image.LANCZOS)


sizes = [16, 20, 24, 32, 40, 48, 64, 128, 256]
*small, large = [draw(size) for size in sizes]
large.save("App/app.ico", sizes=[(size, size) for size in sizes], append_images=small)
for state in ["on", "resting", "help"]:
    *small, large = [draw(size, state) for size in sizes[:6]]
    large.save(f"App/tray-{state}.ico", sizes=[(size, size) for size in sizes[:6]], append_images=small)
