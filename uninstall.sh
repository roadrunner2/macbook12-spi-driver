#!/bin/bash
# Remove the applespi DKMS package and its source tree. The in-tree
# applespi module (archived by DKMS at install time) is restored
# automatically. Reboot afterwards to unload the DKMS modules.
#
# Usage: sudo ./uninstall.sh
set -euo pipefail

PKG=applespi
VER=1.0.0

[ "$(id -u)" = 0 ] || { echo "run as root: sudo ./uninstall.sh" >&2; exit 1; }
command -v dkms >/dev/null || { echo "dkms not installed" >&2; exit 1; }

if dkms status -m "$PKG" -v "$VER" 2>/dev/null | grep -q installed; then
	dkms remove -m "$PKG" -v "$VER" --all
else
	echo "not installed for any kernel; skipping dkms remove"
fi
rm -rf "/usr/src/$PKG-$VER"

echo
echo "Removed. Reboot (sudo reboot) to unload the modules."
