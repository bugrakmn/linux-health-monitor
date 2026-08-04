#!/usr/bin/env bash
# modules/uptime.sh — Uptime bilgisi
#
# Diğerlerinden farklı olarak alarm eşiği yok; sadece bilgi amaçlı (INFO).

check_uptime() {
    local uptime_str
    uptime_str=$(uptime -p 2>/dev/null || uptime)
    echo "UPTIME|INFO|0|${uptime_str}"
}
