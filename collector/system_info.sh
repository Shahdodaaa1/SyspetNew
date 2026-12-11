#!/bin/bash
set -o pipefail
export LC_ALL=C
# SysPet - Lumi
# Collect real system readings

timestamp=$(date +%s) || exit 1

echo "===== Lumi System Info ====="
echo "Date: $(date)"
echo "Timestamp: $timestamp"

# CPU usage from Windows

cpu=$(powershell.exe -NoProfile -Command "(Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -ErrorAction Stop | Where-Object Name -eq '_Total').PercentProcessorTime" | tr -d '\r') || cpu="NA"
if [[ "$cpu" =~ ^[0-9]+$ ]] && [ "$cpu" -le 100 ]; then
    echo "CPU Usage: $cpu%"
else
    cpu="NA"
    echo "CPU Usage: NA"
fi
# Memory storage from windows
memory=$(powershell.exe -NoProfile -Command '$os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop; [math]::Round((1 - $os.FreePhysicalMemory / $os.TotalVisibleMemorySize) * 100, 2)' | tr -d '\r') || memory="NA"

if [[ "$memory" =~ ^[0-9]+(\.[0-9]+)?$ ]] && awk -v m="$memory" 'BEGIN {exit !(m >= 0 && m <= 100)}'; then
    echo "Memory Usage: $memory%"
else
    memory="NA"
    echo "Memory Usage: NA"
fi
# Disk free space from Windows
disk=$(powershell.exe -NoProfile -Command '$disk = Get-CimInstance Win32_LogicalDisk -ErrorAction Stop | Where-Object DeviceID -eq "C:"; [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 2)' | tr -d '\r') || disk="NA"
if [[ "$disk" =~ ^[0-9]+(\.[0-9]+)?$ ]] && awk -v d="$disk" 'BEGIN {exit !(d >= 0 && d <= 100)}'; then
    echo "Disk Free: $disk%"
else
    disk="NA"
    echo "Disk Free: NA"
fi
# Load average from WSL
load=$(awk '{print $1}' /proc/loadavg) || load="NA"

if [[ "$load" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "Load Average: $load"
else
    load="NA"
    echo "Load Average: NA"
fi
# Network statistics from Windows
network=$(powershell.exe -NoProfile -Command '
$adapters = Get-NetAdapter -Physical -ErrorAction Stop |
    Where-Object Status -eq "Up"

if ($adapters) {
    $stats = $adapters | Get-NetAdapterStatistics -ErrorAction Stop
    $rx = ($stats | Measure-Object ReceivedBytes -Sum).Sum
    $tx = ($stats | Measure-Object SentBytes -Sum).Sum
    "$rx,$tx"
}' | tr -d '\r') || network="NA"

if [[ "$network" =~ ^[0-9]+,[0-9]+$ ]]; then
    rx=${network%,*}
    tx=${network#*,}
else
    rx="NA"
    tx="NA"
fi

echo "Network Received: $rx bytes"
echo "Network Sent: $tx bytes"
# Zombie processes from WSL
zombies=$(set -o pipefail; ps -eo stat= | awk '$1 ~ /^Z/ {count++} END {print count+0}') || zombies="NA"

if [[ "$zombies" =~ ^[0-9]+$ ]]; then
    echo "Zombie Processes: $zombies"
else
    zombies="NA"
    echo "Zombie Processes: NA"
fi

# Save readings to CSV
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1
history="$SCRIPT_DIR/history.csv"

if [ ! -s "$history" ]; then
    echo "timestamp,cpu_percent,memory_percent,disk_free_percent,load_1m,network_rx_bytes,network_tx_bytes,zombie_count" > "$history" || exit 1
fi
if echo "$timestamp,$cpu,$memory,$disk,$load,$rx,$tx,$zombies" >> "$history"; then
    echo "Reading saved to history.csv"
else
    echo "Error: Could not save reading" >&2
    exit 1
fi
