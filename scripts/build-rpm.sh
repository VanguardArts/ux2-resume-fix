#!/usr/bin/env bash
#
# Build an RPM for ux2-resume-fix (Fedora, RHEL, Rocky/Alma, openSUSE).
#
# Output: build/rpm/RPMS/noarch/ux2-resume-fix-<version>-<release>.noarch.rpm
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="1.0.0"
NAME="ux2-resume-fix"
OUT="$ROOT/build/rpm"
TARBALL="$NAME-$VERSION.tar.gz"

command -v rpmbuild >/dev/null 2>&1 || {
    echo "error: rpmbuild not found (install 'rpm-build' / 'rpm')" >&2
    exit 1
}
command -v tar >/dev/null 2>&1 || { echo "error: tar not found" >&2; exit 1; }

rm -rf "$OUT"
mkdir -p "$OUT"/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}

# Stage a clean source tree under the versioned directory expected by %setup.
STAGE="$(mktemp -d)/$NAME-$VERSION"
mkdir -p "$STAGE"
cp -a "$ROOT/ux2-resume-fix" "$ROOT/packaging" "$ROOT/LICENSE" "$ROOT/README.md" "$STAGE/"
tar -C "$(dirname "$STAGE")" -czf "$OUT/SOURCES/$TARBALL" "$NAME-$VERSION"
rm -rf "$(dirname "$STAGE")"

rpmbuild -bb --define "_topdir $OUT" "$ROOT/packaging/rpm/ux2-resume-fix.spec"

echo "✔ RPM built:"
find "$OUT/RPMS" -name '*.rpm' -exec ls -l {} \;
