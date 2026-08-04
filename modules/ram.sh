#!/usr/bin/env bash
# modules/ram.sh — RAM kullanım kontrolü
#
#   RAM_WARN_THRESHOLD=80 RAM_CRIT_THRESHOLD=90 ./bin/health-check.sh

check_ram() {
    local warn_threshold="${RAM_WARN_THRESHOLD:-80}"
    local crit_threshold="${RAM_CRIT_THRESHOLD:-90}"
    local total used usage_pct status="OK"

    read -r total used <<< "$(free -m | awk '/^Mem:/ {print $2, $3}')"
    usage_pct=$(awk -v u="$used" -v t="$total" 'BEGIN { printf "%.0f", (u/t)*100 }')

    if (( usage_pct >= crit_threshold )); then
        status="CRIT"
    elif (( usage_pct >= warn_threshold )); then
        status="WARN"
    fi

    echo "RAM|${status}|${usage_pct}|used=${used}MB,total=${total}MB"
}
