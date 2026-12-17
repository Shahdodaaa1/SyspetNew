#!/bin/bash

export LC_ALL=C

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1

HISTORY="$DIR/history.csv"
ALERTS="$DIR/alerts.log"

# Monitoring interval
INTERVAL=5

# Alert thresholds
CPU_LIMIT=70
MEMORY_LIMIT=80
DISK_LIMIT=20
LOAD_LIMIT=8
ZOMBIE_LIMIT=3
TEMP_LIMIT=70

# Prevent duplicate monitors
exec 9>"$DIR/monitor.lock" || exit 1

if ! flock -n 9; then
    echo "Monitor is already running."
    exit 1
fi

touch "$ALERTS" || exit 1

declare -A ACTIVE

# Write alerts to screen and file
send_alert() {
    local message="$1"
    local timestamp

    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    printf '%s | %s\n' "$timestamp" "$message" \
        >> "$ALERTS" || return 1

    echo "ALERT: $message"
}

# Compare numeric readings with thresholds
compare() {
    awk -v x="$1" -v limit="$2" -v op="$3" '
    BEGIN {
        if(x !~ /^-?[0-9]+(\.[0-9]+)?$/)
            print "NA"
        else if(op=="high")
            print (x>=limit)
        else if(op=="low")
            print (x<=limit)
    }'
}

# Alert only when a condition becomes active
update_alert() {
    local key="$1"
    local condition="$2"
    local message="$3"

    case "$condition" in
        1)
            if [[ "${ACTIVE[$key]:-0}" != "1" ]]; then
                if send_alert "$message"; then
                    ACTIVE[$key]=1
                fi
            fi
            ;;
        0)
            if [[ "${ACTIVE[$key]:-0}" == "1" ]]; then
                if send_alert "Recovery: $key returned to normal"; then
                    unset "ACTIVE[$key]"
                fi
            fi
            ;;
    esac
}

# Read the latest real system measurements
check_thresholds() {
    local row timestamp cpu memory disk load rx tx zombies temperature

    row=$(tail -n 1 "$HISTORY") || return 1

    if ! awk -F',' 'NF!=9 {exit 1}' <<< "$row"; then
        echo "Warning: Invalid CSV row."
        return 1
    fi

    IFS=',' read -r timestamp cpu memory disk load rx tx zombies temperature <<< "$row"

    update_alert cpu \
        "$(compare "$cpu" "$CPU_LIMIT" high)" \
        "Tired: CPU usage is $cpu%"

    update_alert load \
        "$(compare "$load" "$LOAD_LIMIT" high)" \
        "Tired: Load average is $load"

    update_alert memory \
        "$(compare "$memory" "$MEMORY_LIMIT" high)" \
        "Warning: Memory usage is $memory%"

    update_alert disk \
        "$(compare "$disk" "$DISK_LIMIT" low)" \
        "Hungry: Disk free space is $disk%"

    update_alert zombies \
        "$(compare "$zombies" "$ZOMBIE_LIMIT" high)" \
        "Warning: $zombies zombie processes detected"

    if [[ "$temperature" == "NA" ]]; then
        update_alert feverish \
            "$(compare "$zombies" "$ZOMBIE_LIMIT" high)" \
            "Feverish: $zombies zombie processes detected (CPU temperature unavailable)"
    else
        update_alert feverish \
            "$(compare "$temperature" "$TEMP_LIMIT" high)" \
            "Feverish: CPU temperature is $temperature C"
    fi
}

# Start continuous monitoring
echo "===== Lumi Automatic Monitor ====="
echo "Username: $(whoami)"
echo "Hostname: $(hostname)"
echo "Collection interval: $INTERVAL seconds"
echo "Press Ctrl+C to stop."

while true; do
    start=$SECONDS

    echo
    echo "----------------------------------------"

    if bash "$DIR/system_info.sh" 9>&-; then
        check_thresholds
    else
        echo "Warning: Collection failed."
    fi

    elapsed=$((SECONDS-start))
    remaining=$((INTERVAL-elapsed))

    if (( remaining > 0 )); then
        sleep "$remaining" 9>&-
    fi
done
