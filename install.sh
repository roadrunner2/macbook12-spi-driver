#!/bin/bash
# Install the applespi DKMS package (applespi, apple-ibridge, apple-ib-tb,
# apple-ib-als) for the running kernel. Rebuilds automatically on future
# kernel upgrades via DKMS AUTOINSTALL.
#
# Usage: sudo ./install.sh
# Then reboot: the iBridge stack must not be live-reloaded.
set -euo pipefail

PKG=applespi
VER=1.0.0
DEST=/usr/src/$PKG-$VER

[ "$(id -u)" = 0 ] || { echo "run as root: sudo ./install.sh" >&2; exit 1; }
command -v dkms >/dev/null || { echo "dkms not installed" >&2; exit 1; }
SRC=$(cd "$(dirname "$0")" && pwd)

# Stage a clean copy (no build artifacts) for DKMS.
rm -rf "$DEST"
mkdir -p "$DEST"
tar -C "$SRC" \
	--exclude=.git --exclude='*.ko' --exclude='*.o' --exclude='*.mod*?' \
	--exclude='.*.cmd' --exclude='*.tar.gz' --exclude='*.pkg.tar.zst' \
	--exclude=Module.symvers --exclude=modules.order \
	-cf - . | tar -C "$DEST" -xf -

# dkms install is a no-op on an already-installed tree, so remove first.
if dkms status -m "$PKG" -v "$VER" 2>/dev/null | grep -q installed; then
	dkms remove -m "$PKG" -v "$VER" --all
fi
dkms install -m "$PKG" -v "$VER"

echo
echo "Installed: $(dkms status -m $PKG -v $VER)"
echo "Reboot now (sudo reboot). Do not insmod/rmmod the iBridge modules:"
echo "partial reloads leave duplicate sysfs state. After reboot, the"
echo "Touch Bar should light and 'lsusb' should show 05ac:8600 (iBridge)."
