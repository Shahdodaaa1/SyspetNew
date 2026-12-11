#!/bin/bash
set -o pipefail
export LC_ALL=C

# SysPet - Lumi
# Collect real system readings

timestamp=$(date +%s) || exit 1

echo "===== Lumi System Info ====="
echo "Date: $(date)"
echo "Timestamp: $timestamp"

# Collect Windows readings in one PowerShell call
windows_data=$(powershell.exe -NoProfile -NonInteractive -Command '
$ErrorActionPreference = "Stop"
[System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::InvariantCulture

$cpu = "NA"
$memory = "NA"
$disk = "NA"
$rx = "NA"
$tx = "NA"

# CPU usage
try {
    $processor = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor |
        Where-Object Name -eq "_Total"

    if ($null -ne $processor.PercentProcessorTime) {
        $cpu = $processor.PercentProcessorTime
    }
} catch {}

# Memory usage
try {
    $os = Get-CimInstance Win32_OperatingSystem

    if ($os.TotalVisibleMemorySize -gt 0 -and
        $null -ne $os.FreePhysicalMemory) {
        $memory = [math]::Round(
            (1 - $os.FreePhysicalMemory / $os.TotalVisibleMemorySize) * 100, 2
        )
    }
} catch {}

# Disk free space
try {
    $drive = Get-CimInstance Win32_LogicalDisk |
        Where-Object DeviceID -eq "C:"

    if ($drive.Size -gt 0 -and $null -ne $drive.FreeSpace) {
        $disk = [math]::Round(
            ($drive.FreeSpace / $drive.Size) * 100, 2
        )
    }
} catch {}

# Network statistics
try {
    $adapters = Get-NetAdapter -Physical |
        Where-Object Status -eq "Up"

    if ($adapters) {
        $stats = $adapters | Get-NetAdapterStatistics

        if ($stats) {
            $received = ($stats | Measure-Object ReceivedBytes -Sum).Sum
            $sent = ($stats | Measure-Object SentBytes -Sum).Sum

            if ($null -ne $received) {
                $rx = $received
            }

            if ($null -ne $sent) {
                $tx = $sent
            }
        }
    }
} catch {}

"$cpu,$memory,$disk,$rx,$tx"
' | tr -d '\r') || windows_data="NA,NA,NA,NA,NA"

# Separate Windows readings
if [[ "$windows_data" =~ ^[^,]+,[^,]+,[^,]+,[^,]+,[^,]+$ ]]; then
    IFS=',' read -r cpu memory disk rx tx <<< "$windows_data"
else
    cpu="NA"
    memory="NA"
    disk="NA"
    rx="NA"
    tx="NA"
fi

# Validate percentage readings
validate_percent() {
    local value="$1"

    if [[ "$value" =~ ^[0-9]+(\.[0-9]+)?$ ]] &&
       awk -v x="$value" 'BEGIN {exit !(x >= 0 && x <= 100)}'; then
        echo "$value"
    else
        echo "NA"
    fi
}

cpu=$(validate_percent "$cpu")
memory=$(validate_percent "$memory")
disk=$(validate_percent "$disk")

# Display percentage readings
show_percent() {
    if [[ "$2" == "NA" ]]; then
        echo "$1: NA"
    else
        echo "$1: $2%"
    fi
}

show_percent "CPU Usage" "$cpu"
show_percent "Memory Usage" "$memory"
show_percent "Disk Free" "$disk"
# Load average from WSL
load=$(awk '{print $1}' /proc/loadavg) || load="NA"

if ! [[ "$load" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    load="NA"
fi

echo "Load Average: $load"

# Validate network statistics
if ! [[ "$rx" =~ ^[0-9]+$ ]]; then
    rx="NA"
fi

if ! [[ "$tx" =~ ^[0-9]+$ ]]; then
    tx="NA"
fi

echo "Network Received: $rx bytes"
echo "Network Sent: $tx bytes"

# Zombie processes from WSL
zombies=$(ps -eo stat= | awk '$1 ~ /^Z/ {count++} END {print count+0}') || zombies="NA"

if ! [[ "$zombies" =~ ^[0-9]+$ ]]; then
    zombies="NA"
fi

echo "Zombie Processes: $zombies"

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
