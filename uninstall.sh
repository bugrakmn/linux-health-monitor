#!/usr/bin/env bash
#
# uninstall.sh — linux-health-monitor'ı sistemden kaldırır
#
# install.sh'in yaptıklarının tam tersini yapar:
#   1. /usr/local/bin/health-check sembolik linkini siler
#   2. /opt/linux-health-monitor dizinini siler
#
# Kullanım:
#   sudo ./uninstall.sh
#
set -euo pipefail

INSTALL_DIR="/opt/linux-health-monitor"
BIN_LINK="/usr/local/bin/health-check"

if [[ $EUID -ne 0 ]]; then
    echo "Bu script root yetkisi gerektirir. 'sudo ./uninstall.sh' ile çalıştır." >&2
    exit 1
fi

if [[ -L "${BIN_LINK}" || -f "${BIN_LINK}" ]]; then
    echo "==> ${BIN_LINK} kaldırılıyor..."
    rm -f "${BIN_LINK}"
else
    echo "==> ${BIN_LINK} zaten yok, atlanıyor."
fi

if [[ -d "${INSTALL_DIR}" ]]; then
    echo "==> ${INSTALL_DIR} kaldırılıyor..."
    rm -rf "${INSTALL_DIR}"
else
    echo "==> ${INSTALL_DIR} zaten yok, atlanıyor."
fi

echo "==> Kaldırma tamamlandı."
