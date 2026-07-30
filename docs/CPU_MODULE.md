# CPU Module

lscpu
cat /proc/cpuinfo
top
uptime
cat /proc/loadavg
nproc

## Purpose

Display CPU information and current usage.


## Information to Collect

- CPU Model
- CPU Vendor
- CPU Architecture
- CPU Cores
- CPU Threads
- CPU Usage
- Load Average
- CPU Temperature

## Linux Commands

- lscpu
- nproc
- cat /proc/loadavg
- cat /proc/stat

## Data Sources

- /proc
- /sys

## Output Format

Terminal
JSON
HTML

## Warning Thresholds

Warning : 80%

Critical : 90%

