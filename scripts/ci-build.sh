#!/usr/bin/env bash
# Runs INSIDE an Arch Linux container (started by the GitHub workflow).
# Builds the tackintosh ISO into ./out
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$REPO/out"
mkdir -p "$OUT"
export REPORT="$OUT/build-report.txt"
: > "$REPORT"
log() { echo "[tackintosh] $*" | tee -a "$REPORT"; }

log "Preparing the build container"
pacman-key --init
pacman-key --populate archlinux
sed -i 's/^CheckSpace/#CheckSpace/' /etc/pacman.conf
pacman -Syu --noconfirm --needed archiso git sassc glib2 gtk3 libxml2 imagemagick which sudo base-devel
# A normal user for building themes and packages (they refuse to run as root).
id builder >/dev/null 2>&1 || useradd -m builder
printf 'builder ALL=(ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/builder
chmod 440 /etc/sudoers.d/builder
pacman -Fy --noconfirm >/dev/null 2>&1 || pacman -Fy

PROFILE="$REPO/build/profile"
rm -rf "$REPO/build"
mkdir -p "$REPO/build"
# Start from Arch's own official live-ISO profile so boot menus always match the archiso version.
cp -r /usr/share/archiso/configs/releng "$PROFILE"
sed -i 's/^CheckSpace/#CheckSpace/' "$PROFILE/pacman.conf"

# The installer (Calamares) is not in Arch's normal repositories, so build it from the AUR.
# If that fails, the ISO is still built, just without the installer.
mkdir -p "$OUT/logs"
log "Building the installer (Calamares) from the AUR"
if bash "$REPO/scripts/build-calamares.sh" "$REPO/build/localrepo" > "$OUT/logs/calamares-build.log" 2>&1; then
    log "Installer package built"
else
    {
        echo "[tackintosh] WARNING: the installer could not be built. Last 40 lines of its log:"
        tail -n 40 "$OUT/logs/calamares-build.log"
    } | tee -a "$REPORT"
    rm -rf "$REPO/build/localrepo"
fi

bash "$REPO/scripts/prepare.sh" "$PROFILE"

log "Building the ISO - this is the long part (20-40 minutes)"
mkdir -p "$OUT/logs"
if ! mkarchiso -v -w /tmp/archiso-work -o "$OUT" "$PROFILE" 2>&1 | tee "$OUT/logs/mkarchiso.log"; then
    {
        echo "[tackintosh] ERROR: mkarchiso failed. Last 60 lines of its output:"
        tail -n 60 "$OUT/logs/mkarchiso.log"
    } >> "$REPORT"
    chmod -R a+rX "$OUT"
    exit 1
fi

# Report which global themes System Settings will list (a theme is listed when it has
# a "defaults" or a "layouts" part). Only the two tackintosh themes should be listed.
LF="/tmp/archiso-work/x86_64/airootfs/usr/share/plasma/look-and-feel"
if [ -d "$LF" ]; then
    log "Global themes inside the ISO:"
    for d in "$LF"/*/; do
        n="$(basename "$d")"
        if [ -e "$d/contents/defaults" ] || [ -e "$d/contents/layouts" ]; then
            case "$n" in
                org.tackintosh.*) log "  listed in Settings: $n" ;;
                *)                echo "[tackintosh] WARNING: stock theme still listed in Settings: $n" | tee -a "$REPORT" ;;
            esac
        else
            log "  hidden: $n"
        fi
    done
fi

# Check that the installer made it into the ISO.
AF="/tmp/archiso-work/x86_64/airootfs"
if [ -x "$AF/usr/bin/calamares" ] && [ -f "$AF/usr/share/tackintosh/calamares/settings.conf" ]; then
    log "Installer: calamares is in the ISO"
else
    echo "[tackintosh] WARNING: no installer in this ISO (live-only image)" | tee -a "$REPORT"
fi

chmod -R a+rX "$OUT"
log "Done:"
ls -lh "$OUT"/*.iso | tee -a "$REPORT"
