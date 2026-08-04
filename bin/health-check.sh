#!/usr/bin/env bash
#
# bin/health-check.sh — Linux sunucu sağlık kontrol aracı
#
# Kullanım:
#   ./bin/health-check.sh                 # renkli terminal raporu
#   ./bin/health-check.sh --json           # JSON çıktısı (başka araçlara aktarmak için)
#   ./bin/health-check.sh --log /var/log/health-check.log   # ayrıca log dosyasına yaz
#   ./bin/health-check.sh --quiet          # sadece exit code için, ekrana yazma
#
# Cron örneği (her 15 dakikada bir çalıştır, sadece hata varsa log tut):
#   */15 * * * * /opt/linux-health-monitor/bin/health-check.sh --log /var/log/health-check.log --quiet
#
# Çıkış kodları (otomasyona bağlamak için):
#   0 = Her şey OK
#   1 = En az bir WARN var
#   2 = En az bir CRIT var
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
MODULES_DIR="${PROJECT_ROOT}/modules"

# shellcheck source=/dev/null
source "${MODULES_DIR}/disk.sh"
# shellcheck source=/dev/null
source "${MODULES_DIR}/cpu.sh"
# shellcheck source=/dev/null
source "${MODULES_DIR}/ram.sh"
# shellcheck source=/dev/null
source "${MODULES_DIR}/uptime.sh"

JSON_OUTPUT=false
LOG_FILE=""
QUIET=false

usage() {
    cat <<EOF
Kullanım: $(basename "$0") [--json] [--log <dosya>] [--quiet]

  --json          Çıktıyı JSON formatında ver
  --log <dosya>   Sonucu belirtilen dosyaya da ekle (append)
  --quiet         Terminale yazma, sadece exit code döndür
  -h, --help      Bu yardım mesajını göster
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --json) JSON_OUTPUT=true; shift ;;
        --log) LOG_FILE="${2:?--log için dosya yolu gerekli}"; shift 2 ;;
        --quiet) QUIET=true; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Bilinmeyen argüman: $1" >&2; usage >&2; exit 64 ;;
    esac
done

RESULTS=(
    "$(check_disk)"
    "$(check_cpu)"
    "$(check_ram)"
    "$(check_uptime)"
)

EXIT_CODE=0

color_for_status() {
    case "$1" in
        OK)   printf '\033[32mOK\033[0m' ;;
        WARN) printf '\033[33mWARN\033[0m' ;;
        CRIT) printf '\033[31mCRIT\033[0m' ;;
        *)    printf '%s' "$1" ;;
    esac
}

update_exit_code() {
    local status="$1"
    [[ "$status" == "WARN" && $EXIT_CODE -lt 1 ]] && EXIT_CODE=1
    [[ "$status" == "CRIT" ]] && EXIT_CODE=2
    return 0
}

if $JSON_OUTPUT; then
    json="{\"timestamp\":\"$(date -Iseconds)\",\"checks\":["
    first=true
    for r in "${RESULTS[@]}"; do
        IFS='|' read -r name status value details <<< "$r"
        $first || json+=","
        first=false
        json+="{\"name\":\"${name}\",\"status\":\"${status}\",\"value\":\"${value}\",\"details\":\"${details}\"}"
        update_exit_code "$status"
    done
    json+="]}"
    $QUIET || echo "$json"
else
    $QUIET || echo "=== Sunucu Sağlık Raporu — $(date '+%Y-%m-%d %H:%M:%S') ==="
    for r in "${RESULTS[@]}"; do
        IFS='|' read -r name status value details <<< "$r"
        if ! $QUIET; then
            printf "%-8s [%s] %s%% — %s\n" "$name" "$(color_for_status "$status")" "$value" "$details"
        fi
        update_exit_code "$status"
    done
fi

if [[ -n "$LOG_FILE" ]]; then
    {
        echo "$(date -Iseconds) exit_code=${EXIT_CODE}"
        for r in "${RESULTS[@]}"; do echo "  $r"; done
    } >> "$LOG_FILE"
fi

exit "$EXIT_CODE"
