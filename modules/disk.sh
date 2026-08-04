#!/usr/bin/env bash
# modules/disk.sh — Disk kullanım kontrolü
#
# Tüm gerçek (tmpfs/devtmpfs hariç) bağlı dosya sistemlerini tarar,
# en yüksek kullanım yüzdesini ve eşiklere göre durumu döner.
#
# Ortam değişkenleriyle eşikleri özelleştirebilirsin:
#   DISK_WARN_THRESHOLD=80 DISK_CRIT_THRESHOLD=90 ./bin/health-check.sh

check_disk() {
    local warn_threshold="${DISK_WARN_THRESHOLD:-80}"
    local crit_threshold="${DISK_CRIT_THRESHOLD:-90}"
    local status="OK"
    local worst_usage=0
    local details=""

    while read -r usage mount; do
        [[ "$usage" =~ ^[0-9]+$ ]] || continue

        if (( usage > worst_usage )); then
            worst_usage=$usage
        fi

        details+="${mount}:${usage}%;"

        if (( usage >= crit_threshold )); then
            status="CRIT"
        elif (( usage >= warn_threshold )) && [[ "$status" != "CRIT" ]]; then
            status="WARN"
        fi
    done < <(df -h -x tmpfs -x devtmpfs --output=pcent,target | tail -n +2 | tr -d '%')

    echo "DISK|${status}|${worst_usage}|${details}"
}
