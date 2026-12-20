#!/bin/bash

set -o pipefail
export LC_ALL=C

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1
HISTORY="$DIR/history.csv"

# 1. CPU usage
cpu_sample() {
    awk '/^cpu / {
        total=0
        for(i=2;i<=9;i++) total+=$i
        printf "%.0f %.0f\n",total,$5+$6
    }' /proc/stat
}

cpu="NA"

if read -r total1 idle1 < <(cpu_sample); then
    sleep 1

    if read -r total2 idle2 < <(cpu_sample); then
        cpu=$(awk -v t1="$total1" -v t2="$total2" \
                  -v i1="$idle1" -v i2="$idle2" '
        BEGIN {
            if(t2>t1)
                printf "%.2f",100*(1-(i2-i1)/(t2-t1))
            else
                print "NA"
        }')
    fi
fi

# 2. Memory usage
memory=$(awk '
/^MemTotal:/ {total=$2}
/^MemAvailable:/ {available=$2; found=1}
END {
    if(total>0 && found)
        printf "%.2f",100*(total-available)/total
    else
        print "NA"
}' /proc/meminfo) || memory="NA"

# 3. Disk free space
disk=$(df -P / | awk '
NR==2 {
    if($2>0)
        printf "%.2f",100*$4/$2
    else
        print "NA"
}') || disk="NA"

# 4. Load average
load=$(awk '{print $1}' /proc/loadavg) || load="NA"

# 5 and 6. Network received and transmitted bytes
network=$(awk '
NR>2 && $1!="lo:" {
    rx+=$2
    tx+=$10
    found=1
}
END {
    if(found)
        printf "%.0f %.0f",rx,tx
    else
        print "NA NA"
}' /proc/net/dev) || network="NA NA"

read -r rx tx <<< "$network"

# 7. Zombie processes
zombies=$(ps -eo stat= | awk '
$1 ~ /^Z/ {count++}
END {print count+0}
') || zombies="NA"

# 8. Real CPU temperature
read_cpu_temperature() {
    local zone type raw hw name label input

    for zone in /sys/class/thermal/thermal_zone*; do
        [[ -r "$zone/type" && -r "$zone/temp" ]] || continue

        read -r type < "$zone/type" || continue

        case "$type" in
            x86_pkg_temp|cpu-thermal|cpu_thermal)
                read -r raw < "$zone/temp" || continue

                if [[ "$raw" =~ ^-?[0-9]+$ ]]; then
                    awk -v t="$raw" 'BEGIN {printf "%.2f\n",t/1000}'
                    return
                fi
                ;;
        esac
    done

    for hw in /sys/class/hwmon/hwmon*; do
        [[ -r "$hw/name" ]] || continue

        read -r name < "$hw/name" || continue

        case "$name" in
            coretemp|k10temp|zenpower)
                for input in "$hw"/temp*_input; do
                    [[ -r "$input" ]] || continue

                    label="${input%_input}_label"
                    [[ -r "$label" ]] || continue
                    read -r type < "$label" || continue

                    case "$type" in
                        "Package id "*|Tdie)
                            read -r raw < "$input" || continue

                            if [[ "$raw" =~ ^-?[0-9]+$ ]]; then
                                awk -v t="$raw" 'BEGIN {printf "%.2f\n",t/1000}'
                                return
                            fi
                            ;;
                    esac
                done
                ;;
        esac
    done

    echo "NA"
}

temperature=$(read_cpu_temperature)

# Yara's contribution: Windows HWiNFO CPU temperature bridge
# Used when the existing Linux temperature sensors are unavailable.
if [[ "$temperature" == "NA" ]]; then
    collector_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    bridge_temperature="$("$collector_dir/windows_temperature.sh")"
    if [[ "$bridge_temperature" =~ ^-?[0-9]+([.][0-9]+)?$ ]]; then
        temperature="$bridge_temperature"
    fi
fi

# Validate percentages
validate_percent() {
    awk -v x="$1" 'BEGIN {
        if(x ~ /^[0-9]+(\.[0-9]+)?$/ && x>=0 && x<=100)
            print x
        else
            print "NA"
    }'
}

cpu=$(validate_percent "$cpu")
memory=$(validate_percent "$memory")
disk=$(validate_percent "$disk")

# Timestamp after collecting readings
timestamp=$(date +%s) || exit 1

# CSV format
header="timestamp,cpu_percent,memory_percent,disk_free_percent,load_1m,network_rx_bytes,network_tx_bytes,zombie_count,cpu_temp_c"

if [[ ! -s "$HISTORY" ]]; then
    printf '%s\n' "$header" > "$HISTORY" || exit 1
elif [[ "$(head -n 1 "$HISTORY")" != "$header" ]]; then
    echo "Error: Incompatible CSV header." >&2
    exit 1
fi

# Save one real reading
printf '%s\n' \
"$timestamp,$cpu,$memory,$disk,$load,$rx,$tx,$zombies,$temperature" \
>> "$HISTORY" || exit 1

# Display system information
echo "===== Lumi System Information ====="
echo "Date: $(date)"
echo "Username: $(whoami)"
echo "Hostname: $(hostname)"
echo "Timestamp: $timestamp"
echo "CPU Usage (%): $cpu"
echo "Memory Usage (%): $memory"
echo "Disk Free (%): $disk"
echo "Load Average: $load"
echo "Network RX (bytes): $rx"
echo "Network TX (bytes): $tx"
echo "Zombie Processes: $zombies"
echo "CPU Temperature (C): $temperature"
echo "Reading saved to history.csv"
