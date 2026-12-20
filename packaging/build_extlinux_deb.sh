#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_SRC="${SCRIPT_DIR}/n1-boot-extlinux"
OUT_DIR="${1:-$(pwd)}"

PKG_NAME="$(awk -F': ' '/^Package:/ {print $2}' "${PKG_SRC}/DEBIAN/control")"
PKG_VER="$(awk -F': ' '/^Version:/ {print $2}' "${PKG_SRC}/DEBIAN/control")"
PKG_ARCH="$(awk -F': ' '/^Architecture:/ {print $2}' "${PKG_SRC}/DEBIAN/control")"
OUT_DEB="${OUT_DIR}/${PKG_NAME}_${PKG_VER}_${PKG_ARCH}.deb"

STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

cp -a "${PKG_SRC}/." "${STAGE_DIR}/"

# Enforce clean Debian permissions
find "${STAGE_DIR}" -type d -exec chmod 0755 {} +
chmod 0644 "${STAGE_DIR}/DEBIAN/control" "${STAGE_DIR}/DEBIAN/conffiles" "${STAGE_DIR}/etc/default/n1-extlinux"
chmod 0755 \
    "${STAGE_DIR}/DEBIAN/postinst" \
    "${STAGE_DIR}/DEBIAN/postrm" \
    "${STAGE_DIR}/usr/sbin/update-n1-extlinux" \
    "${STAGE_DIR}/etc/kernel/postinst.d/zz-n1-extlinux" \
    "${STAGE_DIR}/etc/kernel/postrm.d/zz-n1-extlinux" \
    "${STAGE_DIR}/etc/initramfs/post-update.d/zz-n1-extlinux"

dpkg-deb --root-owner-group --build "${STAGE_DIR}" "${OUT_DEB}"
echo "Built ${OUT_DEB}"
