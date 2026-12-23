
#!/bin/bash

# ==========================================
# SysPet - Guard Dog
# Defensive Security Monitor
# ==========================================

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

AUTH_LOG="/var/log/auth.log"
ALERT_FILE="$DIR/guard_alerts.log"
BASELINE_FILE="$DIR/ports_baseline.txt"
HASH_FILE="$DIR/file_hashes.txt"
PROCESS_FILE="$DIR/process_baseline.txt"

INTERVAL=10
CPU_THRESHOLD=80

log_alert() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" >> "$ALERT_FILE"
}

# ==========================================
# 1. FAILED LOGIN DETECTION
# ==========================================

check_failed_logins() {
    [[ -r "$AUTH_LOG" ]] || return

    local current="$DIR/auth_current.tmp"
    local previous="$DIR/auth_previous.tmp"

    grep -a -iE "Failed password|authentication failure|Invalid user|auth could not identify password" \
        "$AUTH_LOG" > "$current"

    if [[ ! -f "$previous" ]]; then
        cp "$current" "$previous"
        rm -f "$current"
        return
    fi

    comm -13 <(sort "$previous") <(sort "$current") |
    while IFS= read -r event; do
        log_alert "FAILED LOGIN | $event"
    done

    mv "$current" "$previous"
}

# ==========================================
# 2. NEW LISTENING PORT DETECTION
# ==========================================

get_ports() {
    ss -H -lntu 2>/dev/null |
        awk '{print $1, $5}' |
        sort -u
}

check_new_ports() {
    local current="$DIR/ports_current.tmp"

    get_ports > "$current"

    if [[ ! -f "$BASELINE_FILE" ]]; then
        cp "$current" "$BASELINE_FILE"
        rm -f "$current"
        return
    fi

    comm -13 <(sort "$BASELINE_FILE") <(sort "$current") |
    while IFS= read -r port; do
        log_alert "NEW LISTENING PORT | $port"
    done

    mv "$current" "$BASELINE_FILE"
}

# ==========================================
# 3. HIGH CPU PROCESS DETECTION
# ==========================================

get_high_cpu_processes() {
    ps -eo pid=,comm=,pcpu= |
        awk -v limit="$CPU_THRESHOLD" '
            $3 >= limit &&
            $2 != "ps" &&
            $2 != "awk" &&
            $2 != "bash" {
                print $1, $2
            }
        '
}

check_high_cpu_processes() {
    local current="$DIR/process_current.tmp"

    get_high_cpu_processes > "$current"

    while IFS= read -r process; do
        [[ -z "$process" ]] && continue

        if ! grep -Fxq "$process" "$PROCESS_FILE" 2>/dev/null; then
            log_alert "HIGH CPU PROCESS | $process"
        fi
    done < "$current"

    mv "$current" "$PROCESS_FILE"
}

# ==========================================
# 4. FILE INTEGRITY - SHA256
# Monitor /etc files only
# ==========================================

create_hash_baseline() {
    {
        for file in \
            /etc/passwd \
            /etc/group \
            /etc/hosts \
            /etc/hostname \
            /etc/ssh/sshd_config
        do
            if [[ -r "$file" ]]; then
                sha256sum "$file"
            fi
        done
    } > "$HASH_FILE"
}

check_changed_files() {
    [[ -f "$HASH_FILE" ]] || return

    local updated="$DIR/file_hashes.tmp"

    while IFS= read -r line; do
        local old_hash="${line%% *}"
        local file="${line#*  }"

        if [[ -f "$file" ]]; then
            local new_hash
            new_hash="$(sha256sum "$file" | awk '{print $1}')"

            if [[ "$new_hash" != "$old_hash" ]]; then
                log_alert "FILE CHANGED | $file"
            fi

            echo "$new_hash  $file" >> "$updated"
        else
            log_alert "FILE MISSING | $file"
        fi
    done < "$HASH_FILE"

    mv "$updated" "$HASH_FILE"
}

# ==========================================
# 5. INITIALIZATION
# ==========================================

if [[ "$EUID" -eq 0 ]]; then
    echo "ERROR: Guard Dog must run as a normal user."
    exit 1
fi

if [[ ! -f "$HASH_FILE" ]]; then
    create_hash_baseline
fi

echo "================================"
echo "GUARD DOG STARTED"
echo "User: $(whoami)"
echo "Interval: ${INTERVAL}s"
echo "================================"

# ==========================================
# 6. MAIN LOOP
# ==========================================

while true; do
    check_failed_logins
    check_new_ports
    check_high_cpu_processes
    check_changed_files

    sleep "$INTERVAL"
done
