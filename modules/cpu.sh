#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

##
# Show CPU model
##
show_cpu_model() {
    echo "CPU Model : $(lscpu | awk -F: '/Model name/ {gsub(/^[ \t]+/, "", $2); print $2}')"
}

##
# Show CPU architecture
##
show_cpu_architecture() {
	:
}

##
# Show CPU cores
##
show_cpu_cores() {
	:
}

##
# Show CPU threads
##
show_cpu_threads() {
	:
}

##
# Show CPU usage
##
show_cpu_usage() {
	:
}

##
# Show load average
##
show_load_average() {
	:
}

##
# Show CPU summary
##
show_cpu_summary() {
	:
}
