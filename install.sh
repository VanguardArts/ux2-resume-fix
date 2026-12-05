#!/usr/bin/env bash
#
# Portable installer for ux2-resume-fix.
#
# Installs the CLI (+ icon/launcher) to $PREFIX (default ~/.local, no root),
# then installs the resume hook to the system (that last step needs root).
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
BIN="$PREFIX/bin"
APPS="$PREFIX/share/applications"
ICONS="$PREFIX/share/icons/hicolor/scalable/apps"

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$BIN" "$APPS" "$ICONS"

install -m 0755 "$SRC_DIR/ux2-resume-fix" "$BIN/ux2-resume-fix"
install -m 0644 "$SRC_DIR/packaging/ux2-resume-fix.desktop" "$APPS/ux2-resume-fix.desktop"
install -m 0644 "$SRC_DIR/packaging/ux2-resume-fix.svg" "$ICONS/ux2-resume-fix.svg"
for sz in 16 24 32 48 64 96 128 256 512; do
    install -Dm 0644 "$SRC_DIR/packaging/icons/hicolor/${sz}x${sz}/apps/ux2-resume-fix.png" \
        "$PREFIX/share/icons/hicolor/${sz}x${sz}/apps/ux2-resume-fix.png"
done

# Refresh desktop/icon caches when the tools exist.
command -v update-desktop-database >/dev/null 2>&1 \
  && update-desktop-database "$PREFIX/share/applications" 2>/dev/null || true
command -v gtk-update-icon-cache >/dev/null 2>&1 \
  && gtk-update-icon-cache -f -t "$PREFIX/share/icons/hicolor" 2>/dev/null || true

# Install the resume hook (needs root).
if [ "$(id -u)" -eq 0 ]; then
    "$BIN/ux2-resume-fix" install
else
    echo "The resume hook must be installed to /usr/lib/systemd/system-sleep/ (root):"
    sudo "$BIN/ux2-resume-fix" install
fi

echo "✔ ux2-resume-fix installed to $PREFIX"
echo "  The hook is active — the fix runs automatically on wake."
echo "  Try:  ux2-resume-fix status"
