#!/usr/bin/env bash
#
# Build a Debian/Ubuntu .deb for ux2-resume-fix using dpkg-deb.
#
# Output: build/deb/ux2-resume-fix_<version>_all.deb
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="1.0.0"
PKG="ux2-resume-fix"
STAGE="$ROOT/build/deb/${PKG}_${VERSION}_all"
DEBIAN="$STAGE/DEBIAN"

command -v dpkg-deb >/dev/null 2>&1 || {
    echo "error: dpkg-deb not found (install 'dpkg' / 'dpkg-dev')" >&2
    exit 1
}

rm -rf "$STAGE"
mkdir -p \
    "$STAGE/usr/bin" \
    "$STAGE/usr/share/applications" \
    "$STAGE/usr/share/icons/hicolor/scalable/apps" \
    "$STAGE/usr/share/doc/$PKG" \
    "$DEBIAN"

install -m 0755 "$ROOT/ux2-resume-fix" "$STAGE/usr/bin/ux2-resume-fix"
install -m 0644 "$ROOT/packaging/ux2-resume-fix.desktop" "$STAGE/usr/share/applications/ux2-resume-fix.desktop"
install -m 0644 "$ROOT/packaging/ux2-resume-fix.svg" "$STAGE/usr/share/icons/hicolor/scalable/apps/ux2-resume-fix.svg"
for sz in 16 24 32 48 64 96 128 256 512; do
    install -Dm 0644 "$ROOT/packaging/icons/hicolor/${sz}x${sz}/apps/ux2-resume-fix.png" \
        "$STAGE/usr/share/icons/hicolor/${sz}x${sz}/apps/ux2-resume-fix.png"
done

# Package control + maintainer scripts.
sed "s/^Version: .*/Version: $VERSION/" "$ROOT/packaging/debian/control" > "$DEBIAN/control"
install -m 0755 "$ROOT/packaging/debian/postinst" "$DEBIAN/postinst"
install -m 0755 "$ROOT/packaging/debian/postrm"  "$DEBIAN/postrm"

# Minimal copyright file.
cat > "$STAGE/usr/share/doc/$PKG/copyright" <<INNER_EOF
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: ux2-resume-fix
Source: https://github.com/VanguardArts/ux2-resume-fix

Files: *
Copyright: 2026 Vanguard Arts SRL
License: GPL-3.0-or-later
 On Debian systems, the full text of the GPL-3 license is in
 /usr/share/common-licenses/GPL-3.
INNER_EOF

# Normalize permissions (a dev umask may leave group-write bits behind).
chmod -R a+rX,u+w,go-w "$STAGE"
find "$STAGE/usr/bin" -type f -exec chmod 0755 {} \;

mkdir -p "$ROOT/build/deb"
DEB_FILE="$ROOT/build/deb/${PKG}_${VERSION}_all.deb"
dpkg-deb --build --root-owner-group "$STAGE" "$DEB_FILE" >/dev/null

echo "✔ Built $DEB_FILE"
ls -l "$DEB_FILE"
