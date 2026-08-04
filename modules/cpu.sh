#!/usr/bin/env bash
# modules/cpu.sh — CPU yük kontrolü
#
# 1 dakikalık load average'ı çekirdek sayısına normalize ederek
# yaklaşık bir "kullanım yüzdesi" üretir. load1 == cores ise %100 sayılır.
#
#   CPU_WARN_THRESHOLD=70 CPU_CRIT_THRESHOLD=90 ./bin/health-check.sh

check_cpu() {
    local warn_threshold="${CPU_WARN_THRESHOLD:-70}"
    local crit_threshold="${CPU_CRIT_THRESHOLD:-90}"
    local cores load1 load_pct status="OK"

    cores=$(nproc)
    load1=$(awk '{print $1}' /proc/loadavg)
    load_pct=$(awk -v l="$load1" -v c="$cores" 'BEGIN { printf "%.0f", (l/c)*100 }')

    if (( load_pct >= crit_threshold )); then
        status="CRIT"
    elif (( load_pct >= warn_threshold )); then
        status="WARN"
    fi

    echo "CPU|${status}|${load_pct}|load1=${load1},cores=${cores}"
}
