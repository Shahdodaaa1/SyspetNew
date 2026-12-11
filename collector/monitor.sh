#!/bin/bash

# SysPet - Lumi
# Automatic system monitoring

export LC_ALL=C

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1

# Prevent multiple monitor instances
exec 9>"$SCRIPT_DIR/monitor.lock" || exit 1

if ! flock -n 9; then
    echo "Could not acquire monitor lock."
    exit 1
fi

INTERVAL=5

# Alert thresholds
CPU_LIMIT=70
MEMORY_LIMIT=80
DISK_LIMIT=20
LOAD_LIMIT=8.0
ZOMBIE_LIMIT=1

HISTORY="$SCRIPT_DIR/history.csv"
ALERTS="$SCRIPT_DIR/alerts.log"

# Display and save alerts
send_alert() {
    local message="$1"
    local alert_time

    alert_time=$(date '+%Y-%m-%d %H:%M:%S')

    echo "ALERT: $message"

    if ! echo "$alert_time | $message" >> "$ALERTS"; then
        echo "Error: Could not save alert." >&2
        return 1
    fi
}

# Remember active warnings
declare -A ACTIVE

# Alert only when a problem starts
update_alert() {
    local key="$1"
    local is_bad="$2"
    local message="$3"

    if [[ "$is_bad" == "1" ]]; then
        if [[ "${ACTIVE[$key]:-0}" != "1" ]]; then
            if send_alert "$message"; then
                ACTIVE[$key]=1
            fi
        fi
    else
        unset "ACTIVE[$key]"
    fi
}

# Check system readings against thresholds
check_thresholds() {
    local timestamp cpu memory disk load rx tx zombies
    local row value

    row=$(tail -n 1 "$HISTORY") || return 1

    # Check CSV format
    if ! awk -F',' 'NF != 8 {exit 1}' <<< "$row"; then
        echo "Warning: Invalid CSV format." >&2
        return 1
    fi

    IFS=',' read -r timestamp cpu memory disk load rx tx zombies <<< "$row"

    # Validate the latest reading
    if [[ ! "$timestamp" =~ ^[0-9]+$ ]] ||
       [[ -z "$cpu" || -z "$memory" || -z "$disk" ||
          -z "$load" || -z "$rx" || -z "$tx" || -z "$zombies" ]]; then
        echo "Warning: Invalid CSV reading." >&2
        return 1
    fi

    # Validate percentage values
    for value in "$cpu" "$memory" "$disk"; do
        if [[ "$value" != "NA" ]]; then
            if ! [[ "$value" =~ ^[0-9]+(\.[0-9]+)?$ ]] ||
               ! awk -v x="$value" 'BEGIN {exit !(x >= 0 && x <= 100)}'; then
                echo "Warning: Invalid percentage." >&2
                return 1
            fi
        fi
    done

    # CPU warning
    if [[ "$cpu" != "NA" ]]; then
        update_alert cpu \
            "$(awk -v x="$cpu" -v l="$CPU_LIMIT" 'BEGIN {print (x >= l)}')" \
            "Tired: CPU usage is $cpu%"
    fi

    # Load average warning
    if [[ "$load" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
        update_alert load \
            "$(awk -v x="$load" -v l="$LOAD_LIMIT" 'BEGIN {print (x >= l)}')" \
            "Tired: WSL load average is $load"
    fi

    # Memory warning
    if [[ "$memory" != "NA" ]]; then
        update_alert memory \
            "$(awk -v x="$memory" -v l="$MEMORY_LIMIT" 'BEGIN {print (x >= l)}')" \
            "Warning: Memory usage is $memory%"
    fi

    # Disk warning
    if [[ "$disk" != "NA" ]]; then
        update_alert disk \
            "$(awk -v x="$disk" -v l="$DISK_LIMIT" 'BEGIN {print (x <= l)}')" \
            "Hungry: Disk free space is $disk%"
    fi

    # Zombie process warning
    if [[ "$zombies" =~ ^[0-9]+$ ]]; then
        update_alert zombies \
            "$(( 10#$zombies >= ZOMBIE_LIMIT ))" \
            "Feverish: $zombies zombie processes detected"
    fi
}

# Start automatic monitoring
echo "===== Lumi Automatic Monitor ====="
echo "Waiting $INTERVAL seconds between readings."
echo "Press Ctrl+C to stop."

while true; do
    echo
    echo "--------------------------------"

    if bash "$SCRIPT_DIR/system_info.sh"; then
        check_thresholds
    else
        echo "Warning: System collection failed." >&2
    fi

    sleep "$INTERVAL"
done
