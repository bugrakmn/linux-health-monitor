#!/usr/bin/env bash
#
# install.sh — linux-health-monitor'ı sisteme kurar
#
# Ne yapar:
#   1. Proje dosyalarını /opt/linux-health-monitor altına kopyalar
#   2. /usr/local/bin/health-check adında bir sembolik link oluşturur
#      (böylece PATH'te olduğu için her yerden "health-check" komutuyla çalıştırılabilir)
#
# Kullanım:
#   sudo ./install.sh
#
set -euo pipefail

INSTALL_DIR="/opt/linux-health-monitor"
BIN_LINK="/usr/local/bin/health-check"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -ne 0 ]]; then
    echo "Bu script root yetkisi gerektirir. 'sudo ./install.sh' ile çalıştır." >&2
    exit 1
fi

echo "==> Dosyalar ${INSTALL_DIR} altına kopyalanıyor..."
mkdir -p "${INSTALL_DIR}"
cp -r "${SCRIPT_DIR}/bin" "${SCRIPT_DIR}/modules" "${INSTALL_DIR}/"
chmod +x "${INSTALL_DIR}/bin/health-check.sh" "${INSTALL_DIR}"/modules/*.sh

echo "==> ${BIN_LINK} sembolik linki oluşturuluyor..."
ln -sf "${INSTALL_DIR}/bin/health-check.sh" "${BIN_LINK}"

echo "==> Kurulum tamamlandı."
echo ""
echo "Test etmek için:"
echo "  health-check"
echo ""
echo "Kaldırmak için:"
echo "  sudo ${SCRIPT_DIR}/uninstall.sh"
