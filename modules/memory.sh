#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

show_total_memory() {
    echo "Total Memory: $(free -h | awk '/Mem:/ {print $2}')"
}

show_used_memory() {
    :
}

show_free_memory() {
    :
}

show_available_memory() {
    :
}

show_swap_memory() {
    :
}

show_memory_usage() {
    :
}

show_memory_summary() {
    :
}

#Geçici test
show_total_memory
