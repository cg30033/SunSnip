#!/usr/bin/env bash
# ============================================================
#  Ginj Linux build script
#  Replaces Install4j — uses only the JDK (jpackage) + Maven
#
#  Prerequisites:
#    - JDK 14+   (java, jpackage)
#    - Maven 3.6+ (mvn)
#    - dpkg-deb  (for .deb — usually pre-installed on Debian/Ubuntu)
#      For RPM:  change <type>DEB</type> to <type>RPM</type> in pom.xml
#                and install rpm-build package
#
#  Output:  target/installer/ginj_<version>_amd64.deb
# ============================================================
set -e

# ── Colours ──────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

info()    { echo -e "${CYAN}──${NC} $*"; }
success() { echo -e "${GREEN}✔${NC}  $*"; }
warn()    { echo -e "${YELLOW}⚠${NC}  $*"; }
error()   { echo -e "${RED}✘${NC}  $*" >&2; exit 1; }

# ── Verify required tools ────────────────────────────────────
command -v java     >/dev/null 2>&1 || error "java not found. Install JDK 14+."
command -v jpackage >/dev/null 2>&1 || error "jpackage not found. Requires JDK 14+."
command -v mvn      >/dev/null 2>&1 || error "mvn not found. Install Maven 3.6+."

echo
info "Java version"
java -version
echo

# ── Check ffmpeg ──────────────────────────────────────────────
if [ ! -f "ffmpeg4.3.1/linux_amd64/ffmpeg" ]; then
    warn "ffmpeg4.3.1/linux_amd64/ffmpeg not found."
    warn "Video capture will not be available in this build."
    warn "Download ffmpeg 4.3.1 static build for Linux (amd64)"
    warn "and place the binary at: ffmpeg4.3.1/linux_amd64/ffmpeg"
    echo
fi

# ── Check icon ────────────────────────────────────────────────
if [ ! -f "packaging/icons/SunSnip.png" ]; then
    warn "packaging/icons/SunSnip.png not found."
    warn "Run  bash packaging/icons/generate-icons.sh  first"
    warn "or copy a 512x512 PNG to packaging/icons/SunSnip.png"
    echo
fi

# ── Step 1: Compile and build fat jar ────────────────────────
info "Step 1: Building SunSnip.jar"
mvn clean package -q || error "Maven build failed."
success "target/SunSnip.jar built"

# ── Step 2: Build .deb installer ─────────────────────────────
echo
info "Step 2: Building Linux installer (.deb)"
mvn verify -P package-linux -q || error "jpackage build failed."

echo
echo -e "${BOLD}══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  BUILD SUCCESSFUL${NC}"
echo -e "  Installer: ${BOLD}target/installer/$(ls target/installer/ 2>/dev/null | head -1)${NC}"
echo -e "${BOLD}══════════════════════════════════════════════════════════${NC}"
echo

# ── Show install command hint ─────────────────────────────────
DEB_FILE=$(ls target/installer/*.deb 2>/dev/null | head -1)
if [ -n "$DEB_FILE" ]; then
    echo "To install:  sudo dpkg -i $DEB_FILE"
    echo "To remove:   sudo dpkg -r ginj"
fi
