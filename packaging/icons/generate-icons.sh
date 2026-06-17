#!/usr/bin/env bash
# ============================================================
#  Generate SunSnip.png (Linux) and SunSnip.icns (macOS) from source
#
#  Linux:  requires ImageMagick (convert)
#            sudo apt install imagemagick   (Debian/Ubuntu)
#            sudo dnf install imagemagick   (Fedora)
#
#  macOS:  requires iconutil (built into Xcode tools)
#            xcode-select --install
# ============================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_ICON="$SCRIPT_DIR/../../src/main/resources/img/app-icon-64.png"

if [ ! -f "$SRC_ICON" ]; then
    echo "ERROR: Source icon not found at $SRC_ICON"
    exit 1
fi

OS="$(uname)"

# ── Linux: just copy/resize to a 512x512 PNG ─────────────────
if [ "$OS" = "Linux" ]; then
    command -v convert >/dev/null 2>&1 || {
        echo "ERROR: ImageMagick 'convert' not found."
        echo "Install with:  sudo apt install imagemagick"
        exit 1
    }
    echo "Generating SunSnip.png (512x512) ..."
    convert "$SRC_ICON" -resize 512x512 "$SCRIPT_DIR/SunSnip.png"
    echo "Done: packaging/icons/SunSnip.png"
fi

# ── macOS: build a proper .icns via iconutil ──────────────────
if [ "$OS" = "Darwin" ]; then
    command -v iconutil >/dev/null 2>&1 || {
        echo "ERROR: iconutil not found. Run:  xcode-select --install"
        exit 1
    }
    command -v sips >/dev/null 2>&1 || {
        echo "ERROR: sips not found (should be built into macOS)."
        exit 1
    }

    ICONSET="$SCRIPT_DIR/SunSnip.iconset"
    mkdir -p "$ICONSET"

    echo "Generating icon sizes for .icns ..."
    for size in 16 32 64 128 256 512; do
        sips -z $size $size "$SRC_ICON" --out "$ICONSET/icon_${size}x${size}.png"   >/dev/null
        sips -z $((size*2)) $((size*2)) "$SRC_ICON" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
    done

    iconutil -c icns "$ICONSET" -o "$SCRIPT_DIR/SunSnip.icns"
    rm -rf "$ICONSET"
    echo "Done: packaging/icons/SunSnip.icns"
fi

# ── Also generate .png on macOS for completeness ──────────────
if [ "$OS" = "Darwin" ]; then
    sips -z 512 512 "$SRC_ICON" --out "$SCRIPT_DIR/SunSnip.png" >/dev/null
    echo "Done: packaging/icons/SunSnip.png"
fi
