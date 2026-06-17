#!/usr/bin/env bash
# ============================================================
#  Ginj macOS build script
#  Replaces Install4j — uses only the JDK (jpackage) + Maven
#
#  Prerequisites:
#    - JDK 14+    (java, jpackage)
#    - Maven 3.6+ (mvn)
#    - Xcode Command Line Tools  (for codesigning — optional)
#      install with:  xcode-select --install
#
#  Output:  target/installer/Ginj-<version>.dmg
#
#  Note on code signing:
#    Without a signing identity the DMG will work but macOS
#    will show an "unidentified developer" warning on first run.
#    To sign:  export SIGN_IDENTITY="Developer ID Application: Your Name (XXXXXXXX)"
#              and uncomment the --mac-sign and --mac-signing-key-user-name
#              lines in pom.xml (or set them via env as shown below).
# ============================================================
set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

info()    { echo -e "${CYAN}──${NC} $*"; }
success() { echo -e "${GREEN}✔${NC}  $*"; }
warn()    { echo -e "${YELLOW}⚠${NC}  $*"; }
error()   { echo -e "${RED}✘${NC}  $*" >&2; exit 1; }

# ── Must run on macOS ─────────────────────────────────────────
[[ "$(uname)" == "Darwin" ]] || error "This script must run on macOS."

# ── Verify required tools ────────────────────────────────────
command -v java     >/dev/null 2>&1 || error "java not found. Install JDK 14+."
command -v jpackage >/dev/null 2>&1 || error "jpackage not found. Requires JDK 14+."
command -v mvn      >/dev/null 2>&1 || error "mvn not found. Install Maven 3.6+."

echo
info "Java version"
java -version
echo

# ── Check ffmpeg ──────────────────────────────────────────────
if [ ! -f "ffmpeg4.3.1/MacOS/ffmpeg" ]; then
    warn "ffmpeg4.3.1/MacOS/ffmpeg not found."
    warn "Video capture will not be available in this build."
    warn "Download a static ffmpeg 4.3.x macOS binary and place it at:"
    warn "ffmpeg4.3.1/MacOS/ffmpeg"
    echo
fi

# ── Check icon ────────────────────────────────────────────────
if [ ! -f "packaging/icons/SunSnip.icns" ]; then
    warn "packaging/icons/SunSnip.icns not found."
    warn "Run  bash packaging/icons/generate-icons.sh  first"
    warn "or create a SunSnip.icns via iconutil and place it in packaging/icons/"
    echo
fi

# ── Step 1: Build fat jar ─────────────────────────────────────
info "Step 1: Building SunSnip.jar"
mvn clean package -q || error "Maven build failed."
success "target/SunSnip.jar built"

# ── Step 2: Build .dmg ───────────────────────────────────────
echo
info "Step 2: Building macOS installer (.dmg)"
mvn verify -P package-macos -q || error "jpackage build failed."

echo
echo -e "${BOLD}══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  BUILD SUCCESSFUL${NC}"
echo -e "  Installer: ${BOLD}target/installer/Ginj-${NC}"
echo -e "${BOLD}══════════════════════════════════════════════════════════${NC}"
echo

DMG=$(ls target/installer/*.dmg 2>/dev/null | head -1)
if [ -n "$DMG" ]; then
    echo "To test:  open $DMG"
fi

# ── Code signing hint ─────────────────────────────────────────
if [ -z "${SIGN_IDENTITY}" ]; then
    echo
    warn "Not code-signed. Set SIGN_IDENTITY env var and re-run to sign:"
    warn "  export SIGN_IDENTITY=\"Developer ID Application: Your Name (XXXXXXXX)\""
fi
