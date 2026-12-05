#!/usr/bin/env python3
"""Render terminal-style screenshots for ux2-resume-fix (a CLI tool).

The tool has no GUI, so instead of an offscreen Qt grab we render its real
command-line output inside a terminal frame using Pillow.
"""
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "screenshots")

FONT_CANDIDATES = [
    "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
    "/usr/share/fonts/truetype/liberation/LiberationMono-Regular.ttf",
]


def load_font(size):
    for p in FONT_CANDIDATES:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                continue
    return ImageFont.load_default()


def render(lines, title, out_path, font_size=18):
    font = load_font(font_size)
    pad = 28
    line_h = font_size + 12
    title_h = 44

    text_w = max((font.getlength(ln) for ln in lines), default=0)
    width = int(text_w + pad * 2 + 10)
    height = title_h + pad + len(lines) * line_h + pad

    img = Image.new("RGB", (width, height), (18, 22, 30))
    d = ImageDraw.Draw(img)

    # Title bar with traffic-light buttons.
    d.rectangle([0, 0, width, title_h], fill=(30, 36, 48))
    d.ellipse([16, 13, 28, 25], fill=(255, 95, 86))
    d.ellipse([36, 13, 48, 25], fill=(255, 189, 46))
    d.ellipse([56, 13, 68, 25], fill=(39, 201, 63))
    d.text((92, 11), title, font=font, fill=(180, 190, 205))

    y = title_h + pad
    for ln in lines:
        color = (120, 200, 90) if ln.startswith("$ ") else (230, 236, 245)
        d.text((pad, y), ln, font=font, fill=color)
        y += line_h

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.save(out_path)
    print("wrote", os.path.relpath(out_path, ROOT))


def main():
    help_lines = [
        "$ ux2-resume-fix --help",
        "Usage: ux2-resume-fix <command>",
        "",
        "  install      Install the resume hook (systemd system-sleep). Requires root.",
        "  uninstall    Remove the resume hook. Requires root.",
        "  status       Show configured/detected devices and hook status.",
        "  reset        Replug the device and restart PipeWire now. Requires root.",
        "",
        "  --help       Show this help.",
        "  --version    Show the version.",
    ]
    status_lines = [
        "$ ux2-resume-fix status",
        "\u2022 ux2-resume-fix v1.0.0",
        "",
        "Configured device(s):",
        "  0e41:4151",
        "",
        "Detected device(s):",
        "  0e41:4151  ->  /sys/bus/usb/devices/3-5  (present)",
        "",
        "hook: installed (/usr/lib/systemd/system-sleep/99-ux2-resume-fix)",
        "config: defaults",
    ]
    render(help_lines, "ux2-resume-fix --help", os.path.join(OUT, "help.png"))
    render(status_lines, "ux2-resume-fix status", os.path.join(OUT, "status.png"))


if __name__ == "__main__":
    main()
