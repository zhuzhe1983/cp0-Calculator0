#!/bin/bash
set -euo pipefail

# Build a CardputerZero APPLaunch compliant arm64 .deb package for Calculator Classic (cp0-calculator0).

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PKG="cp0-calculator0"
VER="$(python3 -c "import json; print(json.load(open('$ROOT/app-builder.json'))['version'])")"
ARCH="arm64"
STAGE="$ROOT/build/deb-stage"
OUT_DIR="$ROOT/dist"
DEB="$OUT_DIR/${PKG}_${VER}_${ARCH}.deb"
BIN="$ROOT/dist/M5CardputerZero-Calculator"

if [ "${SKIP_SCONS_BUILD:-0}" != "1" ] || [ ! -x "$BIN" ]; then
    echo "[1/3] Building AArch64 binary via scons..."
    (
        cd "$ROOT"
        CardputerZero=1 scons -j4
    )
fi

echo "[2/3] Staging Debian package tree..."
rm -rf "$STAGE"
mkdir -p \
    "$STAGE/DEBIAN" \
    "$STAGE/usr/share/APPLaunch/applications" \
    "$STAGE/usr/share/APPLaunch/bin" \
    "$STAGE/usr/share/APPLaunch/share/images" \
    "$STAGE/usr/share/doc/$PKG" \
    "$OUT_DIR"

install -m 0755 "$BIN" "$STAGE/usr/share/APPLaunch/bin/cp0-calculator0"
if command -v aarch64-linux-gnu-strip >/dev/null 2>&1; then
    aarch64-linux-gnu-strip "$STAGE/usr/share/APPLaunch/bin/cp0-calculator0"
elif command -v aarch64-unknown-linux-gnu-strip >/dev/null 2>&1; then
    aarch64-unknown-linux-gnu-strip "$STAGE/usr/share/APPLaunch/bin/cp0-calculator0"
fi

install -m 0644 "$ROOT/applications/cp0-calculator0.desktop" "$STAGE/usr/share/APPLaunch/applications/cp0-calculator0.desktop"
install -m 0644 "$ROOT/share/images/cp0-calculator0.png" "$STAGE/usr/share/APPLaunch/share/images/cp0-calculator0.png"

cat > "$STAGE/usr/share/doc/$PKG/copyright" <<'EOF'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: Calculator Classic (cp0-calculator0)
Source: https://github.com/zhuzhe1983/cp0-Calculator0

Files: *
Copyright: 2026 Zhu Zhe <1917345+zhuzhe1983@users.noreply.github.com>
License: MIT

See /usr/share/doc/cp0-calculator0/LICENSE for full license text.
EOF
install -m 0644 "$ROOT/LICENSE" "$STAGE/usr/share/doc/$PKG/LICENSE"
install -m 0644 "$ROOT/README.md" "$STAGE/usr/share/doc/$PKG/README.md"
install -m 0644 "$ROOT/KEYMAP.md" "$STAGE/usr/share/doc/$PKG/KEYMAP.md"

INSTALLED_KB="$(du -sk "$STAGE/usr" | awk '{print $1}')"

cat > "$STAGE/DEBIAN/control" <<EOF
Package: ${PKG}
Version: ${VER}
Architecture: ${ARCH}
Maintainer: Zhu Zhe <1917345+zhuzhe1983@users.noreply.github.com>
Installed-Size: ${INSTALLED_KB}
Section: APPLaunch
Priority: optional
Depends: libc6, libstdc++6, libgcc-s1
Homepage: https://github.com/zhuzhe1983/cp0-Calculator0
Description: Classic 44-key scientific calculator for CardputerZero
 Full-keypad iOS-inspired scientific calculator for M5Stack CardputerZero with
 trigonometric, logarithmic, power, factorial, Ans memory, Deg/Rad switching,
 TCA8418 hardware keyboard mapping, and melodic keypad audio cues.
EOF

echo "[3/3] Packing $DEB ..."
dpkg-deb --root-owner-group -Zxz -b "$STAGE" "$DEB"
ls -lh "$DEB"
shasum -a 256 "$DEB" "$STAGE/usr/share/APPLaunch/bin/cp0-calculator0"
