#!/usr/bin/env bash
#
# Uninstall ux2-resume-fix (portable install — matches install.sh).
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
BIN="$PREFIX/bin/ux2-resume-fix"

# Remove the resume hook first (needs root), before the binary is deleted.
if [ -x "$BIN" ]; then
    if [ "$(id -u)" -eq 0 ]; then
        "$BIN" uninstall 2>/dev/null || true
    else
        sudo "$BIN" uninstall 2>/dev/null || true
    fi
fi

rm -f \
  "$PREFIX/bin/ux2-resume-fix" \
  "$PREFIX/share/applications/ux2-resume-fix.desktop" \
  "$PREFIX/share/icons/hicolor/scalable/apps/ux2-resume-fix.svg"

for sz in 16 24 32 48 64 96 128 256 512; do
    rm -f "$PREFIX/share/icons/hicolor/${sz}x${sz}/apps/ux2-resume-fix.png"
done

command -v update-desktop-database >/dev/null 2>&1 \
  && update-desktop-database "$PREFIX/share/applications" 2>/dev/null || true

echo "✔ ux2-resume-fix uninstalled from $PREFIX"
