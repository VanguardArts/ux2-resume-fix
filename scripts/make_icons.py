#!/usr/bin/env python3
"""Generate the ux2-resume-fix PNG icon set from the canonical SVG.

Rasterizes packaging/ux2-resume-fix.svg (single source of truth) to the
standard hicolor PNG sizes with cairosvg.
"""
import os

import cairosvg

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SVG = os.path.join(ROOT, "packaging", "ux2-resume-fix.svg")
ICON_DIR = os.path.join(ROOT, "packaging", "icons", "hicolor")


def main():
    os.makedirs(ICON_DIR, exist_ok=True)
    for size in (16, 24, 32, 48, 64, 96, 128, 256, 512):
        out_dir = os.path.join(ICON_DIR, f"{size}x{size}", "apps")
        os.makedirs(out_dir, exist_ok=True)
        cairosvg.svg2png(
            url=SVG,
            write_to=os.path.join(out_dir, "ux2-resume-fix.png"),
            output_width=size,
            output_height=size,
        )
    print("icons written to", ICON_DIR)


if __name__ == "__main__":
    main()
