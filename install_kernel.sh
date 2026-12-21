#!/bin/bash
set -euo pipefail

# Thin wrapper for pure .deb installation on Phicomm N1
# Installs n1-boot-extlinux, n1-firmware-brcm, linux-image, and linux-headers packages via apt.

TARGET_DIR="${1:-.}"
if [[ ! -d "$TARGET_DIR" ]]; then
    echo "ERROR: Directory does not exist: $TARGET_DIR" >&2
    exit 1
fi

cd "$TARGET_DIR"

shopt -s nullglob
DEBS=(./n1-boot-extlinux_*.deb ./n1-firmware-brcm_*.deb ./linux-image-*.deb ./linux-headers-*.deb)
shopt -u nullglob

# Exclude -dbg packages if present
FILTERED_DEBS=()
for d in "${DEBS[@]}"; do
    [[ "$d" == *-dbg_* ]] && continue
    FILTERED_DEBS+=("$d")
done

if (( ${#FILTERED_DEBS[@]} == 0 )); then
    echo "ERROR: No kernel .deb packages found in $(pwd)" >&2
    exit 1
fi

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: Please run with sudo" >&2
    exit 1
fi

echo "Installing packages: ${FILTERED_DEBS[*]}"
apt-get install -y "${FILTERED_DEBS[@]}"
sync
echo "Installation completed. Reboot to boot the new kernel."
